# Quick check that your endpoint works, in Python.
# pip install openai
# Replace ENDPOINT_ID, then run:  RUNPOD_API_KEY=your_key python test.py
# The first request after a break can take a few minutes while the model loads.
import os
from openai import OpenAI

ENDPOINT_ID = "ENDPOINT_ID"

client = OpenAI(
    api_key=os.environ["RUNPOD_API_KEY"],
    base_url=f"https://api.runpod.ai/v2/{ENDPOINT_ID}/openai/v1",
    timeout=600,
)

reply = client.chat.completions.create(
    model="my-model",
    messages=[{"role": "user", "content": "Say hi in one short sentence."}],
    max_tokens=100,
)
print(reply.choices[0].message.content)
