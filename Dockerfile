# Any Model API
# A thin wrapper around Runpod's official vLLM worker (MIT licensed):
# https://github.com/runpod-workers/worker-vllm
#
# Nothing is rebuilt here. The official image already contains vLLM, the
# OpenAI-compatible routes and the serverless handler (/src/handler.py).
# All the setup happens through the environment variables in .runpod/hub.json.
# Checked 2026-12-20: v2.33.0 is the newest stable tag (vLLM 0.35.0, CUDA 13.0).
# Newer tags: https://hub.docker.com/r/runpod/worker-v1-vllm/tags (ignore test-* and dev-*).
FROM runpod/worker-v1-vllm:v2.33.0
