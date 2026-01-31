from openai.types.chat import ChatCompletionChunk
from streamlit.logger import get_logger
import streamlit as st
import requests
import logging
import json
import os


logger = get_logger(__name__)
CHAT = os.getenv("CHAT", "http://localhost:8000/chat")


def stream(messages):
  with requests.post(CHAT, json = messages, stream = True) as stream:
    for chunk in stream.iter_content(chunk_size = None, decode_unicode = True):
      yield ChatCompletionChunk(**json.loads(chunk))


st.title("Chat")

if "messages" not in st.session_state:
  st.session_state.messages = []

for i, message in enumerate(st.session_state.messages):
  with st.chat_message(message["role"]):
    st.markdown(message["content"])

if prompt := st.chat_input("Ask something", accept_file = "multiple", accept_audio = True):
  st.session_state.messages.append({"role": "user", "content": prompt.text})

  with st.chat_message("user"):
    st.markdown(prompt.text)

  with st.chat_message(name = "assistant"):
    messages = [
      {"role": message["role"], "content": message["content"]}
      for message in st.session_state.messages
    ]

    with st.spinner("Thinking...", show_time = True):
      response = st.write_stream(stream(messages))

  st.session_state.messages.append({"role": "assistant", "content": response})
