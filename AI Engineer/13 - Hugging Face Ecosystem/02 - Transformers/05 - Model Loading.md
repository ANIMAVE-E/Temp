# Model Loading

*AI Engineer › Hugging Face Ecosystem › Transformers* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/model-loading

The previous lesson covered AutoConfig which inspects a model's architecture cheaply. This lesson covers model loading in practice: choosing the numeric precision (dtype) and the device and letting Transformers place a model that is too big for one GPU. These choices decide whether a model fits in memory and how fast it runs.

![A model name an available device and a chosen precision model loading bringing all three together correctly resulting in model ready on the right hardware in the right format](../images/model-loading/1785938448513-380056449.png)

*This is exactly what deliberate model loading does: bringing together a model the available hardware and the right precision into one correctly configured working model.*

---

## 1. Introduction

### 1.1 What is it?

Deliberate model loading means passing explicit options to from_pretrained instead of accepting every default. The main options are dtype (for example torch.float32 or torch.bfloat16) and device_map (for example "auto" or "cuda:0") and for very large models a quantization_config that stores weights in 8 or 4 bits.

### 1.2 Why does it exist?

Memory is the hard limit. Each parameter takes 4 bytes in float32 and 2 bytes in bfloat16 or float16. An 8 billion parameter model needs about 32 GB in float32 and about 16 GB in bfloat16 just for its weights. Loading it in the wrong precision or on the wrong device is the most common reason for out of memory errors and slow inference.

### 1.3 Why should you learn it?

AutoTokenizer and AutoModel and AutoConfig from the earlier lessons tell you what to load. This lesson is about how to load it on real hardware. The Inference lesson that ends this module then runs generation on the loaded model.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Packing specifically for a trip's actual climate and activities rather than grabbing clothes at random avoids being unprepared once you arrive. Deliberate model loading gives a deployment that same considered environment-matched preparation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team deployed a 7 billion parameter model on a 16 GB GPU and loaded it in float32. The weights alone needed about 28 GB so the server crashed with an out of memory error. Loading the same model with dtype=torch.bfloat16 halved the weight memory to about 14 GB. On an older T4 GPU without fast bfloat16 support they used float16 instead.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> AutoModel and AutoTokenizer and AutoConfig covered earlier in this module are the individual tools. Deliberate loading is where you combine them with your hardware: the config tells you the parameter count and the dtype and device options decide whether those parameters fit.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| dtype | The from_pretrained argument for weight precision such as torch.float32 or torch.bfloat16 or "auto". Older code calls it torch_dtype which Transformers 5 still accepts |
| "auto" dtype | Use the precision stored in the checkpoint. This is the default in Transformers 5 |
| device_map | Where the weights go. "auto" lets Accelerate fill GPUs first then CPU RAM then disk |
| bfloat16 | A 16 bit format with the same range as float32 and less precision. Preferred on modern GPUs for LLMs |
| Quantization | Storing weights in 8 or 4 bits through a quantization_config such as BitsAndBytesConfig to cut memory further |

### 3.2 Fundamental principles

A naive load works on a laptop with a small model but ignores memory and hardware. A deliberate load picks a precision the hardware supports and a device that has room and checks the memory footprint afterwards.

![A naive default load working but ignoring device and memory considerations compared with deliberate model loading choosing device precision and memory settings explicitly](../images/model-loading/1785938450452-220820364.png)

*This comparison shows exactly what deliberate loading adds: real considered choices matched to the actual deployment environment not just defaults.*

### 3.3 Important components

- dtype which controls the bytes used per parameter.
- device_map or .to(device) which control where the weights live.
- quantization_config which loads weights in 8 or 4 bits when even 16 bits is too much.
- get_memory_footprint which reports how many bytes the loaded weights use.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Read the parameter count and estimate memory for each precision.
> - Pick a device: cuda for NVIDIA GPUs or mps for Apple Silicon or cpu.
> - Call from_pretrained with an explicit dtype and device_map or move the model with .to(device).
> - Check model.device and model.dtype and the memory footprint before serving.

### 4.2 Internal processing

You estimate memory from the parameter count then pick a device and a precision. You load with those options and finally confirm where the model ended up and how much memory it uses.

![Choosing a model and checking available hardware CPU or GPU loading the model with an explicit device and precision setting moving the model to the chosen device if not already there model ready correctly placed and sized for the available hardware](../images/model-loading/1785938452213-657433622.png)

*This flow is exactly the practical process behind deliberately loading a model for a real deployment environment.*

### 4.3 Data flow

Deliberate loading avoids out of memory crashes and uses the fastest device available. It also halves memory with 16 bit weights which usually costs almost no accuracy for inference.

![Why deliberate model loading matters beyond the default including avoiding an out-of-memory error on limited hardware using the fastest available device GPU when present and choosing a precision balancing speed against accuracy deliberately](../images/model-loading/1785938453957-447157965.png)

*Recognizing these benefits together is exactly what a developer needs to see why deliberate loading settings matter for any real deployment.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A deployment environment with specific hardware constraints has a model loaded with device and precision settings matched to that hardware. The model correctly places on the available device sized appropriately delivering reliable efficient inference within the environment's real constraints.

![A deployment environment with specific hardware constraints model loaded with device and precision settings matched to that hardware model correctly placed on the available device sized appropriately reliable efficient inference within the environment's real constraints](../images/model-loading/1785938455704-480189279.png)

*This end-to-end view is exactly how deliberate model loading fits into a real deployment with genuine hardware constraints.*

### 5.2 Component interaction

- The next lesson covers Inference which runs generation on the model you have loaded here.
- This builds on AutoModel and AutoConfig covered earlier in this module.
- It also connects to Mixed Precision and Device Management in the Accelerate module which apply the same precision and placement ideas to training.

### 5.3 Scalability considerations

Loading choices matter more as models grow. A 124 million parameter GPT-2 fits anywhere while a 70 billion parameter model needs about 140 GB in bfloat16 and must be split across several GPUs or quantized.

### 5.4 Where it fits in production

Production deployments fix the dtype and device in code or configuration for each hardware target and record the memory footprint so capacity planning is based on real numbers.

---

## 6. Examples

### 6.1 Beginner example

Estimate weight memory before you download anything. Multiply parameters by bytes per parameter. Remember that generation also needs memory for activations and the KV cache on top of this.

```python
BYTES = {"float32": 4, "bfloat16": 2, "int8": 1, "4-bit": 0.5}

def weight_gb(params, dtype):
    return params * BYTES[dtype] / 1e9

for name, params in [("gpt2", 124_439_808), ("8B model", 8_000_000_000)]:
    row = "  ".join(f"{d}={weight_gb(params, d):.2f} GB" for d in BYTES)
    print(f"{name:9} {row}")
```

```text
gpt2      float32=0.50 GB  bfloat16=0.25 GB  int8=0.12 GB  4-bit=0.06 GB
8B model  float32=32.00 GB  bfloat16=16.00 GB  int8=8.00 GB  4-bit=4.00 GB
```

### 6.2 Intermediate example

Let Transformers place the model for you. With device_map="auto" the Accelerate library puts weights on the GPU if one exists and spills to CPU RAM if the GPU is full. dtype="auto" keeps the checkpoint's own precision which is float32 for GPT-2. On an Apple Silicon Mac this printed mps:0 and on an NVIDIA machine it prints cuda:0.

```python
from transformers import AutoModelForCausalLM

model = AutoModelForCausalLM.from_pretrained("gpt2", device_map="auto", dtype="auto")
print("Placed on:", model.device)
print("Loaded as:", model.dtype)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team serving an 8 billion parameter assistant on a single 24 GB GPU loads it in bfloat16 so the weights take about 16 GB. That leaves room for the KV cache of several conversations. On a cheaper 12 GB card they load a 4 bit quantized version instead and accept a small drop in answer quality.

---

## 7. Code Implementation

### 7.1 Complete implementation

The script below picks the best available device and loads GPT-2 in float32 and bfloat16 to compare real memory use. It then runs a short greedy generation on the chosen device. It was run on an Apple Silicon Mac so the device is mps. On an NVIDIA machine the first line shows cuda and on a plain laptop it shows cpu.

```python
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer

if torch.cuda.is_available():
    device = "cuda"
elif torch.backends.mps.is_available():
    device = "mps"
else:
    device = "cpu"
print("Chosen device:", device)

for dtype in [torch.float32, torch.bfloat16]:
    model = AutoModelForCausalLM.from_pretrained("gpt2", dtype=dtype)
    size_mb = model.get_memory_footprint() / 1e6
    print(f"{str(dtype):15} weights dtype={model.dtype} footprint={size_mb:.0f} MB")

tokenizer = AutoTokenizer.from_pretrained("gpt2")
model = AutoModelForCausalLM.from_pretrained("gpt2", dtype=torch.float32).to(device)
inputs = tokenizer("Chai and samosa are", return_tensors="pt").to(device)
with torch.no_grad():
    out = model.generate(**inputs, max_new_tokens=8, do_sample=False, pad_token_id=tokenizer.eos_token_id)
print("Model sits on:", model.device.type)
print(tokenizer.decode(out[0]))
```

```text
Chosen device: mps
torch.float32   weights dtype=torch.float32 footprint=498 MB
torch.bfloat16  weights dtype=torch.bfloat16 footprint=249 MB
Model sits on: mps
Chai and samosa are the two most popular dishes in the city
```

### 7.2 Code explanation

- The device check tries cuda then mps then cpu so the same script works on a cloud GPU and a MacBook and a plain laptop.
- dtype=torch.bfloat16 halved the footprint from 498 MB to 249 MB which matches 124 million parameters times 4 bytes and times 2 bytes.
- Transformers 5 uses the argument name dtype. Older tutorials write torch_dtype which still works but is the legacy name.
- The inputs must move to the same device as the model which is why the tokenizer output is followed by .to(device).
- pad_token_id=tokenizer.eos_token_id avoids a warning because GPT-2 has no padding token of its own.

### 7.3 Best coding practices

- Always pass an explicit dtype in production code. Use bfloat16 on modern GPUs and float16 on older ones such as the T4.
- Move inputs to model.device so the model and its inputs are never on different devices.
- Print model.get_memory_footprint() after loading to confirm your estimate.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Transformers provides the dtype and device_map and quantization_config arguments of from_pretrained.
- Accelerate covered in a later module does the actual placement when device_map="auto" is used and can offload layers to CPU or disk.
- bitsandbytes provides the 8 bit and 4 bit loading used through BitsAndBytesConfig.

### 8.2 Frameworks

Serving engines such as vLLM and Text Generation Inference take a dtype setting at startup in the same way and also reserve GPU memory for the KV cache.

### 8.3 Tools

nvidia-smi on NVIDIA machines and Activity Monitor on a Mac show how much GPU memory the process really uses after loading.

### 8.4 When to use each

Use bfloat16 or float16 for inference on a GPU. Use float32 on CPU because CPUs are usually not faster with 16 bit weights. Use 4 bit or 8 bit quantization only when 16 bits does not fit.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- It prevents out of memory errors by matching precision to the hardware.
- It uses the fastest available device instead of silently running on the CPU.
- 16 bit loading halves memory with almost no change in output quality for most models.

### 9.2 Drawbacks

- Explicit settings add a few lines of code and must be kept in sync with the hardware.
- Aggressive quantization such as 4 bit can lower output quality and some older GPUs lack fast bfloat16 support.
- device_map="auto" with CPU or disk offloading avoids crashes but makes inference much slower.

### 9.3 Trade-offs

Deliberate loading trades a few extra lines of code for a model that fits the hardware and runs at the speed you expect.

### 9.4 Common mistakes

- Loading a large model with no dtype on a GPU that cannot hold its float32 weights.
- Using float16 or bfloat16 on CPU and getting slower inference than float32.
- Moving the model to cuda but leaving the input tensors on the CPU which raises a device mismatch error.

---

## 10. Best Practices

### 10.1 Industry standards

Teams fix the dtype and device_map per hardware target and pin the model revision so a deployment loads the same way every time.

### 10.2 Optimization techniques

Compare outputs of the 16 bit or quantized model with the float32 model on a set of real prompts before switching. Most models show no visible difference at 16 bits.

### 10.3 Performance recommendations

Check memory right after loading and again during peak traffic since the KV cache grows with longer prompts and more parallel requests.

---

## 11. Real Company Usage

### 11.1 Meta

Llama 3.1 8B has about 8 billion parameters so its bfloat16 weights need about 16 GB. That is why it is commonly run on 24 GB GPUs or in 4 bit form on smaller cards.

### 11.2 Hugging Face

Transformers saves weights as safetensors by default. Loading from safetensors uses memory mapping which keeps peak RAM low and cannot execute hidden code the way pickle based files can.

### 11.3 Google

The free GPU in Google Colab has typically been an NVIDIA T4 with 16 GB of memory. The T4 has no fast bfloat16 support so float16 is the usual choice there.

### 11.4 Apple

PyTorch's mps backend runs models on the GPU of Apple Silicon Macs which is why the example above picks mps when CUDA is not available.

### 11.5 NVIDIA

Ampere and newer NVIDIA GPUs such as the A100 support bfloat16 in hardware which is why bfloat16 became the default precision for training and serving LLMs on them.

### 11.6 bitsandbytes

The bitsandbytes library behind load_in_4bit and load_in_8bit in BitsAndBytesConfig is what QLoRA used to fine tune large models on a single GPU.

### 11.7 Production architecture

A typical deployment reads the model name and revision and dtype and device from configuration. It loads the model once at startup and logs the memory footprint. A readiness check runs one short generation before traffic is allowed.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Write a loader that chooses device and precision automatically and prove it with real measurements.

### 12.2 Step-by-step implementation

1. Write a function that returns cuda or mps or cpu depending on what is available.
2. Load gpt2 in float32 and in bfloat16 and print get_memory_footprint for each.
3. Generate ten tokens greedily with both and compare the text.
4. Estimate how much memory an 8 billion parameter model would need in each precision and decide which GPU you would rent.

### 12.3 Production-ready approach

A production ready loader logs the chosen device and dtype and memory footprint and fails fast with a clear message if the model cannot fit.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a device mismatch: the model is on cuda but the tokenizer output is still on the CPU. Always move inputs with .to(model.device).

### 13.2 Debugging techniques

When loading fails with out of memory compute parameters times bytes per parameter and compare it with free GPU memory. Then try bfloat16 or float16 or quantization or a smaller model.

### 13.3 Monitoring

Monitor GPU memory after loading and during peak load since the KV cache and batch size add to the weight memory.

### 13.4 Logging

Log the model name and revision and dtype and device for each deployment so performance numbers can be compared fairly.

### 13.5 Security

Prefer safetensors checkpoints from trusted publishers. Older .bin files use Python pickle which can run arbitrary code when loaded.

### 13.6 Cost optimization

Halving precision often lets you use a GPU with half the memory which can cut cloud cost a lot for the same model.

---

## 14. Summary

### 14.1 Key takeaways

- Weight memory is parameters times bytes per parameter: 4 for float32 and 2 for bfloat16 or float16.
- Pass dtype (formerly torch_dtype) and device_map to from_pretrained instead of trusting defaults.
- Keep the model and its inputs on the same device and check the memory footprint after loading.

### 14.2 Important points to remember

- Use bfloat16 on modern GPUs and float16 on older ones and float32 on CPU.
- Use quantization only when 16 bits does not fit and test quality first.
- The next lesson covers Inference which runs generation on the loaded model.

### 14.3 Quick revision

Deliberate model loading picks a precision and a device that match the real hardware so a model fits in memory and runs fast. The next lesson covers Inference which uses the loaded model to generate output.

