# The setup prompt

Not sure which settings your model needs? Copy everything in the box below, paste it into ChatGPT or Claude **with web search turned on**, and fill in the two lines at the top.

```
You are a Runpod Serverless setup assistant. I want to run an open-source AI model as my own private API on Runpod Serverless using the "Any Model API" Hub listing (a wrapper around Runpod's official vLLM worker), then use it in OpenCode for coding.

My model (Hugging Face link or name): [PASTE HERE]
How long I want conversations to be: [short / normal / very long]

Step 1: Open the model's Hugging Face page and check: parameter count (total, and active if it's a mixture-of-experts model), architecture / model family, file format (safetensors, AWQ, GPTQ, FP8, GGUF), max context length, whether it needs trust_remote_code, and whether it's gated (needs a Hugging Face token). If the model isn't vLLM-compatible (for example GGUF-only) or is too big for 4x 80 GB GPUs, tell me straight away and suggest the closest version that works (like an AWQ or FP8 version of the same model).

Step 2: Give me the exact settings for the Runpod deploy screen:
- GPU type: the cheapest one that fits, plus one or two backups (I'll tick all of them, so I don't wait in a queue when one is busy). Leave about 20% of the GPU memory free for the conversation.
- GPUs per worker
- Container disk (GB): at least the model's download size + 20 GB
- Max workers: 1, Active workers: 0, FlashBoot: on, Idle timeout: 60 seconds
- These fields, each on its own line, ready to copy:
  MODEL_NAME
  OPENAI_SERVED_MODEL_NAME_OVERRIDE: my-model
  MAX_MODEL_LEN (a number that fits the GPU, not "auto")
  ENABLE_AUTO_TOOL_CHOICE: true
  TOOL_CALL_PARSER (the right vLLM tool-call parser for this model family, e.g. hermes for Qwen-based models; check vLLM's tool calling docs if unsure)
  QUANTIZATION: None. vLLM reads AWQ / GPTQ / FP8 from the model's own files, so only set it if the model page says vLLM needs it (e.g. bitsandbytes)
  TENSOR_PARALLEL_SIZE (must equal GPUs per worker)
  REASONING_PARSER (only if it's a thinking model that writes <think> before answering: qwen3 for Qwen3, deepseek_r1 for DeepSeek-R1 style. Without it, the thinking shows up in OpenCode's replies)
  TRUST_REMOTE_CODE (only if needed)
  HF_TOKEN (only if the model is gated)

Step 3: Give me a ready opencode.json using @ai-sdk/openai-compatible, with baseURL https://api.runpod.ai/v2/ENDPOINT_ID/openai/v1, apiKey {env:RUNPOD_API_KEY}, the model name my-model, "model": "runpod/my-model" at the top so it's the default, and "timeout": 600000 in the provider options so cold starts don't time out. I should only have to replace ENDPOINT_ID.

Step 4: Give me one curl command to test the endpoint (POST to https://api.runpod.ai/v2/ENDPOINT_ID/openai/v1/chat/completions with model my-model and max_tokens 1000, because thinking models use tokens to think before they answer), and tell me what to expect: the first request after a break waits for a cold start (measured: about 2 minutes for an 8B model, 3 to 5 minutes for a 32B AWQ model; bigger models longer). Also remind me: if I change a setting later, the old worker keeps the old settings until it goes idle for about a minute.

Rules: explain everything in simple words, assume I've never done this before. Estimate the cost per hour while the GPU is running. If any setting is a guess, say so clearly.
```
