# llama.cpp

*AI Engineer › Prompting & APIs › Open Source Model APIs* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/prompting-apis/llama-cpp

The previous lesson covered LM Studio, a visual app for running models locally. This lesson covers llama.cpp, the open source C/C++ engine that LM Studio uses to run GGUF models and that started the whole local LLM movement. Ollama was also built on it and still uses its ggml library.

![A model converted to an efficient on-device format run directly on CPU or modest hardware by llama.cpp resulting in fast local inference without a powerful GPU](../images/llama-cpp/1785913073635-157993583.png)

*This is exactly what llama.cpp provides: fast local inference on modest hardware without requiring a powerful GPU.*

---

## 1. Introduction

### 1.1 What is it?

llama.cpp is an open source project started by Georgi Gerganov in March 2023 and now maintained under the ggml-org organisation on GitHub. It runs large language models in plain C/C++ with no Python or PyTorch needed at run time. It works on ordinary CPUs and also uses GPUs through backends such as CUDA for NVIDIA, Metal for Apple Silicon, Vulkan, ROCm for AMD and SYCL for Intel. Models are stored in its own single file format called GGUF.

The project ships ready to use programs. llama-cli chats with a model in the terminal. llama-server runs an OpenAI compatible HTTP server with a small web chat page. llama-quantize shrinks a model to fewer bits and llama-bench measures speed.

### 1.2 Why does it exist?

A 7B model in 16 bit precision needs about 14 GB of memory and is usually run with PyTorch on an NVIDIA GPU. Most laptops and phones cannot do that. llama.cpp exists to make such models run on everyday hardware. It does this with quantisation that shrinks weights to 4 to 8 bits, hand tuned CPU code that uses vector instructions such as AVX and NEON and the option to split layers between CPU and GPU.

### 1.3 Why should you learn it?

Ollama and LM Studio from this module both sit on llama.cpp and its ggml library. When you understand llama.cpp you understand what their settings really mean: the GGUF file, the quantisation level, the context size and how many layers go to the GPU. You can also use llama.cpp directly when you need a tiny dependency free server, an offline app or an edge device.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a Maruti Alto compared with a luxury SUV. Both take you to office. The Alto is light, cheap to run and parks anywhere. llama.cpp is that small efficient car for AI models. It may not win a race against a data centre GPU but it gets a capable model running on the laptop you already own.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A field survey team in rural Madhya Pradesh needed a model that could summarise notes on laptops with no GPU and often no internet. A 3B model quantised to 4 bits ran through llama.cpp at a usable speed on the laptop CPUs and worked fully offline.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> LM Studio from the previous lesson gives you buttons and sliders. llama.cpp is the engine that does the actual maths when you press them. Knowing the engine lets you tune it directly, run it on servers and devices where no desktop app exists and debug problems the app hides.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| ggml | The C tensor library under llama.cpp that does the maths on CPU and GPU backends |
| GGUF | A single file format that stores quantised weights, the tokenizer and model settings together |
| Quantisation | Storing weights in fewer bits with a shared scale per small block of weights to cut memory and speed up inference |
| Q4_K_M and Q8_0 | Common GGUF quantisation types. Q4_K_M is about 4.8 bits per weight and Q8_0 is about 8.5 |
| n_gpu_layers (-ngl) | How many transformer layers are offloaded to the GPU. The rest run on the CPU |
| Context size (-c) | Maximum tokens the model can attend to. It decides how big the KV cache is |
| llama-server | The built in HTTP server with OpenAI compatible routes such as /v1/chat/completions |

### 3.2 Fundamental principles

Token generation on a local machine is usually limited by memory bandwidth and not by raw compute. For every new token the whole model must be read from memory once. A 4 bit model is about a quarter the size of a 16 bit one so it can produce tokens roughly up to four times faster on the same machine and fits where the larger one would not. llama.cpp is built around this idea. Small quantised weights and tight loops on whatever hardware you have.

![GPU-focused frameworks typically needing a powerful dedicated GPU compared with llama.cpp being built to run efficiently on CPU or modest hardware](../images/llama-cpp/1785913075663-324191259.png)

*This comparison shows exactly what makes llama.cpp accessible: efficient performance without requiring expensive specialized hardware.*

### 3.3 Important components

- The GGUF model file. You can download ready made GGUF files from Hugging Face or create one with convert_hf_to_gguf.py.
- The quantiser llama-quantize that turns a 16 bit GGUF into Q8_0, Q4_K_M or other types.
- The ggml backends that run the maths on CPU, CUDA, Metal, Vulkan and others.
- The front ends: llama-cli for the terminal, llama-server for HTTP and the C API that bindings such as llama-cpp-python wrap.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Get a GGUF file. Download one from Hugging Face or convert a model with convert_hf_to_gguf.py.
> - Optionally quantise it with llama-quantize, for example to Q4_K_M.
> - Start llama-cli or llama-server with the file, a context size and the number of GPU layers.
> - Send prompts from the terminal, the web page or any OpenAI compatible client.

### 4.2 Internal processing

At start up llama.cpp memory maps the GGUF file so the operating system loads weights only as they are needed. It reads the tokenizer and chat template stored in the file and places the chosen number of layers on the GPU. For a request it applies the chat template, tokenises the prompt and processes all prompt tokens in one pass called prompt processing. Then it generates one token at a time, storing attention keys and values in the KV cache so earlier tokens are not recomputed. Sampling settings such as temperature, top_p and repeat penalty pick each next token.

![Converting a model into the GGUF format loading it into llama.cpp llama.cpp running inference efficiently on available hardware application receiving fast local results without a powerful GPU](../images/llama-cpp/1785913077287-67358663.png)

*This flow is exactly the practical process behind running efficient local inference through llama.cpp.*

### 4.3 Data flow

With llama-server the data path looks like a cloud API but stays on your machine or network. Your client sends JSON to http://localhost:8080/v1/chat/completions. The server queues the request into one of its slots, runs the model and returns a chat completion or a stream of chunks. It also has /health for readiness checks, /v1/embeddings when started with an embedding model and /metrics when metrics are turned on. Tools built on this engine include LM Studio, Ollama (through ggml) and many mobile and desktop apps.

![Tools built on top of llama.cpp including Ollama a friendly command-line and API wrapper LM Studio a visual desktop app for local models and many other local inference tools across the ecosystem](../images/llama-cpp/1785913079086-168984581.png)

*Recognizing these tools together is exactly what a developer needs to see how central llama.cpp is to the local model ecosystem.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

On a laptop the picture is one process. Your app talks to llama-server or links the library directly. On a small server you can run llama-server with several parallel slots set by --parallel behind a reverse proxy that adds authentication. On phones and edge boards apps embed the C library or bindings and ship a small GGUF model inside the app.

![An application needing efficient local inference on modest hardware model converted to GGUF and loaded into llama.cpp llama.cpp running inference efficiently on CPU or modest GPU application receiving fast results without needing high-end hardware](../images/llama-cpp/1785913080769-872840034.png)

*This end-to-end view is exactly how llama.cpp fits into a real application needing efficient inference on modest hardware.*

### 5.2 Component interaction

- Ollama and LM Studio, covered earlier in this module, are friendlier layers over the same engine.
- vLLM, covered earlier in this module, is the contrasting engine built for many users on data centre GPUs.
- This completes the Open Source Model APIs module. The next module covers Embeddings APIs that turn text into numeric vectors, and llama-server can serve embedding models too.

### 5.3 Scalability considerations

llama-server can handle several requests at once through parallel slots and continuous batching but each slot shares one machine's memory and bandwidth. It is great for one user, a team or an edge device. For hundreds of concurrent users on GPUs an engine like vLLM usually gives much higher throughput.

### 5.4 Where it fits in production

llama.cpp fits in local development, offline desktop and mobile apps, privacy sensitive tools that must not send data out and CPU only servers where GPUs are not available. Its server's OpenAI compatible API lets the same app code move to a hosted API later.

---

## 6. Examples

### 6.1 Beginner example

Install llama.cpp with a package manager or download a release build from GitHub. On macOS brew install llama.cpp works. The -hf option downloads a GGUF straight from Hugging Face. -ngl 99 offloads all layers to the GPU if you have one and -c sets the context size.

```bash
brew install llama.cpp

llama-cli -hf Qwen/Qwen2.5-0.5B-Instruct-GGUF:Q4_K_M -p "What is a linked list?" -n 100

llama-server -hf Qwen/Qwen2.5-0.5B-Instruct-GGUF:Q4_K_M -c 4096 -ngl 99 --port 8080
```

Once the server is running open http://localhost:8080 for its chat page or call it from Python with the OpenAI SDK. This script streams the reply and measures time to first token.

```python
import time
from openai import OpenAI

client = OpenAI(base_url="http://localhost:8080/v1", api_key="sk-no-key-required")

prompt = "Explain what a hash map is in three short lines."
start = time.perf_counter()
stream = client.chat.completions.create(
    model="local",
    messages=[{"role": "user", "content": prompt}],
    max_tokens=100,
    stream=True,
)
first_token = None
pieces = []
for chunk in stream:
    if not chunk.choices:
        continue
    delta = chunk.choices[0].delta.content or ""
    if delta and first_token is None:
        first_token = time.perf_counter() - start
    pieces.append(delta)
total = time.perf_counter() - start
print("".join(pieces))
print(f"time to first token {first_token:.2f}s, total {total:.2f}s")
```

### 6.2 Intermediate example

To see why quantisation works this script copies the core idea behind GGUF types such as Q8_0 and Q4_0. Weights are split into blocks of 32. Each block stores one 16 bit scale plus small integers. It runs with NumPy and prints the real size and error.

```python
import numpy as np

BLOCK = 32

def quantize_blocks(weights, bits):
    levels = 2 ** (bits - 1) - 1
    blocks = weights.reshape(-1, BLOCK)
    scales = np.abs(blocks).max(axis=1, keepdims=True) / levels
    scales[scales == 0] = 1.0
    q = np.clip(np.round(blocks / scales), -levels, levels).astype(np.int8)
    return q, scales.astype(np.float16)

def dequantize(q, scales):
    return (q.astype(np.float32) * scales.astype(np.float32)).reshape(-1)

if __name__ == "__main__":
    rng = np.random.default_rng(0)
    weights = rng.normal(0, 0.02, size=4096 * BLOCK).astype(np.float32)
    print(f"F32 : 32.0 bits per weight, size {weights.nbytes / 1024:.0f} KB")
    for bits in (8, 4):
        q, scales = quantize_blocks(weights, bits)
        restored = dequantize(q, scales)
        bits_per_weight = bits + 16 / BLOCK
        size_kb = weights.size * bits_per_weight / 8 / 1024
        error = np.abs(restored - weights).mean() / np.abs(weights).mean()
        print(f"Q{bits}  : {bits_per_weight:.1f} bits per weight, size {size_kb:.0f} KB, mean relative error {error:.2%}")
```

Output:

```text
F32 : 32.0 bits per weight, size 512 KB
Q8  : 8.5 bits per weight, size 136 KB, mean relative error 0.56%
Q4  : 4.5 bits per weight, size 72 KB, mean relative error 10.24%
```

8 bit blocks are almost lossless. Naive 4 bit blocks lose more per weight. Real K quants such as Q4_K_M use smarter nested scales and keep sensitive tensors at higher precision so the drop in answer quality is much smaller than this simple version suggests. Always test quality on your own prompts.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Mozilla's llamafile project packs llama.cpp and a GGUF model into one executable that runs on Windows, macOS and Linux. A team can hand a single file to staff and they get a private local chatbot with no install and no internet.

---

## 7. Code Implementation

### 7.1 Complete implementation

The Python bindings llama-cpp-python let you use llama.cpp inside a Python program without a separate server. Install them with pip install llama-cpp-python. This example downloads a small Qwen GGUF file from Hugging Face and runs a chat completion.

```python
from llama_cpp import Llama

llm = Llama.from_pretrained(
    repo_id="Qwen/Qwen2.5-0.5B-Instruct-GGUF",
    filename="*q4_k_m.gguf",
    n_ctx=2048,
    n_gpu_layers=-1,
    verbose=False,
)

result = llm.create_chat_completion(
    messages=[
        {"role": "system", "content": "You are a concise tutor."},
        {"role": "user", "content": "What does quantisation do to a model? Two lines."},
    ],
    max_tokens=80,
    temperature=0.2,
)
print(result["choices"][0]["message"]["content"])
print(result["usage"])
```

### 7.2 Code explanation

- Llama.from_pretrained downloads the matching GGUF file from the Hugging Face repo once and caches it. The filename pattern picks the Q4_K_M file.
- n_ctx sets the context size and n_gpu_layers=-1 offloads every layer to the GPU when one is available. On a CPU only machine the layers simply stay on the CPU.
- create_chat_completion applies the chat template stored in the GGUF file and returns a dictionary in the OpenAI response shape.
- usage gives prompt and completion token counts so you can measure speed and context use.

### 7.3 Best coding practices

- Start with Q4_K_M and move to Q5_K_M or Q8_0 only if quality is not good enough and memory allows.
- Set the context size to what you need. A bigger context means a bigger KV cache and more memory.
- Offload as many layers to the GPU as fit. Partial offload still helps.
- Use instruct or chat models for chat. Base models do not follow instructions well.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- llama.cpp itself with llama-cli, llama-server, llama-quantize and llama-bench.
- llama-cpp-python for Python, including a built in OpenAI compatible server.
- Bindings for other languages such as Go, Rust, Node.js and Swift built on the C API.
- The gguf Python package and convert_hf_to_gguf.py for reading and creating GGUF files.

### 8.2 Frameworks

Ollama, LM Studio and llamafile are built on llama.cpp or its ggml library. LangChain and LlamaIndex can use llama.cpp through llama-cpp-python integrations or simply through llama-server's OpenAI compatible URL.

### 8.3 Tools

Hugging Face hosts thousands of ready made GGUF files and its model pages can show the command to run a GGUF with llama.cpp. GGUF-my-repo is a Hugging Face Space that converts and quantises a model for you. llama-bench measures prompt processing and generation speed on your hardware.

### 8.4 When to use each

Use LM Studio or Ollama when you want convenience. Use llama.cpp directly when you need full control, the smallest possible dependency, a custom build for unusual hardware or an engine to embed in your own app. Use vLLM or TGI for high traffic GPU serving.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Runs on CPUs, Apple Silicon, NVIDIA, AMD and Intel GPUs from one code base.
- Quantised GGUF files make large models fit on laptops and even phones.
- Tiny dependency footprint and an OpenAI compatible server built in.
- Fully open source under the MIT licence with very fast support for new models.

### 9.2 Drawbacks

- Low bit quantisation can reduce answer quality, especially below 4 bits.
- Throughput for many concurrent users is far lower than GPU serving engines.
- Many command line flags and fast changing options make it harder for beginners than Ollama or LM Studio.

### 9.3 Trade-offs

llama.cpp trades some accuracy from quantization for genuinely accessible efficient local inference on modest hardware.

### 9.4 Common mistakes

- Choosing a very low quantisation such as Q2 to save memory and then blaming the model for poor answers.
- Forgetting -ngl so a machine with a good GPU runs everything on the CPU.
- Setting a huge context size and running out of memory.
- Using llama.cpp for large scale concurrent serving where vLLM or TGI fits better.

---

## 10. Best Practices

### 10.1 Industry standards

Teams pick the quantisation by testing several levels on their own evaluation prompts, pin the llama.cpp version they tested and keep the server behind authentication when it is shared.

### 10.2 Optimization techniques

Run llama-bench with a few quantisation levels and -ngl values to find the fastest setting that fits. Use flash attention where supported and quantise the KV cache to save memory on long contexts.

### 10.3 Performance recommendations

Measure prompt processing speed and generation speed separately. Long prompts stress the first number and long answers stress the second. Tune context size and parallel slots to your real workload.

---

## 11. Real Company Usage

### 11.1 llama.cpp and ggml-org

The open source project on GitHub under ggml-org maintains the engine and the ggml library. It is one of the most active AI projects on GitHub with frequent releases.

### 11.2 Ollama and LM Studio

LM Studio runs GGUF models with llama.cpp. Ollama was built on llama.cpp and continues to use the ggml library for running models.

### 11.3 Mozilla llamafile

Mozilla's llamafile project combines llama.cpp with Cosmopolitan Libc so a model and its runtime ship as a single file that runs on most operating systems.

### 11.4 Production architecture

A typical setup downloads or converts a GGUF model, quantises it to the level that passed quality tests and runs it with llama-server behind a reverse proxy, or embeds it in an app through bindings. The app talks to it with OpenAI style requests.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an offline notes summariser. It runs a small GGUF model with llama-server and summarises any text file you give it, and you compare two quantisation levels for speed and quality.

### 12.2 Step-by-step implementation

1. Install llama.cpp and start llama-server with a 1B to 3B instruct model at Q4_K_M.
2. Write a Python script with the OpenAI SDK that reads a text file and asks for a five point summary.
3. Record time to first token and total time for three different files.
4. Restart the server with the Q8_0 version of the same model and repeat.
5. Compare speed, memory use and summary quality and write down which level you would ship.

### 12.3 Production-ready approach

A production ready version pins the model file and llama.cpp version, checks /health before sending requests, limits input size, sets a timeout and logs speed for each request.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are failing to load a model because the GGUF is from an architecture the installed llama.cpp version does not support yet, out of memory errors from a large context, very slow output because no layers were offloaded to the GPU and garbled chat because the wrong chat template was used.

### 13.2 Debugging techniques

Read the start up log. It prints the model architecture, quantisation type, how many layers went to the GPU and how much memory the KV cache took. Update llama.cpp if a new model fails to load. Run llama-bench to see whether slowness comes from prompt processing or generation.

### 13.3 Monitoring

Monitor RAM, VRAM, prompt processing speed and tokens per second. llama-server can expose Prometheus metrics with the --metrics flag.

### 13.4 Logging

Log the model file, quantisation, context size, prompt tokens, generated tokens and timing for each request.

### 13.5 Security

Running locally keeps data on the device which is a real privacy benefit. When you share llama-server on a network set an API key with --api-key, keep it behind a firewall and download GGUF files only from trusted publishers.

### 13.6 Cost optimization

llama.cpp has no per request fees. You pay only for hardware and power. A quantised model on an existing laptop or a cheap CPU server can handle light workloads that would otherwise cost money on a hosted API.

---

## 14. Summary

### 14.1 Key takeaways

- llama.cpp is an open source C/C++ engine that runs LLMs on CPUs and many kinds of GPUs.
- GGUF files and block quantisation such as Q4_K_M make models small enough for everyday hardware.
- llama-server offers an OpenAI compatible API and llama-cpp-python brings the engine into Python.
- LM Studio and Ollama build on it. vLLM and TGI suit large scale GPU serving instead.

### 14.2 Important points to remember

- Pick the quantisation by testing quality on your own prompts.
- Use -ngl to offload layers to the GPU and -c to control context memory.
- Put authentication in front of llama-server when it is shared.
- This completes the Open Source Model APIs module. The next module covers Embeddings APIs that convert text into numeric vectors.

### 14.3 Quick revision

llama.cpp is the engine behind most local model tools. It runs quantised GGUF models on CPUs and GPUs with a tiny footprint and offers an OpenAI compatible server. This completes the Open Source Model APIs module. The next module covers Embeddings APIs that convert text into numeric vectors.

