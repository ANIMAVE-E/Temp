# Real-Time Inference

*AI Engineer › Deep Learning Fundamentals › Production Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/real-time-inference

The previous lesson covered batch inference which runs many inputs through a model together for efficiency. This lesson covers real-time inference. Here a caller sends a request and waits for the answer so every millisecond of delay is felt by a user or another service.

![A single request processed immediately giving a low latency response](../images/real-time-inference/1785844309413-942485289.png)

*This is exactly what real-time inference does: it responds to a single request immediately with minimal delay.*

---

## 1. Introduction

### 1.1 What is it?

Real-time inference also called online inference means the model computes a prediction at the moment a request arrives and returns it while the caller waits. Nothing is precomputed. The system is judged by its latency budget which is the maximum time the answer may take such as 100 milliseconds for a payment fraud check.

### 1.2 Why does it exist?

Real-time inference exists because many answers cannot be computed ahead of time. A fraud score depends on the exact payment being made right now. A chat reply depends on the message the user just typed. A search ranking depends on the query. In all these cases the input only exists at request time so the model must run then.

### 1.3 Why should you learn it?

Most user facing AI features are real-time. Knowing how to measure tail latency set a budget and keep a model fast under load is what separates a demo from a product people can actually use.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A UPI payment app must decide in a fraction of a second whether a payment looks like fraud. It cannot score the payment tonight in a batch job because the money moves now. The fraud model runs the moment you tap Pay and its answer decides whether the payment goes through or asks for extra checks.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team is building an interactive chat application where users expect an immediate response to each message. Real-time inference solves this by processing each request individually with minimal delay rather than waiting to batch requests together.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Batch jobs only work when inputs are known in advance. When the input is created by the user at that very moment the prediction has to be made on demand within a strict time limit. Real-time inference is the set of techniques that make this possible without the app feeling slow.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Real-time inference | Computing a prediction on demand while the caller waits for it |
| Latency | The time from a request arriving to its response being sent |
| Latency budget | The maximum latency the product can accept such as 100 ms |
| p50 p95 p99 | Percentile latencies. p99 is the time within which 99 percent of requests finish so it shows the slow tail |
| Cold start | Extra delay on the first requests while a model loads or a GPU warms up |
| Warm-up | Sending a few dummy requests at startup so the first real user does not pay the cold start cost |
| Micro-batching | Dynamic batching with a very short wait of a few milliseconds used to raise throughput without breaking the latency budget |
| Time to first token | For LLMs the delay before the first word of a streamed reply appears |

### 3.2 Fundamental principles

A single incoming request has the model process it immediately. The response gets returned with minimal delay.

![A single incoming request having the model process it immediately with the response returned with minimal delay](../images/real-time-inference/1785782812455-446377037.png)

*This immediate individual processing is exactly what distinguishes real-time inference from the batch inference covered in the previous lesson.*

### 3.3 Important components

- An API endpoint that receives one request and must answer within a latency budget.
- A model already loaded in memory and warmed up so no request pays the loading cost.
- A fast feature lookup since many models need extra data such as a user's recent history from a store like Redis.
- A fallback path such as a simple rule that answers if the model is too slow or fails.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load the model once when the server starts and run a few warm-up predictions.
> - Receive a request and validate its input.
> - Fetch any extra features the model needs from a fast store.
> - Run the forward pass immediately or after a wait of a few milliseconds if micro-batching is on.
> - Return the prediction and record the latency so p95 and p99 can be tracked.

### 4.2 Internal processing

The total latency a user sees is the sum of several parts. Network time to reach the server. Input parsing and validation. Feature lookup. Copying the input to the GPU. The forward pass itself. Post processing and the response. In many systems the model is not the slowest part so latency must be measured piece by piece. To shrink the model part teams use the optimisation techniques from this module such as TensorRT pruning and distillation along with quantization which is covered in the Fine-Tuning course.

### 4.3 Data flow

A request flows from the client to a load balancer then to one of several model server replicas. The server validates the input fetches features runs the model and sends the response straight back. Busy servers often add micro-batching with a wait of 1 to 5 milliseconds so a GPU can handle many users at once while each request still meets its budget.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Batch inference prioritizes throughput accepting some delay. Real-time inference prioritizes low latency accepting less throughput. These represent different priorities for different needs.

![Batch inference prioritizing throughput and accepting some delay and real-time inference prioritizing low latency and accepting less throughput as different priorities for different needs](../images/real-time-inference/1785782813867-665941884.png)

*This contrast highlights exactly why both batch and real-time inference remain important complementary techniques for different kinds of applications.*

### 5.2 Component interaction

- Real-time inference and batch inference from the previous lesson are often used together. Batch jobs precompute what they can and the real-time model handles what depends on the live request.
- It benefits heavily from the optimisation techniques covered earlier in this module such as TensorRT pruning and distillation.
- It runs on top of the serving infrastructure covered in the serving lesson which handles routing health checks and scaling.

### 5.3 Scalability considerations

Real-time systems scale out by running more replicas of the model server behind a load balancer and autoscaling on request rate or latency. Under heavy traffic micro-batching lets each GPU serve many users together. Always size capacity for peak traffic such as a festival sale because queues build up quickly once servers are full and latency then shoots up for everyone.

### 5.4 Where it fits in production

Real-time inference powers fraud checks at payment time search ranking ad selection chat assistants and voice assistants. Anything where the input is created by a user at that moment needs it.

---

## 6. Examples

### 6.1 Beginner example

Start by measuring latency the right way. The script below warms up the model and then times 1000 single requests and reports percentiles instead of an average because users notice the slow tail.

```python
import time
import numpy as np
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(64, 256), nn.ReLU(), nn.Linear(256, 2))
model.eval()

def predict_one(features):
    with torch.inference_mode():
        return model(features.unsqueeze(0)).argmax(dim=1).item()

for _ in range(20):
    predict_one(torch.randn(64))

latencies_ms = []
for _ in range(1000):
    x = torch.randn(64)
    start = time.perf_counter()
    predict_one(x)
    latencies_ms.append((time.perf_counter() - start) * 1000)

p50, p95, p99 = np.percentile(latencies_ms, [50, 95, 99])
print(f"p50={p50:.3f} ms  p95={p95:.3f} ms  p99={p99:.3f} ms")
```

Sample output from one run on a laptop CPU. Your numbers will differ:

```text
p50=0.012 ms  p95=0.013 ms  p99=0.087 ms
```

Notice that p99 is several times p50 even for a tiny model. Garbage collection other processes and the operating system cause these spikes. Real services report p95 and p99 for exactly this reason.

### 6.2 Intermediate example

Real systems protect their latency budget with a timeout and a fallback. Here a fraud model must answer within 150 ms. If it is too slow a simple rule answers instead so the payment is never stuck.

```python
import asyncio

LATENCY_BUDGET_SECONDS = 0.15

async def fraud_model(amount, delay):
    await asyncio.sleep(delay)
    return 0.91 if amount > 50000 else 0.05

def rule_based_fallback(amount):
    return 0.5 if amount > 50000 else 0.1

async def score(amount, model_delay):
    try:
        risk = await asyncio.wait_for(fraud_model(amount, model_delay), LATENCY_BUDGET_SECONDS)
        return risk, "model"
    except asyncio.TimeoutError:
        return rule_based_fallback(amount), "fallback"

async def main():
    print(await score(75000, model_delay=0.02))
    print(await score(75000, model_delay=0.40))
    print(await score(1200, model_delay=0.40))

asyncio.run(main())
```

Output:

```text
(0.91, 'model')
(0.5, 'fallback')
(0.1, 'fallback')
```

The first call finishes in 20 ms so the model answers. The other two take 400 ms which breaks the budget so the rule based score is used. The second label in each result also lets you count how often the fallback fires which is a useful health metric.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Chat assistants stream their answer token by token so the user sees the first words quickly. Under the hood the LLM server uses continuous batching to serve many users on one GPU. So real-time does not mean one request per GPU. It means each user gets a response within a tight time limit while the server still shares hardware cleverly.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working real-time endpoint with FastAPI. The model weights are loaded once at startup in the lifespan function and warmed up. Input is validated with Pydantic and each response reports its latency. The TestClient at the bottom sends a valid and an invalid request so you can run the file directly.

```python
import time
from contextlib import asynccontextmanager

import torch
import torch.nn as nn
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field


def build_model():
    return nn.Sequential(nn.Linear(4, 16), nn.ReLU(), nn.Linear(16, 2))


torch.manual_seed(0)
torch.save(build_model().state_dict(), "model_weights.pt")

state = {}


@asynccontextmanager
async def lifespan(app: FastAPI):
    model = build_model()
    model.load_state_dict(torch.load("model_weights.pt", weights_only=True))
    model.eval()
    with torch.inference_mode():
        model(torch.zeros(1, 4))
    state["model"] = model
    yield
    state.clear()


app = FastAPI(lifespan=lifespan)


class PredictRequest(BaseModel):
    features: list[float] = Field(min_length=4, max_length=4)


@app.post("/predict")
def predict(req: PredictRequest):
    start = time.perf_counter()
    with torch.inference_mode():
        logits = state["model"](torch.tensor([req.features]))
    label = int(logits.argmax(dim=1).item())
    latency_ms = (time.perf_counter() - start) * 1000
    return {"label": label, "latency_ms": round(latency_ms, 3)}


with TestClient(app) as client:
    ok = client.post("/predict", json={"features": [0.5, 1.2, -0.3, 2.0]})
    print(ok.status_code, sorted(ok.json().keys()))
    bad = client.post("/predict", json={"features": [1.0, 2.0]})
    print(bad.status_code)
```

Output:

```text
200 ['label', 'latency_ms']
422
```

### 7.2 Code explanation

- build_model defines the network and torch.save stores only its state_dict which is the recommended way to save PyTorch weights.
- lifespan runs once at startup. It loads the weights with weights_only=True runs one warm-up prediction and keeps the model in memory for every request.
- PredictRequest makes FastAPI reject any body that is not exactly four numbers so bad input returns 422 before it reaches the model.
- time.perf_counter measures latency with a high resolution clock and torch.inference_mode turns off gradient tracking for speed.
- The earlier version loaded a whole pickled model with torch.load which fails by default in PyTorch 2.6 and later because torch.load now uses weights_only=True.

### 7.3 Best coding practices

- Load the model once at startup and never inside the request handler.
- Warm up the model before the server accepts traffic.
- Validate input with a schema so malformed requests fail fast.
- Set a timeout and a fallback for every model call on a critical path.
- Track p95 and p99 latency not just the average.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- FastAPI with Uvicorn for building Python model endpoints.
- NVIDIA Triton Inference Server for high performance GPU serving with optional dynamic batching.
- ONNX Runtime and TensorRT from earlier lessons for faster forward passes.
- vLLM and Hugging Face Text Generation Inference for LLM serving with token streaming.

### 8.2 Frameworks

Managed platforms such as SageMaker real-time endpoints Vertex AI online prediction and Azure ML online endpoints handle replicas autoscaling and health checks for you. KServe and Ray Serve offer the same on Kubernetes.

### 8.3 Tools

Load testing tools such as Locust and k6 send realistic traffic and report latency percentiles. Prometheus and Grafana track p95 and p99 in production and OpenTelemetry tracing shows which step of a request is slow.

### 8.4 When to use each

Use real-time inference when the input only exists at request time and a user or service is waiting. Use batch inference from the previous lesson when results can be computed ahead of time. Many products use both together.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Answers depend on the live request so predictions are always fresh.
- Enables interactive features such as fraud checks search and chat that batch jobs cannot serve.

### 9.2 Drawbacks

- Servers must run all day even when traffic is low which costs money.
- Strict latency budgets limit how large the model can be.
- Traffic spikes can push latency past the budget unless capacity and autoscaling are planned.

### 9.3 Trade-offs

Real-time inference gives fresh answers on demand but costs more per prediction than batch jobs and limits model size. Micro-batching sits in between. It adds a few milliseconds of wait in exchange for much higher throughput.

### 9.4 Common mistakes

- Running a real-time endpoint for predictions that could have been precomputed in a nightly batch job.
- Reporting only average latency which hides the slow tail that users actually complain about.
- Loading the model inside the request handler so every request pays the loading cost.
- Having no timeout so one slow call blocks the whole request chain.

---

## 10. Best Practices

### 10.1 Industry standards

The common practice is to define a latency budget and an availability target for each endpoint and to alert when p95 or p99 crosses it. Teams load test before launch and before known traffic peaks.

### 10.2 Optimization techniques

Reduce model latency with TensorRT ONNX Runtime pruning distillation and quantization. Cache answers for repeated inputs. Keep feature lookups in memory or in a fast store and enable micro-batching only if it keeps p99 inside the budget.

### 10.3 Performance recommendations

Benchmark with realistic traffic patterns not just one request at a time. Measure at the expected peak load because latency at 10 requests per second says little about latency at 1000.

---

## 11. Real Company Usage

### 11.1 Google

Google has published research on why the tail matters. The paper The Tail at Scale by Jeffrey Dean and Luiz Andre Barroso explains how rare slow responses dominate user experience in large online services.

### 11.2 OpenAI

OpenAI's API supports streaming so applications can show a reply token by token instead of waiting for the full answer which keeps chat interfaces responsive.

### 11.3 NVIDIA

NVIDIA builds Triton Inference Server which is open source and used to serve models in real time on GPUs with features such as dynamic batching and multiple model instances per GPU.

### 11.4 Netflix

Netflix has described on its tech blog a recommendation design with offline nearline and online layers. The online layer reacts to what a member is doing right now while heavier work happens in batch.

### 11.5 Amazon

Amazon Web Services offers SageMaker real-time endpoints which host a model behind an HTTPS endpoint with autoscaling for low latency predictions.

### 11.6 Microsoft

Microsoft Azure Machine Learning offers managed online endpoints for real-time scoring with traffic splitting between model versions.

### 11.7 Production architecture

A typical production design places a load balancer in front of several model server replicas. Each replica keeps a warmed up model in memory reads features from a fast store and reports latency metrics. Autoscaling adds replicas when latency or traffic rises.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a real-time prediction endpoint and measure its tail latency under load.

### 12.2 Step-by-step implementation

1. Build the FastAPI endpoint from section 7 with startup loading and warm-up.
2. Send 1000 requests with a load testing tool or a simple loop and record p50 p95 and p99.
3. Add a timeout and fallback and confirm the fallback fires when you add an artificial delay.
4. Export the model to ONNX Runtime or apply quantization and measure the latency again.
5. Compare the numbers and note which part of the request is now the slowest.

### 12.3 Production-ready approach

A production-ready approach runs several replicas behind a load balancer with autoscaling. It tracks p95 and p99 latency with alerts and has a fallback for every critical model call.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include loading the model inside the handler on every request and forgetting model.eval() which leaves dropout active and makes answers random. Another is running a heavy CPU forward pass inside an async FastAPI handler which blocks the event loop and freezes all other requests. Use a normal def handler or a thread pool for blocking work.

### 13.2 Debugging techniques

If latency is too high time each step separately. Check feature lookup network time and preprocessing before blaming the model. Then try faster runtimes such as ONNX Runtime or TensorRT.

### 13.3 Monitoring

Monitor p50 p95 and p99 latency along with error rate request rate and GPU or CPU use. Alert on p99 crossing the budget.

### 13.4 Logging

Log latency and model version for every request along with a request ID so a slow or wrong answer can be traced later.

### 13.5 Security

Validate input size and type with a schema so a huge or malformed payload cannot slow down or crash the server. Add rate limits per client to protect the latency budget for everyone else.

### 13.6 Cost optimization

Autoscale replicas with traffic and scale down at night. Precompute anything that does not depend on the live request in a batch job since batch predictions are much cheaper.

---

## 14. Summary

### 14.1 Key takeaways

- Real-time inference computes predictions on demand while the caller waits.
- It is judged by tail latency such as p95 and p99 against a fixed latency budget.
- Startup loading warm-up timeouts and fallbacks keep it fast and reliable.
- Real-time does not forbid batching. Micro-batching and continuous batching share GPUs while still meeting the budget.

### 14.2 Important points to remember

- Use real-time inference only for answers that depend on the live request and precompute the rest.
- Model optimisation techniques from earlier in this module directly cut real-time latency.
- The next lesson covers retraining which keeps production models accurate as data changes over time.

### 14.3 Quick revision

Real-time inference returns predictions on demand within a strict latency budget for features such as fraud checks search and chat. It is measured by tail latency and protected with warm-up timeouts and fallbacks. The next lesson covers retraining which keeps production models accurate as the world changes.

