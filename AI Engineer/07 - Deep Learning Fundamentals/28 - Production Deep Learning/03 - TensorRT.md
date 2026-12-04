# TensorRT

*AI Engineer › Deep Learning Fundamentals › Production Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/tensorrt

The previous lesson covered ONNX, a portable format that runs across environments. This lesson covers TensorRT, NVIDIA's engine that optimises a model for fast inference on NVIDIA GPUs.

![A trained model optimized specifically for fast GPU inference giving much lower latency in production as with TensorRT](../images/tensorrt/1785844300358-110111598.png)

*This is exactly what TensorRT does: it optimizes a model specifically to run as fast as possible on GPU hardware.*

---

## 1. Introduction

### 1.1 What is it?

TensorRT is NVIDIA's software development kit for high performance deep learning inference on NVIDIA GPUs. It takes a trained network, usually as an ONNX file, and compiles it into an engine. The engine is a binary file tuned for one specific GPU model and TensorRT version. At inference time you load the engine and run it, usually with much lower latency and higher throughput than running the same model in eager PyTorch.

Think of it as a compiler for neural networks. The ONNX graph is the source code. TensorRT is the compiler that knows every trick of the target GPU, and the engine file is the compiled program.

### 1.2 Why does it exist?

A framework like PyTorch runs a model layer by layer. Each layer launches its own GPU kernel, writes its result to GPU memory and the next layer reads it back. It also uses 32 bit floats by default. Much of the time goes into memory traffic and kernel launches rather than useful maths, and the Tensor Cores built for 16 bit and 8 bit maths sit partly idle. TensorRT exists to remove this waste once, at build time, so every later request runs faster.

### 1.3 Why should you learn it?

On NVIDIA GPUs TensorRT is the standard way to get the last large speed up for vision, speech and recommendation models. Its sister project TensorRT-LLM does the same for large language models. Serving stacks such as NVIDIA Triton and NVIDIA NIM are built on it. Knowing how engines are built, what precision they use and why they must be rebuilt for each GPU will save you from slow deployments and confusing production bugs.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A car engine tuned specifically for a racetrack performs better there than a general-purpose engine would since it is optimized for that exact environment. TensorRT does something similar tuning a model specifically for the GPU hardware it will run on.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs a model to respond extremely quickly in production but its standard inference speed is too slow for their latency requirements. TensorRT solves this by applying GPU-specific optimizations that significantly speed up inference.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without tools like TensorRT teams would be limited to a model's standard inference speed potentially missing the low-latency requirements many production applications demand.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| TensorRT | NVIDIA's SDK that compiles trained networks into optimised inference engines for NVIDIA GPUs |
| Engine (plan file) | The compiled and serialized result of a TensorRT build. It is tied to the GPU model and TensorRT version it was built with |
| Builder | The TensorRT component that parses the network, applies optimisations and times candidate kernels to produce an engine |
| Layer fusion | Merging several operations such as Conv, BatchNorm and ReLU into one GPU kernel so intermediate results never go to memory |
| Precision modes | Running layers in FP32, FP16, BF16, INT8 or FP8 (on newer GPUs). Lower precision is faster and uses less memory |
| Calibration | Running sample data through the network to choose scaling factors for INT8 so accuracy is kept |
| Optimization profile | The minimum, typical and maximum input shapes an engine must support when inputs have dynamic shapes |
| trtexec | A command line tool that builds engines from ONNX files and benchmarks them |

### 3.2 Fundamental principles

A trained model often provided via ONNX has TensorRT apply GPU-specific optimizations. The result is a highly optimized engine for fast inference.

![A trained model often via ONNX having TensorRT apply GPU-specific optimizations producing a highly optimized engine for fast inference](../images/tensorrt/1785782331851-71754327.png)

*This optimization process is exactly what transforms a standard model into one tuned for maximum GPU inference speed.*

### 3.3 Important components

- A trained model exported to ONNX as in the previous lesson. Torch-TensorRT can also compile PyTorch models directly.
- The ONNX parser, which turns the ONNX graph into a TensorRT network definition.
- The builder and builder config, which set the precision, workspace memory and shape profiles and then produce the engine.
- The runtime and execution context, which load the engine and run inference on GPU buffers.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with a trained model often already converted to ONNX format.
> - Feed this model into TensorRT for optimization.
> - TensorRT applies GPU-specific transformations like layer fusion and precision tuning.
> - Deploy the resulting optimized engine for fast inference on the target GPU.

### 4.2 Internal processing

During the build TensorRT does several things. It removes layers whose outputs are not used and folds constants. It fuses chains of operations such as Conv, BatchNorm and ReLU into one kernel. It chooses a precision for each layer from the ones you allow. Then it runs kernel auto tuning: for every layer it times several candidate kernel implementations (called tactics) on the actual GPU and keeps the fastest. Finally it plans memory so that activation buffers are reused between layers.

Because of the timing step, building an engine can take seconds to many minutes. The result is valid only for that GPU architecture and TensorRT version. An engine built on an A100 will not load on an L4, and an engine from TensorRT 8 will not load in TensorRT 10. Teams therefore build engines on the same GPU type as production, often during container start or in a CI job per GPU type.

Lower precision gives most of the speed up. FP16 halves memory and uses Tensor Cores with almost no accuracy loss for most models. INT8 and FP8 give more speed but need calibration data or a model that was trained with quantization in mind. Quantization is covered in the next lesson.

### 4.3 Data flow

PyTorch model → ONNX file → TensorRT parser → network definition → builder with config (precision, workspace, shape profiles) → serialized engine file → runtime loads the engine → execution context binds input and output GPU buffers → results on the GPU. The build happens once per model, GPU type and TensorRT version. Inference then runs many times.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The same model can run unoptimised in its training framework or go through the TensorRT build, which produces an engine for one GPU type. The build is slow and happens once. Every inference after that runs on the faster engine.

![An unoptimized model at standard inference speed and a TensorRT-optimized model at significantly faster inference bridged by the TensorRT optimization process](../images/tensorrt/1785782333484-626125799.png)

*This speed improvement is exactly the value TensorRT provides for performance-critical production deployments.*

### 5.2 Component interaction

- TensorRT usually takes the ONNX file from the previous lesson as its input.
- It works together with quantization from the next lesson: an INT8 or FP8 model is where TensorRT gives its biggest gains.
- The ONNX Runtime TensorRT execution provider and Torch-TensorRT let you use TensorRT from inside ONNX Runtime or PyTorch, and Triton Inference Server serves engine files directly.

### 5.3 Scalability considerations

Engines with dynamic shapes need optimization profiles. TensorRT tunes kernels for the opt shape, so set it to the batch size you will usually serve. Throughput rises with batch size until the GPU is saturated, so servers such as Triton combine requests with dynamic batching. Several execution contexts can share one engine to run requests in parallel on the same GPU. For mixed GPU fleets you need one engine per GPU type.

### 5.4 Where it fits in production

TensorRT is used where GPU inference cost or latency matters most: video analytics on many camera streams, speech recognition at scale, ad and recommendation ranking, medical imaging and LLM serving through TensorRT-LLM. On CPUs, AMD GPUs or Apple chips it does not apply, and ONNX Runtime or the vendor's own runtime is used instead.

---

## 6. Examples

### 6.1 Beginner example

TensorRT needs an NVIDIA GPU, so this example shows the idea behind its biggest speed up on any machine: running in FP16 instead of FP32. Weight memory halves, and the predictions almost never change. This is why FP16 is usually the first precision you enable in a TensorRT build.

```python
import torch
import torch.nn as nn

def weight_bytes(model):
    return sum(p.numel() * p.element_size() for p in model.parameters())

torch.manual_seed(0)
model = nn.Sequential(
    nn.Linear(256, 512), nn.ReLU(),
    nn.Linear(512, 512), nn.ReLU(),
    nn.Linear(512, 10),
).eval()
x = torch.randn(64, 256)

with torch.no_grad():
    fp32_logits = model(x)
    print("FP32 weight bytes:", weight_bytes(model))
    model = model.half()
    fp16_logits = model(x.half()).float()
    print("FP16 weight bytes:", weight_bytes(model))

max_diff = (fp32_logits - fp16_logits).abs().max().item()
same_class = (fp32_logits.argmax(1) == fp16_logits.argmax(1)).float().mean().item()
print(f"Largest logit difference: {max_diff:.4f}")
print(f"Same predicted class: {same_class:.0%}")
```

```text
FP32 weight bytes: 1597480
FP16 weight bytes: 798740
Largest logit difference: 0.0002
Same predicted class: 100%
```

The exact logit difference depends on your hardware, but it stays tiny compared with the gaps between classes. INT8 has only 256 levels, so it needs the calibration step mentioned above to keep accuracy.

### 6.2 Intermediate example

Layer fusion is TensorRT's other big trick. Here we fuse a Conv, BatchNorm pair by hand in PyTorch. In eval mode BatchNorm is a fixed scale and shift per channel, so it can be folded into the convolution's weights and bias. Three layers become two and the output is unchanged. TensorRT goes further and also fuses the ReLU into the same GPU kernel.

```python
import torch
import torch.nn as nn

torch.manual_seed(0)
conv = nn.Conv2d(3, 16, kernel_size=3, padding=1)
bn = nn.BatchNorm2d(16)
bn.running_mean.uniform_(-0.5, 0.5)
bn.running_var.uniform_(0.5, 2.0)
bn.weight.data.uniform_(0.5, 1.5)
bn.bias.data.uniform_(-0.2, 0.2)
unfused = nn.Sequential(conv, bn, nn.ReLU()).eval()

def fuse_conv_bn(conv, bn):
    scale = bn.weight / torch.sqrt(bn.running_var + bn.eps)
    fused = nn.Conv2d(conv.in_channels, conv.out_channels, conv.kernel_size, padding=conv.padding)
    fused.weight.data = conv.weight * scale.view(-1, 1, 1, 1)
    fused.bias.data = (conv.bias - bn.running_mean) * scale + bn.bias
    return fused

fused = nn.Sequential(fuse_conv_bn(conv, bn), nn.ReLU()).eval()

x = torch.randn(8, 3, 32, 32)
with torch.no_grad():
    a = unfused(x)
    b = fused(x)
print("Layers before fusion:", len(unfused), "after:", len(fused))
print("Outputs match:", torch.allclose(a, b, atol=1e-5))
```

```text
Layers before fusion: 3 after: 2
Outputs match: True
```

Every fused layer saves one full write and read of the activation tensor to GPU memory. For small layers this memory traffic often costs more time than the maths.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A city traffic system analyses video from hundreds of cameras on a few GPUs. Each detection model is exported to ONNX and built into an FP16 or INT8 TensorRT engine with a batch profile that matches the number of streams per GPU. NVIDIA's DeepStream SDK, which runs models through TensorRT, decodes the video on the GPU and batches frames from many cameras into each inference call. The same work in eager PyTorch would need several times more GPUs.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete TensorRT 10 build script for the tiny_cnn.onnx file exported in the previous lesson (input named image, output named logits, dynamic batch). It needs an NVIDIA GPU, the CUDA driver and pip install tensorrt. Older tutorials use the EXPLICIT_BATCH flag and builder.build_engine. The flag is ignored in TensorRT 10 because all networks now use explicit batch, and build_engine was removed in favour of build_serialized_network.

```python
import tensorrt as trt

ONNX_PATH = "tiny_cnn.onnx"
ENGINE_PATH = "tiny_cnn.engine"

logger = trt.Logger(trt.Logger.WARNING)
builder = trt.Builder(logger)
network = builder.create_network(0)
parser = trt.OnnxParser(network, logger)

with open(ONNX_PATH, "rb") as f:
    if not parser.parse(f.read()):
        for i in range(parser.num_errors):
            print(parser.get_error(i))
        raise SystemExit("Could not parse the ONNX file")

config = builder.create_builder_config()
config.set_memory_pool_limit(trt.MemoryPoolType.WORKSPACE, 1 << 30)
config.set_flag(trt.BuilderFlag.FP16)

profile = builder.create_optimization_profile()
profile.set_shape("image", min=(1, 3, 64, 64), opt=(8, 3, 64, 64), max=(32, 3, 64, 64))
config.add_optimization_profile(profile)

serialized_engine = builder.build_serialized_network(network, config)
if serialized_engine is None:
    raise SystemExit("Engine build failed")

with open(ENGINE_PATH, "wb") as f:
    f.write(serialized_engine)
print("Saved", ENGINE_PATH, "with", network.num_layers, "network layers before optimisation")
```

The same build can be done without Python using trtexec: trtexec --onnx=tiny_cnn.onnx --saveEngine=tiny_cnn.engine --fp16 --minShapes=image:1x3x64x64 --optShapes=image:8x3x64x64 --maxShapes=image:32x3x64x64. trtexec also prints latency and throughput numbers, so it is the quickest way to benchmark an engine.

To run the engine, load it with the runtime, set the actual input shape and give TensorRT the GPU addresses of the input and output tensors. Using PyTorch CUDA tensors as buffers avoids any extra CUDA library.

```python
import tensorrt as trt
import torch

logger = trt.Logger(trt.Logger.WARNING)
runtime = trt.Runtime(logger)
with open("tiny_cnn.engine", "rb") as f:
    engine = runtime.deserialize_cuda_engine(f.read())
context = engine.create_execution_context()

images = torch.randn(8, 3, 64, 64, device="cuda")
context.set_input_shape("image", tuple(images.shape))
logits = torch.empty(tuple(context.get_tensor_shape("logits")), device="cuda")

context.set_tensor_address("image", images.data_ptr())
context.set_tensor_address("logits", logits.data_ptr())

stream = torch.cuda.current_stream()
context.execute_async_v3(stream_handle=stream.cuda_stream)
stream.synchronize()
print("Logits shape:", tuple(logits.shape))
```

### 7.2 Code explanation

- create_network(0) creates an explicit batch network, the only kind in TensorRT 10, and OnnxParser fills it from the ONNX file. Printing parser errors shows exactly which ONNX node is unsupported.
- set_memory_pool_limit gives the builder up to 1 GB of scratch memory for trying kernels. Too little can rule out the fastest tactics.
- BuilderFlag.FP16 allows TensorRT to run layers in FP16 where that is faster. Inputs and outputs stay FP32 unless you change them.
- The optimization profile tells TensorRT which batch sizes the engine must accept and which one (opt) to tune for.
- build_serialized_network returns the engine bytes, which are saved as a plan file. Loading it later skips the slow build.
- At run time set_input_shape picks the batch size, set_tensor_address binds GPU memory by tensor name and execute_async_v3 runs the engine on a CUDA stream.

### 7.3 Best coding practices

- Build engines on the same GPU model and TensorRT version as production, and include both in the engine file name.
- Check the ONNX file with ONNX Runtime first. If it runs there but fails in TensorRT, the problem is a TensorRT operator gap, not the export.
- Compare engine outputs with the PyTorch or ONNX Runtime outputs on a fixed test set and set a tolerance for each precision mode.
- Benchmark with trtexec at your real batch sizes before and after enabling FP16 or INT8.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- TensorRT: the core builder and runtime, with Python and C++ APIs.
- Torch-TensorRT: compiles PyTorch models with TensorRT directly, falling back to PyTorch for unsupported parts.
- TensorRT-LLM: NVIDIA's library for LLM inference with in flight batching, paged KV cache and FP8 and INT4 support.
- ONNX Runtime TensorRT execution provider: runs supported parts of an ONNX graph in TensorRT and the rest in CUDA or CPU.
- NVIDIA Model Optimizer: quantizes models to INT8, FP8 or INT4 before building TensorRT engines.

### 8.2 Frameworks

NVIDIA Triton Inference Server loads TensorRT engines (as model.plan files) and adds dynamic batching, multiple model instances and metrics. NVIDIA NIM packages popular models as containers that use TensorRT and TensorRT-LLM inside. DeepStream uses TensorRT for video analytics pipelines.

### 8.3 Tools

trtexec builds and benchmarks engines from the command line. Polygraphy, also from NVIDIA, compares outputs between ONNX Runtime and TensorRT layer by layer and helps find which layer loses accuracy. Nsight Systems shows a timeline of GPU kernels to see where time goes.

### 8.4 When to use each

Use plain TensorRT with ONNX for stable vision, speech and ranking models on NVIDIA GPUs. Use Torch-TensorRT when export to ONNX is difficult. Use TensorRT-LLM, or a serving engine that supports it, for large language models. Use ONNX Runtime with the TensorRT execution provider when you want one code path that also runs on CPU. Stay with PyTorch when the model changes too often to justify a build step.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Large latency and throughput gains on NVIDIA GPUs from fusion, kernel tuning and lower precision.
- Lower GPU memory use, so bigger batches or more models fit on one GPU.
- A self contained engine file that does not need PyTorch at serving time.

### 9.2 Drawbacks

- Works only on NVIDIA GPUs.
- Engines must be rebuilt for each GPU model and TensorRT version, and builds can be slow.
- Some operators are unsupported and need rewrites or plugins.
- INT8 and FP8 can reduce accuracy if calibration data does not match real traffic.

### 9.3 Trade-offs

TensorRT trades flexibility for speed. You gain a much faster engine but lose portability and add a build step, version pinning and extra validation. FP16 is almost always worth it. INT8 and FP8 give more speed but need careful accuracy checks. For a model that serves millions of requests a day the trade is clearly worth it. For a small internal tool it may not be.

### 9.4 Common mistakes

- Copying an engine file to a different GPU type or TensorRT version and expecting it to load.
- Setting the opt shape to batch 1 while production mostly sends batch 16, which leaves speed on the table.
- Turning on INT8 without calibration or accuracy checks.
- Following old tutorials that call build_engine or set EXPLICIT_BATCH, which fail or do nothing on TensorRT 10.

---

## 10. Best Practices

### 10.1 Industry standards

Teams build engines in CI or at container start on the exact production GPU type, version the engine together with the ONNX file and TensorRT version, and gate deployment on an accuracy test and a trtexec benchmark.

### 10.2 Optimization techniques

Start with FP16. Then try INT8 or FP8 using quantization from the next lesson, with calibration data drawn from real traffic. Set optimization profiles to real batch sizes, use dynamic batching in the server and run two or more model instances per GPU so one can compute while the other copies data.

### 10.3 Performance recommendations

Measure p50 and p99 latency and throughput on the actual production GPU, after warm up and with realistic batch sizes. Compare with ONNX Runtime and PyTorch baselines so you know what TensorRT is really adding.

---

## 11. Real Company Usage

### 11.1 NVIDIA

NVIDIA builds TensorRT and uses it in its own MLPerf Inference submissions, in the DeepStream video analytics SDK and inside NIM microservices, which serve popular open models with TensorRT and TensorRT-LLM.

### 11.2 Microsoft

ONNX Runtime, maintained by Microsoft, ships a TensorRT execution provider. It lets any ONNX model use TensorRT on NVIDIA GPUs while unsupported nodes fall back to CUDA or CPU.

### 11.3 PyTorch

Torch-TensorRT is developed in the open by NVIDIA and the PyTorch community. It lets PyTorch users compile models with TensorRT without leaving PyTorch.

### 11.4 Triton users

NVIDIA Triton Inference Server, used by many companies to serve models on GPUs, has a native TensorRT backend that loads engine files directly and adds dynamic batching.

### 11.5 Amazon

Amazon SageMaker's Large Model Inference (LMI) containers support TensorRT-LLM as one of their backends for serving large language models on NVIDIA GPUs.

### 11.6 LLM serving

TensorRT-LLM supports many open model families such as Llama, Mistral and Qwen, and it is one of the main engines used to serve open LLMs on NVIDIA GPUs.

### 11.7 Production architecture

A typical setup exports the trained model to ONNX, builds FP16 or INT8 engines per GPU type in CI with trtexec or the Python API, checks accuracy against the original, stores the engines in a model repository and serves them with Triton, which adds batching, metrics and multiple instances per GPU.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Take a pretrained image classifier, build FP32, FP16 and INT8 TensorRT engines from it and produce a table of latency, throughput and top 1 accuracy for each. A free cloud notebook with an NVIDIA T4 GPU is enough.

### 12.2 Step-by-step implementation

- Export the classifier to ONNX with a dynamic batch dimension and check it with ONNX Runtime.
- Build three engines with trtexec: default FP32, with --fp16, and with --int8 using a calibration set of a few hundred real images.
- Run 1,000 validation images through each engine and compute top 1 accuracy.
- Benchmark each engine at batch 1 and batch 32 and record latency and images per second.
- Choose the engine that meets your accuracy target with the best speed and write down why.

### 12.3 Production-ready approach

Automate the build in CI for each production GPU type, store engines with the TensorRT version in the name, gate release on accuracy and latency thresholds, and serve with Triton behind a load balancer.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- The engine fails to deserialize because it was built on a different GPU type or TensorRT version.
- The ONNX parser reports an unsupported node. Change the opset, simplify the graph with onnxsim or rewrite that layer.
- A shape error at run time because the input batch is outside the optimization profile range.
- Outputs are NaN or very different in FP16 because some values overflow the FP16 range. Keep those layers in FP32.

### 13.2 Debugging techniques

Use Polygraphy to run the same input through ONNX Runtime and TensorRT and compare every layer output, which shows exactly where results diverge. Build with a verbose logger to see which tactics and precisions were chosen, and use trtexec --dumpProfile to see per layer timing.

### 13.3 Monitoring

Track latency percentiles, throughput, GPU utilisation and GPU memory for each engine. Also compare a sample of production predictions with a reference model offline, because a precision issue shows up as drift in prediction scores rather than as errors.

### 13.4 Logging

Log the engine file name, TensorRT version, GPU model, precision flags and optimization profile for each deployment so that any result can be reproduced on the same setup.

### 13.5 Security

Engine files are binary programs built for your GPU. Load only engines you built yourself in a trusted pipeline, store their hashes and never accept engine files from users. Keep TensorRT and GPU drivers patched.

### 13.6 Cost optimization

A faster engine means fewer GPUs for the same traffic. FP16 or INT8 engines often let a model move to a cheaper GPU such as an L4 or T4 instead of a larger one. Combine this with dynamic batching to keep each GPU busy.

---

## 14. Summary

### 14.1 Key takeaways

- TensorRT compiles a trained network, usually from ONNX, into an engine optimised for one NVIDIA GPU type.
- It speeds up inference with layer fusion, kernel auto tuning, memory planning and lower precision.
- Engines are tied to the GPU model and TensorRT version and must be rebuilt when either changes.
- TensorRT 10 uses build_serialized_network, explicit batch networks and optimization profiles for dynamic shapes.

### 14.2 Important points to remember

- Always compare engine outputs with the original model, especially after FP16, INT8 or FP8.
- Tune the optimization profile for the batch sizes you actually serve.
- The next lesson covers quantization, which reduces numeric precision for further speed and memory savings.

### 14.3 Quick revision

TensorRT turns an ONNX model into a GPU specific engine using fusion, kernel tuning and FP16, INT8 or FP8 precision. Build it on the production GPU type, set shape profiles, validate accuracy and serve it with Triton. The next lesson covers quantization.

