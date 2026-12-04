# Serving

*AI Engineer › Deep Learning Fundamentals › Production Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/serving

The previous lesson covered distillation, which creates a smaller and cheaper model. This lesson covers serving, the system that runs a model in production and answers real requests.

![A deployed model exposed through an API handling prediction requests](../images/serving/1785844306348-548031280.png)

*This is exactly what serving means: making a deployed model available to handle real prediction requests.*

---

## 1. Introduction

### 1.1 What is it?

Model serving means running a trained model as a long lived service that other software can call. A model server loads the model into memory once, listens on an endpoint (usually HTTP or gRPC), validates each request, runs inference and returns the prediction. Around that core sit batching, scaling, health checks, versioning and monitoring.

Serving is different from running a model in a notebook. A notebook runs once for one person. A serving system has to answer thousands of requests from many clients, keep latency low and stable, survive crashes and bad inputs, and let you replace the model with a new version without downtime.

### 1.2 Why does it exist?

Loading a model is slow. A large model can take seconds to minutes to read from disk and move to a GPU, so it cannot be loaded per request. GPUs are also expensive and only efficient when they process many inputs at once. A serving layer solves both problems. It keeps the model warm in memory and groups requests into batches, while hiding all of this behind a simple API that application developers can call like any other web service.

### 1.3 Why should you learn it?

Every technique in this module, from serialization to ONNX, TensorRT, quantization, pruning and distillation, only creates value when the model is served. As an AI engineer you will regularly wrap models in APIs, choose between tools such as FastAPI, Triton, vLLM and managed endpoints, and debug latency and memory problems under load. Getting serving right is often the difference between a demo and a product.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant kitchen needs a reliable system for taking orders cooking food and delivering meals to customers not just skilled chefs alone. A model serving system provides this same reliable organized process for delivering a model's predictions to users.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team has a well-trained optimized model but needs a reliable way for their application to actually send requests to it and receive predictions back. Serving solves this by providing the infrastructure to handle these requests consistently and reliably.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a proper serving system a trained model would remain a file on disk with no reliable way for real applications to actually use it.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Model server | A long running process that loads a model and answers inference requests |
| Endpoint | The URL or RPC method clients call, such as POST /predict |
| Latency (p50, p95, p99) | Time to answer one request. p99 is the time within which 99 percent of requests finish |
| Throughput | Requests or tokens processed per second |
| Dynamic batching | Holding requests for a few milliseconds and running them through the model together to use the hardware better |
| Readiness and liveness checks | Endpoints that tell the load balancer whether a replica has loaded its model and whether it is still healthy |
| Autoscaling | Adding or removing replicas automatically based on load such as queue length or GPU usage |
| Canary and blue green deployment | Releasing a new model version to a small share of traffic, or to a parallel set of replicas, before switching fully |
| Load balancer | A component that spreads requests across replicas and stops sending to unhealthy ones |

### 3.2 Fundamental principles

An incoming request goes to a serving system that loads and runs the model. The response then gets sent back to the caller.

![An incoming request going to a serving system that loads and runs the model sending the response back to the caller](../images/serving/1785782654164-882247624.png)

*This request and response cycle is exactly what a model serving system handles for every single inference request.*

### 3.3 Important components

- The model artifact from earlier lessons (state_dict, safetensors, ONNX file or TensorRT engine) plus the code to build and load it.
- An API layer that defines the request and response schema and validates inputs.
- An inference runtime (PyTorch, ONNX Runtime, TensorRT or an LLM engine) and a batching layer in front of it.
- Infrastructure around it: containers, a load balancer, autoscaling, health checks, logging and metrics.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - At startup, load the model once, move it to the device, switch to eval mode and run a warm up input.
> - Report ready on the health endpoint so the load balancer starts sending traffic.
> - For each request, validate the input against a schema and convert it to tensors.
> - Queue the request so it can be batched with others, then run inference without gradients.
> - Convert outputs to a response with the model version, log metrics and return it.

### 4.2 Internal processing

A model server keeps one or more copies of the model in memory. Each request is parsed and validated, then placed in a queue. A batching loop collects requests until it reaches a maximum batch size or a short timeout such as 5 milliseconds, stacks them into one tensor and runs a single forward pass. The outputs are split and sent back to each waiting caller. This trades a few milliseconds of waiting for a large gain in throughput, because a GPU often takes about the same time for a batch of 16 as for a batch of 1.

LLM servers go further. Engines such as vLLM use continuous batching, where new requests join the running batch at every token step instead of waiting for the whole batch to finish. They also use PagedAttention to store the key value cache in small blocks, so GPU memory is not wasted on padding. This is why an LLM engine can serve many times more users per GPU than a simple loop calling model.generate.

### 4.3 Data flow

Client → load balancer → replica API layer (validate, convert to tensor) → batch queue → model forward pass on CPU or GPU → split results → response with model version → client. Metrics and logs are emitted at each step, and the load balancer uses the health endpoint to decide which replicas receive traffic.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A load balancer spreads incoming requests across several identical model server replicas and stops sending traffic to any replica that fails its health check. This keeps responses fast and the service available even when one replica crashes or traffic spikes.

![A load balancer distributing requests across multiple model server instances producing consistent reliable responses](../images/serving/1785782655780-398325828.png)

*This kind of infrastructure is exactly what allows a serving system to handle high volumes of requests reliably.*

### 5.2 Component interaction

- Serving loads the artifacts from earlier lessons: serialized weights, ONNX files or TensorRT engines, often already quantized, pruned or distilled.
- Batch inference and real time inference, the next two lessons, are two ways of using models: scoring large datasets offline versus answering live requests with low latency.
- Monitoring, covered later in the course, uses the metrics and logs the serving layer emits to track latency, errors and model quality.

### 5.3 Scalability considerations

Scale up first by making each replica efficient: batching, lower precision and an optimised runtime. Then scale out by adding replicas behind a load balancer, with autoscaling on queue length, latency or GPU usage rather than CPU alone. GPU replicas take time to start because the model must load, so keep a minimum number warm and add capacity before the peak. Keep replicas stateless so any one of them can serve any request.

### 5.4 Where it fits in production

Serving sits between applications and models. Product backends, mobile apps and other services call it over HTTP or gRPC. Behind it are the model registry that supplies versions and the monitoring stack that watches it. It is usually deployed as containers on Kubernetes or on a managed platform such as SageMaker, Vertex AI or Azure Machine Learning endpoints.

---

## 6. Examples

### 6.1 Beginner example

Build a small prediction endpoint with FastAPI and test it in the same script with FastAPI's TestClient, so no server needs to be started. Pydantic validates the input before the model ever sees it.

```python
import torch
import torch.nn as nn
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(4, 8), nn.ReLU(), nn.Linear(8, 3)).eval()
LABELS = ["setosa", "versicolor", "virginica"]

class PredictRequest(BaseModel):
    features: list[float] = Field(min_length=4, max_length=4)

app = FastAPI()

@app.post("/predict")
def predict(request: PredictRequest):
    x = torch.tensor([request.features])
    with torch.no_grad():
        probs = torch.softmax(model(x), dim=-1)[0]
    best = int(probs.argmax())
    return {"label": LABELS[best], "confidence": round(probs[best].item(), 3)}

client = TestClient(app)
good = client.post("/predict", json={"features": [5.1, 3.5, 1.4, 0.2]})
bad = client.post("/predict", json={"features": [5.1, 3.5]})
print(good.status_code, good.json())
print(bad.status_code, bad.json()["detail"][0]["type"])
```

```text
200 {'label': 'virginica', 'confidence': 0.44}
422 too_short
```

The model is untrained, so the label itself means nothing here. What matters is the shape of the service. A valid request returns 200 with a label and confidence. A request with only two features is rejected with 422 by Pydantic, so bad input never reaches the model.

### 6.2 Intermediate example

Build the dynamic batching loop that servers such as Triton and TorchServe provide. Twenty concurrent requests are collected into batches of at most 8, waiting at most 5 milliseconds, and the results are checked against running each request on its own.

```python
import asyncio
import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Sequential(nn.Linear(16, 64), nn.ReLU(), nn.Linear(64, 2)).eval()

class DynamicBatcher:
    def __init__(self, model, max_batch_size=8, max_wait_ms=5):
        self.model = model
        self.max_batch_size = max_batch_size
        self.max_wait = max_wait_ms / 1000
        self.queue = asyncio.Queue()
        self.batch_sizes = []

    async def predict(self, x):
        future = asyncio.get_running_loop().create_future()
        await self.queue.put((x, future))
        return await future

    async def run(self):
        while True:
            items = [await self.queue.get()]
            deadline = asyncio.get_running_loop().time() + self.max_wait
            while len(items) < self.max_batch_size:
                timeout = deadline - asyncio.get_running_loop().time()
                if timeout <= 0:
                    break
                try:
                    items.append(await asyncio.wait_for(self.queue.get(), timeout))
                except asyncio.TimeoutError:
                    break
            batch = torch.stack([x for x, _ in items])
            with torch.no_grad():
                outputs = self.model(batch)
            self.batch_sizes.append(len(items))
            for (_, future), out in zip(items, outputs):
                future.set_result(out)

async def main():
    batcher = DynamicBatcher(model)
    worker = asyncio.create_task(batcher.run())
    inputs = [torch.randn(16) for _ in range(20)]
    results = await asyncio.gather(*(batcher.predict(x) for x in inputs))
    worker.cancel()

    with torch.no_grad():
        one_by_one = torch.stack([model(x.unsqueeze(0))[0] for x in inputs])
    print("Requests:", len(results))
    print("Model calls:", len(batcher.batch_sizes), "batch sizes:", batcher.batch_sizes)
    print("Same results as one by one:", torch.allclose(torch.stack(results), one_by_one, atol=1e-6))

asyncio.run(main())
```

```text
Requests: 20
Model calls: 3 batch sizes: [8, 8, 4]
Same results as one by one: True
```

Twenty requests needed only three forward passes, and each caller still receives exactly its own result. On a GPU this kind of batching can raise throughput several times. The cost is up to max_wait_ms of extra latency per request, which is why the timeout is kept small.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A food delivery app predicts delivery time for every order shown on the checkout screen. The model runs in containers behind a load balancer with at least three replicas across zones. Each replica loads the current version from the model registry at startup and reports ready only after a warm up prediction. Requests are batched for a few milliseconds. New versions go to 5 percent of traffic first, and if p99 latency and prediction error stay within limits the rollout continues to 100 percent.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a more complete FastAPI model service. It loads a state_dict once at startup with weights_only=True, warms the model up, exposes a health endpoint, accepts a batch of instances with size limits and returns the model version and latency with each response. Save it as serve.py and run it with uvicorn serve:app --host 0.0.0.0 --port 8000.

```python
import time
from contextlib import asynccontextmanager

import torch
import torch.nn as nn
from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field

MODEL_PATH = "model_weights.pt"
MODEL_VERSION = "iris-mlp-v3"
LABELS = ["setosa", "versicolor", "virginica"]
MAX_BATCH = 64

def build_model():
    return nn.Sequential(nn.Linear(4, 16), nn.ReLU(), nn.Linear(16, 3))

state = {}

@asynccontextmanager
async def lifespan(app: FastAPI):
    model = build_model()
    model.load_state_dict(torch.load(MODEL_PATH, weights_only=True))
    model.eval()
    with torch.no_grad():
        model(torch.zeros(1, 4))
    state["model"] = model
    yield
    state.clear()

app = FastAPI(lifespan=lifespan)

class PredictRequest(BaseModel):
    instances: list[list[float]] = Field(min_length=1, max_length=MAX_BATCH)

class Prediction(BaseModel):
    label: str
    confidence: float

class PredictResponse(BaseModel):
    model_version: str
    predictions: list[Prediction]
    latency_ms: float

@app.get("/health")
def health():
    return {"status": "ok", "model_loaded": "model" in state}

@app.post("/predict", response_model=PredictResponse)
def predict(request: PredictRequest):
    if any(len(row) != 4 for row in request.instances):
        raise HTTPException(status_code=422, detail="each instance needs exactly 4 features")
    start = time.perf_counter()
    x = torch.tensor(request.instances, dtype=torch.float32)
    with torch.no_grad():
        probs = torch.softmax(state["model"](x), dim=-1)
    conf, idx = probs.max(dim=-1)
    predictions = [Prediction(label=LABELS[i], confidence=round(c, 3))
                   for i, c in zip(idx.tolist(), conf.tolist())]
    return PredictResponse(model_version=MODEL_VERSION, predictions=predictions,
                           latency_ms=round((time.perf_counter() - start) * 1000, 2))
```

This test script trains a small model on the Iris dataset, saves its weights and calls the service through TestClient. Using the client as a context manager runs the lifespan function, so the model is loaded exactly as it would be under uvicorn.

```python
import torch
import torch.nn as nn
from fastapi.testclient import TestClient
from sklearn.datasets import load_iris
from serve import app, build_model

torch.manual_seed(0)
iris = load_iris()
X = torch.tensor(iris.data, dtype=torch.float32)
y = torch.tensor(iris.target)
model = build_model()
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
for _ in range(300):
    optimizer.zero_grad()
    nn.functional.cross_entropy(model(X), y).backward()
    optimizer.step()
torch.save(model.state_dict(), "model_weights.pt")

with TestClient(app) as client:
    print(client.get("/health").json())
    response = client.post("/predict", json={"instances": [[5.1, 3.5, 1.4, 0.2], [6.7, 3.0, 5.2, 2.3]]})
    body = response.json()
    print(response.status_code, body["model_version"])
    for p in body["predictions"]:
        print(p)
    print("Bad input status:", client.post("/predict", json={"instances": [[1.0, 2.0]]}).status_code)
```

```text
{'status': 'ok', 'model_loaded': True}
200 iris-mlp-v3
{'label': 'setosa', 'confidence': 0.999}
{'label': 'virginica', 'confidence': 0.996}
Bad input status: 422
```

### 7.2 Code explanation

- lifespan runs once when the server starts. It builds the architecture, loads the state_dict safely with weights_only=True and runs one warm up input so the first real request is not slow.
- Loading a state_dict instead of a whole pickled model avoids the UnpicklingError that torch.load raises by default since PyTorch 2.6 and keeps loading safe.
- PredictRequest limits a request to between 1 and 64 instances, and the handler checks each has 4 features. Oversized or malformed requests are rejected before they can use memory or crash the model.
- The endpoint is a plain def function, so FastAPI runs it in a thread pool and the CPU bound model call does not block the event loop.
- Each response carries model_version and latency_ms, which makes it easy to trace a prediction back to a model and to spot slow requests.

### 7.3 Best coding practices

- Load the model once at startup, never per request, and report ready only after loading and warm up.
- Define strict request and response schemas with limits on sizes and lengths.
- Run inference under torch.no_grad() or torch.inference_mode() with the model in eval mode.
- Return the model version with every prediction and keep the serving code and model version in the same release record.
- Run one model copy per worker process and size the number of workers to the CPU cores or GPU memory available.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- FastAPI with uvicorn: simple, typed HTTP APIs for small and medium models.
- NVIDIA Triton Inference Server: serves PyTorch, ONNX, TensorRT and Python models with dynamic batching and concurrent model execution.
- vLLM and SGLang: high throughput LLM serving with continuous batching and an OpenAI compatible API. TensorRT-LLM fills the same role on NVIDIA GPUs.
- Ray Serve, BentoML and KServe: frameworks for building and scaling model services, KServe on Kubernetes.
- TensorFlow Serving for TensorFlow SavedModels. TorchServe is no longer actively developed, so new PyTorch projects usually choose one of the options above.

### 8.2 Frameworks

Managed platforms remove most of the infrastructure work: Amazon SageMaker endpoints, Google Vertex AI endpoints, Azure Machine Learning online endpoints and Hugging Face Inference Endpoints. They handle containers, autoscaling and traffic splitting between model versions. You pay more per hour of compute in return.

### 8.3 Tools

Load testing tools such as Locust and k6 measure latency percentiles and throughput under realistic traffic. Prometheus and Grafana collect and chart metrics, and OpenTelemetry traces a request through the API, queue and model. Triton's perf_analyzer benchmarks models at different batch sizes and concurrency levels.

### 8.4 When to use each

Use FastAPI for small models, prototypes and services with custom business logic. Use Triton when you serve several models or need dynamic batching on GPUs. Use vLLM, SGLang or TensorRT-LLM for large language models. Use a managed endpoint when the team is small and speed of delivery matters more than infrastructure cost.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- A stable API lets any application use the model without knowing how it works.
- Batching, warm models and optimised runtimes make inference fast and cost effective.
- Replicas, health checks and staged rollouts give high availability and safe model updates.

### 9.2 Drawbacks

- Running GPU services around the clock is expensive, especially at low traffic.
- Cold starts are slow for large models, which makes scaling to zero hard.
- More moving parts: containers, load balancers, autoscalers and monitoring all need care.

### 9.3 Trade-offs

Larger batches raise throughput but add waiting time to each request. More replicas improve availability and latency but cost more when idle. Managed platforms save engineering time but cost more and offer less control. A custom FastAPI service is simple and flexible but lacks the batching and multi model features of Triton or vLLM.

### 9.4 Common mistakes

- Loading the model inside the request handler.
- Using torch.load on a fully pickled model, which fails by default since PyTorch 2.6 and is unsafe for untrusted files.
- No limits on request size, so one large request can exhaust memory.
- Autoscaling on CPU usage for a GPU bound service, so it never scales when it should.

---

## 10. Best Practices

### 10.1 Industry standards

Production model services are packaged as containers, expose readiness and liveness endpoints, run at least two replicas across zones, publish latency percentiles, error rates and throughput, and roll out new model versions gradually with automatic rollback.

### 10.2 Optimization techniques

Combine the runtime optimisations from this module, such as ONNX Runtime, TensorRT, FP16 and INT8, with dynamic batching, response caching for repeated inputs and request timeouts. For LLMs use an engine with continuous batching and paged KV cache instead of a simple generate loop.

### 10.3 Performance recommendations

Load test before launch with realistic request sizes and concurrency. Track p95 and p99 latency, not only the average. Find the batch size and number of replicas that meet the latency target at peak traffic with some headroom.

---

## 11. Real Company Usage

### 11.1 Google

Google open sourced TensorFlow Serving in 2016 to serve TensorFlow models with versioning and batching, and its Vertex AI endpoints provide managed online prediction.

### 11.2 Uber

Uber described its Michelangelo machine learning platform in 2017. It supports both online serving for real time predictions, such as estimated arrival times, and offline batch prediction, with models deployed and versioned through the platform.

### 11.3 vLLM

vLLM began at UC Berkeley and introduced PagedAttention in 2023. It is now one of the most widely used open source engines for serving LLMs and offers an OpenAI compatible API.

### 11.4 NVIDIA

NVIDIA's Triton Inference Server is open source and serves models from PyTorch, ONNX, TensorRT and other backends with dynamic batching. NVIDIA NIM packages models as ready to run serving containers.

### 11.5 Amazon

Amazon SageMaker offers several serving options: real time endpoints, serverless endpoints, asynchronous endpoints for long jobs and batch transform for offline scoring.

### 11.6 Microsoft

Azure Machine Learning managed online endpoints let teams run several deployments behind one endpoint and split traffic between them, which supports blue green and canary rollouts of new model versions.

### 11.7 Production architecture

A typical architecture has an API gateway and load balancer in front of a pool of stateless model server replicas on Kubernetes or a managed platform. Each replica pulls its model version from a registry at startup. Autoscaling follows queue length or GPU usage, and metrics flow to a monitoring system that also drives alerts and rollbacks.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Turn a trained image or text classifier into a production style service with FastAPI, Docker and a load test, and measure how batching and multiple workers change throughput.

### 12.2 Step-by-step implementation

- Save the trained model as a state_dict or ONNX file and write a service like the one in section 7.1 with health and predict endpoints.
- Package it in a Docker image and run it with uvicorn and two worker processes.
- Load test it with Locust at 10, 50 and 200 concurrent users and record p50 and p99 latency and throughput.
- Add the dynamic batcher from section 6.2 inside the service and repeat the test.
- Write down the best configuration and the latency it achieves at your target load.

### 12.3 Production-ready approach

Deploy the container to Kubernetes or a managed endpoint with at least two replicas, readiness checks, autoscaling on request rate or queue length, Prometheus metrics and a canary rollout for new model versions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

- Model loaded per request, making every call slow.
- UnpicklingError at startup because a fully pickled model is loaded with the default weights_only=True. Save and load a state_dict instead.
- Out of memory crashes when several worker processes each load their own copy of a large model onto one GPU.
- Predictions that change between calls because the model was not switched to eval mode and dropout is still active.

### 13.2 Debugging techniques

Time each stage separately: request parsing, preprocessing, queue wait, model forward pass and response building. Often the model is fast and the time goes into JSON parsing, image decoding or waiting in the queue. Compare one request's output with offline inference on the same input to catch preprocessing differences.

### 13.3 Monitoring

Track request rate, p50, p95 and p99 latency, error rate, queue length, batch size, GPU usage and memory for each model version. Also track the distribution of predictions, since a sudden shift often means a bug in inputs rather than a change in the world.

### 13.4 Logging

Log a request ID, model version, latency and status for every call. Log inputs and outputs only for a sample and with sensitive fields masked, so you can debug and later evaluate without storing personal data unnecessarily.

### 13.5 Security

Put authentication and rate limiting in front of the endpoint, validate input sizes and types, set timeouts, load only trusted model files with safe loaders and do not expose internal error messages to clients. For LLM endpoints also limit prompt and output lengths.

### 13.6 Cost optimization

Use the smallest model and the cheapest hardware that meet the latency target, batch requests, autoscale down at night and use spot or preemptible instances for replicas that can be replaced. For low or bursty traffic consider serverless or managed endpoints that scale with demand.

---

## 14. Summary

### 14.1 Key takeaways

- Serving runs a model as a long lived service that loads once, validates requests and returns predictions.
- Dynamic batching trades a few milliseconds of waiting for much higher throughput.
- Production serving needs health checks, multiple replicas, autoscaling, versioning and staged rollouts.
- Choose FastAPI for simple models, Triton for multi model GPU serving and vLLM or similar engines for LLMs.

### 14.2 Important points to remember

- Load a state_dict safely at startup and warm up the model before accepting traffic.
- Measure p99 latency under realistic load, not just the average on one request.
- The next lesson covers batch inference, which scores large amounts of data offline instead of answering one live request at a time.

### 14.3 Quick revision

Serving turns a saved model into an API. Load the model once, validate inputs, batch requests, expose health checks, run several replicas and roll out new versions gradually. The next lesson covers batch inference for scoring large datasets offline.

