#!/usr/bin/env bash
# Quick check that your endpoint works.
#
#   export RUNPOD_API_KEY=your_key
#   bash test.sh YOUR_ENDPOINT_ID
#
# Your Endpoint ID is in the Runpod console > Serverless > your endpoint (e.g. abc123xyz456).
# The first request after a break waits for a cold start: about 2 minutes for an 8B model,
# about 3 minutes for a 32B AWQ model. That's normal. After that, replies take seconds.

ENDPOINT_ID="${1:-${ENDPOINT_ID:-}}"

if [ -z "$ENDPOINT_ID" ]; then
  echo "Usage: bash test.sh YOUR_ENDPOINT_ID"
  exit 1
fi
if [ -z "${RUNPOD_API_KEY:-}" ]; then
  echo "RUNPOD_API_KEY isn't set in this terminal. Run:  export RUNPOD_API_KEY=your_key"
  exit 1
fi

echo "Asking your model to say hi (the first request can take a few minutes)..."

# max_tokens is 1000 because thinking models (like Qwen3) think before they answer.
response=$(curl -s "https://api.runpod.ai/v2/${ENDPOINT_ID}/openai/v1/chat/completions" \
  -H "Authorization: Bearer ${RUNPOD_API_KEY}" \
  -H "Content-Type: application/json" \
  --max-time 900 \
  -d '{
    "model": "my-model",
    "messages": [{"role": "user", "content": "Say hi in one short sentence."}],
    "max_tokens": 1000
  }')

# Print just the answer if python3 is around, otherwise the raw reply.
if command -v python3 >/dev/null 2>&1; then
  printf '%s' "$response" | python3 -c '
import json, sys
raw = sys.stdin.read()
try:
    msg = json.loads(raw)["choices"][0]["message"]
except Exception:
    print("Something went wrong. Raw reply from Runpod:")
    print(raw or "(empty: the request timed out, probably a cold start. Run it again in a minute.)")
    sys.exit(1)
answer = (msg.get("content") or "").strip()
if not answer:
    print("The model only thought and gave no answer yet. Raise max_tokens, or check REASONING_PARSER.")
    sys.exit(1)
print("It works! The model says:", answer)
'
else
  echo "$response"
fi
