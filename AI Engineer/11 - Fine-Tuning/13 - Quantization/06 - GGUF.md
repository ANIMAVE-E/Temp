# GGUF

*AI Engineer › Fine-Tuning › Quantization* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/gguf

The previous lesson covered AWQ protecting important weights during quantization. This lesson covers GGUF a widely used file format that packages a quantized model into a single portable file that runs well on everyday hardware.

![Quantized model weights packaged into a single GGUF file easy to share and run anywhere](../images/gguf/1785869024631-509013841.png)

*This is exactly what GGUF does: it packages a quantized model's weights tokenizer and metadata into a single file that is easy to share and run anywhere.*

---

## 1. Introduction

### 1.1 What is it?

GGUF is the binary file format used by llama.cpp and the ggml library. One .gguf file holds the model weights in one of ggml's own quantization types plus everything needed to run them such as the architecture name and hyperparameters and the tokenizer vocabulary and the chat template. It replaced the older GGML file format in August 2023 because GGML files broke whenever a new field was needed.

### 1.2 Why does it exist?

GGUF exists because running models locally needed one file that a C or C++ program can open without Python or framework code. A Hugging Face checkpoint is a folder of safetensors shards plus config.json plus tokenizer files. GGUF puts all of that in one file whose metadata is stored as typed key value pairs so new models can add new keys without breaking old readers. Its tensor data is aligned so the file can be memory mapped and loaded almost instantly.

### 1.3 Why should you learn it?

If you run a model on a laptop with Ollama or LM Studio or llama.cpp you are almost certainly running a GGUF file. Knowing the format and its quant names such as Q4_K_M and Q8_0 lets you pick the right file for your RAM and judge the quality you give up.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A single self-contained travel kit with everything packed together is far easier to carry and use than scattered individual items. GGUF packages a model the same way bundling everything needed into one file.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A startup in Pune wants its developers to test a fine tuned 7B model offline on 16 GB MacBooks. The FP16 checkpoint needs about 15 GB of RAM and does not fit comfortably. A Q4_K_M GGUF file of about 4.7 GB runs at a usable speed with llama.cpp on Apple Silicon and needs no Python setup.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> GPTQ and AWQ from earlier lessons are mainly used for GPU serving engines. GGUF has its own family of quantization types designed for fast CPU and Apple Silicon kernels and is usually made directly from the full precision model and not from a GPTQ or AWQ checkpoint.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| GGUF | Single file format of llama.cpp and ggml holding typed metadata tensor descriptions and aligned tensor data |
| llama.cpp | Open source C and C++ inference engine for GGUF models on CPUs Apple Silicon and GPUs |
| Metadata key | A typed key value pair such as general.architecture or tokenizer.chat_template stored in the file header |
| Q8_0 and Q4_0 | Legacy block quants with one FP16 scale per block of 32 weights. About 8.5 and 4.5 bits per weight |
| K-quants | Newer types such as Q4_K_M and Q5_K_M that use super blocks of 256 weights with scales stored in 6 bits |
| imatrix | Importance matrix from calibration text that tells the quantizer which weights to round most carefully |

### 3.2 Fundamental principles

A GGUF file has four parts in order. A header with the magic bytes GGUF and a version number and counts. The metadata key value pairs. One info record per tensor with its name shape ggml type and offset. Then the tensor data itself padded to an alignment of 32 bytes by default. Every tensor can use a different type so a file labelled Q4_K_M keeps some sensitive tensors at higher precision.

![Raw quantized weights scattered across framework-specific files compared with GGUF as a single self-contained file with metadata](../images/gguf/1785869026935-721197448.png)

*This comparison is exactly why GGUF became so popular for sharing and running quantized models outside of specialized training environments.*

### 3.3 Important components

- Header and metadata which describe the architecture hyperparameters such as context length and head count and the file type.
- Tokenizer data stored as metadata arrays of tokens scores and merges plus the chat template so no separate tokenizer files are needed.
- Tensor infos and tensor data where each weight is stored in a ggml type such as F16 Q8_0 or Q4_K.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Download the full precision Hugging Face model in FP16 or BF16.
> - Convert it with convert_hf_to_gguf.py into an F16 GGUF file.
> - Optionally compute an importance matrix with llama-imatrix on calibration text.
> - Quantize with llama-quantize to a type such as Q4_K_M.
> - Run the single file with llama.cpp Ollama or LM Studio.

### 4.2 Internal processing

The converter reads config.json and the tokenizer files and writes them as metadata keys. It renames every tensor to the ggml naming scheme such as blk.0.attn_q.weight and writes the weights in F16. llama-quantize then rewrites each tensor in the chosen type. For Q4_0 every block of 32 weights gets one FP16 scale and 32 four bit integers which is 18 bytes or 4.5 bits per weight. K-quants group blocks into super blocks of 256 and quantize the block scales too which gives better accuracy for a similar size.

![A quantized model converted to GGUF format bundling weights tokenizer and metadata together single portable file ready for local inference](../images/gguf/1785869029080-595991806.png)

*This flow is exactly how a model trained and quantized elsewhere becomes easy to distribute and run on everyday hardware.*

### 4.3 Data flow

At load time llama.cpp memory maps the file so the operating system pages weights in from disk on demand. It reads the architecture key to pick the right model graph and the tokenizer keys to build the tokenizer. During generation its kernels dequantize blocks on the fly inside the matrix multiply on CPU Metal CUDA or Vulkan. Layers can be split between GPU and CPU with the n-gpu-layers option when VRAM is small.

![GGUF becoming popular because it runs well on CPUs and consumer hardware widely supported by tools like llama.cpp and Ollama](../images/gguf/1785869031758-255740449.png)

*This is exactly why GGUF became the standard choice for running quantized language models locally.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A quantized language model gets packaged as a single GGUF file loaded by local inference tools like llama.cpp running efficiently on a laptop or personal computer.

![A quantized language model packaged as a single GGUF file loaded by tools like llama.cpp running on a laptop or personal computer](../images/gguf/1785869035741-61713199.png)

*This end-to-end view is exactly how GGUF makes running quantized language models accessible on everyday personal hardware.*

### 5.2 Component interaction

- The next lesson covers quantization aware training training a model to expect quantization from the start. Google's QAT Gemma 3 checkpoints were released as Q4_0 GGUF files which links the two ideas.
- It connects to int4 quantization earlier in this module since Q4 types are block wise int4 with per block scales.
- It also connects to Ollama covered later in this course which stores and runs models as GGUF files.

### 5.3 Scalability considerations

File size follows parameters times bits per weight. A 7B model is about 14 GB in F16 and about 7 GB in Q8_0 and about 4 to 5 GB in Q4_K_M. You also need RAM for the KV cache which grows with context length. llama.cpp can offload some layers to a GPU and keep the rest on CPU so a model larger than VRAM still runs but slower.

### 5.4 Where it fits in production

GGUF is the default for local and edge use and for small self hosted services. llama-server from llama.cpp exposes an OpenAI compatible HTTP API so a GGUF model can back an internal tool. For high throughput multi user GPU serving teams usually prefer vLLM or TensorRT-LLM with safetensors AWQ GPTQ or FP8 checkpoints.

---

## 6. Examples

### 6.1 Beginner example

Run the Python code in section 7. It writes a tiny GGUF file with Q8_0 weights and reads it back so you can see the header metadata and block layout.

### 6.2 Intermediate example

Convert Qwen2.5-1.5B-Instruct to GGUF with llama.cpp then quantize it to Q8_0 and Q4_K_M and compare file size speed and answers using the commands in section 7.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team builds an offline assistant for field sales staff who often lack network access. They quantize their fine tuned 3B model to Q4_K_M GGUF with an importance matrix made from real sales queries and ship it inside a desktop app that uses llama.cpp. They keep a Q8_0 build for testers to compare answers.

---

## 7. Code Implementation

### 7.1 Complete implementation

This script writes a real GGUF version 3 file by hand with three metadata keys and one Q8_0 tensor then parses it back. It follows the published GGUF layout so you can see exactly what sits on disk. Real files are made with the converter and llama-quantize shown after it.

```python
import struct
import numpy as np

GGUF_MAGIC = b"GGUF"
TYPE_UINT32, TYPE_STRING = 4, 8
GGML_TYPE_Q8_0 = 8
ALIGNMENT = 32

def pack_string(s):
    data = s.encode("utf-8")
    return struct.pack("<Q", len(data)) + data

def quantize_q8_0(x):
    blocks = x.reshape(-1, 32)
    out = b""
    for block in blocks:
        d = np.abs(block).max() / 127
        q = np.round(block / d).astype(np.int8) if d > 0 else np.zeros(32, np.int8)
        out += np.float16(d).tobytes() + q.tobytes()
    return out

def write_gguf(path, metadata, name, tensor):
    data = quantize_q8_0(tensor.ravel())
    out = GGUF_MAGIC + struct.pack("<IQQ", 3, 1, len(metadata))
    for key, value in metadata.items():
        out += pack_string(key)
        if isinstance(value, str):
            out += struct.pack("<I", TYPE_STRING) + pack_string(value)
        else:
            out += struct.pack("<II", TYPE_UINT32, value)
    dims = tensor.shape[::-1]
    out += pack_string(name) + struct.pack("<I", len(dims))
    out += struct.pack(f"<{len(dims)}Q", *dims) + struct.pack("<IQ", GGML_TYPE_Q8_0, 0)
    out += b"\x00" * (-len(out) % ALIGNMENT)
    with open(path, "wb") as f:
        f.write(out + data)

def read_gguf(path):
    buf = open(path, "rb").read()
    pos = 0
    def take(fmt):
        nonlocal pos
        vals = struct.unpack_from(fmt, buf, pos)
        pos += struct.calcsize(fmt)
        return vals
    def take_string():
        nonlocal pos
        (n,) = take("<Q")
        s = buf[pos:pos + n].decode("utf-8")
        pos += n
        return s
    assert buf[:4] == GGUF_MAGIC
    pos = 4
    version, n_tensors, n_kv = take("<IQQ")
    meta = {}
    for _ in range(n_kv):
        key = take_string()
        (vtype,) = take("<I")
        meta[key] = take_string() if vtype == TYPE_STRING else take("<I")[0]
    name = take_string()
    (n_dims,) = take("<I")
    dims = take(f"<{n_dims}Q")
    ggml_type, offset = take("<IQ")
    pos += -pos % ALIGNMENT
    n = int(np.prod(dims))
    raw = np.frombuffer(buf, dtype=np.uint8, count=n // 32 * 34, offset=pos + offset).reshape(-1, 34)
    scales = raw[:, :2].copy().view(np.float16).astype(np.float32)
    q = raw[:, 2:].copy().view(np.int8).astype(np.float32)
    weights = (q * scales).reshape(dims[::-1])
    return version, meta, name, ggml_type, weights, len(buf)

rng = np.random.default_rng(0)
w = rng.normal(0, 0.02, (64, 128)).astype(np.float32)
metadata = {"general.architecture": "llama", "general.name": "tiny-demo", "llama.context_length": 4096}
write_gguf("demo.gguf", metadata, "blk.0.attn_q.weight", w)

version, meta, name, ggml_type, w_back, size = read_gguf("demo.gguf")
print("GGUF version:", version)
print("Metadata:", meta)
print("Tensor:", name, "shape", w_back.shape, "type", ggml_type)
print("File size:", size, "bytes vs", w.nbytes, "bytes in float32")
print(f"Max abs error after Q8_0: {np.abs(w - w_back).max():.6f}")

```

Running the file prints this.

```text
GGUF version: 3
Metadata: {'general.architecture': 'llama', 'general.name': 'tiny-demo', 'llama.context_length': 4096}
Tensor: blk.0.attn_q.weight shape (64, 128) type 8
File size: 8928 bytes vs 32768 bytes in float32
Max abs error after Q8_0: 0.000302
```

Type 8 is the ggml id for Q8_0. Each block of 32 weights takes 34 bytes which is why 8192 weights need 8704 bytes of data plus a small header.

### 7.2 Code explanation

- quantize_q8_0 splits weights into blocks of 32 and stores one FP16 scale d = max abs / 127 followed by 32 int8 values exactly as ggml does.
- write_gguf writes the header with version 3 the typed key value metadata and a tensor info record then pads to 32 bytes before the data.
- GGUF stores dimensions with the fastest changing one first so the shape is reversed when writing and reading.
- read_gguf parses the same layout and dequantizes by multiplying each int8 value by its block scale.

### 7.3 Best coding practices

- Make real files with convert_hf_to_gguf.py and llama-quantize or with the gguf Python package from the llama.cpp repo and not with hand written code.
- Pick a recent llama.cpp build because support for new architectures and quant types is added often.
- Check the chat template in the metadata since a wrong template is a common cause of poor answers.

The real workflow with llama.cpp looks like this. It needs git cmake and the downloaded Hugging Face model folder.

```bash
git clone https://github.com/ggml-org/llama.cpp
cd llama.cpp
pip install -r requirements.txt
cmake -B build
cmake --build build --config Release

python convert_hf_to_gguf.py ../Qwen2.5-1.5B-Instruct --outtype f16 --outfile qwen-f16.gguf
./build/bin/llama-quantize qwen-f16.gguf qwen-Q4_K_M.gguf Q4_K_M
./build/bin/llama-cli -m qwen-Q4_K_M.gguf -p "Explain GST in two lines"
```

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- llama.cpp and ggml which define GGUF and provide the converter quantizer CLI and llama-server.
- The gguf Python package in the llama.cpp repo for reading and writing GGUF files from Python.
- llama-cpp-python which wraps llama.cpp for Python apps.
- Ollama covered later in this course and LM Studio which run GGUF models with a simple interface.

### 8.2 Frameworks

Hugging Face Transformers can load a GGUF file with the gguf_file argument and dequantizes it to full precision for training or inspection. vLLM has experimental GGUF support but GGUF is mainly a llama.cpp format.

### 8.3 Tools

The Hugging Face Hub shows GGUF metadata and tensor types in its file viewer and lets you filter models by GGUF. llama-imatrix builds importance matrices and llama-perplexity measures quality loss after quantization.

### 8.4 When to use each

Use Q8_0 when you want near lossless quality and have the memory. Use Q4_K_M or Q5_K_M as the usual balance for laptops. Use Q3 or Q2 types only when memory is very tight and test quality carefully. Use AWQ or GPTQ instead for GPU serving engines.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One self contained file with tokenizer and chat template makes sharing and versioning easy.
- Memory mapping gives fast loading and lets several processes share the same weights.
- Many quant types from 2 to 8 bits let you trade size for quality per device.

### 9.2 Drawbacks

- It is tied to the llama.cpp ecosystem so high throughput GPU servers usually use other formats.
- New architectures need converter and kernel support in llama.cpp before they can run.
- Low bit types such as Q2_K lose noticeable quality especially on smaller models.

### 9.3 Trade-offs

GGUF trades some large-scale serving flexibility for exceptional simplicity and portability for local use.

### 9.4 Common mistakes

- Using GGUF for large-scale production serving where a more scalable serving format would be more appropriate.
- Using an outdated conversion tool version that produces an incompatible GGUF file.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses GGUF specifically for local development personal use and lightweight deployments rather than massive production serving.

### 10.2 Optimization techniques

Build an importance matrix from text that looks like your real prompts before quantizing to 4 bits or less. It usually improves quality at the same file size especially for the IQ and low bit K-quant types.

### 10.3 Performance recommendations

Test a GGUF file on the actual target hardware since performance can vary significantly across different CPUs and consumer GPUs.

---

## 11. Real Company Usage

### 11.1 Google

Google released quantization aware trained Gemma 3 models as official Q4_0 GGUF files on Hugging Face so they run well in llama.cpp and Ollama.

### 11.2 OpenAI

When OpenAI released its open weight gpt-oss models they were made available in GGUF through llama.cpp and Ollama for local use.

### 11.3 Meta

Llama models are among the most downloaded GGUF conversions on the Hub and Ollama's library serves them as GGUF files.

### 11.4 Microsoft

Microsoft published official GGUF builds of some Phi models such as Phi-3-mini-4k-instruct-gguf on Hugging Face.

### 11.5 Qwen team

The Qwen team publishes official GGUF repositories such as Qwen2.5-7B-Instruct-GGUF with several quant types side by side.

### 11.6 Hugging Face

The Hub supports GGUF natively with a metadata viewer and lets you run a GGUF repo directly in Ollama with a hf.co model path.

### 11.7 Production architecture

A typical development workflow uses GGUF for local testing and experimentation before considering a more scalable serving format for production.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a GGUF inspector that prints the metadata and tensor types of any GGUF file and use it to compare two quant levels of the same model.

### 12.2 Step-by-step implementation

1. Extend read_gguf from section 7 to handle all metadata value types including arrays.
2. Download a small GGUF model such as a Q4_K_M and a Q8_0 build of Qwen2.5-0.5B-Instruct.
3. Print the number of tensors per ggml type in each file to see which tensors stay at higher precision.
4. Run llama-perplexity on both files on the same text and relate the quality gap to the file sizes.

### 12.3 Production-ready approach

A production-ready approach uses an established conversion tool to produce GGUF files tests them on target hardware and chooses an appropriate quantization level for the use case.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are an old llama.cpp build that reports an unknown model architecture and a missing or wrong chat template that makes the model ramble or ignore the system prompt. Running out of memory usually means the context size is set too high for the KV cache.

### 13.2 Debugging techniques

Print the file's metadata to check general.architecture and tokenizer.chat_template. Run llama-cli with a short prompt and verbose logs to see how many layers were offloaded to the GPU and how much memory the KV cache took.

### 13.3 Monitoring

Monitor inference speed and memory usage on the actual target hardware when using a GGUF model locally.

### 13.4 Logging

Log the GGUF file version and quantization level used for every local deployment.

### 13.5 Security

A GGUF file is data and cannot run code by itself unlike old pickle checkpoints. Still download from trusted publishers and check hashes because the parsers are C and C++ code and bugs in them have been found and patched over time.

### 13.6 Cost optimization

GGUF's ability to run on consumer hardware can eliminate the need for dedicated server infrastructure for smaller-scale use cases.

---

## 14. Summary

### 14.1 Key takeaways

- GGUF is the single file format of llama.cpp holding metadata tokenizer chat template and tensors.
- It is usually made from FP16 weights with convert_hf_to_gguf.py and llama-quantize and not from GPTQ or AWQ checkpoints.
- Quant types such as Q8_0 and Q4_K_M trade size for quality and Q4_K_M is the common default for laptops.

### 14.2 Important points to remember

- Use GGUF for local development and lightweight deployments not large-scale production serving.
- Verify tool version compatibility before using a GGUF file.
- The next lesson covers quantization aware training training a model to expect quantization from the start.

### 14.3 Quick revision

GGUF stores a model's metadata tokenizer and quantized tensors in one memory mapped file for llama.cpp and tools built on it such as Ollama. You create it from full precision weights and pick a ggml quant type for your hardware. The next lesson covers quantization aware training training a model to expect quantization from the start.

