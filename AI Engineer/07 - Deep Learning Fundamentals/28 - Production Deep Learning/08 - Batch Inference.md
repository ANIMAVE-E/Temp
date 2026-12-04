# Batch Inference

*AI Engineer › Deep Learning Fundamentals › Production Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/batch-inference

The previous lesson covered serving which is the general system for handling prediction requests. This lesson covers batch inference. It means running a model on many inputs in one forward pass instead of one input at a time.

![Many inputs collected and processed together for efficiency with predictions returned as a batch](../images/batch-inference/1785844307805-872739531.png)

*This is exactly what batch inference does: it processes many inputs together rather than one at a time for efficiency.*

---

## 1. Introduction

### 1.1 What is it?

Batch inference means passing many inputs through the model in one forward pass instead of calling the model once per input. The term is used in two related ways and this lesson covers both. Offline batch inference is a scheduled job that scores a whole dataset such as every customer every night and writes the results to a table. Dynamic batching happens inside an online server. The server holds incoming requests for a few milliseconds and then runs them through the model together.

### 1.2 Why does it exist?

Batch inference exists because GPUs and even CPUs are much faster at one big matrix operation than at many small ones. For a single small request most of the time goes into reading the model weights from memory and launching GPU kernels. The actual maths is tiny. When 64 inputs go together the weights are read once and reused for all 64 so the cost per input drops sharply.

### 1.3 Why should you learn it?

Batch inference is one of the cheapest ways to cut serving cost. The same GPU that answers 100 requests per second one by one can often answer several times more when requests are batched. For a team paying for GPU hours that difference decides whether a feature is affordable at all.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A bus carrying many passengers at once uses fuel far more efficiently per person than driving each passenger individually in a separate car. Batch inference works the same way processing many requests together to use hardware more efficiently.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team needs to process a large volume of requests but finds that handling them one at a time underutilizes their expensive GPU hardware. Batch inference solves this by grouping requests together making much better use of available compute.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without batch inference processing requests one at a time would waste significant hardware capacity especially on GPUs designed to handle many computations in parallel.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Batch inference | Running many inputs through a model in one forward pass |
| Batch size | The number of inputs grouped into one forward pass |
| Throughput | How many inputs the system finishes per second |
| Latency | How long one request waits from arrival to answer |
| Offline batch job | A scheduled run that scores a whole dataset and stores the results for later lookup |
| Dynamic batching | A server feature that collects live requests for a short window and runs them together |
| Max wait time | The longest a request may wait for others to join its batch before the batch runs anyway |
| Padding | Filler values added so inputs of different lengths such as sentences can be stacked into one tensor |
| Continuous batching | An LLM serving method where new requests join a running batch at every generation step instead of waiting for the whole batch to finish |

### 3.2 Fundamental principles

Many individual requests get grouped into a single batch. The model then processes the whole batch together rather than each request separately.

![Many individual requests being grouped into a single batch with the model processing the whole batch together](../images/batch-inference/1785782727262-348260655.png)

*This grouping step is exactly what allows batch inference to make much more efficient use of hardware than processing requests one at a time.*

### 3.3 Important components

- Multiple incoming requests waiting to be grouped together.
- A batching mechanism deciding how and when to group requests into a batch.
- A model capable of processing a batch of inputs together efficiently.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect multiple incoming requests over a short time window.
> - Group these requests together into a single batch.
> - Run the model once on this entire batch producing predictions for all requests together.
> - Return each individual prediction back to its corresponding original request.

### 4.2 Internal processing

A linear layer with one input does a matrix times vector product. With a batch of B inputs the same layer does a matrix times matrix product of shape (B x in) times (in x out). The weight matrix is the same for every input so it is loaded from memory once and reused B times. Small requests are memory bound which means the GPU spends most of its time waiting for weights to arrive. Batching turns the work into a compute bound job that keeps the cores busy. Each row of the batch is still computed independently so the answer for one input does not depend on the others as long as the model is in eval mode.

### 4.3 Data flow

Individual requests flow into a batching step which stacks them into one tensor. The tensor flows through the model in a single forward pass. The output tensor is then split row by row and each row goes back to the request it came from. Keeping track of which row belongs to which request is the job of the batching code.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Processing one request at a time underutilizes hardware capacity. Processing many requests together uses hardware capacity efficiently. Batching improves efficiency significantly.

![Processing one request at a time underutilizing hardware capacity and processing many requests together using hardware capacity efficiently with batching improving efficiency](../images/batch-inference/1785782728831-124092905.png)

*This efficiency improvement is exactly why batch inference is such a valuable technique for high-volume production systems.*

### 5.2 Component interaction

- Batch inference is one specific strategy that a serving system covered in the previous lesson can implement.
- It works especially well with GPU-optimized models like those covered with TensorRT in an earlier lesson.
- Real-time inference covered in the next lesson addresses situations where batching is less practical due to latency needs.

### 5.3 Scalability considerations

Larger batch sizes improve hardware use but only up to a point. Once the GPU cores are fully busy throughput stops rising while memory keeps growing because activations scale with batch size. Very large batches also make each request wait longer. Most teams find a sweet spot by measuring throughput and p95 latency at several batch sizes on the real hardware.

### 5.4 Where it fits in production

Offline batch jobs suit work where the answer can be computed before anyone asks such as nightly recommendations or credit risk scores. Dynamic batching suits live APIs with heavy traffic where a few milliseconds of extra wait is acceptable in exchange for much higher throughput.

---

## 6. Examples

### 6.1 Beginner example

A common first batch job scores a whole table in chunks. The DataLoader cuts 1000 customer rows into batches of 256 and the model scores each chunk in one call. The last batch is smaller because 1000 is not a multiple of 256.

```python
import torch
import torch.nn as nn
from torch.utils.data import DataLoader, TensorDataset

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(10, 5), nn.ReLU(), nn.Linear(5, 1))
model.eval()

customers = torch.randn(1000, 10)
loader = DataLoader(TensorDataset(customers), batch_size=256, shuffle=False)

all_scores = []
with torch.inference_mode():
    for step, (features,) in enumerate(loader):
        scores = torch.sigmoid(model(features)).squeeze(1)
        all_scores.append(scores)
        print(f"batch {step}: {features.shape[0]} rows")

all_scores = torch.cat(all_scores)
print("Total scores:", all_scores.shape[0])
```

Output:

```text
batch 0: 256 rows
batch 1: 256 rows
batch 2: 256 rows
batch 3: 232 rows
Total scores: 1000
```

Note shuffle=False. An offline job must keep rows in their original order so each score can be joined back to the right customer ID.

### 6.2 Intermediate example

The next step is to measure how throughput changes with batch size. This script scores the same 2048 rows with batch sizes 1 8 64 and 512 and prints rows per second.

```python
import time
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(512, 2048), nn.ReLU(), nn.Linear(2048, 10))
model.eval()
inputs = torch.randn(2048, 512)

def run(batch_size):
    start = time.perf_counter()
    with torch.inference_mode():
        for i in range(0, len(inputs), batch_size):
            model(inputs[i:i + batch_size])
    elapsed = time.perf_counter() - start
    return len(inputs) / elapsed

for bs in [1, 8, 64, 512]:
    print(f"batch_size={bs:4d}  throughput={run(bs):10.0f} rows per second")
```

Sample output from one run on a laptop CPU. Your numbers will differ but the trend will be the same:

```text
batch_size=   1  throughput=     35527 rows per second
batch_size=   8  throughput=     37884 rows per second
batch_size=  64  throughput=    147269 rows per second
batch_size= 512  throughput=    276511 rows per second
```

Going from batch size 1 to 512 gives roughly an eight times gain on this CPU. On a GPU the gap is usually much larger because a single input leaves almost all of its cores idle.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A food delivery app wants a ranked list of restaurants for every user on the home screen. Scoring every user against every nearby restaurant at request time would be slow. So a nightly batch job scores all users in large batches on GPUs and writes the top results to a fast key value store such as Redis. When the app opens it only reads the stored list. A live model can then re rank that short list using signals such as current time and location.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of dynamic batching. A background worker collects requests from a queue until it has 4 of them or 10 milliseconds have passed. It then runs one forward pass and sends each answer back to the request that asked for it.

```python
import asyncio
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(10, 5), nn.ReLU(), nn.Linear(5, 1))
model.eval()

MAX_BATCH_SIZE = 4
MAX_WAIT_SECONDS = 0.01

queue = asyncio.Queue()

async def batcher():
    while True:
        features, future = await queue.get()
        batch = [(features, future)]
        deadline = asyncio.get_running_loop().time() + MAX_WAIT_SECONDS
        while len(batch) < MAX_BATCH_SIZE:
            timeout = deadline - asyncio.get_running_loop().time()
            if timeout <= 0:
                break
            try:
                batch.append(await asyncio.wait_for(queue.get(), timeout))
            except asyncio.TimeoutError:
                break
        inputs = torch.stack([f for f, _ in batch])
        with torch.inference_mode():
            outputs = model(inputs).squeeze(1)
        print(f"ran one forward pass for {len(batch)} requests")
        for (_, fut), out in zip(batch, outputs):
            fut.set_result(round(out.item(), 4))

async def predict(features):
    future = asyncio.get_running_loop().create_future()
    await queue.put((features, future))
    return await future

async def main():
    worker = asyncio.create_task(batcher())
    requests = [torch.randn(10) for _ in range(10)]
    results = await asyncio.gather(*(predict(r) for r in requests))
    print("answers returned:", len(results))
    worker.cancel()

asyncio.run(main())
```

Output:

```text
ran one forward pass for 4 requests
ran one forward pass for 4 requests
ran one forward pass for 2 requests
answers returned: 10
```

### 7.2 Code explanation

- Each call to predict puts its input and an empty future on a shared queue and then waits on that future.
- The batcher takes the first request and keeps pulling more until it has MAX_BATCH_SIZE requests or MAX_WAIT_SECONDS has passed.
- torch.stack turns the list of input vectors into one tensor of shape (batch size x 10) so the model runs once for the whole group.
- zip pairs each output row with the future of the request it belongs to so every caller gets its own answer.
- Ten requests arrive together so the worker runs batches of 4 then 4 then 2. That is 3 forward passes instead of 10.

### 7.3 Best coding practices

- Choose a batch size that balances throughput against memory use and latency and confirm it with measurements.
- Always set a maximum wait time so the first request in a quiet period is not stuck waiting for others.
- Call model.eval() and use torch.inference_mode() so dropout is off and no gradient memory is kept.
- For text inputs sort or bucket requests by length so short sentences are not padded to the length of a very long one.
- Keep a request ID with every input so outputs can never be returned to the wrong caller.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- PyTorch and TensorFlow accept batched tensors natively so any model can run on a batch.
- NVIDIA Triton Inference Server has a built in dynamic batcher for online serving.
- vLLM and Hugging Face Text Generation Inference use continuous batching for LLMs.
- Ray Data and Apache Spark run offline batch jobs across many machines over large datasets.

### 8.2 Frameworks

Production serving frameworks batch requests for you. In Triton you enable dynamic_batching in the model config and set max_queue_delay_microseconds to cap the wait and preferred_batch_size to hint good sizes. Managed cloud services also run offline jobs for you such as SageMaker Batch Transform on AWS and batch prediction on Google Vertex AI.

### 8.3 Tools

Triton ships perf_analyzer which measures throughput and latency at different loads and batch sizes. torch.profiler shows where time goes inside the model and nvidia-smi shows whether the GPU is actually busy.

### 8.4 When to use each

Use offline batch inference when results can be computed ahead of time. Use dynamic batching for busy live APIs that can accept a few milliseconds of extra wait. Use real-time inference covered in the next lesson when every millisecond of per-request delay matters.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Significantly improves hardware utilization and overall throughput.
- Reduces per-request compute cost by processing many requests together.

### 9.2 Drawbacks

- Introduces some delay while waiting for enough requests to form a batch.
- Not well suited for applications needing an immediate response to each individual request.

### 9.3 Trade-offs

Batch inference improves throughput and efficiency but at the cost of added latency for waiting to form a full batch unlike real-time inference covered in the next lesson.

### 9.4 Common mistakes

- Using batch inference for a latency-sensitive application where immediate responses matter.
- Choosing a batch size too large causing excessive memory usage or wait times.

---

## 10. Best Practices

### 10.1 Industry standards

The common practice is to precompute whatever can be precomputed with offline batch jobs and to switch on dynamic batching in the serving layer for live traffic. Strictly one request at a time serving is kept for low traffic or very latency critical paths.

### 10.2 Optimization techniques

Tune batch size and maximum wait time together. Bucket inputs by length to reduce padding. Use lower precision such as FP16 or INT8 from the earlier optimisation lessons so bigger batches fit in GPU memory.

### 10.3 Performance recommendations

Benchmark throughput and p95 latency at several batch sizes on the actual target hardware. A batch size that is best on a laptop CPU is rarely best on a production GPU.

---

## 11. Real Company Usage

### 11.1 Google

Google Cloud offers batch prediction jobs on Vertex AI for scoring large datasets stored in Cloud Storage or BigQuery. The Gemini API also has a Batch Mode for large sets of prompts at a lower price than normal calls.

### 11.2 OpenAI

OpenAI offers a Batch API. You upload a file of requests and results come back within a 24 hour window at about half the price of normal API calls.

### 11.3 Anthropic

Anthropic offers a Message Batches API that processes large groups of Claude requests asynchronously at about half the normal price. It is built for work like evaluations and bulk classification where nobody waits for an instant answer.

### 11.4 Netflix

Netflix has described on its tech blog a recommendation design with offline nearline and online layers. Heavy model scoring runs offline in batch and the stored results are combined with fast online logic when a member opens the app.

### 11.5 Amazon

Amazon Web Services provides SageMaker Batch Transform for running a trained model over an entire dataset in S3 without keeping an endpoint running. Amazon Bedrock also supports batch inference jobs for foundation models.

### 11.6 Microsoft

Microsoft Azure Machine Learning provides batch endpoints for scoring large datasets and Azure OpenAI offers a batch deployment type for bulk requests at a lower price.

### 11.7 Production architecture

A typical production system combines both modes. Offline batch jobs precompute scores into a database or key value store while an online server with dynamic batching handles live requests that cannot be precomputed.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small batch scoring pipeline and measure how much faster it is than scoring one input at a time. Then add the dynamic batcher from section 7 in front of it.

### 12.2 Step-by-step implementation

1. Create 2000 random input rows and a small PyTorch model.
2. Score the rows one at a time and record total time.
3. Score the same rows with a DataLoader at batch sizes 8 64 and 512 and record the time for each.
4. Check that the batched scores match the one by one scores using torch.allclose.
5. Plot throughput against batch size and pick the size after which gains flatten out.

### 12.3 Production-ready approach

A production-ready approach separates the two paths. A scheduled job such as a Spark or Ray job writes precomputed scores to storage. A serving framework with dynamic batching such as Triton handles live traffic with a tuned batch size and max wait time.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include a batch size too large for GPU memory which causes out of memory errors. Another is forgetting model.eval(). In training mode batch normalisation uses statistics of the current batch so one user's prediction changes depending on who else is in the batch. A third is returning outputs in the wrong order after shuffling or sorting requests.

### 13.2 Debugging techniques

If throughput does not improve check whether the GPU is actually busy with nvidia-smi. Often the bottleneck is data loading or preprocessing on the CPU not the model. If results differ between batched and single runs compare them with torch.allclose and look for missing eval mode or wrong padding masks.

### 13.3 Monitoring

Monitor throughput along with p50 and p95 latency and the average batch size actually formed. If the average batch size stays near 1 traffic is too low for batching to help.

### 13.4 Logging

Log batch size and processing time for each batch helping identify opportunities for further tuning.

### 13.5 Security

Validate each request before it enters a batch so one malformed input does not fail the whole batch. Track request IDs carefully because returning one user's output to another user is a data leak.

### 13.6 Cost optimization

Batching directly cuts compute cost per prediction. For LLM workloads that are not urgent the batch APIs from OpenAI Anthropic and Google cost about half of normal calls.

---

## 14. Summary

### 14.1 Key takeaways

- Batch inference runs many inputs through the model in one forward pass.
- Offline batch jobs score whole datasets ahead of time while dynamic batching groups live requests inside a server.
- Batching raises throughput because weights are loaded once and reused for every input in the batch.
- It adds some latency while a batch forms so a max wait time is essential.

### 14.2 Important points to remember

- Batch inference suits high-volume less latency-sensitive workloads best.
- Batch size and wait time need careful tuning for the best overall balance.
- The next lesson covers real-time inference handling requests individually with minimal delay.

### 14.3 Quick revision

Batch inference groups many requests together and processes them through the model at once significantly improving hardware efficiency for high-volume workloads. The next lesson covers real-time inference that handles requests individually to minimize delay when immediate responses matter most.

