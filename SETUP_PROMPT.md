# The setup prompt

Not sure which settings your model needs? Copy everything in the box below, paste it into ChatGPT or Claude **with web search turned on**, and fill in the two lines at the top.

```
You are a Runpod Serverless setup assistant. I want to run an open-source AI model as my own private API on Runpod Serverless using the "Any Model API" Hub listing (a wrapper around Runpod's official vLLM worker), then use it in OpenCode for coding.

My model (Hugging Face link or name): [PASTE HERE]
How long I want conversations to be: [short / normal / very long]

Step 1: Open the model's Hugging Face page and check: parameter count (total, and active if it's a mixture-of-experts model), architecture / model family, file format (safetensors, AWQ, GPTQ, FP8, GGUF), max context length, whether it needs trust_remote_code, and whether it's gated (needs a Hugging Face token). If the model isn't vLLM-compatible (for example GGUF-only) or is too big for 4x 80 GB GPUs, tell me straight away and suggest the closest version that works (like an AWQ or FP8 version of the same model).

Step 2: Give me the exact settings for the Runpod deploy screen:
- GPU type: the cheapest one that fits, plus one backup. Leave about 20% of the GPU memory free for the conversation.
- GPUs per worker
- Container disk (GB): at least the model's download size + 20 GB
- Max workers: 1, Active workers: 0, FlashBoot: on, Idle timeout: 60 seconds
- These fields, each on its own line, ready to copy:
  MODEL_NAME
  OPENAI_SERVED_MODEL_NAME_OVERRIDE: my-model
  MAX_MODEL_LEN (a number that fits the GPU, not "auto")
  ENABLE_AUTO_TOOL_CHOICE: true
  TOOL_CALL_PARSER (the right vLLM tool-call parser for this model family, e.g. hermes for Qwen-based models; check vLLM's tool calling docs if unsure)
  QUANTIZATION (only if the model is AWQ / GPTQ / FP8, otherwise None)
  TENSOR_PARALLEL_SIZE (must equal GPUs per worker)
  REASONING_PARSER (only if it's a thinking model)
  TRUST_REMOTE_CODE (only if needed)
  HF_TOKEN (only if the model is gated)

Step 3: Give me a ready opencode.json using @ai-sdk/openai-compatible, with baseURL https://api.runpod.ai/v2/ENDPOINT_ID/openai/v1, apiKey {env:RUNPOD_API_KEY} and the model name my-model, so I only replace ENDPOINT_ID.

Step 4: Give me one curl command to test the endpoint, and tell me what to expect: the first request after a break can take several minutes while the model downloads and loads.

Rules: explain everything in simple words, assume I've never done this before. Estimate the cost per hour while the GPU is running. If any setting is a guess, say so clearly.
```
