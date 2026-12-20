# Any Model API

**Run almost any AI model from Hugging Face as your own private API, even if your PC can't run it.**
Open models, coding models, abliterated / uncensored models. Paste the model name, click deploy, and use it in OpenCode, Cursor, Cline or your own code.

## 🎬 Watch the full tutorial first

**▶️ [Step-by-step video: YOUTUBE_LINK_HERE](YOUTUBE_LINK_HERE)**

The video shows every click, from a fresh account to vibe coding in OpenCode with your own model.

---

## What you get

- ✅ Your own OpenAI-compatible API (works with anything that supports a "custom OpenAI provider")
- ✅ Any vLLM-compatible model from Hugging Face, including abliterated ones
- ✅ Pay only while it's running. It scales to zero when you're not using it
- ✅ Tool calling turned on, so coding agents like OpenCode can edit files
- ✅ A copy-paste prompt that tells you the exact settings for your model

## What you need

1. A Runpod account: **[sign up here](https://runpod.io?ref=9s65jq8z)** and add a few dollars of credit
2. A model name from [Hugging Face](https://huggingface.co/models), e.g. `Qwen/Qwen3-8B`
3. Optional: [OpenCode](https://opencode.ai) for vibe coding

## Setup in 5 steps

**1. Get your settings.** Copy the prompt from [SETUP_PROMPT.md](SETUP_PROMPT.md) into ChatGPT or Claude (web search on), paste your model link, and it tells you which GPU and settings to use.

**2. Deploy.** Open **[Any Model API on the Runpod Hub](HUB_LINK_HERE)**, click **Deploy**, pick a preset or paste your model, enter the settings from step 1, and create the endpoint.

**3. Get your keys.** In the [Runpod console](https://runpod.io?ref=9s65jq8z): copy your **Endpoint ID** (Serverless → your endpoint) and create an **API key** (Settings → API Keys).

**4. Test it.** Put your Endpoint ID into [examples/test.sh](examples/test.sh) and run:
```bash
RUNPOD_API_KEY=your_key bash examples/test.sh
```
⚠️ The first request can take **a few minutes**, because the worker has to download and load the model. After that it's fast until the worker goes idle.

**5. Vibe code.** Copy [examples/opencode.json](examples/opencode.json) to `~/.config/opencode/opencode.json`, replace `ENDPOINT_ID`, then:
```bash
export RUNPOD_API_KEY=your_key
opencode
```
Press `Ctrl+P` → **Switch model** → pick **My Model**.

## Which GPU do I need?

Rough guide. The setup prompt gives you the exact answer for your model.

| Model size | Example | GPU |
|---|---|---|
| up to ~9B | Qwen3 8B | 24 GB (RTX 4090 / L4) or 48 GB |
| ~14B to 32B, AWQ / 4-bit | Qwen3 32B AWQ | 48 GB (A40 / L40S / RTX 6000 Ada) |
| ~32B, full size | | 80 GB (A100 / H100) |
| ~70B, AWQ / 4-bit | | 80 GB, or 2× 48 GB |
| bigger | | several 80 GB GPUs per worker (set `TENSOR_PARALLEL_SIZE` to match) |

## Costs and cold starts

- You pay per second **only while a worker is running**. With Active workers set to 0, it costs nothing while idle.
- A **cold start** (the first request after a break) re-downloads and loads the model. Small models: about a minute. Big models: several minutes.
- Want instant replies? Set **Active workers to 1**. But that GPU then runs (and bills) 24/7.

## Troubleshooting

| Problem | Fix |
|---|---|
| Worker crashes with "out of memory" | Lower `MAX_MODEL_LEN` (e.g. 16384), or pick a bigger GPU |
| OpenCode chats but can't edit files | Check `ENABLE_AUTO_TOOL_CHOICE` is on and `TOOL_CALL_PARSER` matches the model family |
| "Model not supported" | The model isn't vLLM-compatible (e.g. GGUF-only). Ask the setup prompt for an AWQ / FP8 version |
| 401 error | Wrong API key, or the key isn't exported in this terminal |
| Request times out | It's probably a cold start. Wait and try again |
| Gated model won't download | Accept the licence on Hugging Face and add your `HF_TOKEN` |

## Use responsibly

Abliterated models have their refusals removed. You're responsible for what you generate and for following the model's licence, Runpod's terms and the law where you live.

## Credits

Built on Runpod's official [vLLM worker](https://github.com/runpod-workers/worker-vllm) (MIT). This repo adds beginner-friendly settings, presets, the setup prompt and OpenCode examples.

**Made by [justlinuxnoob](https://github.com/justlinuxnoob). Don't forget the [tutorial video](YOUTUBE_LINK_HERE)!**
