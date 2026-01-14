from pymilvus import (
  MilvusClient,
  AnnSearchRequest,
  RRFRanker,
  DataType,
  Function,
  FunctionType
)
from pymilvus.exceptions import MilvusException
from dspy import (
  Embedder,
  Retrieve,
  Prediction,
  Module
)
from uuid import uuid3, NAMESPACE_URL
from dataclasses import dataclass
from datasets import Dataset
from tqdm import tqdm
import logging


logger = logging.getLogger(__name__)


@dataclass
class CorpusFields:
  id: str
  content: str
  metadata: list[str]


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
    end = min(i + 1, embedder.batch_size)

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

    milvus.insert(collection_name = collection_name, data = data)


class MilvusRM(Module):
  def __init__(
      self,
      client: MilvusClient,
      embedder: Embedder,
      collection_name: str,
      k: int = 5
    ):
    """
    Milvus retrieval module.
    """
    self.client = client
    self.embedder = embedder
    self.collection_name = collection_name
    self.k = k

  async def aforward(self, query: str | list[str]) -> Prediction:
    """
    Perform a hybrid search request using dense and sparse representations.
    Rerank the combined results.
    """
    if not isinstance(query, list):
      query = [query]

    embedding = await self.embedder.acall(query)

    sparse_request = AnnSearchRequest(
      query,
      "sparse_vector",
      {"metric_type": "BM25"},
      limit = self.k
    )

    dense_request = AnnSearchRequest(
      embedding,
      "dense_vector",
      {"metric_type": "IP"},
      limit = self.k
    )

    try:
      results = self.client.hybrid_search(
        collection_name = self.collection_name,
        reqs = [sparse_request, dense_request],
        output_fields = ["content", "metadata"],
        ranker = RRFRanker(),
        limit = 2 * self.k
      )

      sorted_matches = sorted(results[0], key = lambda match: match["distance"], reverse = True)

      prediction = Prediction(
        chunks = [match["entity"]["content"] for match in sorted_matches],
        uuids = [match["uuid"] for match in sorted_matches],
        titles = [match["entity"]["metadata"]["title"] for match in sorted_matches]
      )

      return prediction
    except: 
      logger.error(f"Collection {self.collection_name} not found.")
      return Prediction(chunks = [], uuids = [], titles = [])

