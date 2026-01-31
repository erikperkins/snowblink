from prefect import flow, task
from prefect.logging import get_run_logger
from pymilvus import (
  MilvusClient,
  DataType,
  Function,
  FunctionType
)
from litellm import embedding
from uuid import uuid3, NAMESPACE_URL
from dataclasses import dataclass
from datasets import Dataset, load_dataset
from typing import Optional
from tqdm import tqdm
import numpy as np


CONTEXT_LENGTH = 1024
EMBEDDING_DIMENSION = 768


@dataclass
class CorpusFields:
  id: str
  content: str
  metadata: list[str]


class Embedder:
  def __init__(self, api_base: str, model: str, max_seq_len: int, batch_size: int):
    self.api_base = api_base
    self.model = model
    self.max_seq_len = max_seq_len
    self.batch_size = batch_size

  def __call__(self, input: list[str]) -> np.ndarray:
    response = embedding(input = input, model = self.model, api_base = self.api_base)
    return np.array([item["embedding"] for item in response.data], dtype = np.float32)


@task
def populate(
    milvus: MilvusClient,
    collection_name: str,
    dataset: Dataset,
    embedder: Embedder,
    embedding_dimension: int,
    corpus_fields: CorpusFields
  ) -> None:
  """
  Create schema and insert data into Milvus.
  """
  logger = get_run_logger()

  schema = MilvusClient.create_schema()

  schema.add_field(
    field_name = "uuid",
    datatype = DataType.VARCHAR,
    is_primary = True,
    auto_id = False,
    max_length = 64
  )

  schema.add_field(
    field_name = "id",
    datatype = DataType.VARCHAR,
    is_primary = False,
    max_length = 256
  )

  schema.add_field(
    field_name = "dense_vector",
    datatype = DataType.FLOAT_VECTOR,
    dim = embedding_dimension
  )

  schema.add_field(
    field_name = "content",
    datatype = DataType.VARCHAR,
    max_length = 65535,
    analyzer_params = {"tokenizer": "standard", "filter": ["lowercase"]},
    enable_match = True,
    enable_analyzer = True
  )

  schema.add_field(
    field_name = "sparse_vector",
    datatype = DataType.SPARSE_FLOAT_VECTOR
  )

  schema.add_field(
    field_name = "metadata",
    datatype = DataType.JSON
  )

  bm25_function = Function(
    name = "bm25",
    function_type = FunctionType.BM25,
    input_field_names = ["content"],
    output_field_names = "sparse_vector"
  )

  schema.add_function(bm25_function)

  index_params = MilvusClient.prepare_index_params()

  index_params.add_index(
    field_name = "sparse_vector",
    index_type = "SPARSE_INVERTED_INDEX",
    metric_type = "BM25"
  )

  index_params.add_index(
    field_name = "dense_vector",
    index_type = "FLAT",
    metric_type = "IP"
  )

  if milvus.has_collection(collection_name):
    milvus.drop_collection(collection_name)

  milvus.create_collection(
    collection_name = collection_name,
    schema = schema,
    index_params = index_params,
    metric_type = "IP",
    consistency_level = "Bounded"
  )

  batches = (len(dataset) + embedder.batch_size) // embedder.batch_size
  for i in tqdm(range(batches)):
    start = i * embedder.batch_size
    end = min((i + 1) * embedder.batch_size, len(dataset))

    records = dataset.select(range(start, end))
    
    texts = list(records[corpus_fields.content])
    embeddings = embedder(texts)

    data = []
    for j, record in enumerate(records):
      uuid = str(uuid3(NAMESPACE_URL, record[corpus_fields.content]))

      data.append({
        "uuid": uuid,
        "id": record[corpus_fields.id] if corpus_fields.id else uuid,
        "dense_vector": embeddings[j],
        "content": record[corpus_fields.content],
        "metadata": {field: record[field] for field in corpus_fields.metadata}
      })

    result = milvus.insert(collection_name = collection_name, data = data)
    logger.info(f"Inserted {result.get('insert_count')} records, {start} to {end}")

  logger.info(f"Inserted {milvus.get_collection_stats(collection_name).get('row_count')} records total.")
  
  milvus.flush(collection_name)
  milvus.close()


@flow
def main(dataset_name: str, collection_name: str, limit: Optional[int] = None):
  dataset = load_dataset(dataset_name, split = f"train[:{limit or ''}]")

  corpus_fields = CorpusFields(
    id = "id",
    content = "chunk",
    metadata = [field for field in dataset.features.keys() if field not in ["id", "chunk"]]
  )

  milvus = MilvusClient(uri = "http://milvus.milvus.svc.cluster.local:19530")

  embedder = Embedder(
      api_base = "http://vllm-nomic-engine-service.vllm.svc.cluster.local/v1",
      model = "hosted_vllm/nomic-ai/nomic-embed-text-v1.5",
      max_seq_len = CONTEXT_LENGTH,
      batch_size = 2**10
  )

  populate(milvus, collection_name, dataset, embedder, EMBEDDING_DIMENSION, corpus_fields)


  if __name__ == "__main__":
    main()