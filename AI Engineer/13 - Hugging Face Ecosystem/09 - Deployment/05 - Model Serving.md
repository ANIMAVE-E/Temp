# Model Serving

*AI Engineer › Hugging Face Ecosystem › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/model-serving

The previous lesson covered Inference Endpoints where Hugging Face runs the serving machines for you. This lesson opens that box. Model serving is the software and the habits that keep a model answering requests quickly and reliably: loading it once exposing an API batching requests checking health measuring latency and rolling out new versions safely.

![A model sitting behind a running service ready to answer requests any time Model Serving keeping it available fast and reliable continuously resulting in real users getting real predictions all day every day](../images/model-serving/1785946288798-657892432.png)

*This is exactly what Model Serving is about: keeping a deployed model reliably available for real users continuously not just deployed once.*

---

## 1. Introduction

### 1.1 What is it?

Model serving means running a model as a long lived service that other systems call over HTTP or gRPC. A serving process loads the weights into memory once and then answers many requests. Around it sit a load balancer health checks autoscaling monitoring and a release process for new model versions. Inference Endpoints package all of this. You can also build it yourself with FastAPI or use servers such as vLLM TGI or TEI.

### 1.2 Why does it exist?

A notebook that calls pipeline() once is not a product. Real traffic arrives in bursts machines fail and models get updated. Without serving practices a single slow request blocks others a crashed process goes unnoticed and a bad new model reaches every user at once.

### 1.3 Why should you learn it?

This closes the Deployment module. Whether you use the Hub hosted inference Endpoints or your own servers the same ideas decide whether users see fast correct answers. These skills also apply to any ML model not just Hugging Face ones.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Opening a restaurant is only the start. Every evening the kitchen must handle rush hour know when a cook is out sick and add a new dish without ruining dinner service. Model serving is that daily kitchen discipline for a deployed model: capacity health checks and careful menu changes.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery app in Chennai served its review classifier from one FastAPI process that loaded the model inside the request handler. Every request reloaded the weights so latency jumped to seconds at dinner time. A new model version was then swapped in for all users at once and it mislabelled Tamil and English mixed reviews. Loading the model once at start up adding a readiness check and rolling out new versions to 5 percent of users first fixed both problems.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> An Endpoint gives you machines and a URL. Serving practices decide how those machines behave under load during failures and during upgrades. You need them whether the machines are managed by Hugging Face or by your own team.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Serving process | A long running program that keeps the model in memory and answers requests |
| Latency p50 and p95 | The time within which 50 percent and 95 percent of requests finish |
| Throughput | Requests or tokens handled per second |
| Batching | Running several inputs through the model together to use the hardware better |
| Liveness check | A cheap endpoint showing the process is alive such as /health |
| Readiness check | An endpoint showing the model is loaded and the instance can take traffic such as /ready |
| Load balancer | Spreads requests across several instances and skips unhealthy ones |
| Canary release | Sending a small share of traffic to a new model version before everyone gets it |
| Rollback | Switching traffic back to the previous version when the new one misbehaves |

### 3.2 Fundamental principles

Load the model once and reuse it. Measure tail latency not just the average because users feel the slow requests. Never send all traffic to a new model version at once. Make every response traceable to a model id and revision. These four habits matter more than which framework you pick.

![An Endpoint covered in the previous lesson being one way to deploy a dedicated serving setup compared with Model Serving being the broader discipline of keeping any deployment reliable over time](../images/model-serving/1785946290856-90914126.png)

*This comparison shows exactly how Model Serving sits above a specific deployment choice like an Endpoint covering the ongoing reliability work around it.*

### 3.3 Important components

- The serving process such as a FastAPI app or a dedicated server like vLLM TGI or TEI.
- Liveness and readiness endpoints that the platform checks.
- A load balancer and autoscaler in front of several instances.
- Metrics and logs for latency errors throughput and model version.
- A release process with canary traffic and quick rollback.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - At start up the process downloads a pinned model revision loads it and runs one warm up prediction.
> - The readiness check starts returning OK and the load balancer sends traffic.
> - Requests are validated batched and run through the model.
> - Each response is logged with latency and model version.
> - New versions get a small canary share of traffic and are promoted only if metrics hold.

### 4.2 Internal processing

Inside one instance a request is parsed and validated then tokenised and sent to the model. On a GPU a server like vLLM or TGI keeps a queue and merges requests into batches continuously so the GPU stays busy. For a CPU classifier a simple batch per request is often enough. The output is decoded into labels or text and returned as JSON. The first request after start up is slower because of lazy initialisation which is why serving code runs a warm up call.

![A model deployed behind a serving layer incoming requests load balanced across available serving instances health checks and monitoring watching for failures or slowdowns reliable predictions keeping flowing even as traffic changes over time](../images/model-serving/1785946292604-619559542.png)

*This flow is exactly the ongoing process behind keeping a deployed model reliably serving real traffic over time.*

### 4.3 Data flow

A user request goes to the load balancer then to a healthy instance then through tokenisation the model and post processing and back. Metrics flow from each instance to a monitoring system. Model files flow from the Hub to each instance only at start up when it loads a pinned revision.

![Why good model serving practice matters for real users including keeping predictions available even during traffic spikes or partial failures supporting rolling out a new model version safely without downtime and providing visibility into latency errors and usage over time](../images/model-serving/1785946294370-61215463.png)

*Recognizing these benefits together is exactly why model serving is treated as an ongoing discipline not a one-time deployment step.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Users call your product API. The product API calls the model service through a load balancer. Behind it several identical instances each hold the model in memory. An autoscaler adds instances when latency or queue length rises. A router can send a small share of traffic to instances running the next model version. Prometheus style metrics and logs feed dashboards and alerts.

![Many users sending prediction requests to a live product a load balancer distributing requests across multiple serving instances serving instances running the model and returning predictions monitored continuously reliable predictions delivered back to users at real production scale](../images/model-serving/1785946296043-483700504.png)

*This end-to-end view is exactly how model serving keeps a deployed model reliable at real production scale not just for a single request.*

### 5.2 Component interaction

- It builds on Inference Endpoints from the previous lesson which handle the machines load balancer and autoscaling for you.
- It uses the Model Hub because every instance loads a pinned repo revision at start up.
- The next module is the Hugging Face Ecosystem review which starts with the Transformers library that runs inside most serving code.

### 5.3 Scalability considerations

Scale out by adding instances and scale up by using bigger hardware. Batching raises throughput but can add a little latency per request so tune batch size against your p95 target. Large models are often limited by GPU memory so the number of requests in flight is capped. Autoscale on latency or queue length rather than CPU alone because GPU bound services can be overloaded while CPU looks idle.

### 5.4 Where it fits in production

Serving sits between your product backend and the model files. Training produces versions in the Hub. Serving decides which version real users get. Monitoring closes the loop by showing whether that version behaves well.

---

## 6. Examples

### 6.1 Beginner example

Averages hide slow requests. This example takes 20 request latencies from a log and compares the average with p50 and p95. Two slow requests barely move p50 but they dominate p95 which is what an unlucky user feels.

```python
import numpy as np

latencies_ms = np.array([42, 45, 39, 51, 47, 44, 40, 300, 43, 46, 48, 41, 45, 44, 280, 43, 42, 47, 46, 45])

print("average:", round(latencies_ms.mean(), 1), "ms")
print("p50:", np.percentile(latencies_ms, 50), "ms")
print("p95:", np.percentile(latencies_ms, 95), "ms")
print("slow requests:", int((latencies_ms > 200).sum()), "of", len(latencies_ms))
```

```text
average: 68.9 ms
p50: 45.0 ms
p95: 281.0 ms
slow requests: 2 of 20
```

### 6.2 Intermediate example

A canary release sends a fixed share of users to the new model version. Hashing the user id keeps each user on the same version across requests so their experience stays consistent. The share is close to the target but not exact for a sample of 1000 users.

```python
import hashlib

def pick_version(user_id, canary_percent):
    bucket = int(hashlib.sha256(user_id.encode()).hexdigest(), 16) % 100
    return "v2" if bucket < canary_percent else "v1"

users = [f"user-{n}" for n in range(1000)]
for percent in (5, 25, 100):
    on_v2 = sum(pick_version(u, percent) == "v2" for u in users)
    print(f"canary {percent}%: {on_v2} of {len(users)} users on v2")

print(pick_version("user-42", 25), pick_version("user-42", 25))
```

```text
canary 5%: 40 of 1000 users on v2
canary 25%: 259 of 1000 users on v2
canary 100%: 1000 of 1000 users on v2
v1 v1
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team releases sentiment model v2 to 5 percent of users using the hashing approach above. For a day they compare p95 latency error rate and the share of each label between v1 and v2. The numbers hold so they move to 25 percent and then 100 percent. Had v2 misbehaved setting the canary share back to 0 would have rolled it back in seconds.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a small but production shaped serving app with FastAPI and a Transformers pipeline. Save it as app.py and run uvicorn app:app --host 0.0.0.0 --port 8000. It loads a pinned model once at start up warms it up exposes liveness and readiness checks validates input size and returns latency and model version with every prediction. The default model downloads from the Hub. Set MODEL_ID and MODEL_REVISION to serve your own model.

```python
import os
import time
from contextlib import asynccontextmanager

from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field
from transformers import pipeline

MODEL_ID = os.getenv("MODEL_ID", "distilbert/distilbert-base-uncased-finetuned-sst-2-english")
MODEL_REVISION = os.getenv("MODEL_REVISION", "main")
state = {}


@asynccontextmanager
async def lifespan(app):
    classifier = pipeline("text-classification", model=MODEL_ID, revision=MODEL_REVISION)
    classifier("warm up")
    state["classifier"] = classifier
    yield
    state.clear()


app = FastAPI(lifespan=lifespan)


class PredictRequest(BaseModel):
    texts: list[str] = Field(min_length=1, max_length=32)


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/ready")
def ready():
    if "classifier" not in state:
        raise HTTPException(status_code=503, detail="model not loaded")
    return {"status": "ready", "model": MODEL_ID, "revision": MODEL_REVISION}


@app.post("/predict")
def predict(request: PredictRequest):
    start = time.perf_counter()
    outputs = state["classifier"](request.texts, batch_size=8, truncation=True)
    latency_ms = round((time.perf_counter() - start) * 1000, 1)
    return {
        "model": MODEL_ID,
        "revision": MODEL_REVISION,
        "latency_ms": latency_ms,
        "predictions": outputs,
    }
```

### 7.2 Code explanation

- The lifespan function loads the pipeline once when the server starts and runs a warm up call so the first real user does not pay the start up cost.
- /health only says the process is alive. /ready returns 503 until the model is loaded so a load balancer or Kubernetes readiness probe does not send traffic too early.
- PredictRequest limits each call to between 1 and 32 texts. Larger or empty requests get a 422 error instead of overloading the model.
- The pipeline runs the texts in batches of 8 with truncation so very long reviews cannot crash the model.
- Every response carries the model id revision and latency which makes logs and canary comparisons easy.
- The endpoints are plain def functions so FastAPI runs them in a thread pool and model work does not block the event loop.

### 7.3 Best coding practices

- Load models at start up never inside the request handler.
- Pin MODEL_REVISION to a tag or commit hash in production.
- Separate liveness from readiness.
- Limit input size and set timeouts on callers.
- Return and log the model version with each prediction.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- FastAPI with Uvicorn for custom Python serving of smaller models.
- vLLM and SGLang for high throughput large language model serving with continuous batching.
- Text Generation Inference (TGI) from Hugging Face for LLM serving and Text Embeddings Inference (TEI) for embedding models.
- NVIDIA Triton Inference Server and Ray Serve for multi model and multi framework serving.

### 8.2 Frameworks

Kubernetes runs serving containers with readiness probes rolling updates and horizontal autoscaling. Service meshes or API gateways handle traffic splitting for canary releases. Managed options such as Inference Endpoints and cloud ML platforms provide the same pieces without running the cluster yourself.

### 8.3 Tools

Prometheus collects metrics and Grafana shows dashboards and alerts. Load testing tools such as Locust or k6 tell you how many requests per second one instance can handle before p95 latency breaks your target.

### 8.4 When to use each

Use FastAPI for small classifiers and simple APIs. Use vLLM SGLang or TGI for chat and generation models on GPUs. Use TEI for embeddings. Use a managed Endpoint when you do not want to run the infrastructure.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Users get steady latency even during traffic spikes.
- Failed instances are taken out of rotation automatically.
- New model versions can be released and rolled back safely.
- Metrics show cost and performance per version.

### 9.2 Drawbacks

- Running your own serving stack needs engineering time and on call support.
- GPU instances are expensive when idle.
- Each extra component such as the load balancer or router adds another thing that can fail.

### 9.3 Trade-offs

Bigger batches raise throughput but add latency. More replicas lower latency but cost more. Managed serving saves effort but gives less control. Pick targets first (for example p95 under 300 ms) and tune toward them.

### 9.4 Common mistakes

- Loading the model per request.
- Watching only average latency.
- Using one health endpoint that returns OK before the model has loaded.
- Releasing a new model version to all users at once.
- Not recording which model version produced a prediction.

---

## 10. Best Practices

### 10.1 Industry standards

Pinned model versions liveness and readiness probes canary releases with fast rollback and p95 or p99 latency targets are standard practice for serving models in production.

### 10.2 Optimization techniques

Batch requests use half precision or quantised weights on GPUs pick smaller models where accuracy allows and cache answers to repeated inputs. For LLMs use servers with continuous batching such as vLLM or TGI.

### 10.3 Performance recommendations

Load test one instance to find its safe requests per second then set autoscaling with headroom. Keep instances warm for user facing traffic and measure latency from the caller's side as well as inside the server.

---

## 11. Real Company Usage

### 11.1 vLLM

vLLM started at UC Berkeley and introduced PagedAttention to manage the attention key value cache efficiently. It is open source and widely used to serve open LLMs and many managed platforms offer it as a serving engine.

### 11.2 Hugging Face TGI and TEI

Hugging Face open sourced Text Generation Inference for LLMs and Text Embeddings Inference for embedding models. Both expose HTTP APIs with health routes and metrics and both can run on Inference Endpoints or your own machines.

### 11.3 Kubernetes probes

Kubernetes documents separate liveness and readiness probes which is the same split as /health and /ready in the code above. Most self hosted model serving setups rely on these probes to keep traffic away from instances that are still loading a model.

### 11.4 Production architecture

A typical setup has a gateway a load balancer several serving instances with pinned model versions an autoscaler a canary router and dashboards for latency errors and label distribution per version.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Turn the complete implementation into a small service and test it like a production team would.

### 12.2 Step-by-step implementation

1. Run app.py with uvicorn and call /health /ready and /predict with curl.
2. Write a short script that sends 200 requests and records each latency.
3. Compute p50 and p95 with the beginner example code.
4. Start a second copy with MODEL_REVISION set to another tag and use the canary function to split traffic between the two ports.
5. Compare latency and label share between versions and decide whether to promote.

### 12.3 Production-ready approach

A production-ready version packages the app in a container sets readiness probes in Kubernetes or uses a managed Endpoint exports metrics to Prometheus and releases new revisions through a canary with automatic rollback on error spikes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are loading the model on every request returning ready before the model is loaded running out of GPU memory under concurrent requests and unbounded input sizes that make one request take seconds.

### 13.2 Debugging techniques

Compare p50 and p95 to tell general slowness from a few slow requests. Check logs for the model revision behind bad predictions. Reproduce slow inputs locally with the same pipeline and batch size. Watch GPU memory with nvidia-smi during a load test.

### 13.3 Monitoring

Track request rate p95 latency error rate instance count and GPU or CPU use. Also track the share of each predicted label per model version because a sudden shift often means a broken model or changed input data.

### 13.4 Logging

Log a request id model id revision latency and status for each call. Keep raw user text out of logs unless you need it and are allowed to store it.

### 13.5 Security

Put the service behind authentication validate and limit input size keep it on a private network where possible and use read only Hub tokens on serving machines.

### 13.6 Cost optimization

Right size instances from load tests autoscale down at night batch requests and use smaller or quantised models where accuracy allows. Scale to zero only where cold starts are acceptable.

---

## 14. Summary

### 14.1 Key takeaways

- Model serving keeps a loaded model answering requests reliably under real traffic.
- Load once warm up and separate liveness from readiness.
- Watch p95 latency not just the average.
- Release new versions with a canary and keep rollback quick.

### 14.2 Important points to remember

- Pin model revisions and return the version with every prediction.
- Use vLLM SGLang or TGI for LLMs and FastAPI for small models.
- The next module reviews the Hugging Face ecosystem starting with the Transformers library.

### 14.3 Quick revision

Model serving is the runtime discipline around a deployed model: load once batch measure tail latency check readiness and roll out versions with canaries. The next module reviews the Hugging Face ecosystem starting with the Transformers library.

