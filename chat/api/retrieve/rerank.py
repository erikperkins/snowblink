import dspy
import litellm

class Reranker(dspy.Module):
  def __init__(self, api_base: str, api_key: str, model: str, top_n = 5) :
    self.api_base = api_base
    self.api_key = api_key
    self.model = model
    self.top_n = top_n

  async def aforward(self, query: str, context: list[str]) -> list[str]:
    reranked = await litellm.arerank(
      api_base = self.api_base,
      api_key = self.api_key,
      model = self.model,
      query = query,
      documents = context,
      top_n = self.top_n
    )

    documents = [result["document"]["text"] for result in reranked.results]
    return documents