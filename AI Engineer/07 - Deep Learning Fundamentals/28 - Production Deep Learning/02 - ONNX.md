# ONNX

*AI Engineer › Deep Learning Fundamentals › Production Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/onnx

The previous lesson covered saving and loading a model in its native format. This lesson covers ONNX, a portable format that lets a model run outside the framework that trained it.

![A model in its original framework converted to a standard framework independent format running across many tools](../images/onnx/1785844298721-464693501.png)

*This is exactly what ONNX does: it converts a model into a common format so it can run across many different tools and runtimes.*

---

## 1. Introduction

### 1.1 What is it?

ONNX (Open Neural Network Exchange) is an open file format for trained models. An ONNX file stores the model as a computation graph. Each node is a standard operator such as Conv, MatMul, Relu or Softmax, and the trained weights are stored alongside as tensors called initializers. Because the operators are defined by a public specification, any runtime that implements them can run the file.

The most common way to run an ONNX file is ONNX Runtime, an inference engine maintained by Microsoft. It runs on Linux, Windows, macOS, Android, iOS and in the browser. It has APIs for Python, C++, C#, Java and JavaScript, so a model trained in Python can be served from a Java or C# service without any Python at all.

### 1.2 Why does it exist?

A PyTorch state_dict from the previous lesson is only useful with PyTorch and with the Python class that defines the model. Many deployment targets cannot use that: a mobile app, a browser, a C++ trading system or an inference engine like TensorRT. ONNX separates the model from the training code. The graph itself says what to compute, so the runtime does not need the original Python class.

### 1.3 Why should you learn it?

ONNX is the most common hand off point between training and optimised inference. TensorRT, covered in the next lesson, usually takes an ONNX file as input. Hugging Face Optimum exports transformer models to ONNX, and transformers.js runs ONNX models in the browser. ONNX Runtime alone often gives faster CPU inference than eager PyTorch because it fuses operators and removes training only work.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A universal power adapter lets a traveler plug their device into outlets from many different countries without needing a separate device for each. ONNX works similarly letting a model run across many different frameworks and platforms.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team trains a model in one framework but needs to deploy it in a production environment built with a different framework or language. ONNX solves this by converting the model into a portable format that both environments can understand.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a portable format like ONNX teams would be locked into using the same framework for both training and deployment limiting flexibility and tooling choices.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| ONNX | Open Neural Network Exchange. An open format that stores a model as a graph of standard operators plus weights |
| Operator (op) | One standard operation in the graph such as Conv, Gemm, Relu or ReduceMean |
| Opset | The version of the operator set a file uses. A runtime must support that opset version to run the file |
| Initializer | A constant tensor stored inside the file. Trained weights are stored as initializers |
| Dynamic axis | An input dimension, usually batch size or sequence length, that is left symbolic so the model accepts any size |
| ONNX Runtime | Microsoft's open source inference engine for ONNX files with CPU, CUDA, TensorRT, DirectML, CoreML and other execution providers |
| Execution provider | A backend inside ONNX Runtime that runs the graph on specific hardware |

### 3.2 Fundamental principles

A model trained in PyTorch converts to ONNX format. It can then run in any ONNX-compatible environment regardless of the original training framework.

![A model trained in PyTorch converting to ONNX format and then running in any ONNX-compatible environment](../images/onnx/1785782241332-649822584.png)

*This conversion step is exactly what unlocks the cross-framework portability that makes ONNX so useful.*

### 3.3 Important components

- A trained model in eval mode, plus an example input with the right shape and dtype.
- An exporter such as torch.onnx.export that traces the model and writes the graph and weights to a .onnx file.
- The onnx Python package to load, check and inspect the file.
- A runtime such as ONNX Runtime that loads the graph, optimises it for the chosen hardware and runs inference.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Train a model in a standard deep learning framework.
> - Convert the trained model into the ONNX format using a conversion tool.
> - Verify the converted model produces the same outputs as the original.
> - Deploy the ONNX model in any compatible runtime environment.

### 4.2 Internal processing

Since PyTorch 2.9 torch.onnx.export uses the torch.export based exporter by default. It runs the model on the example input, captures every tensor operation into a graph and translates each PyTorch operation into one or more ONNX operators. Python control flow such as if statements is resolved during capture. A branch that depends on input values is fixed to the path the example took unless it is rewritten with torch.cond. The older TorchScript based exporter is still available with dynamo=False but is deprecated.

After translation the exporter optimises the graph. In eval mode a BatchNorm layer is just a fixed scale and shift, so it can be folded into the weights of the convolution before it. The intermediate example shows this. When ONNX Runtime loads the file it applies more graph optimisations, such as fusing MatMul and Add or Conv and Relu, and then assigns each node to an execution provider.

The file itself is a Protocol Buffers message. It holds the graph nodes, input and output names with shapes, the opset version and the initializers. Models above 2 GB store their weights in separate external data files because of a Protocol Buffers size limit.

### 4.3 Data flow

PyTorch model in eval mode + example input → torch.onnx.export → model.onnx (graph + weights) → onnx.checker and output comparison with PyTorch → ONNX Runtime session on the target hardware → NumPy arrays in, NumPy arrays out. The training code and PyTorch are only needed on the left side of this flow.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The same ONNX file can run in ONNX Runtime from Python, C++, C#, Java or JavaScript, on phones and in browsers, or be handed to a hardware specific engine such as TensorRT. Only the runtime changes. The model file stays the same.

![An ONNX model file running with PyTorch runtime a different language or platform and specialized hardware accelerators](../images/onnx/1785782242940-628871228.png)

*This flexibility across many different environments is exactly what makes ONNX so valuable for production deployment.*

### 5.2 Component interaction

- ONNX starts from a trained model, the result of the serialization step in the previous lesson.
- TensorRT in the next lesson usually parses an ONNX file and builds a GPU engine from it.
- Quantization tools in ONNX Runtime can convert an ONNX file to int8, and serving systems such as NVIDIA Triton can serve ONNX files directly.

### 5.3 Scalability considerations

Export with a dynamic batch dimension so the server can group many requests into one call. For language models also make the sequence length dynamic. The same ONNX file can then run on CPU nodes for cheap traffic and on GPU nodes with the CUDA or TensorRT execution provider for heavy traffic. For models larger than 2 GB keep the external data files next to the .onnx file when you copy or upload it.

### 5.4 Where it fits in production

ONNX sits between training and serving. Data scientists train in PyTorch. A CI job exports the model to ONNX, checks that outputs match and benchmarks it. The serving team deploys the ONNX file in ONNX Runtime, Triton or a mobile app without depending on the training code.

---

## 6. Examples

### 6.1 Beginner example

Export a small model with a dynamic batch dimension, run it with ONNX Runtime and check that its output matches PyTorch. Install the tools first with pip install onnx onnxscript onnxruntime. The exporter needs onnx and onnxscript and the runtime needs onnxruntime.

```python
import numpy as np
import onnxruntime as ort
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(10, 5), nn.ReLU(), nn.Linear(5, 1))
model.eval()

example = torch.randn(1, 10)
batch = torch.export.Dim("batch")
torch.onnx.export(
    model,
    (example,),
    "model.onnx",
    input_names=["features"],
    output_names=["score"],
    dynamic_shapes=({0: batch},),
    verbose=False,
)

session = ort.InferenceSession("model.onnx", providers=["CPUExecutionProvider"])
x = torch.randn(8, 10)
onnx_out = session.run(None, {"features": x.numpy()})[0]
with torch.no_grad():
    torch_out = model(x).numpy()

print("Input name:", session.get_inputs()[0].name, session.get_inputs()[0].shape)
print("ONNX output shape:", onnx_out.shape)
print("Matches PyTorch:", np.allclose(onnx_out, torch_out, atol=1e-5))
```

```text
Input name: features ['batch', 10]
ONNX output shape: (8, 1)
Matches PyTorch: True
```

The model was exported with a batch of 1 but runs on a batch of 8, because dynamic_shapes marked dimension 0 as the symbolic size batch. ONNX Runtime takes and returns NumPy arrays. Outputs are compared with np.allclose, since a different runtime can change the last few decimal places through different operation order.

### 6.2 Intermediate example

Look inside an exported file with the onnx package. This small CNN has a convolution, batch norm, ReLU, global average pooling and a linear head.

```python
import onnx
import torch
import torch.nn as nn

class TinyCNN(nn.Module):
    def __init__(self):
        super().__init__()
        self.conv = nn.Conv2d(3, 8, kernel_size=3, padding=1)
        self.bn = nn.BatchNorm2d(8)
        self.head = nn.Linear(8, 4)

    def forward(self, x):
        x = torch.relu(self.bn(self.conv(x)))
        x = x.mean(dim=(2, 3))
        return self.head(x)

torch.manual_seed(0)
model = TinyCNN().eval()
torch.onnx.export(model, (torch.randn(1, 3, 32, 32),), "tiny_cnn.onnx",
                  input_names=["image"], output_names=["logits"], verbose=False)

graph_model = onnx.load("tiny_cnn.onnx")
onnx.checker.check_model(graph_model)
print("Opset:", graph_model.opset_import[0].version)
print("Operators:", [node.op_type for node in graph_model.graph.node])
print("Weights stored:", [init.name for init in graph_model.graph.initializer])
```

```text
Opset: 20
Operators: ['Conv', 'Relu', 'ReduceMean', 'Gemm']
Weights stored: ['conv.weight', 'conv.bias', 'head.weight', 'head.bias', 'val_10']
```

There is no BatchNormalization node. In eval mode the exporter folded the batch norm scale and shift into conv.weight and conv.bias, which saves a full pass over the activations. The linear layer became a Gemm (general matrix multiply) node, and val_10 is a small constant holding the axes for ReduceMean. The opset number depends on your PyTorch version. You can request one with opset_version if your runtime is older.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Hugging Face's transformers.js library runs models such as sentence embedding and speech recognition models directly in the browser. The models are exported to ONNX with Hugging Face Optimum and executed with ONNX Runtime Web using WebAssembly or WebGPU. The user's data never leaves the device and there is no server GPU cost.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete export and verification script. It exports a CNN with a dynamic batch size, checks the file is valid, creates an optimised ONNX Runtime session and confirms the outputs match PyTorch at several batch sizes. In a real project this script runs in CI every time a new model is trained.

```python
import numpy as np
import onnx
import onnxruntime as ort
import torch
import torch.nn as nn

class TinyCNN(nn.Module):
    def __init__(self, num_classes=4):
        super().__init__()
        self.features = nn.Sequential(
            nn.Conv2d(3, 16, kernel_size=3, padding=1), nn.BatchNorm2d(16), nn.ReLU(),
            nn.MaxPool2d(2),
            nn.Conv2d(16, 32, kernel_size=3, padding=1), nn.BatchNorm2d(32), nn.ReLU(),
        )
        self.head = nn.Linear(32, num_classes)

    def forward(self, x):
        x = self.features(x).mean(dim=(2, 3))
        return self.head(x)

def export_model(model, path):
    model.eval()
    example = torch.randn(1, 3, 64, 64)
    batch = torch.export.Dim("batch", min=1, max=256)
    torch.onnx.export(
        model, (example,), path,
        input_names=["image"], output_names=["logits"],
        dynamic_shapes=({0: batch},),
        verbose=False,
    )
    onnx.checker.check_model(onnx.load(path))

def make_session(path):
    options = ort.SessionOptions()
    options.graph_optimization_level = ort.GraphOptimizationLevel.ORT_ENABLE_ALL
    options.intra_op_num_threads = 4
    return ort.InferenceSession(path, options, providers=["CPUExecutionProvider"])

def verify(model, session, batch_sizes=(1, 4, 16)):
    for n in batch_sizes:
        x = torch.randn(n, 3, 64, 64)
        with torch.no_grad():
            expected = model(x).numpy()
        actual = session.run(["logits"], {"image": x.numpy()})[0]
        ok = np.allclose(actual, expected, rtol=1e-4, atol=1e-5)
        print(f"batch {n:2d}: shape {actual.shape} matches PyTorch: {ok}")

torch.manual_seed(0)
model = TinyCNN()
export_model(model, "tiny_cnn.onnx")
session = make_session("tiny_cnn.onnx")
verify(model, session)
```

```text
batch  1: shape (1, 4) matches PyTorch: True
batch  4: shape (4, 4) matches PyTorch: True
batch 16: shape (16, 4) matches PyTorch: True
```

### 7.2 Code explanation

- model.eval() before export freezes BatchNorm statistics and disables dropout, so the graph contains inference behaviour only.
- torch.export.Dim("batch", min=1, max=256) and dynamic_shapes mark the first dimension of the input as variable within that range.
- onnx.checker.check_model validates the graph structure and operator usage against the ONNX specification.
- SessionOptions with ORT_ENABLE_ALL turns on all graph optimisations, and intra_op_num_threads limits CPU threads, which matters when several workers share one machine.
- verify compares outputs at several batch sizes with a small tolerance. Testing more than one batch size catches shapes that were accidentally fixed during export.

### 7.3 Best coding practices

- Always call model.eval() before export and export with realistic input shapes and dtypes.
- Give inputs and outputs clear names because serving code refers to them by name.
- Mark batch size and sequence length as dynamic unless the deployment truly needs fixed shapes.
- Keep an automated parity test against PyTorch and a latency benchmark for every exported model.
- Pin the opset version when the target runtime is older than the exporter default.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- torch.onnx: PyTorch's built in exporter. It needs the onnx and onnxscript packages.
- onnx: load, check, inspect and edit ONNX files.
- onnxruntime: the main inference engine with CPU, CUDA, TensorRT, DirectML, CoreML and web builds.
- Hugging Face Optimum: exports transformer models to ONNX and runs them with ONNX Runtime.
- tf2onnx and skl2onnx: converters for TensorFlow and Keras models and for scikit-learn models.

### 8.2 Frameworks

Serving frameworks such as NVIDIA Triton Inference Server have an ONNX Runtime backend and can serve .onnx files directly. TensorRT parses ONNX files to build GPU engines. ONNX Runtime Mobile and ONNX Runtime Web cover phones and browsers.

### 8.3 Tools

Netron is a free viewer that draws the graph of an ONNX file so you can see every node, shape and weight. onnxsim (ONNX Simplifier) removes redundant nodes and folds constants. ONNX Runtime's quantization tools convert models to int8, and its profiler shows which nodes take the most time.

### 8.4 When to use each

Stay with native PyTorch when you serve from Python on GPUs and need the newest operators. Use ONNX with ONNX Runtime for fast CPU inference, for serving from non Python languages, for browsers and mobile, and as the input to TensorRT. Use Optimum when the model is a Hugging Face transformer, because it handles the input names and dynamic axes for you.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- One file runs in many runtimes, languages and devices without the training code.
- Graph level optimisations often make CPU inference faster than eager PyTorch.
- A standard input format for hardware specific engines such as TensorRT, OpenVINO and mobile runtimes.

### 9.2 Drawbacks

- Custom or very new PyTorch operations may have no ONNX equivalent and need a custom translation or rewrite.
- Python control flow that depends on input values is fixed during export unless rewritten with torch.cond.
- Every export must be validated, because small numerical differences or a wrongly fixed shape can slip in.
- Files over 2 GB need external data files, which adds deployment steps for large models.

### 9.3 Trade-offs

ONNX gives portability and often speed, but you give up some flexibility. The model becomes a fixed graph with the shapes and branches captured at export time. Debugging also moves away from readable Python code to graph nodes. For stable production models this trade is usually worth it. For models that change every week, the export and validation work adds friction.

### 9.4 Common mistakes

- Exporting in training mode, so dropout and batch statistics end up in the graph.
- Forgetting dynamic axes, so the model only accepts batch size 1.
- Skipping the output comparison with PyTorch and only discovering differences in production.
- Using an opset newer than the target runtime supports.

---

## 10. Best Practices

### 10.1 Industry standards

Teams treat the ONNX file as a build artifact. It is produced by a script in version control, checked with onnx.checker, compared with the PyTorch outputs on a fixed test set and stored in the model registry next to the original weights with the opset and exporter versions recorded.

### 10.2 Optimization techniques

Turn on ORT_ENABLE_ALL graph optimisations, use the CUDA or TensorRT execution provider on NVIDIA GPUs and try ONNX Runtime's dynamic int8 quantization for transformer models on CPU. For maximum GPU speed, pass the ONNX file to TensorRT, which is covered in the next lesson.

### 10.3 Performance recommendations

Benchmark with realistic batch sizes after a few warm up runs and compare p50 and p99 latency with the PyTorch baseline on the same hardware. Tune the thread count for your server. More threads are not always faster when several worker processes share the CPU.

---

## 11. Real Company Usage

### 11.1 Microsoft

Microsoft and Facebook announced ONNX in September 2017. Microsoft open sourced ONNX Runtime in December 2018 and uses it inside products such as Bing, Office and Windows ML, which is built on ONNX Runtime.

### 11.2 Meta

Meta, then Facebook, co founded ONNX so that PyTorch research models could move to production engines. The ONNX exporter has been part of PyTorch since its early releases and is now built on torch.export.

### 11.3 Amazon

AWS joined the ONNX project in late 2017. Amazon SageMaker Neo accepts ONNX models as one of its input formats when compiling models for cloud and edge devices.

### 11.4 Hugging Face

Hugging Face Optimum exports transformer models to ONNX with one command, and many models on the Hugging Face Hub include ONNX versions that transformers.js runs in the browser.

### 11.5 NVIDIA

NVIDIA TensorRT reads ONNX files through its ONNX parser and trtexec tool, and Triton Inference Server includes an ONNX Runtime backend.

### 11.6 Linux Foundation

ONNX became a graduate project of the LF AI and Data Foundation in 2019, so its specification is governed in the open rather than by one company.

### 11.7 Production architecture

A typical setup trains in PyTorch, exports to ONNX in CI, runs parity and latency tests, stores the file in a model registry and serves it with ONNX Runtime or Triton. GPU services may convert the same ONNX file to a TensorRT engine for extra speed.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Export a small image classifier to ONNX and serve it from a FastAPI endpoint that uses only ONNX Runtime and NumPy, with no PyTorch installed in the serving container.

### 12.2 Step-by-step implementation

- Train or load a small CNN in PyTorch and call model.eval().
- Export it with a dynamic batch dimension using the script from section 7.1.
- Open the file in Netron and note the operators and input and output names.
- Write a FastAPI endpoint that preprocesses an uploaded image with NumPy and runs the ONNX Runtime session.
- Compare latency and Docker image size against the same endpoint using PyTorch.

### 12.3 Production-ready approach

Run the export and parity test in CI, store the ONNX file in a registry with its opset and exporter versions, load the session once at server startup and add a startup check that runs one known input and compares it with a stored expected output.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- Export fails with an unsupported operator error. Rewrite that part with standard operations or register a custom translation.
- A shape mismatch error at runtime because the batch or sequence dimension was exported as a fixed number.
- Outputs differ because the model was exported in training mode.
- A data dependent if statement in forward was captured for only one branch, so some inputs silently take the wrong path.

### 13.2 Debugging techniques

Compare intermediate outputs layer by layer between PyTorch and ONNX Runtime to find where results diverge. Open the file in Netron to check shapes and operators. Run the exporter with report=True to get a report of the export steps, and try verify=True to compare outputs automatically during export.

### 13.3 Monitoring

Track latency percentiles, throughput and error rates of the ONNX service, and keep comparing a sample of its predictions with the PyTorch model offline. A drift between them points to an export or preprocessing problem.

### 13.4 Logging

Log the PyTorch, onnx, onnxscript and ONNX Runtime versions, the opset and the execution provider used for each exported model, because a change in any of them can change speed or results.

### 13.5 Security

ONNX files are data rather than pickles, so loading one does not run arbitrary Python code, which is safer than loading an untrusted .pt file. Still download models only from trusted sources, check file hashes and keep ONNX Runtime updated, because parsers can have bugs and a model can be tampered with to give wrong answers.

### 13.6 Cost optimization

ONNX Runtime on CPU with int8 quantization can serve many small models without GPUs. Smaller serving images without PyTorch also start faster and cost less to store and scale.

---

## 14. Summary

### 14.1 Key takeaways

- ONNX stores a model as a graph of standard operators plus weights, independent of the training framework.
- torch.onnx.export captures the model with torch.export by default and needs onnx and onnxscript installed.
- ONNX Runtime runs the file on many platforms and languages and applies extra graph optimisations.
- Always export in eval mode, mark dynamic axes and verify outputs against PyTorch.

### 14.2 Important points to remember

- ONNX removes the framework lock in of native serialization from the previous lesson.
- Data dependent control flow and custom operators are the main export problems.
- The next lesson covers TensorRT, which usually takes an ONNX file and builds a fast NVIDIA GPU engine from it.

### 14.3 Quick revision

ONNX is an open graph format that lets a model trained in PyTorch run in ONNX Runtime, TensorRT, browsers and phones without the training code. Export in eval mode with dynamic axes, check the file and compare outputs with PyTorch. The next lesson covers TensorRT for fast inference on NVIDIA GPUs.

