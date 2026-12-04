# TorchScript

*AI Engineer › PyTorch › Model Saving & Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/torchscript

The previous lesson covered loading models back into Python with your own class code. This lesson covers TorchScript. It captures a trained PyTorch model as a self contained program that can be saved and later run from C++ or from Python without the original class code. You will also learn an important fact for 2026. TorchScript is now deprecated and new projects should use torch.export which this lesson introduces at the end.

![A trained PyTorch model needing a Python runtime TorchScript converting it into a portable Python-independent format resulting in model runnable in production environments without Python installed](../images/torchscript/1785936325136-806485589.png)

*This is exactly what TorchScript does: taking a Python-dependent model and converting it into something that can run entirely on its own without Python at all.*

---

## 1. Introduction

### 1.1 What is it?

TorchScript is a subset of Python plus a compiler inside PyTorch. It turns a model's forward method into an intermediate representation called a graph and stores that graph together with the weights in one .pt file. That file can be loaded with torch.jit.load in Python or with torch::jit::load in C++ through LibTorch. Your original class definition is not needed at load time.

### 1.2 Why does it exist?

Eager PyTorch runs your Python code line by line. That is great for research but it ties every deployment to a Python interpreter and to your exact source files. TorchScript was created around 2018 to break that link so models could run inside C++ servers and mobile apps and so the compiler could see the whole graph and optimise it.

### 1.3 Why should you learn it?

Many existing production systems still ship TorchScript files and you will meet torch.jit.trace and torch.jit.script in older code and tutorials. Knowing how tracing and scripting differ helps you debug those systems. Knowing that TorchScript is deprecated helps you choose torch.export and ONNX for new work.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A recipe written in a standard printed format can be followed in any kitchen without the original cook standing there. TorchScript does the same for a model. It writes the steps of forward into a standard format that another program can follow without your Python class.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needed to run a ranking model inside an existing C++ service where adding Python was not allowed. They traced the model to TorchScript and loaded it with LibTorch. Months later a bug appeared only for some inputs. The model had an if statement that tracing had frozen into one branch. Switching that part to scripting fixed it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Loading a model from the previous lesson still needs Python and your class code. TorchScript removes both needs which matters for C++ services and older mobile pipelines. Today the same goal is reached with torch.export so it helps to understand both.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Tracing | torch.jit.trace runs the model once on an example input and records the tensor operations that actually happened |
| Scripting | torch.jit.script compiles the forward method's source code so if statements and loops are kept |
| ScriptModule | The object returned by tracing or scripting. It can be saved with .save and loaded with torch.jit.load |
| TorchScript graph | The captured intermediate representation of the computation that the TorchScript interpreter runs |
| LibTorch | PyTorch's C++ library which can load and run a saved TorchScript file |
| torch.export | The current recommended way to capture a model as a graph. It produces an ExportedProgram saved as a .pt2 file |

### 3.2 Fundamental principles

A plain PyTorch model is just Python code that runs eagerly. TorchScript records that code as a graph that does not depend on Python. The catch is how the graph is captured. Tracing only sees the path one example input took. Scripting reads the source code and so keeps control flow but it only understands a typed subset of Python.

![A plain PyTorch model covered earlier requiring a full Python runtime to run compared with TorchScript running independently no Python interpreter required](../images/torchscript/1785936327755-372663615.png)

*This comparison shows exactly what TorchScript solves: removing a real sometimes significant deployment constraint the need for Python itself.*

### 3.3 Important components

- torch.jit.trace for models whose forward has no data dependent if statements or loops.
- torch.jit.script for models with control flow that depends on input values.
- The saved .pt file holding both the graph and the weights.
- torch.jit.load in Python or torch::jit::load in C++ to run the saved file.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Put the trained model in eval mode.
> - Capture it with torch.jit.trace and an example input or with torch.jit.script.
> - Save the ScriptModule with .save.
> - Load it with torch.jit.load in Python or LibTorch in C++.
> - Compare its outputs with the original model before deploying.

### 4.2 Internal processing

During tracing PyTorch runs forward on the example input and records every tensor operation into a graph. Python values such as the result of if x.sum() > 0 are turned into constants so only the branch taken is kept. Tracing prints a TracerWarning when this happens. During scripting the TorchScript compiler parses the Python source of forward and builds a graph that includes if and loop nodes. Unsupported Python features raise a compile error instead.

![Taking a trained PyTorch model in Python converting it to TorchScript using tracing or scripting TorchScript capturing the model's computation as a portable graph model runs in C++ or other environments without Python installed](../images/torchscript/1785936329973-687838927.png)

*This flow is exactly the practical process behind converting a PyTorch model into portable TorchScript.*

### 4.3 Data flow

At run time the saved file is read by the TorchScript interpreter. Inputs flow through the recorded graph node by node using the same kernels eager PyTorch uses. The interpreter can apply graph optimisations such as fusing simple operations. In practice speed gains over eager mode are often small so benchmark instead of assuming a speedup.

![Why convert a model to TorchScript for deployment including running in production environments without a Python runtime often running faster through graph-level optimizations and providing a stable portable format across different systems](../images/torchscript/1785936332045-731906096.png)

*Recognizing these benefits together is exactly what a developer needs to see why TorchScript matters for genuinely diverse Python-independent deployment targets.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A trained model needing to run in a non-Python production environment gets converted to TorchScript via tracing or scripting. That portable file deploys to the target environment running independently and serving predictions without Python installed.

![A trained model needing to run in a non-Python production environment model converted to TorchScript via tracing or scripting portable TorchScript file deployed to the target environment model runs independently serving predictions without Python installed](../images/torchscript/1785936334187-149975082.png)

*This end-to-end view is exactly how TorchScript fits into a real deployment needing to run outside a Python environment.*

### 5.2 Component interaction

- The next lesson covers ONNX export an open format that lets a model run in ONNX Runtime and many other runtimes.
- This builds directly on loading models from the previous lesson.
- Serving models later in this module shows where a captured model is deployed.

### 5.3 Scalability considerations

A TorchScript model has no Python global interpreter lock in the way so a C++ server can run it from many threads at once. That was a key reason teams adopted it for high throughput services. Each loaded copy still uses its own memory so plan the number of copies per GPU carefully.

### 5.4 Where it fits in production

Existing deployments use TorchScript inside C++ services and inside NVIDIA Triton's PyTorch backend which loads TorchScript files. For new deployments the PyTorch team recommends torch.export with AOTInductor for servers and ExecuTorch for mobile and edge devices.

---

## 6. Examples

### 6.1 Beginner example

The first example traces a small model and saves it. It then loads the file without the class and confirms the outputs match. Recent PyTorch versions also print a FutureWarning saying torch.jit.trace is deprecated. The warning goes to stderr and is not shown in the output below.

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
    traced_model = torch.jit.trace(model, sample_input)
    traced_model.save("model_torchscript.pt")

    loaded = torch.jit.load("model_torchscript.pt")
    test_input = torch.rand(3, 4)
    with torch.inference_mode():
        same = torch.allclose(model(test_input), loaded(test_input))
    print("Saved model_torchscript.pt")
    print("Loaded type:", type(loaded).__name__)
    print("Matches the original:", same)
```

```text
Saved model_torchscript.pt
Loaded type: RecursiveScriptModule
Matches the original: True
```

### 6.2 Intermediate example

The second example shows the classic tracing bug. The model flips the sign of its output when the input sum is negative. Tracing with a positive example freezes the positive branch so the traced model gives the wrong sign for a negative input. Scripting keeps the if statement as you can see in the printed scripted.code.

```python
import torch
import torch.nn as nn


class SignFlip(nn.Module):
    def __init__(self):
        super().__init__()
        self.linear = nn.Linear(4, 1)

    def forward(self, x):
        if x.sum() > 0:
            return self.linear(x)
        return -self.linear(x)


torch.manual_seed(0)
model = SignFlip().eval()
traced = torch.jit.trace(model, torch.ones(1, 4))
scripted = torch.jit.script(model)

negative = -torch.ones(1, 4)
with torch.inference_mode():
    print("Original:", round(model(negative).item(), 4))
    print("Traced:  ", round(traced(negative).item(), 4))
    print("Scripted:", round(scripted(negative).item(), 4))
print(scripted.code)
```

```text
Original: -0.3224
Traced:   0.3224
Scripted: -0.3224
def forward(self,
    x: Tensor) -> Tensor:
  if bool(torch.gt(torch.sum(x), 0)):
    linear = self.linear
    _0 = (linear).forward(x, )
  else:
    linear0 = self.linear
    _0 = torch.neg((linear0).forward(x, ))
  return _0
```

The modern replacement is torch.export. It captures a full graph ahead of time and refuses to silently drop a branch. A data dependent if statement like the one above makes export fail with a clear error and you rewrite it with torch.cond or tensor operations. Here is a model without such branches exported with a dynamic batch size and saved as a .pt2 file.

```python
import torch
import torch.nn as nn


class SmallNet(nn.Module):
    def __init__(self):
        super().__init__()
        self.net = nn.Sequential(nn.Linear(4, 8), nn.ReLU(), nn.Linear(8, 1))

    def forward(self, x):
        return self.net(x)


torch.manual_seed(0)
model = SmallNet().eval()
example = (torch.rand(2, 4),)
batch = torch.export.Dim("batch")
exported = torch.export.export(model, example, dynamic_shapes={"x": {0: batch}})
torch.export.save(exported, "small_net.pt2")

restored = torch.export.load("small_net.pt2")
x = torch.rand(5, 4)
print("Works for batch of 5:", restored.module()(x).shape)
print("Matches the original:", torch.allclose(model(x), restored.module()(x)))
```

```text
Works for batch of 5: torch.Size([5, 1])
Matches the original: True
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team with a C++ ranking service loads a TorchScript file with LibTorch at startup and serves predictions from many threads. For their next model they move to torch.export with AOTInductor which compiles the exported graph into a package that a C++ runtime can load. Their mobile team uses ExecuTorch instead of the old PyTorch Mobile runtime.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete script that converts a model to TorchScript with tracing. It saves the file and then loads it back without the class to confirm the outputs match.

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
    traced_model = torch.jit.trace(model, sample_input)
    traced_model.save("model_torchscript.pt")

    loaded = torch.jit.load("model_torchscript.pt")
    test_input = torch.rand(3, 4)
    with torch.inference_mode():
        same = torch.allclose(model(test_input), loaded(test_input))
    print("Saved model_torchscript.pt")
    print("Loaded type:", type(loaded).__name__)
    print("Matches the original:", same)
```

```text
Saved model_torchscript.pt
Loaded type: RecursiveScriptModule
Matches the original: True
```

### 7.2 Code explanation

- model.eval() comes first so dropout and batch normalization are captured in inference mode.
- torch.jit.trace runs forward once on sample_input and records the operations that ran.
- traced_model.save writes the graph and the weights into one file.
- torch.jit.load returns a RecursiveScriptModule. The SimpleModel class is not needed to load it.
- torch.allclose compares outputs on new inputs which is the minimum check before deployment.

### 7.3 Best coding practices

- Use scripting or torch.export for any model with data dependent if statements or loops.
- Read every TracerWarning. Each one is a place where tracing may have frozen a value.
- Test the converted model on several inputs including different batch sizes and edge cases.
- Start new projects with torch.export because TorchScript is deprecated.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- torch.jit.trace torch.jit.script and torch.jit.load in PyTorch for TorchScript.
- LibTorch the C++ distribution of PyTorch which loads TorchScript files with torch::jit::load.
- torch.export which produces an ExportedProgram and is the recommended path for new work.
- ExecuTorch the PyTorch runtime for mobile and edge devices which replaces PyTorch Mobile.

### 8.2 Frameworks

NVIDIA Triton Inference Server has a PyTorch backend that serves TorchScript files directly. Older mobile apps used PyTorch Mobile which loaded TorchScript files but new mobile work uses ExecuTorch with models captured by torch.export.

### 8.3 Tools

AOTInductor compiles an exported program ahead of time into a shared library packaged as a .pt2 file that can be loaded from C++. ONNX export covered in the next lesson is the other common route when the target runtime is not PyTorch at all.

### 8.4 When to use each

Keep TorchScript for maintaining existing systems that already depend on it. Use torch.export with AOTInductor or ExecuTorch for new PyTorch native deployments. Use ONNX when the model must run in ONNX Runtime TensorRT or another non PyTorch runtime.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A saved TorchScript file runs without Python and without the original class code.
- C++ servers can run it from many threads without the Python global interpreter lock.
- Scripting keeps control flow so if statements and loops survive conversion.

### 9.2 Drawbacks

- TorchScript is deprecated and recent PyTorch versions warn when you use it.
- Tracing silently freezes data dependent branches into one path.
- Scripting only supports a typed subset of Python so many models need code changes.
- Speed gains over eager mode are often small.

### 9.3 Trade-offs

Tracing is easy and works with almost any code but can be silently wrong. Scripting is safer for control flow but harder to get compiling. torch.export is stricter than both and fails loudly instead of silently which is why it is the recommended path now.

### 9.4 Common mistakes

- Tracing a model with an if statement on tensor values and getting wrong results for other inputs.
- Tracing in train mode so dropout is captured and outputs become random.
- Ignoring TracerWarnings.
- Starting a brand new deployment on TorchScript without noticing the deprecation.

---

## 10. Best Practices

### 10.1 Industry standards

Teams validate every converted model against the original on a held out set of inputs before deploying it. New pipelines are built on torch.export and older TorchScript models are migrated as they are retrained.

### 10.2 Optimization techniques

Use scripting or torch.export whenever forward depends on input values. Wrap only the parts with control flow in a scripted submodule if the rest traces cleanly.

### 10.3 Performance recommendations

Benchmark the converted model against eager mode with the same batch sizes and hardware. If there is no gain choose the option that is simpler to maintain.

---

## 11. Real Company Usage

### 11.1 Meta and PyTorch

TorchScript was built by the PyTorch team at Meta to move research models into C++ production. The same team now recommends torch.export AOTInductor and ExecuTorch and marks TorchScript as deprecated in the documentation.

### 11.2 NVIDIA Triton Inference Server

Triton's PyTorch backend is built on LibTorch and serves models saved as TorchScript files. This is one of the most common places TorchScript still runs in production.

### 11.3 Detectron2

Meta's Detectron2 object detection library documents export to TorchScript through both tracing and scripting so its models can be deployed without Python.

### 11.4 Hugging Face Transformers

The Transformers documentation has a guide for exporting models to TorchScript with a torchscript=True config flag that makes models traceable.

### 11.5 PyTorch Mobile

PyTorch Mobile ran TorchScript models on Android and iOS. It has been replaced by ExecuTorch which loads programs captured with torch.export.

### 11.6 TorchServe

TorchServe accepted TorchScript files as one of its model formats. The project is no longer actively maintained which is another sign of the move away from TorchScript.

### 11.7 Production architecture

A typical older architecture traces or scripts the model in a Python build step then ships the .pt file to a LibTorch based C++ service or to Triton. A newer architecture exports with torch.export and compiles with AOTInductor or converts to ONNX in the same build step.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Convert a small model to TorchScript and prove when tracing is safe and when it is not.

### 12.2 Step-by-step implementation

1. Build and train a small model then set it to evaluation mode.
2. Trace it with a sample input save it and load it with torch.jit.load.
3. Compare predictions from the original and the loaded model on 100 random inputs with torch.allclose.
4. Add an if statement on tensor values and show that tracing breaks while scripting works.
5. Export the version without the if statement with torch.export and compare all three.

### 12.3 Production-ready approach

A production ready approach captures the model in a build step and runs an automated output comparison against the original. It records which capture method was used and fails the build if outputs differ beyond a small tolerance.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a traced model that silently follows one branch for every input. Another is a scripting compile error from Python features TorchScript does not support such as some dynamic attribute access or untyped containers.

### 13.2 Debugging techniques

Read every TracerWarning. Print scripted.code or traced.graph to see what was captured. If outputs differ feed the same inputs to both models and find the first input where they disagree.

### 13.3 Monitoring

Keep shadow checks in production that send a small sample of requests to both the new converted model and a reference model and compare outputs.

### 13.4 Logging

Log the PyTorch version used for conversion and the capture method. A TorchScript file loads best with a PyTorch or LibTorch version close to the one that created it.

### 13.5 Security

Treat a TorchScript file as code because it contains a program not only weights. Only load files you built or from sources you trust and check a checksum before deploying.

### 13.6 Cost optimization

Measure throughput per server before and after conversion. Only move to the converted format if it improves cost or removes a real constraint such as needing Python in a C++ service.

---

## 14. Summary

### 14.1 Key takeaways

- TorchScript captures a model as a graph that runs without Python or the original class.
- Tracing records one example run and scripting compiles the source code with its control flow.
- TorchScript is deprecated. torch.export with AOTInductor or ExecuTorch is the recommended path for new work.

### 14.2 Important points to remember

- Never trace a model whose forward branches on tensor values.
- Always compare a converted model with the original before deploying it.
- The next lesson covers ONNX export an open format that lets a model run in ONNX Runtime and many other runtimes.

### 14.3 Quick revision

TorchScript turns a PyTorch model into a saved program through tracing or scripting so it can run without Python. It is deprecated now and torch.export is the modern way to capture a model. The next lesson covers ONNX export an open format that lets a model run in ONNX Runtime and many other runtimes.

