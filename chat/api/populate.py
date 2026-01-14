from retrieve.milvus import CorpusFields, populate
from pymilvus import MilvusClient
from datasets import load_dataset
from dspy import Embedder


CONTEXT_LENGTH = 1024
EMBEDDING_DIMENSION = 768


if __name__ == "__main__":
  arxiv = load_dataset("jamescalam/ai-arxiv2-chunks", split = "train")

  corpus_fields = CorpusFields(
    id = "id",
    content = "chunk",
    metadata = [field for field in arxiv.features.keys() if field not in ["id", "chunk"]]
  )

  milvus = MilvusClient(uri = "http://milvus.milvus.svc.cluster.local:19530")

  embedder = Embedder(
      api_base = "http://vllm-nomic-engine-service.vllm.svc.cluster.local/v1",
      model = "hosted_vllm/nomic-ai/nomic-embed-text-v1.5",
      max_seq_len = CONTEXT_LENGTH,
      batch_size = 2**10
  )

  populate(
      milvus,
      "arxiv",
      arxiv,
      embedder,
      EMBEDDING_DIMENSION,
      corpus_fields
  )