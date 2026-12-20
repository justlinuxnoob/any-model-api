# Quick check that your endpoint works, in Python.
#
#   pip install openai
#   export RUNPOD_API_KEY=your_key
#   python test.py YOUR_ENDPOINT_ID
#
# The first request after a break waits for a cold start: about 2 minutes for an 8B model,
# about 3 minutes for a 32B AWQ model. After that, replies take seconds.
import os
import sys

from openai import OpenAI

endpoint_id = sys.argv[1] if len(sys.argv) > 1 else os.environ.get("ENDPOINT_ID", "")
if not endpoint_id:
    sys.exit("Usage: python test.py YOUR_ENDPOINT_ID")
if not os.environ.get("RUNPOD_API_KEY"):
    sys.exit("RUNPOD_API_KEY isn't set in this terminal. Run:  export RUNPOD_API_KEY=your_key")

client = OpenAI(
    api_key=os.environ["RUNPOD_API_KEY"],
    base_url=f"https://api.runpod.ai/v2/{endpoint_id}/openai/v1",
    timeout=900,
)

print("Asking your model to say hi (the first request can take a few minutes)...")
reply = client.chat.completions.create(
    model="my-model",
    messages=[{"role": "user", "content": "Say hi in one short sentence."}],
    max_tokens=1000,  # thinking models (like Qwen3) think before they answer
)
answer = (reply.choices[0].message.content or "").strip()
if not answer:
    sys.exit("The model only thought and gave no answer yet. Raise max_tokens, or check REASONING_PARSER.")
print("It works! The model says:", answer)
