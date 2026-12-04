# Model Export

*AI Engineer › Fine-Tuning › Inference & Serving* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fine-tuning/model-export

The previous lesson covered adapter merging which produces a standalone Hugging Face checkpoint. This lesson covers model export. That means preparing the trained model in the exact file format your chosen inference engine expects and checking that nothing changed on the way.

![A trained model in its native training format converted to a target serving format ready for a specific inference engine](../images/model-export/1785873727570-814813039.png)

*This is exactly what model export does: it converts a trained model from its native training format into whatever format a specific inference engine actually requires.*

---

## 1. Introduction

### 1.1 What is it?

Model export takes the weights and configuration your training code produced and writes them in a format a serving engine can load. Sometimes this is only a save in the right layout. Sometimes it is a real conversion into a new file type or a compiled engine built for one specific GPU.

Three families of target cover most real deployments. The Hugging Face folder with safetensors files and config.json is loaded directly by vLLM TGI and SGLang. GGUF is the single file format used by llama.cpp Ollama and LM Studio for CPU and laptop inference. ONNX and TensorRT engines are compiled graphs used for optimised serving of smaller models or NVIDIA specific deployments.

### 1.2 Why does it exist?

Training code keeps optimiser state and Python objects and often saves with pickle. None of that is useful at inference time and pickle files can run arbitrary code when loaded. Each serving engine also has its own loader. llama.cpp cannot read a PyTorch checkpoint and a TensorRT engine is compiled ahead of time for one GPU type. Export bridges that gap.

### 1.3 Why should you learn it?

Export is where many fine-tuning projects quietly break. A wrong tokenizer file or a missing chat template or a bad quantisation choice gives a model that loads fine but answers badly. Knowing what each format needs lets you catch these problems before users do.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Converting a document into the specific file format a particular printer or software expects rather than assuming any format works everywhere is a necessary practical step. Model export performs this same kind of necessary conversion.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team has a fine-tuned support bot. They want to serve it on GPUs with vLLM for the website and also let field staff run a small version offline on laptops. The same merged model must be exported twice: as a safetensors folder for vLLM and as a quantised GGUF file for llama.cpp.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Adapter merging covered in the previous lesson produces a standalone model. Model export is the further step of converting that model into the specific format a target serving engine actually requires.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Export format | The file structure a target inference engine expects |
| safetensors | A simple and safe tensor file format that cannot execute code on load. The default for Hugging Face models |
| GGUF | A single file format from llama.cpp that stores weights (often quantised) plus tokenizer and metadata |
| ONNX | An open graph format that runtimes such as ONNX Runtime can optimise and run on many devices |
| TensorRT engine | A compiled model built for a specific NVIDIA GPU and TensorRT version |
| Parity check | Running the same inputs through the original and exported model and comparing outputs |

### 3.2 Fundamental principles

A training format is optimised for flexibility and further training. An export format is optimised for loading fast and running fast. The more an export format is optimised (quantised GGUF or a compiled TensorRT engine) the more it is tied to one runtime and the more carefully you must check output parity.

![Training format optimized for flexibility and further training compared with export format optimized for fast efficient inference](../images/model-export/1785873730079-131194582.png)

*This comparison is exactly why a separate export step exists since training and inference have genuinely different requirements.*

### 3.3 Important components

- The weights file in the target format.
- The configuration that describes the architecture (config.json or GGUF metadata).
- The tokenizer and chat template. Without the same tokenizer the exported model receives different token IDs and gives wrong answers.
- A parity check script that proves the exported model behaves like the original.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start with a fine-tuned model after training completes.
> - Choose a target serving format.
> - Convert weights and configuration to that format.
> - The exported file gets loaded by the chosen inference engine.

### 4.2 Internal processing

For safetensors the exporter writes each tensor as raw bytes plus a small JSON header with names shapes and dtypes. For GGUF the converter maps every Hugging Face tensor name to a llama.cpp name stores tokenizer vocabulary in the metadata and can then quantise blocks of weights to formats such as Q4_K_M. For ONNX the exporter traces the PyTorch forward pass into a static graph of operators. For TensorRT the builder takes such a graph or a checkpoint and fuses and tunes kernels for one GPU.

![A fine-tuned model with a target serving format chosen weights and configuration converted exported file loaded by the chosen inference engine](../images/model-export/1785873731957-672836109.png)

*This flow is exactly how model export bridges the gap between a completed fine-tuning pipeline and an actual production serving engine.*

### 4.3 Data flow

Common export targets include GGUF covered earlier in this course for local inference. ONNX suits smaller models such as classifiers and embedding models on CPU. TensorRT engines and the Hugging Face safetensors folder are the usual targets for GPU serving.

![Common export formats including GGUF covered earlier for local inference and ONNX and TensorRT-style formats for optimized serving](../images/model-export/1785873733807-524555927.png)

*This is exactly the range of formats a team might target depending on their chosen deployment engine and environment.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A completed fine-tuning pipeline has a model export step converting to the target format producing an exported file compatible with the chosen serving engine deployed for efficient production inference.

![A completed fine-tuning pipeline with a model export step converting to the target format exported file compatible with the serving engine deployed for efficient inference](../images/model-export/1785873735608-816841481.png)

*This end-to-end view is exactly how model export connects fine-tuning to the specific serving engines covered throughout the rest of this module.*

### 5.2 Component interaction

- The next lesson covers TensorRT-LLM which builds an optimised engine from a Hugging Face checkpoint.
- GGUF from Module 13 (Quantization) is one of the most common export targets.
- Adapter merging from the previous lesson usually happens right before export because most converters expect a plain model and not a PEFT adapter.

### 5.3 Scalability considerations

Choosing the right export format matters more as deployment scale grows since format-specific optimizations can meaningfully affect serving throughput and cost.

### 5.4 Where it fits in production

In a production pipeline export runs after training and merging and before deployment. It is usually an automated job that writes versioned artefacts to a model registry so the serving layer always pulls a known file.

---

## 6. Examples

### 6.1 Beginner example

The simplest export is saving weights as safetensors. This runs on any laptop and proves the reload is exact.

```python
import os
import torch
from safetensors.torch import save_file, load_file

torch.manual_seed(0)
model = torch.nn.Sequential(torch.nn.Linear(16, 32), torch.nn.ReLU(), torch.nn.Linear(32, 3)).eval()

save_file(model.state_dict(), "classifier.safetensors", metadata={"format": "pt"})
print("File size in bytes:", os.path.getsize("classifier.safetensors"))

restored = torch.nn.Sequential(torch.nn.Linear(16, 32), torch.nn.ReLU(), torch.nn.Linear(32, 3)).eval()
restored.load_state_dict(load_file("classifier.safetensors"))

x = torch.randn(4, 16)
with torch.no_grad():
    print("Outputs match:", torch.equal(model(x), restored(x)))
print("Tensors stored:", sorted(load_file("classifier.safetensors").keys()))
```

Output:

```text
File size in bytes: 2876
Outputs match: True
Tensors stored: ['0.bias', '0.weight', '2.bias', '2.weight']
```

Every tensor is stored by name. A loader reads the header and maps the bytes straight into memory with no pickle and no code execution.

### 6.2 Intermediate example

Exporting the merged support bot to GGUF with llama.cpp. The first command converts to a 16 bit GGUF file and the second quantises it to 4 bit so it fits on a laptop. The last command is a quick smoke test.

```bash
git clone https://github.com/ggml-org/llama.cpp
pip install -r llama.cpp/requirements.txt

python llama.cpp/convert_hf_to_gguf.py exports/support-bot-merged \
  --outfile support-bot-f16.gguf --outtype f16

llama-quantize support-bot-f16.gguf support-bot-Q4_K_M.gguf Q4_K_M

llama-cli -m support-bot-Q4_K_M.gguf -p "How do I reset my UPI PIN?" -n 64
```

Always run the same few prompts through the original model and the GGUF file. Some quality loss after 4 bit quantisation is expected. A completely different style of answer usually means a tokenizer or chat template problem.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A typical pipeline merges the adapter and saves a safetensors folder that vLLM or TGI serves on GPUs. The same folder is then converted to GGUF for an offline or on device build. Each artefact is stored with its parity test results and the exact tool versions used.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a real ONNX export for a small PyTorch model followed by a parity check in ONNX Runtime. ONNX is a good fit for classifiers and embedding models that need fast CPU inference. In current PyTorch the exporter uses torch.export under the hood so it needs the onnx and onnxscript packages installed.

```python
import numpy as np
import torch
import onnxruntime as ort

torch.manual_seed(0)
model = torch.nn.Sequential(torch.nn.Linear(16, 32), torch.nn.ReLU(), torch.nn.Linear(32, 3)).eval()
example = torch.randn(1, 16)

torch.onnx.export(
    model,
    (example,),
    "classifier.onnx",
    input_names=["features"],
    output_names=["logits"],
    dynamic_axes={"features": {0: "batch"}},
)

session = ort.InferenceSession("classifier.onnx")
batch = torch.randn(4, 16)
onnx_out = session.run(["logits"], {"features": batch.numpy()})[0]
with torch.no_grad():
    torch_out = model(batch).numpy()

print("ONNX output shape:", onnx_out.shape)
print("Matches PyTorch:", np.allclose(onnx_out, torch_out, atol=1e-4))
```

### 7.2 Code explanation

- torch.onnx.export traces the model with an example input and writes classifier.onnx.
- dynamic_axes marks the batch dimension as variable so the exported graph accepts any batch size.
- onnxruntime.InferenceSession loads the file and runs it without PyTorch.
- The final allclose check is the parity test. A small tolerance is used because the runtime may fuse operations and change rounding slightly.

### 7.3 Best coding practices

- Use established conversion tools specific to each target format rather than a manual implementation.
- Validate exported model outputs match the original before deploying to production.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- safetensors and save_pretrained in transformers for the standard Hugging Face folder used by vLLM TGI and SGLang.
- llama.cpp convert_hf_to_gguf.py and llama-quantize for GGUF files used by llama.cpp and Ollama.
- torch.onnx and ONNX Runtime for ONNX export and inference. Hugging Face Optimum wraps this for transformer models.
- TensorRT-LLM for compiled NVIDIA engines which the next lesson covers.

### 8.2 Frameworks

vLLM and TGI need no conversion beyond a correct Hugging Face folder. Ollama imports a GGUF file through a Modelfile. TensorRT-LLM needs a build step for the target GPU.

### 8.3 Tools

A parity script that runs fixed prompts through the original and exported model is the most useful tool. For ONNX the Netron viewer helps you inspect the exported graph and its input names.

### 8.4 When to use each

- GPU serving with vLLM or TGI: export the merged safetensors folder.
- Laptop or CPU or Ollama: export GGUF and pick a quantisation level such as Q4_K_M or Q8_0.
- Small encoder models on CPU or edge devices: export ONNX.
- Maximum throughput on fixed NVIDIA hardware: build a TensorRT-LLM engine.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Model export enables deployment on the wide variety of serving engines available today.
- Format-specific optimizations can meaningfully improve inference speed and efficiency.

### 9.2 Drawbacks

- Each target format has its own specific requirements and potential conversion issues.
- Some format conversions can introduce subtle numeric differences requiring careful validation.

### 9.3 Trade-offs

Model export trades some conversion effort for the ability to use the most efficient serving engine for a specific deployment need.

### 9.4 Common mistakes

- Exporting to the wrong format for the actually chosen serving engine.
- Not validating exported model outputs against the original before deploying to production.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice validates exported models against their original pre-export outputs before considering deployment ready.

### 10.2 Optimization techniques

Choose an export format matched specifically to the target serving engine's strengths and requirements.

### 10.3 Performance recommendations

Benchmark exported model performance on the actual target serving engine before finalizing a deployment.

---

## 11. Real Company Usage

### 11.1 Hugging Face

Hugging Face made safetensors the default save format in transformers because pickle based checkpoints can execute code when loaded. Most models on the Hub now ship as safetensors.

### 11.2 Meta

Meta publishes Llama weights in Hugging Face format. The community and tools such as Ollama then convert them to GGUF so the same model runs on laptops.

### 11.3 Microsoft

Microsoft created ONNX Runtime and publishes ONNX builds of some of its small models such as Phi for CPU and on device inference.

### 11.4 NVIDIA

NVIDIA's TensorRT-LLM builds optimised engines from Hugging Face checkpoints and its NIM containers package such optimised models for deployment.

### 11.5 OpenAI

OpenAI's open weight gpt-oss models were released in Hugging Face format and runtimes such as vLLM and Ollama added support for them at launch.

### 11.6 Production architecture

A typical production deployment pipeline includes a model export step matched to the specific serving engine chosen for that deployment.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Take the tiny merged GPT-2 from the previous lesson. Export it as a safetensors folder and then as ONNX. Write one script that runs the same inputs through all three versions and reports the largest difference in logits.

### 12.2 Step-by-step implementation

1. Save the merged model and tokenizer with save_pretrained.
2. Export the model to ONNX and load it with ONNX Runtime.
3. Run ten fixed inputs through PyTorch and ONNX Runtime and compare logits with a tolerance.
4. Write the tool versions file sizes and parity results to a small JSON report next to the artefacts.

### 12.3 Production-ready approach

A production-ready approach uses established conversion tools for the specific target format validates outputs and benchmarks on the actual serving engine.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a tokenizer or chat template that was not exported with the weights and special tokens that map to different IDs after conversion. Another is a GGUF converter that does not yet support a new architecture. Each shows up as a model that loads but gives odd answers.

### 13.2 Debugging techniques

When exported model outputs differ from the original compare outputs on identical test inputs to isolate exactly where the conversion introduced a discrepancy.

### 13.3 Monitoring

Monitor exported model output quality in production especially immediately after any format conversion or export tool update.

### 13.4 Logging

Log the exact export format tool version and validation results for every deployed model.

### 13.5 Security

Prefer safetensors over pickle based .bin or .pt files because loading a pickle can run arbitrary code. Only load exported files from your own pipeline or trusted sources and record a checksum for each artefact.

### 13.6 Cost optimization

Choosing an export format well-optimized for the target serving engine can meaningfully reduce inference cost at scale.

---

## 14. Summary

### 14.1 Key takeaways

- Model export writes a trained model in the exact format the target engine loads.
- vLLM and TGI load the Hugging Face safetensors folder. llama.cpp and Ollama need GGUF. ONNX and TensorRT engines suit optimised and hardware specific serving.
- Always export the tokenizer and chat template with the weights and run a parity check.

### 14.2 Important points to remember

- Merge adapters before exporting.
- Prefer safetensors over pickle files.
- The next lesson covers TensorRT-LLM which compiles a model into a fast engine for NVIDIA GPUs.

### 14.3 Quick revision

Model export converts a trained model into the format a target serving engine expects. Pick the format from the engine and always check output parity. The next lesson covers TensorRT-LLM.

