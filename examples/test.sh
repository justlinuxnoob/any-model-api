#!/usr/bin/env bash
# Quick check that your endpoint works.
# 1. Replace ENDPOINT_ID below with your endpoint's ID (Runpod console > Serverless > your endpoint).
# 2. Run:  RUNPOD_API_KEY=your_key bash test.sh
# The first request after a break can take a few minutes while the model loads. That's normal.

ENDPOINT_ID="ENDPOINT_ID"

curl -s "https://api.runpod.ai/v2/${ENDPOINT_ID}/openai/v1/chat/completions" \
  -H "Authorization: Bearer ${RUNPOD_API_KEY}" \
  -H "Content-Type: application/json" \
  --max-time 600 \
  -d '{
    "model": "my-model",
    "messages": [{"role": "user", "content": "Say hi in one short sentence."}],
    "max_tokens": 100
  }'
echo
