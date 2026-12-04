# Safetensors

*AI Engineer › Hugging Face Ecosystem › Hugging Face Ecosystem* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/safetensors

Loading a model checkpoint covered earlier with AutoModel actually reads a file storing that model's weights. This lesson covers Safetensors the format Hugging Face uses to store those weights safely without any risk of hidden executable code.

![Model weights saved to a file Safetensors format storing them safely without any executable code inside a file that cannot run malicious code when loaded](../images/safetensors/1785946811761-237550707.png)

*This is exactly what Safetensors provides: a way to store model weights that cannot possibly contain hidden executable code.*

---

## 1. Introduction

### 1.1 What is it?

Safetensors is a file format and a small library from Hugging Face for storing tensors. A .safetensors file holds only three things: an 8 byte number that gives the size of the header then a JSON header that lists every tensor with its data type shape and byte position and finally one long block of raw tensor bytes. There is no place in this layout for code so opening the file can never run anything.

### 1.2 Why does it exist?

Older PyTorch checkpoints such as pytorch_model.bin or model.pt are saved with Python's pickle module. Pickle does not only store data. It stores instructions for rebuilding Python objects and those instructions can call any Python function while the file is being loaded. Anyone who uploads a checkpoint can therefore hide a command inside it that runs on your machine the moment you load it. Safetensors exists to remove that risk entirely by storing plain bytes plus a JSON description and nothing else.

PyTorch has also reduced the risk on its side. Since PyTorch 2.6 the default for torch.load is weights_only=True which refuses to rebuild arbitrary objects. That helps but it is a guard around a risky format. Safetensors is a format that never had the risk in the first place and it also brings faster loading.

### 1.3 Why should you learn it?

This connects directly to Model Loading and the Model Hub covered earlier. Every time you call from_pretrained you are reading a file someone else wrote. Understanding Safetensors explains why that file is now almost always a .safetensors file and why loading a model is a genuine security decision and not just a technical detail.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Opening a sealed inspected package feels safe but opening a package that could secretly contain anything at all is a real risk. Safetensors is the sealed inspected package for model weights guaranteed to contain only data never a hidden surprise.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A security team raised concerns about downloading model checkpoints from external sources worried about the older Pickle format's ability to run arbitrary code. Requiring the Safetensors format instead removed that specific risk since the format simply cannot contain executable code.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Model Loading covered earlier focused on how to load a checkpoint. Safetensors is needed to make that loading process genuinely safe especially when downloading a model from a source you do not fully control.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Safetensors format | A file format that stores only raw tensor bytes plus a JSON header and no executable code |
| Pickle format | Python's general object format used by older torch.save checkpoints which can run code while loading |
| Header | The JSON section at the start of the file listing each tensor's dtype shape and data_offsets |
| __metadata__ | An optional entry in the header holding string to string notes such as format or source |
| Zero-copy loading | Mapping the file into memory so tensor data is used in place instead of being copied again |
| Lazy loading | Reading only the tensors or slices you ask for instead of the whole file |
| Sharded checkpoint | A large model split into several files such as model-00001-of-00004.safetensors with an index JSON file |
| weights_only | A torch.load option that only allows tensors and simple types and is the default since PyTorch 2.6 |

### 3.2 Fundamental principles

The older pickle format stores a program that rebuilds Python objects so loading it means running that program. The Safetensors format stores numbers and a description of where each tensor lives. A loader only has to parse JSON check that every byte range is valid and copy or map bytes into tensors. Nothing in that process can execute code that came from the file.

![The older Pickle format as used by older PyTorch checkpoints being able to contain executable code compared with the Safetensors format storing only raw numbers with no executable code possible](../images/safetensors/1785946813786-574145504.png)

*This comparison shows exactly why Safetensors became the safer now-default choice over the older Pickle format.*

### 3.3 Important components

- The first 8 bytes are an unsigned 64 bit little endian integer that says how long the JSON header is.
- The JSON header maps each tensor name to its dtype such as F32 F16 or BF16 its shape and its data_offsets inside the byte buffer.
- An optional __metadata__ entry stores plain string notes such as the framework or where the weights came from.
- The byte buffer holds every tensor's raw values back to back so a loader can map the file into memory and read any tensor directly.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A trained model produces its final set of weights as a dictionary of named tensors.
> - save_file or save_pretrained writes the JSON header and then the raw bytes of every tensor.
> - Large models are split into shards with an index file that says which tensor lives in which shard.
> - Loading reads the header first and then maps only the bytes it needs into memory. No code from the file is ever run.

### 4.2 Internal processing

When you call load_file or safe_open the library reads the first 8 bytes to learn the header size. It then parses the JSON header and checks that every tensor's offsets fit inside the file and do not overlap. After that it memory maps the file and builds each tensor straight from its byte range. Because the header is read first you can ask for a single tensor or even a single slice of a tensor without reading the rest of the file.

![A trained model's weights saved to disk using the Safetensors format file containing only raw numeric data no executable code at all loading the file later being fast and provably safe](../images/safetensors/1785946815410-376642323.png)

*This flow is exactly the practical process behind saving and safely loading model weights with Safetensors.*

### 4.3 Data flow

The format matters for sharing models for three reasons. It removes the possibility of executable code. It usually loads faster than pickle because tensors are mapped from disk instead of being rebuilt object by object. It is also framework independent so the same file can be read from PyTorch NumPy JAX TensorFlow or Rust. That is why Transformers saves .safetensors files by default and why most popular models on the Hub now ship in this format.

![Why the Safetensors format matters for safely sharing models including no executable code possible removing a real security risk faster loading than the older Pickle-based format and now being the default format across the Model Hub covered earlier](../images/safetensors/1785946817070-748747146.png)

*Recognizing these benefits together is exactly why Safetensors replaced the older Pickle format as the standard for sharing model weights.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A developer downloads a model from the Model Hub covered earlier and gets weights stored as .safetensors shards with a model.safetensors.index.json file. from_pretrained reads the index and loads each shard. On a machine with several GPUs each process can read only the tensors it needs. The result is a model loaded quickly and safely into memory with no hidden code having run.

![A developer downloading a model from the Model Hub covered earlier weights stored in the Safetensors format not the older Pickle format file loaded quickly with no risk of executing hidden code a trustworthy ready-to-use model loaded safely into memory](../images/safetensors/1785946818685-49674133.png)

*This end-to-end view is exactly how Safetensors keeps the model downloading and loading process genuinely safe.*

### 5.2 Component interaction

- The next lesson covers Optimum the library dedicated to optimizing models for faster inference.
- This builds directly on Model Loading covered earlier and connects to Security covered in a later category.
- It also affects the Model Hub covered earlier that now defaults new uploads to the Safetensors format.

### 5.3 Scalability considerations

Zero-copy loading and lazy loading make Safetensors a good fit for very large models. A 70 billion parameter model is split into many shard files and each shard can be memory mapped. When a model is split across GPUs each worker reads only its own slices with get_slice instead of loading the full checkpoint and then throwing most of it away.

### 5.4 Where it fits in production

Production systems favour Safetensors checkpoints because they remove the pickle risk and start up faster. Inference servers such as vLLM and Text Generation Inference load .safetensors weights directly and many teams block pickle files from their model registries altogether.

---

## 6. Examples

### 6.1 Beginner example

Saving two small tensors with metadata and then reading the file header by hand. This shows that the file really is just a JSON description followed by bytes.

```python
import json
import struct

import torch
from safetensors import safe_open
from safetensors.torch import load_file, save_file

weights = {
    "layer1.weight": torch.arange(16, dtype=torch.float32).reshape(4, 4),
    "layer1.bias": torch.zeros(4, dtype=torch.float16),
}
save_file(weights, "tiny.safetensors", metadata={"format": "pt", "author": "axl-demo"})

with open("tiny.safetensors", "rb") as f:
    header_size = struct.unpack("<Q", f.read(8))[0]
    header = json.loads(f.read(header_size))

print("Header bytes:", header_size)
for name, info in header.items():
    print(name, info)

with safe_open("tiny.safetensors", framework="pt") as f:
    print("Keys:", list(f.keys()))
    print("Metadata:", f.metadata())
    row = f.get_slice("layer1.weight")[1:2]
    print("Only row 1:", row)

loaded = load_file("tiny.safetensors")
print("Same values:", torch.equal(loaded["layer1.weight"], weights["layer1.weight"]))
```

Output:

```text
Header bytes: 192
__metadata__ {'author': 'axl-demo', 'format': 'pt'}
layer1.weight {'dtype': 'F32', 'shape': [4, 4], 'data_offsets': [0, 64]}
layer1.bias {'dtype': 'F16', 'shape': [4], 'data_offsets': [64, 72]}
Keys: ['layer1.bias', 'layer1.weight']
Metadata: {'format': 'pt', 'author': 'axl-demo'}
Only row 1: tensor([[4., 5., 6., 7.]])
Same values: True
```

The 4 by 4 float32 weight takes 64 bytes and the four float16 bias values take 8 bytes which is exactly what data_offsets shows. get_slice read one row without loading the whole tensor.

### 6.2 Intermediate example

Seeing why pickle is risky. The class below tells pickle to call print while loading. A real attacker would call something far worse. Note how plain pickle.load runs it while torch.load with its safe default refuses the file.

```python
import pickle

import torch


class Surprise:
    def __reduce__(self):
        return (print, ("This line ran while the file was being loaded",))


with open("model.pkl", "wb") as f:
    pickle.dump({"weights": [0.1, 0.2], "extra": Surprise()}, f)

with open("model.pkl", "rb") as f:
    data = pickle.load(f)

torch.save({"weights": torch.ones(2), "extra": Surprise()}, "model.pt")
try:
    torch.load("model.pt")
except Exception as e:
    print("torch.load refused:", type(e).__name__)
```

Output:

```text
This line ran while the file was being loaded
torch.load refused: UnpicklingError
```

Never run this kind of test on a file you did not create yourself. The point is that the risk lives in the format. Safetensors has no equivalent of __reduce__ so the same trick cannot exist there.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company's security review flags any model checkpoint not stored in the Safetensors format requiring every deployed model to use this safer format before it can go live in production.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that converts an older pickle checkpoint to Safetensors safely. It loads the old file with weights_only=True then saves contiguous tensors with metadata and finally checks that every tensor and the model's output match after the round trip.

```python
import os

import torch
from safetensors.torch import load_file, save_file


def convert_checkpoint(pt_path, st_path):
    state_dict = torch.load(pt_path, map_location="cpu", weights_only=True)
    clean = {name: t.contiguous() for name, t in state_dict.items()}
    save_file(clean, st_path, metadata={"source": os.path.basename(pt_path)})
    reloaded = load_file(st_path)
    for name, tensor in clean.items():
        if not torch.equal(tensor, reloaded[name]):
            raise ValueError(f"Mismatch in {name}")
    return len(reloaded)


if __name__ == "__main__":
    torch.manual_seed(0)
    model = torch.nn.Sequential(torch.nn.Linear(8, 4), torch.nn.ReLU(), torch.nn.Linear(4, 2))
    torch.save(model.state_dict(), "classifier.pt")

    count = convert_checkpoint("classifier.pt", "classifier.safetensors")
    print("Tensors converted:", count)

    fresh = torch.nn.Sequential(torch.nn.Linear(8, 4), torch.nn.ReLU(), torch.nn.Linear(4, 2))
    fresh.load_state_dict(load_file("classifier.safetensors"))
    x = torch.randn(1, 8)
    print("Same output:", torch.allclose(model(x), fresh(x)))
    print("Keys:", list(load_file("classifier.safetensors").keys()))
```

Output:

```text
Tensors converted: 4
Same output: True
Keys: ['0.bias', '0.weight', '2.bias', '2.weight']
```

### 7.2 Code explanation

- torch.load with weights_only=True only accepts tensors and simple containers so a malicious old checkpoint is refused instead of executed.
- contiguous() matters because save_file refuses tensors that are views with gaps in memory.
- The metadata argument stores plain strings in the header which is a handy place to record the source file.
- The verification loop compares every tensor after reloading so a broken or partial conversion is caught before deployment.
- load_state_dict proves the new file plugs straight back into the same model class.

### 7.3 Best coding practices

- Prefer Safetensors over pickle for any new checkpoint you save. With Transformers save_pretrained already does this by default.
- Convert older pickle checkpoints to Safetensors before deploying them and only load the old file with weights_only=True.
- Use save_model and load_model from safetensors.torch for models with tied weights instead of save_file on the state dict.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Transformers covered earlier writes model.safetensors from save_pretrained by default and reads it first in from_pretrained.
- Diffusers PEFT and timm also save and load .safetensors files for pipelines adapters and vision models.
- Inference servers such as vLLM and Text Generation Inference load .safetensors weights directly.
- Tools that convert models for local use such as the llama.cpp conversion scripts read .safetensors checkpoints as input.

### 8.2 Frameworks

Safetensors has loaders for PyTorch NumPy TensorFlow JAX through Flax PaddlePaddle and Rust because the format itself only stores raw bytes and a JSON description. A file saved from one framework can be opened from another.

### 8.3 Tools

Hugging Face runs a conversion Space that opens a pull request adding .safetensors files to a model repository that only has pickle weights. On the Hub the model page also reads the Safetensors header to show the parameter count and tensor types without downloading the weights.

### 8.4 When to use each

Use save_file and load_file for a plain dictionary of tensors. Use save_model and load_model for an nn.Module with shared or tied weights. Use safe_open with get_slice when you only need part of a large checkpoint.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- No executable code is possible so loading an untrusted file cannot run an attacker's command.
- Loading is usually faster than pickle because tensors are memory mapped instead of rebuilt object by object.
- Lazy loading lets a process read only the tensors or slices it needs.
- The format is simple and framework independent and it has been through an external security audit.

### 9.2 Drawbacks

- It stores only tensors and string metadata. Optimizer state objects or custom Python classes need a separate file such as JSON.
- Tensors that share memory such as tied embeddings need save_model or must be deduplicated first.
- Some very old checkpoints are still only available as pickle files and need a one time conversion.

### 9.3 Trade-offs

Safetensors gives up pickle's ability to store any Python object. In return you get guaranteed safety and generally faster loading. For model weights that is almost always the right trade.

### 9.4 Common mistakes

- Loading a pickle checkpoint from an unverified source with plain pickle.load or with weights_only=False.
- Assuming every checkpoint is already in Safetensors format without checking the file extension.
- Calling save_file on a model with tied weights and then being surprised by the shared memory error.
- Deleting the old checkpoint before verifying that every tensor survived the conversion.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice now defaults to Safetensors for any newly shared or deployed model checkpoint. Many model registries treat any pickle file as untrusted by default.

### 10.2 Optimization techniques

Rely on memory mapped loading and use safe_open with get_slice when a process needs only a part of a large checkpoint such as one shard of a tensor parallel model.

### 10.3 Performance recommendations

Convert any remaining pickle checkpoints to Safetensors and keep large models sharded so that downloads and loads can proceed file by file.

---

## 11. Real Company Usage

### 11.1 Hugging Face

Hugging Face created Safetensors and Transformers has saved model.safetensors by default since version 4.35 in 2023. The Hub reads the Safetensors header to show each model's parameter count and tensor types.

### 11.2 EleutherAI and Stability AI

In 2023 Hugging Face EleutherAI and Stability AI commissioned an external security audit of the Safetensors library from Trail of Bits. The audit found no critical flaws that could lead to code execution and the issues it did find were fixed.

### 11.3 Stable Diffusion tools

Image generation communities moved to .safetensors checkpoints for Stable Diffusion models and LoRA files after malicious pickle checkpoints became a real concern. Popular tools such as ComfyUI load the format directly.

### 11.4 Meta

Meta's Llama model repositories on the Hugging Face Hub ship their weights as sharded .safetensors files with an index file. This is the same layout described in section 5.

### 11.5 vLLM

The vLLM inference engine loads .safetensors weights directly and can use memory mapping to start serving large models quickly.

### 11.6 PyTorch

PyTorch made weights_only=True the default for torch.load in version 2.6. This shows how seriously the ecosystem treats the pickle risk that Safetensors avoids by design.

### 11.7 Production architecture

A typical production setup stores every deployed checkpoint as Safetensors in a model registry. A CI check rejects pickle files and the inference servers load the shards with memory mapping.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small checkpoint safety checker for a folder of model files.

### 12.2 Step-by-step implementation

1. List every file and flag .bin .pt .pth and .ckpt files as pickle based.
2. For each pickle file load it with torch.load(weights_only=True) and convert it with the convert_checkpoint function from section 7.
3. Verify every tensor after conversion and compare model outputs on a sample input.
4. Compare load time before and after with time.perf_counter.
5. Write a short report listing each file its format and whether it passed verification.

### 12.3 Production-ready approach

A production-ready approach runs this checker in CI so no pickle checkpoint reaches production. It stores the source of each converted file in the Safetensors __metadata__ field for later audits.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is the error that says some tensors share memory. It appears when save_file is given a state dict with tied weights such as an embedding shared with the output layer. Use save_model instead which keeps one copy on disk and restores the tie on load. Another is a non contiguous tensor error which contiguous() fixes.

```python
import torch
from safetensors.torch import load_model, save_file, save_model


class TinyLM(torch.nn.Module):
    def __init__(self):
        super().__init__()
        self.embed = torch.nn.Embedding(10, 4)
        self.head = torch.nn.Linear(4, 10, bias=False)
        self.head.weight = self.embed.weight


model = TinyLM()
try:
    save_file(model.state_dict(), "tied.safetensors")
except RuntimeError as e:
    print("save_file refused:", "share memory" in str(e))

save_model(model, "tied.safetensors")
fresh = TinyLM()
missing, unexpected = load_model(fresh, "tied.safetensors")
print("Missing:", missing, "Unexpected:", unexpected)
print("Still tied:", fresh.head.weight.data_ptr() == fresh.embed.weight.data_ptr())
```

Output:

```text
save_file refused: True
Missing: set() Unexpected: []
Still tied: True
```

### 13.2 Debugging techniques

When a loaded checkpoint seems incomplete compare its tensor keys and shapes against the original before conversion. You can read the header with safe_open and list keys without loading any weights.

### 13.3 Monitoring

Monitor checkpoint load times. A slower than expected load can mean the files are being read over a slow network disk or that memory mapping is not being used.

### 13.4 Logging

Log the checkpoint format used for every deployed model supporting an audit of which files still need conversion.

### 13.5 Security

Treat any checkpoint still in pickle format as untrusted until it is converted. If you must open one use torch.load with weights_only=True and never weights_only=False on a file from an unknown source.

### 13.6 Cost optimization

Faster Safetensors loading reduces compute time spent on model startup especially for large models loaded frequently.

---

## 14. Summary

### 14.1 Key takeaways

- Safetensors stores model weights as a JSON header plus raw bytes with no possibility of executable code.
- It usually loads faster than pickle thanks to memory mapping and it supports lazy loading of single tensors.
- Transformers saves it by default and most popular models on the Hub now ship in this format.

### 14.2 Important points to remember

- Prefer Safetensors for any new checkpoint you save or download.
- Convert older pickle checkpoints with weights_only=True and verify every tensor before trusting the new file.
- Use save_model for models with tied weights.
- The next lesson covers Optimum the library for optimising models for faster inference on specific hardware.

### 14.3 Quick revision

Safetensors stores model weights as pure numeric data with no possibility of hidden executable code loading faster and more safely than the older Pickle format. The next lesson covers Optimum the library dedicated to optimizing models for faster inference.

