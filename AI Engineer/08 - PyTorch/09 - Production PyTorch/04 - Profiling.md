# Profiling

*AI Engineer › PyTorch › Production PyTorch* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/profiling

The previous lesson covered knowledge distillation which shrinks a model through training. This lesson covers profiling. Profiling measures where a model actually spends its time and memory so you work from evidence instead of guesses.

![A model that feels slow no clear reason why profiling measuring exactly where time and memory are being spent resulting in precise evidence-based understanding of the real bottleneck](../images/profiling/1785936817158-370672986.png)

*This is exactly what profiling does: replacing a vague feeling that something is slow with precise concrete evidence of exactly where the time is going.*

---

## 1. Introduction

### 1.1 What is it?

Profiling attaches a measurement tool to a training or inference run. The tool records how much time and memory each operation uses. In PyTorch the main tool is torch.profiler. It can record CPU work and GPU kernels and memory allocations and the shapes of the tensors involved.

### 1.2 Why does it exist?

Profiling exists because guessing at a performance problem is slow and often wrong. Without real measurement a developer might optimize a part of the model that was never actually the bottleneck.

### 1.3 Why should you learn it?

This builds on knowledge distillation and quantization and pruning covered earlier in this module. Those are ways to make a model faster. Profiling tells you whether the model is even the slow part and which layer to attack first. Interviewers for ML engineering roles often ask how you would find out why training or inference is slow. Profiling is the answer they expect.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A mechanic diagnosing a car's problem with an actual diagnostic tool rather than guessing at the cause finds and fixes the real issue far faster. Profiling gives a slow model that same precise evidence-based diagnosis.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team assumed their model's slow inference was caused by the neural network itself and spent weeks optimizing model architecture with little improvement. Profiling revealed the real bottleneck was actually slow data loading not the model at all and fixing that instead solved the performance problem in a single afternoon.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Knowledge distillation quantization and pruning all covered earlier in this module are techniques for making a model faster. Profiling is what tells you whether the model itself is even the actual bottleneck worth optimizing in the first place.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Profiler | A tool that measures how time and memory are used during execution |
| Bottleneck | The operation or step that takes the largest share of total time |
| Trace | A recorded timeline of every operation the profiler captured |
| Self time | Time spent inside an operation itself excluding the operations it calls |
| Total time | Time spent inside an operation including everything it calls |
| Warm up | Running the code a few times before measuring so one time setup costs do not distort the results |

### 3.2 Fundamental principles

Guessing at a performance problem is slow and often wrong. Profiling instead measures exactly where time and memory actually go directly.

Read the profiler table carefully. aten::linear shows a large total time because it calls aten::addmm which does the actual matrix multiply. Sort by self time to see which low level operation really does the work. Sort by total time to see which high level step is expensive overall.

![Guessing at a performance problem being slow and often wrong compared with profiling measuring exactly where time and memory actually go directly](../images/profiling/1785936819117-6272230.png)

*This comparison shows exactly why profiling matters: replacing an unreliable guess with real concrete measurement.*

### 3.3 Important components

- The profiler the tool actively recording time and memory usage during execution.
- The trace the detailed recorded breakdown of every measured operation.
- The bottleneck the specific operation the profiler reveals as consuming the most time.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Wrap a training or inference run in a profiler.
> - The profiler records time and memory spent in every operation.
> - Results reveal which specific operations dominate total time.
> - Optimization effort is focused precisely on the real bottleneck.

### 4.2 Internal processing

You wrap a run in a profiler it records time and memory per operation the results reveal which operations dominate and optimization effort then focuses precisely on the real bottleneck.

![Wrapping a training or inference run in a profiler profiler recording time and memory spent in every operation results revealing which specific operations dominate total time optimization effort focused precisely on the real bottleneck](../images/profiling/1785936820714-580895638.png)

*This flow is exactly the practical process behind profiling a model to find its real performance bottleneck.*

### 4.3 Data flow

There are three reasons to profile instead of guessing. It shows the actual bottleneck and not an assumed one. It stops you wasting effort on a part that was never slow. It gives numbers you can compare before and after every change.

One trap applies to GPUs. CUDA operations run asynchronously so the Python line returns before the GPU has finished. Timing GPU code with time.time() alone gives wrong numbers. Either call torch.cuda.synchronize() before reading the clock or use torch.profiler with ProfilerActivity.CUDA which records the real kernel times.

![Why profile a model instead of guessing at performance issues including revealing the actual bottleneck not an assumed one preventing wasted effort optimizing a part that was never slow and giving concrete measurable evidence for every optimization decision](../images/profiling/1785936822326-682592777.png)

*Recognizing these benefits together is exactly what a developer needs to see why profiling always comes before any real optimization effort.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A training or inference pipeline feeling slower than expected has a profiler attached recording time and memory across every operation. A detailed breakdown reveals exactly which operations dominate runtime letting targeted optimization be applied precisely where it genuinely matters.

![A training or inference pipeline feeling slower than expected profiler attached recording time and memory across every operation detailed breakdown reveals exactly which operations dominate runtime targeted optimization applied precisely where it genuinely matters](../images/profiling/1785936823933-229114056.png)

*This end-to-end view is exactly how profiling fits into a real performance investigation from a vague slow feeling to a precise targeted fix.*

### 5.2 Component interaction

- The next lesson covers performance optimization applying targeted fixes based on what profiling reveals.
- This builds on knowledge distillation quantization and pruning all covered earlier in this module.
- It also connects to batch processing covered in the Data Loading module that profiling often reveals as a genuine bottleneck when data loading is slower than model computation.

### 5.3 Scalability considerations

Profiling adds overhead so it is usually run on a short representative slice of training or inference and not left on in production. For training torch.profiler.schedule lets you skip a few warm up steps and then record only a handful of steps.

### 5.4 Where it fits in production

Production teams profile a model before any significant optimization effort ensuring time and resources go toward fixing the genuine measured bottleneck.

---

## 6. Examples

### 6.1 Beginner example

Profiling a training step with record_function labels so the forward pass and backward pass and optimizer step show up as named blocks. The trace can be opened in Perfetto for a visual timeline.

```python
import torch
import torch.nn as nn
from torch.profiler import profile, record_function, ProfilerActivity

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(256, 1024), nn.ReLU(), nn.Linear(1024, 10))
opt = torch.optim.SGD(model.parameters(), lr=0.01)
loss_fn = nn.CrossEntropyLoss()
x = torch.randn(128, 256)
y = torch.randint(0, 10, (128,))


def train_step():
    with record_function("forward"):
        loss = loss_fn(model(x), y)
    with record_function("backward"):
        opt.zero_grad()
        loss.backward()
    with record_function("optimizer_step"):
        opt.step()


train_step()

with profile(activities=[ProfilerActivity.CPU]) as prof:
    for _ in range(5):
        train_step()

labels = {"forward", "backward", "optimizer_step"}
rows = [e for e in prof.key_averages() if e.key in labels]
for e in sorted(rows, key=lambda e: e.cpu_time_total, reverse=True):
    print(f"{e.key:<15} {e.cpu_time_total / 1000:.2f} ms over {e.count} calls")

prof.export_chrome_trace("train_trace.json")
print("Trace saved. Open it in https://ui.perfetto.dev to see the timeline.")

# Example output (times vary by machine):
# forward         4.05 ms over 5 calls
# backward        3.68 ms over 5 calls
# optimizer_step  0.93 ms over 5 calls
# Trace saved. Open it in https://ui.perfetto.dev to see the timeline.
```

### 6.2 Intermediate example

Measuring how much of an epoch is spent waiting for data versus running the model. The dataset here sleeps for 2 ms per item to imitate slow image decoding. The answer tells you whether to fix the data pipeline or the model.

```python
import time

import torch
import torch.nn as nn
from torch.utils.data import DataLoader, Dataset


class SlowDataset(Dataset):
    def __len__(self):
        return 256

    def __getitem__(self, i):
        time.sleep(0.002)
        return torch.randn(64), torch.randint(0, 10, ()).item()


model = nn.Sequential(nn.Linear(64, 128), nn.ReLU(), nn.Linear(128, 10))
opt = torch.optim.SGD(model.parameters(), lr=0.01)
loss_fn = nn.CrossEntropyLoss()
loader = DataLoader(SlowDataset(), batch_size=32)

data_time = 0.0
compute_time = 0.0
end = time.perf_counter()
for xb, yb in loader:
    start = time.perf_counter()
    data_time += start - end
    loss = loss_fn(model(xb), yb)
    opt.zero_grad()
    loss.backward()
    opt.step()
    end = time.perf_counter()
    compute_time += end - start

share = data_time / (data_time + compute_time)
print(f"Waiting for data: {share:.0%} of the epoch")
print("Bottleneck:", "data loading" if share > 0.5 else "model compute")

# Example output (the exact share varies):
# Waiting for data: 96% of the epoch
# Bottleneck: data loading
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team profiling their inference pipeline discovers that data preprocessing not the model itself consumes seventy percent of total request time redirecting their optimization effort toward preprocessing instead of the model architecture.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a basic profile of a model's forward pass. It runs one warm up pass first and then records CPU time and memory for the second pass.

```python
import torch
import torch.nn as nn
from torch.profiler import profile, ProfilerActivity


def profile_model(model, sample_input):
    model.eval()
    with torch.inference_mode():
        model(sample_input)
        with profile(activities=[ProfilerActivity.CPU], record_shapes=True, profile_memory=True) as prof:
            model(sample_input)
    return prof


if __name__ == "__main__":
    model = nn.Sequential(
        nn.Linear(64, 128),
        nn.ReLU(),
        nn.Linear(128, 10),
    )
    sample_input = torch.rand(32, 64)

    prof = profile_model(model, sample_input)
    print(prof.key_averages().table(sort_by="cpu_time_total", row_limit=5))
```

The table lists operations such as aten::linear and aten::addmm and aten::relu with columns for self CPU time and total CPU time and memory and number of calls. The exact times change from run to run and machine to machine.

### 7.2 Code explanation

- profile wraps the code and records timing for every operation that runs inside it.
- The warm up call before profiling stops one time setup costs from showing up in the results.
- record_shapes=True stores the input shapes so you can see which layer sizes are slow. profile_memory=True adds the memory columns.
- key_averages() groups the events by operation and table() prints them sorted by the column you choose.

### 7.3 Best coding practices

- Profile a realistic workload with real batch sizes and not a tiny toy input.
- Always do a few warm up steps before you start recording.
- Profile before any optimization change and again afterwards to confirm it helped.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- torch.profiler is built into PyTorch and records CPU and CUDA activity and memory.
- prof.export_chrome_trace() writes a trace that you can open in Perfetto or chrome://tracing. The older TensorBoard profiler plugin is deprecated so Perfetto is now the usual viewer.

### 8.2 Frameworks

Holistic Trace Analysis from Meta is an open source library that reads PyTorch profiler traces from many GPUs and summarises things like idle time and communication overlap.

### 8.3 Tools

NVIDIA Nsight Systems shows the whole timeline of CPU threads and GPU kernels and memory copies. It reveals hardware level problems that torch.profiler alone may not explain. Python level tools such as cProfile and py-spy help when the slow part is plain Python code like preprocessing.

### 8.4 When to use each

Start with simple timers to see if data loading or compute dominates. Use torch.profiler to find the slow operations inside the model. Reach for Nsight Systems when you need to understand GPU kernel level behaviour.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Profiling reveals the actual bottleneck not an assumed one based on guesswork.
- It prevents wasted effort optimizing a part of the pipeline that was never genuinely slow.

### 9.2 Drawbacks

- Profiling itself adds some overhead so results should be interpreted with that in mind.
- Interpreting a detailed profiler trace correctly takes some practice and familiarity with the tool.

### 9.3 Trade-offs

Profiling trades a small amount of upfront measurement time for dramatically more effective targeted optimization effort afterward.

### 9.4 Common mistakes

- Skipping profiling and optimizing based on an assumption that turns out to be wrong.
- Profiling an unrealistic tiny workload that does not show the bottleneck present at real scale.
- Measuring GPU time without synchronizing so the numbers only show how long it took to queue the work.
- Including the first warm up iteration in the measurement.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice always profiles before optimizing using a realistic workload representative of actual production conditions.

### 10.2 Optimization techniques

Profile both before and after an optimization change confirming the change genuinely improved the measured bottleneck.

### 10.3 Performance recommendations

Focus optimization effort specifically on the top few operations a profiler reveals as consuming the most time rather than spreading effort thinly.

---

## 11. Real Company Usage

### 11.1 Meta

Meta develops the PyTorch profiler and open sourced Holistic Trace Analysis which it built to analyse performance of large training jobs across many GPUs.

### 11.2 Microsoft

Microsoft worked with the PyTorch team on the PyTorch profiler and the TensorBoard profiler plugin that was announced in 2021. That plugin is now deprecated in favour of trace viewers like Perfetto.

### 11.3 Google

Google built the Perfetto trace viewer used for Android and Chrome performance work. It is now a common way to open PyTorch profiler traces.

### 11.4 NVIDIA

NVIDIA provides Nsight Systems and Nsight Compute which teams across the industry use to profile deep learning workloads down to individual GPU kernels.

### 11.5 Hugging Face

Hugging Face documentation and blog posts regularly use torch.profiler and memory benchmarks to explain where speedups in its libraries come from.

### 11.6 Amazon

Amazon SageMaker offers a profiler feature that collects system and framework metrics from training jobs and flags issues such as low GPU utilisation.

### 11.7 Production architecture

A typical production architecture profiles a model pipeline regularly especially before major optimization efforts ensuring resources target the genuine bottleneck.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Profile a small model's forward pass and identify which operation consumes the most time.

### 12.2 Step-by-step implementation

1. Build a small model with a few layers of different types.
2. Wrap a forward pass through the model in a PyTorch profiler.
3. Review the resulting table identifying the operation consuming the most time.
4. Discuss what optimization approach you would try first based on that result.

### 12.3 Production-ready approach

A production-ready approach profiles with a realistic workload profiles before and after any optimization change and focuses effort on the genuine top bottleneck.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is timing GPU code without torch.cuda.synchronize(). The result looks extremely fast because only the time to launch the kernels is measured.

### 13.2 Debugging techniques

When a performance optimization effort shows little improvement profile again to confirm you are genuinely targeting the real bottleneck.

### 13.3 Monitoring

Monitor key performance metrics over time periodically re-profiling to catch a new bottleneck that may have emerged as the system evolved.

### 13.4 Logging

Log profiler results from significant investigations supporting later reference and comparison as the model or pipeline changes.

### 13.5 Security

Ensure profiling data that can reveal architectural details is handled with appropriate access controls if the model is sensitive.

### 13.6 Cost optimization

Profiling directs optimization effort precisely where it matters avoiding the wasted engineering cost of fixing a part of the system that was never actually slow.

---

## 14. Summary

### 14.1 Key takeaways

- Profiling measures exactly where time and memory are spent during training or inference.
- It reveals the actual bottleneck preventing wasted effort on an assumed one.
- Always profile before and after an optimization change to confirm real improvement.

### 14.2 Important points to remember

- Profile with a realistic representative workload.
- Always confirm an optimization genuinely helped by profiling again afterward.
- The next lesson covers performance optimization applying targeted fixes based on what profiling reveals.

### 14.3 Quick revision

Profiling measures exactly where a model spends its time and memory replacing guesswork with real precise evidence of the genuine bottleneck. The next lesson covers performance optimization applying targeted fixes based on what profiling reveals.

