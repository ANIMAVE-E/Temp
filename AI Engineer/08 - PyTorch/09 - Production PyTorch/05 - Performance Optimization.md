# Performance Optimization

*AI Engineer › PyTorch › Production PyTorch* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/performance-optimization

The previous lesson covered profiling which shows where time and memory actually go. This final lesson of the Production PyTorch module covers performance optimization. You will pick a fix that matches the measured bottleneck apply it and prove with a fair benchmark that it helped without changing the model's results.

![A bottleneck identified precisely by profiling performance optimization applying a targeted fix directly to that bottleneck resulting in measurably faster more efficient model pipeline](../images/performance-optimization/1785936913818-924146765.png)

*This is exactly what performance optimization does: taking the precise bottleneck profiling revealed and applying a fix targeted directly at it.*

---

## 1. Introduction

### 1.1 What is it?

Performance optimization is a loop. Measure a baseline. Find the bottleneck with the profiler. Apply one fix that targets that bottleneck. Measure again with the same benchmark and check that the outputs are still correct. Keep the change only if both checks pass and then look for the next bottleneck.

### 1.2 Why does it exist?

Profiling only tells you where the problem is. Different bottlenecks need very different fixes. A slow data pipeline is not helped by a faster model and a GPU bound model is not helped by more data loader workers. A separate disciplined step is needed to choose the right fix and to prove it worked.

### 1.3 Why should you learn it?

This lesson pulls the whole module together. Quantization pruning and knowledge distillation from earlier lessons become tools in a toolbox along with batching inference_mode torch.compile mixed precision and better data loading. Knowing which tool fits which bottleneck is what makes training runs cheaper and APIs faster.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A doctor treats the condition the test results show instead of trying every medicine at once. Performance work is the same. The profiler is the test and the fix must match what it found.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's GPU sat idle 60 percent of the time during training. They first tried mixed precision and nothing changed. The profiler showed the time was spent decoding JPEG images in the DataLoader. Raising num_workers and enabling pin_memory kept the GPU busy and cut the epoch time. Mixed precision only helped after that because only then was the GPU the bottleneck.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Profiling from the previous lesson gives you the diagnosis. This lesson turns it into a measured improvement and shows how to avoid fixes that look fast in a quick test but change results or slow down real traffic.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Baseline | The measured speed and memory before any change using a fixed benchmark |
| Bottleneck | The single slowest stage such as data loading CPU preprocessing GPU compute or memory transfer |
| Warm up | Running a few iterations before timing so one time costs such as compilation and memory allocation are not measured |
| Latency and throughput | Latency is time for one request. Throughput is requests or samples processed per second |
| Regression | A change that makes speed memory or accuracy worse |
| torch.compile | A PyTorch 2 feature that compiles a model into optimised kernels. The first call is slow because it compiles |

### 3.2 Fundamental principles

Change one thing at a time and measure it with the same benchmark. Untargeted tuning spreads effort thin and you cannot tell which change helped. Also check correctness after every change because a faster model that gives different answers is a bug not an optimization.

![Broad untargeted tuning spreading effort thin with uncertain results compared with targeted performance optimization focusing effort precisely on the real bottleneck](../images/performance-optimization/1785936915966-888691141.png)

*This comparison shows exactly why a systematic evidence-driven approach beats broad unfocused tuning.*

### 3.3 Important components

- A fixed benchmark with warm up repeated runs and the same input sizes as production.
- The profiler result that names the bottleneck.
- One targeted fix chosen from the table in section 8.4.
- A correctness check such as torch.allclose or a validation accuracy comparison.
- A record of the before and after numbers.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Measure a baseline with warm up and repeated runs.
> - Profile and name the bottleneck.
> - Apply one fix that targets it.
> - Measure again with the same benchmark and check outputs still match.
> - Keep or revert the change then profile again for the next bottleneck.

### 4.2 Internal processing

Timing PyTorch code fairly needs care. GPU work is asynchronous so a Python timer can stop before the GPU finishes unless you call torch.cuda.synchronize(). torch.utils.benchmark.Timer handles synchronization warm up and repeated runs for you. The first call to torch.compile or to a cuDNN kernel is much slower than later calls so always discard warm up iterations.

![Starting from a bottleneck identified through profiling choosing an optimization technique matched to that specific bottleneck applying the fix and measuring its real impact directly confirming the bottleneck genuinely improved before moving on](../images/performance-optimization/1785936917556-408195186.png)

*This flow is exactly the practical process behind a systematic evidence-driven performance optimization effort.*

### 4.3 Data flow

Most fixes fall into a few groups. Input pipeline fixes such as more DataLoader workers pin_memory and vectorized preprocessing feed the GPU faster. Compute fixes such as batching mixed precision and torch.compile make each step cheaper. Model size fixes such as quantization pruning and distillation shrink the work itself. Overhead fixes such as inference_mode and zero_grad(set_to_none=True) remove bookkeeping.

![Why approach performance optimization systematically instead of ad hoc including every change being backed by real measured evidence avoiding wasting effort on a change that does not genuinely help and compounding into meaningful reliable speedups over time](../images/performance-optimization/1785936919544-809394988.png)

*Recognizing these benefits together is exactly what a developer needs to see why systematic profiling-driven optimization beats guesswork every time.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A production pipeline needing faster more efficient execution has its bottleneck identified through profiling and matched to a specific technique. The optimization applies and measures against the original baseline leaving the pipeline running measurably faster ready for the next bottleneck.

![A production pipeline needing faster more efficient execution bottleneck identified through profiling matched to a specific technique optimization applied and measured against the original baseline pipeline runs measurably faster ready for the next bottleneck](../images/performance-optimization/1785936921371-817664082.png)

*This end-to-end view is exactly how performance optimization fits into a real ongoing effort to keep a production pipeline efficient.*

### 5.2 Component interaction

- The next module covers the PyTorch ecosystem starting with TorchVision for computer vision.
- This closes the Production PyTorch module and uses profiling from the previous lesson plus knowledge distillation and model compression from earlier in the module.
- It also connects to mixed precision training and distributed training from the Model Optimization module which are common fixes for compute bound training.

### 5.3 Scalability considerations

Fixing one bottleneck usually reveals the next one. After data loading is fixed the GPU becomes the limit. After compute is cheaper memory transfer may dominate. At larger scale communication between GPUs in distributed training often becomes the bottleneck so the loop never really ends.

### 5.4 Where it fits in production

Teams keep a benchmark suite in CI that runs on fixed hardware and fails a pull request if latency or memory gets worse by more than a set threshold. Production dashboards then track p50 and p99 latency GPU utilisation and cost per 1000 predictions.

---

## 6. Examples

### 6.1 Beginner example

The first example fixes a CPU preprocessing bottleneck. A Python loop normalises each row one value at a time. Replacing it with vectorized tensor operations does the same maths in optimised C++ code. The millisecond numbers come from one run on a laptop CPU and will differ on your machine. The True or False lines are what you should check.

```python
import time
import torch


def normalize_loop(rows):
    out = []
    for row in rows:
        mean = sum(row) / len(row)
        std = (sum((v - mean) ** 2 for v in row) / len(row)) ** 0.5
        out.append([(v - mean) / std for v in row])
    return torch.tensor(out)


def normalize_vectorized(x):
    return (x - x.mean(dim=1, keepdim=True)) / x.std(dim=1, correction=0, keepdim=True)


if __name__ == "__main__":
    torch.manual_seed(0)
    data = torch.rand(2000, 64)
    rows = data.tolist()

    start = time.perf_counter()
    slow = normalize_loop(rows)
    loop_s = time.perf_counter() - start

    start = time.perf_counter()
    fast = normalize_vectorized(data)
    vec_s = time.perf_counter() - start

    print(f"Python loop: {loop_s * 1000:.1f} ms")
    print(f"Vectorized:  {vec_s * 1000:.1f} ms")
    print("Same result:", torch.allclose(slow, fast, atol=1e-5))
    print("At least 5x faster:", loop_s / vec_s >= 5)
```

```text
Python loop: 16.5 ms
Vectorized:  0.8 ms
Same result: True
At least 5x faster: True
```

If the slow step lives inside a Dataset the other standard fix is DataLoader(num_workers=4 pin_memory=True persistent_workers=True). Workers prepare batches in parallel processes. On macOS and Windows each worker starts a new Python process so start up can take several seconds. persistent_workers=True keeps them alive between epochs so you only pay that cost once.

### 6.2 Intermediate example

The second example shows the usual compute fixes in a training step. It picks the device at run time and uses torch.autocast for mixed precision. float16 is used with GradScaler on CUDA and bfloat16 is used on CPU where no scaler is needed. It also uses torch.compile zero_grad(set_to_none=True) and pinned memory with non_blocking copies on GPU.

```python
import torch
import torch.nn as nn

device = "cuda" if torch.cuda.is_available() else "cpu"
amp_dtype = torch.float16 if device == "cuda" else torch.bfloat16
torch.backends.cudnn.benchmark = True

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(128, 256), nn.ReLU(), nn.Linear(256, 2)).to(device)
model = torch.compile(model)
optimizer = torch.optim.AdamW(model.parameters(), lr=1e-3)
scaler = torch.amp.GradScaler(device, enabled=(amp_dtype == torch.float16))
loss_fn = nn.CrossEntropyLoss()

x = torch.randn(512, 128)
y = (x[:, 0] > 0).long()
if device == "cuda":
    x, y = x.pin_memory(), y.pin_memory()

losses = []
for step in range(30):
    xb = x.to(device, non_blocking=True)
    yb = y.to(device, non_blocking=True)
    optimizer.zero_grad(set_to_none=True)
    with torch.autocast(device_type=device, dtype=amp_dtype):
        loss = loss_fn(model(xb), yb)
    scaler.scale(loss).backward()
    scaler.step(optimizer)
    scaler.update()
    losses.append(loss.item())

print("Device:", device)
print("Loss went down:", losses[-1] < losses[0])
```

```text
Device: cpu
Loss went down: True
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team's profiler shows that tokenisation in Python takes most of an API's latency. They switch to a batched fast tokenizer and group requests into small batches. They confirm with the same benchmark that p99 latency dropped and that predictions on a stored test set are unchanged.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete benchmark of a common inference fix. The baseline runs 64 requests one at a time with autograd tracking on. The optimized version runs them as one batch inside torch.inference_mode. The script checks that both give the same predictions before comparing speed. The millisecond numbers come from one run on a laptop CPU and will differ on your machine. The True or False lines are what you should check.

```python
import torch
import torch.nn as nn
from torch.utils import benchmark


def measure_ms(fn):
    for _ in range(5):
        fn()
    timer = benchmark.Timer(stmt="fn()", globals={"fn": fn})
    return timer.blocked_autorange(min_run_time=0.5).median * 1000


if __name__ == "__main__":
    torch.manual_seed(0)
    model = nn.Sequential(nn.Linear(256, 512), nn.ReLU(), nn.Linear(512, 10)).eval()
    requests = torch.rand(64, 256)

    def baseline():
        return torch.cat([model(row.unsqueeze(0)) for row in requests])

    def optimized():
        with torch.inference_mode():
            return model(requests)

    with torch.inference_mode():
        same = torch.allclose(baseline(), optimized(), atol=1e-6)

    base_ms = measure_ms(baseline)
    opt_ms = measure_ms(optimized)
    print(f"Baseline:  {base_ms:.2f} ms")
    print(f"Optimized: {opt_ms:.2f} ms")
    print("Same predictions:", same)
    print("At least 3x faster:", base_ms / opt_ms >= 3)
```

```text
Baseline:  0.69 ms
Optimized: 0.04 ms
Same predictions: True
At least 3x faster: True
```

### 7.2 Code explanation

- measure_ms runs five warm up calls and then uses torch.utils.benchmark.Timer which repeats the call and reports a stable median.
- baseline runs one row at a time and keeps autograd on which is how many naive API handlers are written.
- optimized batches all rows into one matrix multiply and turns off autograd with inference_mode.
- torch.allclose confirms the optimization did not change any prediction.
- The last line checks the speedup with a threshold instead of an exact number because timings vary between runs.

### 7.3 Best coding practices

- Always measure a baseline with warm up before changing anything.
- Change one thing at a time and keep a log of each result.
- Check outputs or accuracy after every change.
- Benchmark with production like batch sizes and input lengths.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- torch.profiler and torch.utils.benchmark for measuring.
- torch.compile torch.autocast and torch.inference_mode for compute and overhead.
- torch.ao.quantization and torchao for quantization.
- DataLoader options num_workers pin_memory and persistent_workers for input pipelines.

### 8.2 Frameworks

CI systems such as GitHub Actions can run a benchmark job on a fixed machine for every pull request. Tools such as pytest-benchmark and asv store results over time and flag regressions.

### 8.3 Tools

NVIDIA Nsight Systems shows CPU and GPU timelines together which helps spot idle GPU time. nvidia-smi shows GPU utilisation and memory at a glance.

### 8.4 When to use each

Match the fix to the profiled bottleneck. Data bound pipelines need input fixes such as more workers pinned memory or vectorized preprocessing. Compute bound models need mixed precision torch.compile or batching. Deployment size and latency limits call for quantization pruning or distillation. Many small calls need batching and inference_mode.

| Bottleneck the profiler shows | First fixes to try |
|---|---|
| GPU idle while waiting for data | More num_workers with pin_memory and persistent_workers or moving heavy preprocessing offline |
| Slow Python preprocessing | Vectorized tensor operations or a faster library such as a fast tokenizer |
| GPU busy with matrix maths | Mixed precision with torch.autocast and torch.compile |
| Many tiny inference calls | Batching requests and torch.inference_mode |
| Model too large or slow to deploy | Quantization pruning or knowledge distillation |
| Out of memory | Smaller batch with gradient accumulation and mixed precision |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Every change is backed by a measured before and after number.
- Effort goes to the stage that actually limits speed.
- Correctness checks catch optimizations that silently change results.

### 9.2 Drawbacks

- Benchmarks take time to set up and must be kept close to real traffic.
- Some fixes such as torch.compile add start up time and can fail on unusual code.
- Lower precision or quantization can reduce accuracy slightly and needs validation.

### 9.3 Trade-offs

Most optimizations trade something. Batching improves throughput but can add waiting time to each request. Quantization saves memory but may cost a little accuracy. torch.compile speeds up steady state but slows the first call. Decide using the metric that matters for your product.

### 9.4 Common mistakes

- Timing without warm up so compilation or memory allocation is counted.
- Timing GPU code without torch.cuda.synchronize() and getting impossibly small numbers.
- Changing several things at once so you cannot tell what helped.
- Benchmarking with a tiny batch when production uses large ones or the other way round.
- Not checking that outputs are unchanged after the optimization.

---

## 10. Best Practices

### 10.1 Industry standards

Teams keep a fixed benchmark run warm up before timing report medians and percentiles instead of single runs and require a correctness check next to every speed claim.

### 10.2 Optimization techniques

Fix the input pipeline first because a starved GPU wastes every other optimization. Then apply batching mixed precision and torch.compile. Use quantization pruning or distillation when the model itself is too large.

### 10.3 Performance recommendations

Run benchmarks automatically in CI on fixed hardware so a regression is caught in the pull request that caused it.

---

## 11. Real Company Usage

### 11.1 PyTorch 2 and torch.compile

The PyTorch team introduced torch.compile in PyTorch 2.0 and reported speedups on a large set of open source models from Hugging Face TIMM and TorchBench. It is now the standard first step for compute bound PyTorch code.

### 11.2 Hugging Face

The Transformers Trainer exposes switches for exactly these fixes such as bf16 fp16 torch_compile dataloader_num_workers and gradient_accumulation_steps.

### 11.3 NVIDIA

NVIDIA's deep learning performance guides recommend mixed precision on Tensor Cores and checking GPU utilisation with Nsight Systems before and after each change.

### 11.4 MLPerf

The MLCommons MLPerf benchmarks publish training and inference results from many hardware vendors. Submissions rely on these same techniques such as mixed precision batching and quantization.

### 11.5 Meta

Meta's open source Holistic Trace Analysis tool analyses PyTorch profiler traces to find idle GPU time and communication overhead in large training jobs.

### 11.6 PyTorch Lightning

Lightning exposes precision settings such as bf16-mixed and a built in profiler so teams can switch on these optimizations without rewriting the training loop.

### 11.7 Production architecture

A typical setup has a benchmark suite in CI production dashboards for latency and GPU utilisation and a regular profiling review. Each optimization is a small pull request with its before and after numbers.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Take a slow training or inference script and make it measurably faster without changing its results.

### 12.2 Step-by-step implementation

1. Write a benchmark with warm up and torch.utils.benchmark.Timer and record the baseline.
2. Profile one run and name the bottleneck.
3. Apply one fix from the table in section 8.4 and measure again.
4. Check outputs with torch.allclose or check validation accuracy.
5. Repeat for the next bottleneck and write a short table of each change and its effect.

### 12.3 Production-ready approach

A production ready approach keeps the benchmark in the repository runs it in CI on fixed hardware checks correctness next to speed and records every change with its numbers.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is trusting a single timing. Another is timing GPU work without synchronization which measures only how long it took to queue the work. A third is an optimization that changes outputs such as quantization that silently drops accuracy.

### 13.2 Debugging techniques

When a result looks too good or too noisy repeat it with blocked_autorange compare medians and check that warm up was discarded. On GPU confirm torch.cuda.synchronize() runs before the timer stops.

### 13.3 Monitoring

Monitor p50 and p99 latency throughput GPU utilisation and memory in production so a slow regression is caught early.

### 13.4 Logging

Log the PyTorch version hardware batch size and the exact settings used for each benchmark so results can be reproduced later.

### 13.5 Security

Benchmark inputs are often copies of real data. Use synthetic or anonymised inputs in shared benchmark reports and CI logs.

### 13.6 Cost optimization

Faster steps directly mean fewer GPU hours. A data loading fix that raises GPU utilisation from 40 percent to 90 percent can roughly halve the cost of a training run.

---

## 14. Summary

### 14.1 Key takeaways

- Measure a fair baseline then fix the bottleneck the profiler shows.
- Use warm up repeated runs and synchronization for honest timing.
- Check correctness after every speed change.
- Input pipeline compute overhead and model size each have their own fixes.

### 14.2 Important points to remember

- Change one thing at a time.
- A faster model with different outputs is a bug.
- The next module covers the PyTorch ecosystem starting with TorchVision for computer vision.

### 14.3 Quick revision

Performance optimization means measuring a baseline fixing the profiled bottleneck with a matched technique and proving the gain without changing results. The next module covers the PyTorch ecosystem starting with TorchVision for computer vision.

