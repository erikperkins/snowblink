from fastapi import FastAPI, HTTPException
from fastapi.responses import StreamingResponse
from retrieve.milvus import MilvusRM
from retrieve.rerank import Reranker
from pymilvus import MilvusClient, AsyncMilvusClient
from pydantic import BaseModel
from prompt.rag import RAG
from datetime import datetime
import logging
import litellm
import asyncio
import json
import dspy
import os


class Message(BaseModel):
  role: str
  content: str


class HealthCheck(BaseModel):
  status: str = "OK"


logger = logging.getLogger("uvicorn.info")

litellm.callbacks = ["otel"]

LLM = dict(
  api_base = os.getenv("LLM_API_BASE", "http://localhost:5080/v1"),
  api_key = "key",
  model = os.getenv("LLM", "hosted_vllm/meta-llama/Llama-3.2-3B-Instruct"),
  cache = True
)

EMBED = dict(
  api_base = os.getenv("EMBED_API_BASE", "http://localhost:5081/v1"),
  api_key = "key",
  model = os.getenv("EMBED", "hosted_vllm/nomic-ai/nomic-embed-text-v1.5")
)

RERANK = dict(
  api_base = os.getenv("RERANK_API_BASE", "http://localhost:5082/v2/rerank"),
  api_key = "key",
  model = os.getenv("RERANK", "hosted_vllm/mixedbread-ai/mxbai-rerank-base-v2")
)

lm = dspy.LM(**LLM)
milvus = MilvusClient(uri = os.getenv("MILVUS", "http://localhost:19530"))
embedder = dspy.Embedder(**EMBED)
retriever = MilvusRM(client = milvus, embedder = embedder, collection_name = "arxiv")
reranker = Reranker(**RERANK)
 
rag = RAG(
  client = milvus,
  embedder = embedder,
  reranker = reranker,
  collection_name = "arxiv"
)

async def generator(messages):
  with dspy.context(lm = lm):
    questions = [message.content for message in messages[:-1] if message.role == "user"]
    answers = [message.content for message in messages[:-1] if message.role == "assistant"]
    
    assert len(questions) == len(answers)
    history = dspy.History(messages = [dict(question = question, answer = answer) for question, answer in zip(questions, answers)])
    question = messages[-1].content

    stream_predict = dspy.streaming.streamify(
      rag,
      stream_listeners = [dspy.streaming.StreamListener(signature_field_name = "answer")],
      include_final_prediction_in_output_stream = False,
      is_async_program = True,
      async_streaming = True
    )

    i = 0
    dump = {
      "id": "", # TODO: StreamListener for response ID?
      "created": int(datetime.now().timestamp()),
      "model": lm.model,
      "object": "chat.completion.chunk"
    }

    async for chunk in stream_predict(history = history, question = question):
      i += 1

      if isinstance(chunk, dspy.streaming.StreamResponse):
        dump["choices"] = [{"index": i, "delta": {"content": chunk.chunk}}]
      else:
        dump["choices"] = [{"index": i, "delta": {"content": chunk.answer}}]
      
      yield json.dumps(dump)
    

app = FastAPI(title = "Backend")

@app.post("/chat")
async def chat(messages: list[Message]) -> StreamingResponse:
  return StreamingResponse(generator(messages), media_type = "application/json")


@app.get("/health")
async def health() -> HealthCheck:
  return HealthCheck(status = "OK")


@app.post("/count")
async def count(messages: list[Message]) -> StreamingResponse:
  async def arange(m, n):
    for i in range(m, n):
      yield i
      await asyncio.sleep(0.1)

  async def counter():
    async for i in arange(10, 20):
      dump = {
        "id": "",
        "created": int(datetime.now().timestamp()),
        "model": "foo/bar",
        "object": "chat.completion.chunk",
        "choices": [{"index": i, "delta": {"content": str(i) + "\n"}}]
      }
      yield json.dumps(dump)

  return StreamingResponse(counter(), media_type = "application/json")
