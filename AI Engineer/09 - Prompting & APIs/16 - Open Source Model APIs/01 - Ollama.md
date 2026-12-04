# Ollama

*AI Engineer › Prompting & APIs › Open Source Model APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/ollama

vLLM covered in its own lesson is built for high throughput serving on GPU servers. This lesson covers Ollama which sits at the opposite end. It makes it very simple to download and run an open model on a laptop or a single machine and to call it through a local API.

![A GGUF model file with Ollama providing a simple interface to run it locally running on a laptop or personal computer](../images/ollama/1785873936500-143971401.png)

*This is exactly what Ollama does: it provides a simple interface for running a GGUF model file locally right on a laptop or personal computer.*

---

## 1. Introduction

### 1.1 What is it?

Ollama is a free open source tool for running open weight language models on your own computer. One command downloads a model and starts it. Ollama then serves it through a local REST API on port 11434. It runs on macOS and Windows and Linux and uses the GPU when one is available including Apple Silicon. On a CPU only machine it still works but slower.

### 1.2 Why does it exist?

Before tools like Ollama running a model locally meant downloading weights by hand and choosing a quantized file and compiling an inference engine and writing a server. Ollama packages all of that. Models come pre quantized in the GGUF format and the server loads and unloads them from memory as requests arrive.

### 1.3 Why should you learn it?

Ollama is one of the most common ways developers try open models. It lets you build and test an LLM app with no API bill and no data leaving your machine. Because it also offers an OpenAI compatible endpoint you can point existing OpenAI SDK code at a local model by changing one URL. It is also a quick way to test your own fine-tuned model once it is exported to GGUF.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A single-button coffee machine that handles every step automatically is far more approachable than one requiring careful manual setup each time. Ollama makes running a local model this same kind of simple one-step experience.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A developer wanting to quickly test a fine-tuned model locally without setting up cloud infrastructure uses Ollama to get it running in minutes on their own machine.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> vLLM is optimised for many users hitting one GPU server at once. Ollama instead prioritises simple setup and good single user speed on everyday hardware. Knowing both lets you develop locally with Ollama and move to a server engine when traffic grows.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Ollama | A tool that downloads and runs open language models locally and serves them over an HTTP API |
| Model library | Ollama's online catalogue of ready to run models pulled by name and tag such as llama3.2 or qwen3:8b |
| Tag | The part after the colon that picks size or quantization such as 8b or q4_K_M |
| Local API | The HTTP server on localhost:11434 with routes such as /api/chat and /api/generate and an OpenAI compatible /v1 route |
| Modelfile | A small text file that builds a custom model from a GGUF file with a system prompt and parameters |
| keep_alive | How long a model stays loaded in memory after the last request. The default is five minutes |

### 3.2 Fundamental principles

vLLM is optimised for high throughput serving of many requests at once. Ollama is optimised for simple local use and puts ease before raw throughput. Most models in its library are 4 bit or 8 bit quantized so an 8 billion parameter model fits in about 5 GB of memory instead of about 16 GB in 16 bit precision.

![vLLM optimized for high-throughput production serving compared with Ollama optimized for simple local use](../images/ollama/1785873938733-194403661.png)

*This comparison is exactly why vLLM and Ollama though both serving tools target very different use cases and audiences.*

### 3.3 Important components

- The model library covered in this lesson as Ollama's collection of ready to run models.
- The local API covered here as the interface every client uses including the ollama command itself.
- GGUF covered in an earlier lesson as the quantized file format Ollama loads.
- The GGML and llama.cpp family of inference code which Ollama builds on for fast CPU and GPU execution.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Choose a model from Ollama's library or a GGUF file.
> - Run a single command to pull and start it.
> - Ollama manages loading and running the model locally.
> - A simple API or chat interface becomes available immediately.

### 4.2 Internal processing

ollama run first checks if the model is already on disk. If not it downloads the layers from the library into a local folder. The background server then loads the GGUF weights into GPU memory if they fit and otherwise splits layers between GPU and CPU. It applies the model's chat template to your messages and streams tokens back. After keep_alive expires with no new requests the model is unloaded to free memory.

Memory has two parts. The weights take a fixed amount based on size and quantization. The KV cache grows with the context length num_ctx. Ollama's default context is smaller than many models support. Set num_ctx yourself when you need long prompts and remember it costs extra memory.

![Choosing a model from Ollama's library or a GGUF file running a single command to pull and start it simple API available immediately](../images/ollama/1785873940842-795655354.png)

*This flow is exactly how Ollama turns what used to be a complex setup process into a single simple command.*

### 4.3 Data flow

A request travels from your code or the CLI to localhost:11434 as JSON. The server finds the loaded model or loads it. It formats the messages with the chat template and generates tokens. It returns either one JSON reply or a stream of JSON lines. Each reply includes timing and token counts such as eval_count. Nothing leaves your machine unless you expose the port.

![Ollama becoming popular because of extremely simple setup with one command and running well on everyday laptops and desktops](../images/ollama/1785873942643-96277581.png)

*This is exactly why Ollama became the go-to tool for developers wanting to quickly experiment with models locally.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A developer working locally has Ollama load and serve a GGUF model locally providing a simple local API for testing and development enabling fast iteration without needing cloud infrastructure.

![A developer working locally with Ollama loading and serving a GGUF model simple local API for testing fast iteration without cloud infrastructure](../images/ollama/1785873944340-449627474.png)

*This end-to-end view is exactly how Ollama fits into a developer's local workflow for testing and iterating on fine-tuned models.*

### 5.2 Component interaction

- vLLM is the production focused alternative for high throughput multi user serving.
- GGUF and llama.cpp provide the file format and engine that Ollama builds on.
- LM Studio offers a similar local experience with a desktop interface.
- TensorRT-LLM and TGI are other serving engines for larger GPU deployments.

### 5.3 Scalability considerations

Ollama can serve a few requests in parallel and can keep more than one model loaded if memory allows. Settings such as OLLAMA_NUM_PARALLEL and OLLAMA_MAX_LOADED_MODELS control this. It does not do the continuous batching and paged KV cache that let vLLM serve hundreds of users on one GPU. For a team tool or a single app server it is fine. For public high traffic APIs use a server engine.

### 5.4 Where it fits in production

Ollama is widely used for local development and offline demos and privacy sensitive internal tools on a single machine. Teams often build against Ollama's OpenAI compatible endpoint on laptops and switch the base URL to a vLLM server in production.

---

## 6. Examples

### 6.1 Beginner example

Install Ollama from ollama.com. Then pull a small model and chat with it from the terminal. The curl call shows the raw API that every client uses.

```bash
ollama pull llama3.2
ollama run llama3.2 "Explain recursion to a 10 year old in three lines"
ollama list
ollama ps

curl http://localhost:11434/api/chat -d '{
  "model": "llama3.2",
  "messages": [{"role": "user", "content": "Why is the sky blue?"}],
  "stream": false
}'
```

Call the same model from Python with the official ollama package. It needs pip install ollama and a running Ollama app.

```python
import ollama

response = ollama.chat(
    model="llama3.2",
    messages=[
        {"role": "system", "content": "You are a helpful assistant. Answer in two sentences."},
        {"role": "user", "content": "What is the difference between RAM and VRAM?"},
    ],
    options={"temperature": 0.3, "num_ctx": 8192},
    keep_alive="10m",
)

print(response.message.content)
print("tokens generated:", response.eval_count)

for chunk in ollama.chat(
    model="llama3.2",
    messages=[{"role": "user", "content": "Give me three names for a chai shop."}],
    stream=True,
):
    print(chunk.message.content, end="", flush=True)
print()

```

### 6.2 Intermediate example

Load your own fine-tuned GGUF model. Write a Modelfile next to the file. A Modelfile can also add a LoRA adapter on top of a base model with an ADAPTER line.

```text
FROM ./brand-voice-q4_k_m.gguf
PARAMETER temperature 0.7
PARAMETER num_ctx 8192
SYSTEM You write short catchy taglines for an Indian tea brand.
```

Then build and run it:

```bash
ollama create brand-voice -f Modelfile
ollama run brand-voice "Tagline for our new elaichi chai"
```

Because Ollama speaks the OpenAI chat format on /v1 you can reuse OpenAI SDK code. The api_key value is required by the SDK but ignored by Ollama.

```python
from openai import OpenAI

client = OpenAI(base_url="http://localhost:11434/v1", api_key="ollama")

completion = client.chat.completions.create(
    model="llama3.2",
    messages=[{"role": "user", "content": "Explain a REST API in one line."}],
)
print(completion.choices[0].message.content)

```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A development team uses Ollama to quickly test their fine-tuned model locally on each developer's laptop before committing to a full cloud deployment pipeline.

---

## 7. Code Implementation

### 7.1 Complete implementation

Choosing a model and quantization that fit your machine is the most important practical decision with Ollama. The script below estimates memory for an 8 billion parameter Llama style model (32 layers and 8 KV heads of size 128). It runs offline.

```python
BITS_PER_WEIGHT = {"q4_K_M": 4.85, "q8_0": 8.5, "f16": 16.0}


def weights_gb(params_billion: float, quant: str) -> float:
    return params_billion * BITS_PER_WEIGHT[quant] / 8


def kv_cache_gb(layers: int, kv_heads: int, head_dim: int, ctx: int, bytes_per_value: int = 2) -> float:
    return 2 * layers * kv_heads * head_dim * ctx * bytes_per_value / 1e9


llama_8b = {"params_billion": 8.0, "layers": 32, "kv_heads": 8, "head_dim": 128}

for quant in BITS_PER_WEIGHT:
    for ctx in (4096, 32768):
        w = weights_gb(llama_8b["params_billion"], quant)
        kv = kv_cache_gb(llama_8b["layers"], llama_8b["kv_heads"], llama_8b["head_dim"], ctx)
        print(f"{quant:7} ctx={ctx:<6} weights={w:5.1f} GB  kv_cache={kv:4.1f} GB  total={w + kv:5.1f} GB")

```

### 7.2 Code explanation

Running it prints:

```text
q4_K_M  ctx=4096   weights=  4.8 GB  kv_cache= 0.5 GB  total=  5.4 GB
q4_K_M  ctx=32768  weights=  4.8 GB  kv_cache= 4.3 GB  total=  9.1 GB
q8_0    ctx=4096   weights=  8.5 GB  kv_cache= 0.5 GB  total=  9.0 GB
q8_0    ctx=32768  weights=  8.5 GB  kv_cache= 4.3 GB  total= 12.8 GB
f16     ctx=4096   weights= 16.0 GB  kv_cache= 0.5 GB  total= 16.5 GB
f16     ctx=32768  weights= 16.0 GB  kv_cache= 4.3 GB  total= 20.3 GB
```

- weights_gb multiplies parameters by bits per weight. q4_K_M averages a little under 5 bits per weight once scales are included.
- kv_cache_gb counts a key and a value vector per layer per KV head per token at 2 bytes each. That is 128 KiB per token for this model.
- On a 16 GB laptop the q4_K_M build with a 4096 token context fits easily. f16 with a 32K context does not.
- These are estimates. Run ollama ps after loading a model to see the real memory use and the GPU and CPU split.

### 7.3 Best coding practices

- Pin a model tag such as llama3.2:3b in code instead of relying on latest which can change.
- Set num_ctx explicitly when prompts are long.
- Use Ollama for local development and a production focused engine like vLLM for high traffic deployment.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Ollama itself plus the official ollama Python and JavaScript libraries.
- The OpenAI SDK pointed at http://localhost:11434/v1 for code that should work with both cloud and local models.
- llama.cpp covered in its own lesson which provides the GGUF format and much of the engine design Ollama builds on.

### 8.2 Frameworks

LangChain has a langchain-ollama package with ChatOllama and LlamaIndex has an Ollama integration. Open WebUI is a popular browser chat interface that runs on top of Ollama.

### 8.3 Tools

The Ollama library at ollama.com lists ready to run models from Meta and Google and Mistral and Alibaba and others with their sizes and tags. Hugging Face GGUF repositories can also be pulled directly by name.

### 8.4 When to use each

Use Ollama for local development testing and personal use and a production-focused engine like vLLM for actual scaled deployment.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Ollama makes running a model locally extremely simple requiring minimal setup.
- It runs well on everyday consumer hardware without needing cloud infrastructure.

### 9.2 Drawbacks

- Ollama is not designed for high throughput large scale multi user serving.
- Local memory limits what model sizes and context lengths you can run.
- Heavily quantized small models are noticeably weaker than large hosted models on hard reasoning tasks.

### 9.3 Trade-offs

Ollama trades production-scale throughput for exceptional simplicity and ease of local use.

### 9.4 Common mistakes

- Using Ollama for large scale public serving where a purpose built engine like vLLM fits better.
- Leaving num_ctx at the default and then wondering why long prompts lose their beginning.
- Exposing port 11434 to the internet. The API has no authentication by default.
- Not verifying a custom model is a valid GGUF file with the right chat template before loading it.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses Ollama specifically for local development and testing not production-scale deployment.

### 10.2 Optimization techniques

Choose the quantization that fits in GPU memory with room for the KV cache. q4_K_M is the usual default. Use q8_0 when you have spare memory and need slightly better quality.

### 10.3 Performance recommendations

Test a model thoroughly with Ollama locally before committing to a full more complex production deployment.

---

## 11. Real Company Usage

### 11.1 Google

Google's Gemma open models are published in the Ollama library on release so developers can run them locally.

### 11.2 OpenAI

OpenAI's open weight gpt-oss models were made available in the Ollama library when they were released in 2025.

### 11.3 Meta

Meta's Llama models are among the most pulled models in the Ollama library.

### 11.4 Open WebUI

Open WebUI is a widely used open source chat interface that uses Ollama as its default local backend.

### 11.5 LangChain

LangChain maintains the langchain-ollama integration so agents and RAG pipelines can run fully on local models.

### 11.6 Developer teams

Many teams use Ollama on laptops for development and offline demos and switch to a hosted model or a vLLM server for production.

### 11.7 Production architecture

A typical workflow codes against the OpenAI compatible API. It runs Ollama on developer machines and points the same code at a production serving engine in deployment.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a local document helper. It runs a small model in Ollama and answers questions about a text file you paste in. It works with no internet once the model is pulled.

### 12.2 Step-by-step implementation

1. Install Ollama and pull a small model such as llama3.2.
2. Write a Python script that reads a text file and sends it with a question through ollama.chat.
3. Set num_ctx large enough for the file and print eval_count and total_duration.
4. Switch the same script to the OpenAI SDK with base_url set to the local /v1 endpoint.
5. Compare answers from a 4 bit and an 8 bit tag of the same model.

### 12.3 Production-ready approach

A production ready approach keeps Ollama behind your own app server and never exposes its port publicly. It pins model tags and sets num_ctx and keep_alive explicitly. It moves to vLLM or a similar engine when concurrent traffic grows.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model that loads but answers badly because a custom GGUF was created without the right chat template. Another is very slow output because the model did not fit in GPU memory and part of it runs on the CPU.

### 13.2 Debugging techniques

Run ollama ps to see each loaded model and how much of it sits on the GPU. Check the server log for load errors. For a custom model run ollama show with the model name to check its template and parameters.

### 13.3 Monitoring

Monitor memory and GPU use while larger models run. Track eval_count divided by eval_duration from each response to see tokens per second.

### 13.4 Logging

Log which model and version were used for every local testing session for reproducibility.

### 13.5 Security

Ollama binds to localhost by default. Setting OLLAMA_HOST to 0.0.0.0 exposes it to the network without any login so put it behind a reverse proxy with authentication if others need it. GGUF files are a data format and not pickle but only pull models from sources you trust.

### 13.6 Cost optimization

Local testing with Ollama avoids cloud infrastructure costs during development and early experimentation.

---

## 14. Summary

### 14.1 Key takeaways

- Ollama runs open models locally with one command and serves them on localhost:11434.
- It supports its own API and an OpenAI compatible /v1 API.
- Quantized GGUF models let 8 billion parameter models run in about 5 GB of memory.
- It is best for local development and single machine use and not for large scale serving.

### 14.2 Important points to remember

- Use Ollama for local development and move to an engine like vLLM for high traffic deployment.
- Set num_ctx and pin model tags.
- Never expose the Ollama port publicly without authentication.

### 14.3 Quick revision

Ollama makes running an open model locally a one command job and gives you a local API that works with the OpenAI SDK. Pick a quantization that fits your memory and use a server engine for high traffic production.

