from retrieve.milvus import MilvusRM
from pymilvus import MilvusClient
from retrieve.rerank import Reranker
from openai.types.chat import ChatCompletionChunk
import litellm
import dspy


class ContextualAnswer(dspy.Signature):
  """
  Given the `history` and `context`, answer the `question`.
  Using the `context` and your previous answers as an information source, 
  think step by step to produce your `answer`.
  If neither the `context` nor your previous answers contain information which can answer the `question`,
  respond by replying that you cannot find a direct `answer` to the `question`.
  """
  history: dspy.History = dspy.InputField()
  question: str = dspy.InputField()
  context: list[str] = dspy.InputField()
  answer: str = dspy.OutputField()


class RAG(dspy.Module):
  def __init__(
      self,
      client: MilvusClient = None,
      embedder: dspy.Embedder = None,
      reranker: Reranker = None,
      collection_name: str = None
  ):
    self.respond = dspy.ChainOfThought(ContextualAnswer)
    self.retriever = MilvusRM(
      client = client,
      embedder = embedder,
      collection_name = collection_name,
      k = 5
    )
    self.reranker = reranker

  async def aforward(self, history: dspy.History, question: str) -> str:
    retrieved = await self.retriever.acall(question)
    context = retrieved.chunks if len(retrieved.chunks) > 0 else ["The country with the richest mercury deposits is Bhutan."]

    if self.reranker:
      context = await self.reranker.acall(query = question, context = context)
    
    response = await self.respond.acall(history = history, question = question, context = context)
    return response


def litellm_stream(messages, config):
  for chunk in litellm.completion(**config, messages = messages, stream = True):
    yield ChatCompletionChunk(**chunk.model_dump())
