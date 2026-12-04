# ONNX Export

*AI Engineer › PyTorch › Model Saving & Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/onnx-export

The previous lesson covered TorchScript which captures a model but still needs PyTorch or LibTorch to run it. This lesson covers ONNX export. You will convert a trained PyTorch model into the Open Neural Network Exchange format which runs in ONNX Runtime TensorRT OpenVINO and many other engines that have nothing to do with PyTorch.

![A model trained specifically in PyTorch ONNX export converting it into an open framework-neutral format resulting in model runnable in TensorFlow ONNX Runtime or many other tools](../images/onnx-export/1785936422070-580643284.png)

*This is exactly what ONNX export does: taking a PyTorch-specific model and converting it into a truly open cross-framework standard.*

---

## 1. Introduction

### 1.1 What is it?

ONNX is an open file format for machine learning models. An .onnx file stores a computation graph made of standard operators such as MatMul Relu and Conv plus the trained weights. torch.onnx.export converts a PyTorch model into that file. Any runtime that implements the ONNX operator set can then load and run it on CPUs GPUs phones or even inside a web browser.

### 1.2 Why does it exist?

ONNX was started in 2017 by Microsoft and Facebook and is now hosted by the Linux Foundation. It exists because training frameworks and deployment engines are built by different groups. Without a shared format every engine would need a separate importer for every framework. With ONNX each framework exports once and each engine imports once.

### 1.3 Why should you learn it?

ONNX is one of the most common ways to deploy a PyTorch model outside Python. It is the usual entry point to ONNX Runtime and TensorRT and it is often how a model ends up in a C# Java or JavaScript application. Many interview questions on model deployment also come back to ONNX.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A universal power adapter lets the same laptop charge from sockets of different shapes in different countries. ONNX plays that role for models. The model is exported once and many different runtimes can plug it in.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team trained a fraud model in PyTorch but the payment service was written in C# and ran on Windows servers. Adding Python was not allowed. They exported the model to ONNX and loaded it with the ONNX Runtime C# package. Latency dropped because there was no extra network hop to a Python service.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> TorchScript from the previous lesson still needs PyTorch's own runtime. ONNX does not. It is the right choice whenever the deployment target is a different engine or a different programming language.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| ONNX | Open Neural Network Exchange. An open format that stores a model as a graph of standard operators plus its weights |
| ONNX Runtime | Microsoft's open source engine for running ONNX models with CPU CUDA TensorRT DirectML and other execution providers |
| Opset version | The version of the ONNX operator set the file uses. A runtime must support that opset to load the file |
| Dynamo exporter | The current exporter used by torch.onnx.export with dynamo=True. It captures the model with torch.export first |
| Dynamic shapes | Dimensions such as batch size that are allowed to change after export |
| Execution provider | The hardware backend ONNX Runtime uses such as CPUExecutionProvider or CUDAExecutionProvider |

### 3.2 Fundamental principles

TorchScript keeps a model inside the PyTorch world. ONNX moves it into a shared format that many engines understand. The price is that every PyTorch operation in the model must map to ONNX operators. Standard layers map cleanly while unusual custom operations may need a rewrite or a custom translation.

![TorchScript covered earlier being portable but still tied specifically to PyTorch compared with ONNX being an open standard usable across many different frameworks](../images/onnx-export/1785936423985-586693123.png)

*This comparison shows exactly what ONNX adds beyond TorchScript: genuine independence from any single framework not just from Python itself.*

### 3.3 Important components

- The trained PyTorch model in eval mode.
- Example inputs that tell the exporter the input types and shapes.
- torch.onnx.export which returns an ONNXProgram that you save as an .onnx file.
- dynamic_shapes which marks dimensions such as batch size as variable.
- A runtime such as ONNX Runtime that loads the file and runs it.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Put the trained model in eval mode.
> - Call torch.onnx.export with example inputs and dynamo=True.
> - Mark variable dimensions such as batch size with dynamic_shapes.
> - Save the result as an .onnx file.
> - Load it in ONNX Runtime and compare its outputs with PyTorch.

### 4.2 Internal processing

In current PyTorch torch.onnx.export uses the dynamo exporter by default. It first captures the model with torch.export the same mechanism you met at the end of the TorchScript lesson. It then decomposes PyTorch operations into simpler ones and translates each one into ONNX operators. Finally it runs graph optimisations and writes the file. The older TorchScript based exporter is still reachable with dynamo=False but it is legacy.

![Taking a trained PyTorch model ready for export exporting it to the ONNX format using a sample input ONNX capturing the model's computation in a framework-neutral graph model runs in any tool supporting the ONNX standard](../images/onnx-export/1785936425695-775418373.png)

*This flow is exactly the practical process behind exporting a PyTorch model to the open ONNX format.*

### 4.3 Data flow

At run time ONNX Runtime reads the graph and applies its own optimisations such as fusing operators and removing constant work. It then hands each part of the graph to an execution provider. Inputs arrive as NumPy arrays or tensors keyed by the input names you chose at export and outputs come back the same way.

![Why export a model to ONNX for deployment including running across many different frameworks and tools being supported broadly by specialized high-performance inference engines and avoiding locking a deployment target to PyTorch specifically](../images/onnx-export/1785936427448-954670268.png)

*Recognizing these benefits together is exactly what a developer needs to see why ONNX matters for truly framework-independent deployment.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A trained model needing to run in a non-PyTorch environment gets exported to the open framework-neutral ONNX format. That file deploys to any compatible runtime or tool running independently of the original PyTorch framework.

![A trained model needing to run in a non-PyTorch environment model exported to the open framework-neutral ONNX format ONNX file deployed to any compatible runtime or tool model runs independently of the original PyTorch framework](../images/onnx-export/1785936429240-731199448.png)

*This end-to-end view is exactly how ONNX export fits into a real deployment needing genuine framework independence.*

### 5.2 Component interaction

- This builds directly on TorchScript and torch.export from the previous lesson.
- The next lesson covers model inference which is about running a trained model efficiently to get predictions.
- Serving models later in this module shows how an ONNX file is put behind an API.

### 5.3 Scalability considerations

ONNX Runtime has no Python interpreter in its hot path and can run many sessions in parallel. It can also quantize a model to int8 with onnxruntime.quantization to cut CPU latency and memory. Gains over eager PyTorch are common on CPU but vary by model so always measure with your real batch sizes.

### 5.4 Where it fits in production

Teams use ONNX when the serving stack is not Python when they want ONNX Runtime or TensorRT speedups or when the same model must run on servers phones and browsers. ONNX files are also a common input for NVIDIA Triton Inference Server through its ONNX Runtime backend.

---

## 6. Examples

### 6.1 Beginner example

The first example exports a small model with a dynamic batch dimension and saves it. The exporter also prints its own progress lines such as Translate the graph into ONNX. They are left out of the output shown here.

```python
import torch
import torch.nn as nn


class SimpleModel(nn.Module):
    def __init__(self):
        super().__init__()
        self.linear = nn.Linear(4, 1)

    def forward(self, x):
        return self.linear(x)


if __name__ == "__main__":
    torch.manual_seed(0)
    model = SimpleModel()
    model.eval()

    sample_input = torch.rand(1, 4)
    batch = torch.export.Dim("batch")
    onnx_program = torch.onnx.export(
        model,
        (sample_input,),
        dynamo=True,
        input_names=["input"],
        output_names=["output"],
        dynamic_shapes={"x": {0: batch}},
    )
    onnx_program.save("model.onnx")
    print("Exported model.onnx")
    print("Inputs:", [v.name for v in onnx_program.model.graph.inputs])
```

```text
Exported model.onnx
Inputs: ['input']
```

### 6.2 Intermediate example

The second example exports a model and runs it in ONNX Runtime on a batch of 8 even though it was exported with a batch of 1. It then checks that ONNX Runtime and PyTorch agree within a small tolerance. Tiny differences are normal because the two engines may run floating point operations in a different order. The exporter also prints its own progress lines such as Translate the graph into ONNX. They are left out of the output shown here.

```python
import numpy as np
import onnxruntime as ort
import torch
import torch.nn as nn


class SmallNet(nn.Module):
    def __init__(self):
        super().__init__()
        self.net = nn.Sequential(nn.Linear(4, 16), nn.ReLU(), nn.Linear(16, 2))

    def forward(self, x):
        return self.net(x)


torch.manual_seed(0)
model = SmallNet().eval()
batch = torch.export.Dim("batch")
torch.onnx.export(
    model,
    (torch.rand(1, 4),),
    dynamo=True,
    input_names=["input"],
    output_names=["logits"],
    dynamic_shapes={"x": {0: batch}},
).save("small_net.onnx")

session = ort.InferenceSession("small_net.onnx", providers=["CPUExecutionProvider"])
x = torch.rand(8, 4)
onnx_out = session.run(["logits"], {"input": x.numpy()})[0]
with torch.inference_mode():
    torch_out = model(x).numpy()

print("ONNX output shape:", onnx_out.shape)
print("Max difference below 1e-5:", bool(np.abs(onnx_out - torch_out).max() < 1e-5))
np.testing.assert_allclose(torch_out, onnx_out, rtol=1e-4, atol=1e-5)
print("Outputs match within tolerance")
```

```text
ONNX output shape: (8, 2)
Max difference below 1e-5: True
Outputs match within tolerance
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team exports a fraud detection model to ONNX in its build pipeline. The pipeline compares ONNX Runtime outputs with PyTorch on a few thousand stored transactions and fails the build if any difference is larger than 1e-4. The approved file is then served from a C# service through ONNX Runtime with no PyTorch installed.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete export script using the current dynamo based exporter. torch.onnx.export returns an ONNXProgram which you save to a file. Running it needs the onnx and onnxscript packages as well as PyTorch.

```python
import torch
import torch.nn as nn


class SimpleModel(nn.Module):
    def __init__(self):
        super().__init__()
        self.linear = nn.Linear(4, 1)

    def forward(self, x):
        return self.linear(x)


if __name__ == "__main__":
    torch.manual_seed(0)
    model = SimpleModel()
    model.eval()

    sample_input = torch.rand(1, 4)
    batch = torch.export.Dim("batch")
    onnx_program = torch.onnx.export(
        model,
        (sample_input,),
        dynamo=True,
        input_names=["input"],
        output_names=["output"],
        dynamic_shapes={"x": {0: batch}},
    )
    onnx_program.save("model.onnx")
    print("Exported model.onnx")
    print("Inputs:", [v.name for v in onnx_program.model.graph.inputs])
```

```text
Exported model.onnx
Inputs: ['input']
```

### 7.2 Code explanation

- model.eval() makes sure dropout and batch normalization are exported in inference mode.
- dynamo=True selects the current exporter. It is the default in recent PyTorch versions but writing it makes the code clear on older versions too.
- The inputs are passed as a tuple because the exporter calls model(*args).
- dynamic_shapes marks dimension 0 of the argument named x as a variable batch size. Without it the file only accepts a batch of exactly 1.
- input_names and output_names set the names you will use when feeding the model in ONNX Runtime.
- onnx_program.save writes the graph and weights to model.onnx.

### 7.3 Best coding practices

- Always compare ONNX Runtime outputs with PyTorch outputs on real inputs before deploying.
- Mark every dimension that can change such as batch size or sequence length as dynamic.
- Pick an opset version that your target runtime supports and record it.
- Prefer the dynamo exporter for new work and keep dynamo=False only for old models that need it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- torch.onnx in PyTorch which exports models and needs the onnx and onnxscript packages.
- onnx the Python package for loading checking and editing .onnx files.
- ONNX Runtime for running models in Python C++ C# Java JavaScript and on mobile.
- Hugging Face Optimum which exports Transformers models to ONNX and runs them with ONNX Runtime.

### 8.2 Frameworks

Many inference engines accept ONNX as input. NVIDIA TensorRT builds optimised GPU engines from ONNX files. Intel OpenVINO reads ONNX for Intel CPUs and GPUs. ONNX Runtime Web runs ONNX models inside the browser and ONNX Runtime Mobile runs them on Android and iOS.

### 8.3 Tools

Netron is a free viewer that draws an .onnx graph so you can inspect its inputs outputs and operators. onnx.checker.check_model validates a file. onnxruntime.quantization converts a float model to int8.

### 8.4 When to use each

Use ONNX when the runtime is not PyTorch or the application is not written in Python. Use torch.export with AOTInductor or ExecuTorch when you want to stay inside the PyTorch ecosystem. Keep plain PyTorch with a saved state dict when a Python service is fine.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One exported file runs in many engines and many programming languages.
- Engines such as ONNX Runtime and TensorRT can speed up inference noticeably.
- No Python or PyTorch is needed at serving time.

### 9.2 Drawbacks

- Some PyTorch operations have no ONNX equivalent and need a rewrite or custom translation.
- Exported models can differ slightly in numbers so they must be validated.
- Training specific behaviour and arbitrary Python logic do not survive export.

### 9.3 Trade-offs

ONNX trades an extra export and validation step for freedom to run anywhere and often better inference speed. If you only ever serve from Python with PyTorch that extra step may not be worth it.

### 9.4 Common mistakes

- Exporting without dynamic_shapes and then sending a batch of 32 to a model fixed to a batch of 1.
- Exporting in train mode so dropout is baked into the graph.
- Skipping output comparison and finding a mismatch only in production.
- Using an opset newer than the deployed runtime supports.

---

## 10. Best Practices

### 10.1 Industry standards

Teams export in an automated build step and validate outputs against PyTorch on stored real inputs. They store the opset version and PyTorch version next to the file in a model registry.

### 10.2 Optimization techniques

Run ONNX Runtime with graph optimisations enabled which is the default. Try int8 quantization for CPU serving and the TensorRT or CUDA execution provider on NVIDIA GPUs.

### 10.3 Performance recommendations

Create one InferenceSession at startup and reuse it for every request. Creating a session is slow because it loads and optimises the graph.

---

## 11. Real Company Usage

### 11.1 Microsoft

Microsoft co founded ONNX and built ONNX Runtime which it uses across its own products. Windows ML runs ONNX models on Windows devices.

### 11.2 Hugging Face

Hugging Face Optimum exports Transformers models to ONNX with one command and provides ORTModel classes that run them with ONNX Runtime.

### 11.3 NVIDIA

NVIDIA TensorRT uses ONNX as its main import format for building optimised GPU inference engines from PyTorch models.

### 11.4 Intel

Intel's OpenVINO toolkit reads ONNX models directly and optimises them for Intel CPUs GPUs and NPUs.

### 11.5 NVIDIA Triton Inference Server

Triton has an ONNX Runtime backend so an .onnx file can be dropped into its model repository and served over HTTP or gRPC.

### 11.6 ONNX Runtime Web

ONNX Runtime Web runs ONNX models inside the browser with WebAssembly and WebGPU which lets websites run small models on the user's own device.

### 11.7 Production architecture

A typical architecture trains in PyTorch then exports to ONNX in CI. It validates outputs and stores the file in a registry. Serving then happens in ONNX Runtime TensorRT or Triton depending on hardware and language.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Export a small classifier to ONNX and serve it with ONNX Runtime.

### 12.2 Step-by-step implementation

1. Build and train a small model then set it to evaluation mode.
2. Export it with torch.onnx.export using dynamo=True and a dynamic batch dimension.
3. Open the file in Netron and look at its operators and input names.
4. Load it in ONNX Runtime and run batches of 1 8 and 64.
5. Compare the outputs with PyTorch using np.testing.assert_allclose and time both engines.

### 12.3 Production-ready approach

A production ready approach exports in CI validates outputs against PyTorch on real data records the opset and versions and benchmarks the runtime before the file is promoted.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a fixed batch size because dynamic_shapes was missing and export failures from operations ONNX cannot represent. Another is a model that exports fine but gives different numbers because it was exported in train mode.

### 13.2 Debugging techniques

Read the exporter's error message which names the operator it could not translate. torch.onnx.export(..., report=True) writes a detailed report. Open the file in Netron to see the graph and compare intermediate outputs layer by layer when numbers differ.

### 13.3 Monitoring

In production compare a sample of ONNX predictions with a PyTorch reference model and alert when the difference grows.

### 13.4 Logging

Log the opset version the PyTorch version used for export and the ONNX Runtime version for every deployed model.

### 13.5 Security

An .onnx file is data rather than pickled Python so loading it does not run arbitrary Python code. Still verify a checksum before deploying it because a swapped file changes every prediction.

### 13.6 Cost optimization

Faster inference in ONNX Runtime or TensorRT and int8 quantization can let the same traffic run on fewer or cheaper machines. Measure before and after to confirm the saving.

---

## 14. Summary

### 14.1 Key takeaways

- ONNX is an open model format that many engines and languages can run.
- torch.onnx.export with dynamo=True is the current way to export and it needs onnx and onnxscript installed.
- dynamic_shapes keeps batch size and other dimensions flexible.
- ONNX Runtime runs the file and must be compared with PyTorch before deployment.

### 14.2 Important points to remember

- Export in eval mode and mark dynamic dimensions.
- Validate outputs with a tolerance because tiny floating point differences are normal.
- The next lesson covers model inference which is about running a trained model efficiently to get predictions.

### 14.3 Quick revision

ONNX export converts a PyTorch model into an open format that runs in ONNX Runtime TensorRT OpenVINO and more. Export with dynamo=True mark dynamic dimensions and validate outputs before deploying. The next lesson covers model inference which is about running a trained model efficiently to get predictions.

