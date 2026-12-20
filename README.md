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
- ✅ Tool calling turned on, so coding agents like OpenCode can edit files (tested with Qwen3 8B and Qwen3 32B AWQ)
- ✅ A copy-paste prompt that tells you the exact settings for your model

## What you need

1. A Runpod account: **[sign up here](https://runpod.io?ref=9s65jq8z)** and add a few dollars of credit
2. A model name from [Hugging Face](https://huggingface.co/models), e.g. `Qwen/Qwen3-8B`
3. Optional: [OpenCode](https://opencode.ai) for vibe coding

## Setup in 5 steps

**1. Get your settings.** Using one of the presets (Qwen3 8B, Qwen3 8B abliterated, Qwen3 32B AWQ)? Skip this step, the preset fills everything in. For any other model, copy the prompt from [SETUP_PROMPT.md](SETUP_PROMPT.md) into ChatGPT or Claude (web search on), paste your model link, and it tells you which GPU and settings to use.

**2. Deploy.** Open **[Any Model API on the Runpod Hub](HUB_LINK_HERE)**, click **Deploy**, pick a preset or paste your model, enter the settings from step 1, and create the endpoint. Keep **Max workers 1**, **Active workers 0** and **Idle timeout 60 s** so you only pay while you use it.

**3. Get your keys.** In the [Runpod console](https://runpod.io?ref=9s65jq8z): copy your **Endpoint ID** (Serverless → your endpoint, the short code like `abc123xyz456`) and create an **API key** (Settings → API Keys).

**4. Test it.** Download this repo (green **Code** button → **Download ZIP**, or `git clone`), open a terminal in its folder and run:
```bash
export RUNPOD_API_KEY=your_key
bash examples/test.sh YOUR_ENDPOINT_ID
```
You should see `It works! The model says: Hello! ...`. Prefer Python? `pip install openai`, then `python examples/test.py YOUR_ENDPOINT_ID`.

⚠️ The first request waits for a **cold start**: the worker downloads and loads the model. We measured **about 2 minutes** for Qwen3 8B and **3 to 5 minutes** for Qwen3 32B AWQ. After that, replies take seconds until the worker goes idle.

**5. Vibe code.** Install [OpenCode](https://opencode.ai). Copy [examples/opencode.json](examples/opencode.json) to `~/.config/opencode/opencode.json` (or into your project folder as `opencode.json`), replace `ENDPOINT_ID` with yours, then:
```bash
export RUNPOD_API_KEY=your_key
opencode
```
Your model is already the default, so just start typing. Quick check without the chat screen: `opencode run "create hello.py that prints hello"`. Already have an `opencode.json`? Copy only the `"model"` line and the `"runpod"` block into it.

## Which GPU do I need?

Rough guide. The setup prompt gives you the exact answer for your model.

| Model size | Example | GPU |
|---|---|---|
| up to ~9B | Qwen3 8B | 48 GB (tested). 24 GB (RTX 4090 / L4) should fit with `MAX_MODEL_LEN` 16384 (not tested) |
| ~14B to 32B, AWQ / 4-bit | Qwen3 32B AWQ | 48 GB (A40 / L40S / RTX 6000 Ada), tested |
| ~32B, full size | | 80 GB (A100 / H100) |
| ~70B, AWQ / 4-bit | | 80 GB, or 2× 48 GB |
| bigger | | several 80 GB GPUs per worker (set `TENSOR_PARALLEL_SIZE` to match) |

Tick more than one GPU type when you deploy. If none of your picked GPUs is free, your request just waits in the queue.

## Costs and cold starts (measured)

Tested on 20 Dec 2026 with worker image `v2.33.0` (vLLM 0.35.0), 1 worker on a 48 GB Ada GPU billed at **$1.89 per hour** while running, 32768 context, idle timeout 60 s.

| | Qwen3 8B | Qwen3 32B AWQ |
|---|---|---|
| Cold start (first request → reply) | 115 s | 166 s, 179 s, 277 s (3 starts) |
| Cost of one cold start | about $0.06 | about $0.09 to $0.15 |
| Warm reply ("say hi") | 4 s | 6 s |
| Speed | about 45 tokens/s | about 35 tokens/s |
| OpenCode fixes a bug in a small file | ✅ edits the file | ✅ edits the file, 40 to 60 s |

- You pay per second **only while a worker is running**: the cold start, your requests, then 60 more seconds (the idle timeout, about $0.03) before it shuts down. Idle = $0.
- The whole test (3 cold starts, OpenCode runs, settings changes) cost **$0.62**.
- Want instant replies? Set **Active workers to 1**. But that GPU then runs (and bills) 24/7, about $45 a day at $1.89/h.

## Troubleshooting

| Problem | Fix |
|---|---|
| Worker crashes with "out of memory" | Lower `MAX_MODEL_LEN` (e.g. 16384), or pick a bigger GPU |
| OpenCode chats but can't edit files | Check `ENABLE_AUTO_TOOL_CHOICE` is on and `TOOL_CALL_PARSER` matches the model family (`hermes` for Qwen) |
| Replies start with `<think>` and ramble | It's a thinking model. Set `REASONING_PARSER` (`qwen3` for Qwen3) so the thinking stays out of the answer |
| Test says "only thought and gave no answer" | The model used up `max_tokens` while thinking. Raise `max_tokens` (the test scripts use 1000) |
| You changed the model or a setting, but still get the old one | A warm worker keeps running the old settings until it goes idle. Wait about a minute with no requests (or stop the worker in the endpoint's **Workers** tab), then try again |
| Request waits forever "in queue" | No GPU of your picked types is free. Edit the endpoint and tick more GPU types |
| "Model not supported" | The model isn't vLLM-compatible (e.g. GGUF-only). Ask the setup prompt for an AWQ / FP8 version |
| 401 error | Wrong API key, or the key isn't exported in this terminal |
| Request times out / empty reply | It's probably a cold start. Wait a minute and try again |
| Gated model won't download | Accept the licence on Hugging Face and add your `HF_TOKEN` |

## Use responsibly

Abliterated models have their refusals removed. You're responsible for what you generate and for following the model's licence, Runpod's terms and the law where you live.

## Credits

Built on Runpod's official [vLLM worker](https://github.com/runpod-workers/worker-vllm) (MIT). This repo adds beginner-friendly settings, presets, the setup prompt and OpenCode examples.

**Made by [justlinuxnoob](https://github.com/justlinuxnoob). Don't forget the [tutorial video](YOUTUBE_LINK_HERE)!**
