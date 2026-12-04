# Optimum

*AI Engineer › Hugging Face Ecosystem › Hugging Face Ecosystem* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/optimum

Every earlier lesson in this module used a standard unoptimized Transformers model. This final lesson covers Optimum the library that takes that same model and tunes it specifically for the hardware it will actually run on making inference meaningfully faster.

![A standard Transformers model ready to deploy Optimum library optimizing it for the specific hardware it will run on the same model now running noticeably faster at inference time](../images/optimum/1785946901888-635492429.png)

*This is exactly what Optimum does: take a standard model and make it run noticeably faster on its actual target hardware.*

---

## 1. Introduction

### 1.1 What is it?

Optimum is a Hugging Face library that connects Transformers and Diffusers models to hardware specific runtimes. Its most used part exports a model to ONNX and runs it with ONNX Runtime through classes such as ORTModelForSequenceClassification. It can also apply graph optimisation and quantization. Sister packages such as optimum-intel optimum-neuron optimum-habana and optimum-nvidia do the same job for Intel CPUs with OpenVINO AWS Inferentia Gaudi accelerators and NVIDIA TensorRT.

### 1.2 Why does it exist?

A standard Transformers model runs in eager PyTorch which is flexible but not tuned for any particular chip. Each hardware vendor has its own runtime with its own model format. Without Optimum you would write separate export and loading code for each one. Optimum exists to close that gap with one familiar from_pretrained style API so the same model can run faster on the hardware you actually have.

### 1.3 Why should you learn it?

This closes the Hugging Face Ecosystem module by connecting back to Model Serving and Endpoints both covered earlier. Knowing how to export and quantize a model is often the difference between a CPU deployment that is too slow and one that fits the latency budget at a fraction of the cost of a GPU.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A car engine tuned specifically for a particular racetrack performs better there than a generic factory-standard engine would. Optimum tunes a model specifically for its actual hardware target the same way getting real performance a generic unoptimized model would not.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team deployed a model behind a dedicated Endpoint covered earlier but found inference slower than their latency budget allowed. Optimizing the same model with Optimum for their specific hardware brought inference speed within budget without changing what the model actually predicted.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Model Serving and Endpoints both covered earlier focus on keeping a deployment reliable and available. Optimum is needed specifically to make that same deployment fast tuning the model itself for its actual hardware.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| ONNX | Open Neural Network Exchange: a framework neutral file format that stores a model as a graph of operators |
| ONNX Runtime | Microsoft's inference engine that runs ONNX graphs on CPUs GPUs and other accelerators through execution providers |
| Export | Converting a PyTorch model into another format such as ONNX so a different runtime can execute it |
| Graph optimization | Rewriting the computation graph for speed for example fusing several operators into one |
| Quantization | Storing weights and sometimes activations in lower precision such as INT8 instead of FP32 |
| Dynamic quantization | Weights are quantized ahead of time while activation scales are computed at run time so no calibration data is needed |
| Static quantization | Activation ranges are measured ahead of time on calibration data which is faster at run time but needs that data |
| Execution provider | The ONNX Runtime backend used for a run such as CPUExecutionProvider or CUDAExecutionProvider |

### 3.2 Fundamental principles

A standard Transformers model runs eagerly in PyTorch one operation at a time. An exported model is a fixed graph that a runtime can inspect as a whole. It can fuse operators remove unused nodes pick kernels tuned for the chip and run lower precision maths. The model's weights and task stay the same. Only the way the computation is executed changes.

![A standard unoptimized Transformers model being simple but not tuned for a specific hardware target compared with an Optimum-optimized model tuned specifically for the target hardware giving faster inference](../images/optimum/1785946904285-382773501.png)

*This comparison shows exactly what Optimum adds on top of a standard Transformers model: real hardware-specific speed.*

### 3.3 Important components

- Exporters that turn a Transformers or Diffusers checkpoint into ONNX or another runtime format through Python or optimum-cli.
- ORTModel classes that load the exported model and keep the same call style as Transformers so the rest of your code barely changes.
- ORTOptimizer for graph optimisation levels and ORTQuantizer with AutoQuantizationConfig presets for CPU families such as avx512_vnni or arm64.
- Hardware specific sister packages such as optimum-intel optimum-neuron optimum-habana and optimum-nvidia.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with a trained Transformers checkpoint from the Hub or your own fine tuning.
> - Export it to ONNX with ORTModel.from_pretrained(..., export=True) or optimum-cli export onnx.
> - Optionally run ORTOptimizer for graph fusion and ORTQuantizer for INT8 weights.
> - Benchmark latency and check that predictions still agree with the original model on real data.
> - Deploy the exported folder and load it with the same ORTModel class.

### 4.2 Internal processing

During export Optimum traces the PyTorch model with example inputs and writes an ONNX graph plus the config and tokenizer files. ONNX Runtime then applies its own graph optimisations when it loads the file. Quantization rewrites the weights of large matrix multiplications as INT8 values with a scale factor. These steps are not automatic. You choose which ones to run and you measure each one.

Here is the core idea of INT8 quantization in plain PyTorch. A weight matrix is divided by a scale rounded to whole numbers between minus 127 and 127 and stored as one byte per value. This snippet runs without any download.

```python
import torch

torch.manual_seed(0)
weight = torch.randn(768, 768)
inputs = torch.randn(16, 768)

scale = weight.abs().max() / 127
weight_int8 = torch.clamp(torch.round(weight / scale), -127, 127).to(torch.int8)
weight_back = weight_int8.float() * scale

fp32_mb = weight.numel() * weight.element_size() / 1e6
int8_mb = weight_int8.numel() * weight_int8.element_size() / 1e6
print(f"FP32 size: {fp32_mb:.2f} MB")
print(f"INT8 size: {int8_mb:.2f} MB")

out_fp32 = inputs @ weight.T
out_int8 = inputs @ weight_back.T
rel_error = (out_fp32 - out_int8).norm() / out_fp32.norm()
print(f"Relative output error: {rel_error.item():.4f}")
```

Output:

```text
FP32 size: 2.36 MB
INT8 size: 0.59 MB
Relative output error: 0.0105
```

The weights become four times smaller and the output changes by about one percent. Real quantizers are smarter with per channel scales and calibration but the trade is the same: less memory and faster integer maths in exchange for a small accuracy cost that you must measure.

![A trained Transformers model Optimum converting and optimizing it for a specific hardware target techniques like quantization and graph optimization applied automatically a faster version of the same model ready for inference](../images/optimum/1785946906311-156456103.png)

*This flow is exactly the practical process behind turning a standard model into a hardware-optimized faster one.*

### 4.3 Data flow

Optimum matters for production inference because it usually gives faster inference and a smaller memory footprint without retraining. It supports many hardware targets from ordinary CPUs to specialised accelerators and it works with the same checkpoints you already load through Transformers. Graph optimisation alone keeps outputs almost identical. Quantization can change outputs slightly which is why validation is part of the workflow.

![Why the Optimum library matters for real production inference speed including meaningfully faster inference without changing the model's behavior supporting multiple hardware targets from CPUs to specialized accelerators and working directly with checkpoints already used through Transformers](../images/optimum/1785946908672-897290310.png)

*Recognizing these benefits together is exactly why teams reach for Optimum once a deployed model needs to run genuinely fast.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A production application that needs fast inference first exports the Transformers checkpoint with Optimum for its target hardware. The exported and optionally quantized model is stored as an artifact and the serving layer loads it with ONNX Runtime or the vendor runtime. Every new model version goes through the same export benchmark and validation steps before release.

![A production application needing fast efficient model inference Optimum converting the Transformers checkpoint for the target hardware optimized model running efficiently on that specific hardware target faster predictions delivered without changing what the model actually predicts](../images/optimum/1785946910469-281036561.png)

*This end-to-end view is exactly how Optimum fits into a real production deployment that needs genuinely fast inference.*

### 5.2 Component interaction

- The next lesson starts the AI Agents and Tool Calling part of the course with What is an Agent. Deployment and LLMOps topics later in the course cover running optimised models in production.
- This builds directly on Transformers covered earlier and connects to Model Serving and Endpoints also covered earlier.
- It also relates to Mixed Precision covered earlier in the Accelerate module. Mixed precision lowers precision during training while quantization here lowers it for inference.

### 5.3 Scalability considerations

An optimised model uses less compute and memory per request. A fixed fleet of servers can therefore handle more traffic and some CPU only deployments become possible that would otherwise need GPUs.

### 5.4 Where it fits in production

Teams apply Optimum when a deployed encoder model such as a classifier embedder or reranker does not meet its latency or cost budget. For large generative LLMs teams more often use dedicated serving engines such as vLLM or TensorRT-LLM which have their own quantization formats.

---

## 6. Examples

### 6.1 Beginner example

Exporting a sentiment model to ONNX and running it with ONNX Runtime. Install it with pip install "optimum-onnx[onnxruntime]". Older guides use pip install "optimum[onnxruntime]" and the import path optimum.onnxruntime is the same.

```python
from optimum.onnxruntime import ORTModelForSequenceClassification
from transformers import AutoTokenizer

MODEL_ID = "distilbert/distilbert-base-uncased-finetuned-sst-2-english"


def load_optimized_model(model_id):
    tokenizer = AutoTokenizer.from_pretrained(model_id)
    model = ORTModelForSequenceClassification.from_pretrained(model_id, export=True)
    return tokenizer, model


def classify(text, tokenizer, model):
    inputs = tokenizer(text, return_tensors="pt")
    logits = model(**inputs).logits
    label_id = logits.argmax(dim=-1).item()
    return model.config.id2label[label_id]


if __name__ == "__main__":
    tokenizer, model = load_optimized_model(MODEL_ID)
    model.save_pretrained("distilbert_onnx")
    tokenizer.save_pretrained("distilbert_onnx")
    print("Prediction:", classify("The delivery came early and the food was great.", tokenizer, model))
```

The same export can be done from the terminal:

```bash
optimum-cli export onnx --model distilbert/distilbert-base-uncased-finetuned-sst-2-english distilbert_onnx/
```

### 6.2 Intermediate example

Applying dynamic INT8 quantization to the exported model. The avx512_vnni preset targets recent Intel and AMD server CPUs. Use AutoQuantizationConfig.arm64 for ARM servers such as AWS Graviton.

```python
from optimum.onnxruntime import ORTModelForSequenceClassification, ORTQuantizer
from optimum.onnxruntime.configuration import AutoQuantizationConfig

onnx_model = ORTModelForSequenceClassification.from_pretrained("distilbert_onnx")
quantizer = ORTQuantizer.from_pretrained(onnx_model)

qconfig = AutoQuantizationConfig.avx512_vnni(is_static=False, per_channel=False)
quantizer.quantize(save_dir="distilbert_onnx_int8", quantization_config=qconfig)

int8_model = ORTModelForSequenceClassification.from_pretrained("distilbert_onnx_int8")
print("Quantized model loaded:", type(int8_model).__name__)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team deploying a model behind a dedicated Endpoint covered earlier uses Optimum to optimize it for their specific GPU hardware bringing inference time comfortably within their product's latency requirements.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete helper for the most important step that tutorials often skip: measuring the speed gain and checking that the optimised model still agrees with the original.

```python
import time

import numpy as np


def benchmark(predict, texts, warmup=3, runs=20):
    for text in texts[:warmup]:
        predict(text)
    timings = []
    for _ in range(runs):
        for text in texts:
            start = time.perf_counter()
            predict(text)
            timings.append((time.perf_counter() - start) * 1000)
    return np.percentile(timings, 50), np.percentile(timings, 95)


def agreement(predict_a, predict_b, texts):
    same = sum(predict_a(t) == predict_b(t) for t in texts)
    return same / len(texts)


if __name__ == "__main__":
    from optimum.onnxruntime import ORTModelForSequenceClassification
    from transformers import AutoTokenizer, AutoModelForSequenceClassification

    model_id = "distilbert/distilbert-base-uncased-finetuned-sst-2-english"
    tokenizer = AutoTokenizer.from_pretrained(model_id)
    original = AutoModelForSequenceClassification.from_pretrained(model_id).eval()
    optimized = ORTModelForSequenceClassification.from_pretrained("distilbert_onnx_int8")

    def make_predict(model):
        def predict(text):
            inputs = tokenizer(text, return_tensors="pt")
            return model(**inputs).logits.argmax(dim=-1).item()
        return predict

    texts = ["Delivery was quick", "The app keeps crashing", "Great value for money", "Support never replied"]
    print("Original p50 and p95 ms:", benchmark(make_predict(original), texts))
    print("Optimized p50 and p95 ms:", benchmark(make_predict(optimized), texts))
    print("Label agreement:", agreement(make_predict(original), make_predict(optimized), texts))
```

### 7.2 Code explanation

- benchmark warms the model up first and then reports the 50th and 95th percentile latency because averages hide slow outliers.
- agreement measures how often the optimised model predicts the same label as the original on the same texts.
- make_predict wraps both models in the same function so the comparison is fair.
- In a real check use a few hundred texts from your own data and the exact hardware you will deploy on.

### 7.3 Best coding practices

- Benchmark before and after optimisation on the real target hardware and with realistic input lengths.
- Check label agreement or task accuracy on a held out set because quantization can change some predictions.
- Save the exported model folder as a versioned artifact instead of exporting again at every server start.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Transformers covered earlier provides the checkpoints that Optimum exports.
- optimum-onnx with ONNX Runtime for portable CPU and GPU inference.
- optimum-intel for OpenVINO and Intel CPUs and optimum-neuron for AWS Inferentia and Trainium.
- optimum-habana for Intel Gaudi and optimum-nvidia for TensorRT-LLM on NVIDIA GPUs.

### 8.2 Frameworks

ONNX Runtime itself chooses an execution provider at load time. CPUExecutionProvider is the default and CUDAExecutionProvider or TensorrtExecutionProvider run on NVIDIA GPUs. Optimum passes the provider argument through from_pretrained.

### 8.3 Tools

optimum-cli handles export and quantization from the terminal. Netron is a free viewer for inspecting an exported ONNX graph. A small benchmark script like the one in section 7 confirms the real gain on your hardware.

### 8.4 When to use each

Use the plain Transformers model during development and experiments. Export with Optimum once you know the deployment hardware. Add quantization only after measuring that the accuracy change is acceptable for your task.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Often noticeably faster CPU inference and a smaller model file with no retraining.
- One familiar API across many hardware targets from CPUs to specialised accelerators.
- Exported ONNX models can run without PyTorch installed on the serving machine.

### 9.2 Drawbacks

- Quantization can change some predictions so accuracy must be checked.
- Some new or custom architectures are not yet supported by the exporter.
- A model optimised for one hardware target does not automatically run well on another.

### 9.3 Trade-offs

Optimum trades extra build steps and a possible small accuracy cost for faster and cheaper inference. Graph optimisation is close to free in accuracy. Quantization saves more but needs validation.

### 9.4 Common mistakes

- Quantizing with a preset for the wrong CPU family so the expected speed up never appears in production.
- Skipping validation after quantization and missing an accuracy drop.
- Benchmarking on a laptop and deploying on a very different server.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to export latency sensitive encoder models to an optimised runtime and to keep the export benchmark and validation steps in the release pipeline.

### 10.2 Optimization techniques

Combine graph optimisation with quantization for the largest gain on CPU and measure each step separately so you know which one helped.

### 10.3 Performance recommendations

Always benchmark on the actual target hardware with realistic batch sizes and sequence lengths because gains vary a lot between chips.

---

## 11. Real Company Usage

### 11.1 Hugging Face

Hugging Face maintains Optimum and its sister packages and many models on the Hub ship ready made ONNX exports in an onnx folder for use with ONNX Runtime or Transformers.js.

### 11.2 Microsoft

Microsoft builds ONNX Runtime the main runtime behind optimum-onnx and uses it to run models across its own products and services.

### 11.3 Intel

Intel works with Hugging Face on optimum-intel which runs models through OpenVINO and Intel Neural Compressor on Intel CPUs and GPUs.

### 11.4 Amazon Web Services

AWS supports optimum-neuron which compiles Hugging Face models for its Inferentia and Trainium chips.

### 11.5 NVIDIA

NVIDIA and Hugging Face released optimum-nvidia to run models with TensorRT-LLM on NVIDIA GPUs.

### 11.6 Habana and Intel Gaudi

optimum-habana lets Transformers training and inference scripts run on Intel Gaudi accelerators with minimal code changes.

### 11.7 Production architecture

A typical production setup exports and optionally quantizes the model in CI. It runs the benchmark and accuracy checks and stores the result as a versioned artifact. The serving layer loads that artifact with ONNX Runtime or the vendor runtime behind an endpoint.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a faster CPU sentiment service by exporting a classifier with Optimum.

### 12.2 Step-by-step implementation

1. Choose a Transformers classifier you already use such as the DistilBERT sentiment model.
2. Export it to ONNX with ORTModelForSequenceClassification and save the folder.
3. Quantize it with ORTQuantizer and the preset that matches your CPU.
4. Use the benchmark and agreement helpers from section 7 on a few hundred real texts.
5. Serve the best version behind a FastAPI endpoint and record latency before and after.

### 12.3 Production-ready approach

A production-ready approach keeps the export and checks in CI. It deploys only if p95 latency improves and label agreement stays above a threshold you set such as 99 percent.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is exporting and quantizing on one machine and deploying on a CPU without the same instruction set. The model runs but the speed up disappears. Another is export failing for an architecture that the exporter does not support yet.

### 13.2 Debugging techniques

When an expected speed up does not appear check which execution provider ONNX Runtime actually used and confirm that the quantization preset matches the deployment CPU. Profile with realistic sequence lengths since short test strings can hide the gain.

### 13.3 Monitoring

Monitor inference latency after deploying an optimized model confirming the improvement holds under real production traffic.

### 13.4 Logging

Log which optimization technique and hardware target were used for each deployed model version.

### 13.5 Security

Validate an optimised model's outputs before deployment because a small precision change could flip sensitive predictions. Load exported models only from your own artifact store or trusted repositories.

### 13.6 Cost optimization

Faster inference directly reduces the compute cost of serving the same amount of real production traffic.

---

## 14. Summary

### 14.1 Key takeaways

- Optimum exports Transformers models to hardware specific runtimes most commonly ONNX Runtime.
- Graph optimisation and quantization are the two main speed up techniques and quantization needs accuracy checks.
- Always benchmark and validate on the actual target hardware after optimising.

### 14.2 Important points to remember

- Export once you know your deployment hardware and keep the exported folder as an artifact.
- Validate prediction accuracy after optimisation not just speed.
- The next lesson What is an Agent starts the AI Agents and Tool Calling part of the course.

### 14.3 Quick revision

Optimum takes a standard Transformers model and exports and tunes it for a specific hardware runtime giving faster inference with the same weights. Quantization adds more speed for a small accuracy cost that you must measure. This completes the Hugging Face Ecosystem module. The next lesson What is an Agent begins the AI Agents and Tool Calling part of the course.

