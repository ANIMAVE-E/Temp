# Real-Time Prediction

*AI Engineer › Machine Learning Fundamentals › Model Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/real-time-prediction

The previous lesson covered batch prediction processing large volumes on a schedule. Real-Time Prediction handles the opposite case: answering a single request instantly the moment it arrives.

![A single request calling the model immediately and receiving a prediction right away](../images/real-time-prediction/1785842580141-333221866.png)

*This is exactly what real-time prediction does: it returns a prediction immediately in response to a single request.*

---

## 1. Introduction

### 1.1 What is it?

Real-time prediction also called online prediction serves individual requests instantly typically within milliseconds by keeping a model loaded and ready to respond at any moment.

The client sends one request such as a single transaction to an HTTP endpoint and waits for the answer. The prediction uses the freshest data available at that moment which batch scores computed last night cannot do.

### 1.2 Why does it exist?

Some use cases genuinely need an immediate answer like fraud detection during a live transaction. Real-time prediction exists specifically to serve exactly these time-sensitive needs.

### 1.3 Why should you learn it?

Real-time prediction is essential for interactive applications making it one of the most common ways machine learning models are actually deployed in user-facing products.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A credit card company needs to decide whether to approve or block a transaction the instant it happens not hours later in an overnight batch job. Real-time prediction is what makes this kind of instant decision possible.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A product team building a live chat assistant needs the underlying model to respond within a fraction of a second to keep the conversation feeling natural. Real-time prediction is the only approach that can meet this need.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without real-time prediction any application requiring an instant decision like fraud detection or live recommendations simply could not function.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Latency | How long it takes to return a prediction after a request arrives |
| p50 and p95 latency | The time within which 50 percent or 95 percent of requests finish. Teams set targets on p95 or p99 because averages hide slow requests |
| Throughput | How many requests per second the service can handle |
| Always on service | A server that stays running continuously ready to handle requests at any time |
| API endpoint | The specific address a client sends prediction requests to such as POST /predict |
| Timeout and fallback | A limit on how long the caller waits and the default answer it uses if the model does not reply in time |

### 3.2 Fundamental principles

Real-time prediction keeps a model loaded in memory continuously so each incoming request only needs to run through the inference pipeline once without any startup delay.

![A client sending a single prediction request the server loading the model once and keeping it ready and a prediction returned in milliseconds](../images/real-time-prediction/1785754614397-74972981.png)

*This always-ready approach is what makes millisecond-level response times possible for real-time prediction.*

### 3.3 Important components

- The always-on server keeping the model loaded and ready continuously.
- The API endpoint the specific address clients send requests to.
- Latency the critical performance metric measuring response speed.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Start a server that loads the trained model once at startup.
> - Expose an API endpoint that accepts prediction requests.
> - For each incoming request run it through the inference pipeline immediately.
> - Return the prediction to the client within milliseconds.

### 4.2 Internal processing

Internally the model is loaded into memory once when the server starts avoiding the overhead of loading it fresh for every single incoming request.

A request's total latency is the sum of network time request parsing and validation feature lookup model computation and response serialization. For a small scikit-learn model the model call takes well under a millisecond so the surrounding code often dominates. Fetching features from a slow database is a very common cause of high latency.

### 4.3 Data flow

A single request flows into the always-running server through the inference pipeline and back out as a prediction all within a very short time window.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A batch system only needs to run its server during scheduled jobs but a real-time system must stay ready every second of the day. This represents a fundamentally different infrastructure commitment.

![Batch systems only running during scheduled jobs real-time systems needing to stay ready every second of the day and real-time requiring a fundamentally different infrastructure commitment](../images/real-time-prediction/1785754615938-726055685.png)

*This always-on requirement is the core architectural difference between real-time and batch prediction systems.*

### 5.2 Component interaction

- Real-time prediction uses the same inference pipeline covered two lessons ago wrapped in an always running server.
- It is the alternative to batch prediction covered in the previous lesson for use cases needing instant answers. Many systems mix both by precomputing heavy features in batch and combining them with fresh request data online.
- Monitoring covered next becomes especially critical for real-time systems since failures affect users immediately.

### 5.3 Scalability considerations

Real-time systems often scale horizontally by running multiple server instances behind a load balancer. Because each instance holds its own copy of the model the model's memory size directly limits how many instances fit on one machine.

### 5.4 Where it fits in production

Real-time prediction powers most interactive user-facing machine learning features like fraud detection live recommendations and chat assistants.

---

## 6. Examples

### 6.1 Beginner example

Training and saving a small fraud model that the API in section 7.1 will load. Run this script once before starting the server.

```python
import joblib
import numpy as np
import pandas as pd
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

rng = np.random.default_rng(1)
train = pd.DataFrame({
    "amount": rng.uniform(100, 50_000, 1000),
    "txns_last_hour": rng.integers(0, 15, 1000).astype(float),
})
is_fraud = ((train["amount"] > 30_000) & (train["txns_last_hour"] > 8)).astype(int)

pipeline = make_pipeline(StandardScaler(), LogisticRegression()).fit(train, is_fraud)
joblib.dump(pipeline, "fraud_pipeline.joblib")
print("Saved fraud_pipeline.joblib")

```

Expected output:

```text
Saved fraud_pipeline.joblib
```

### 6.2 Intermediate example

Calling the endpoint and measuring its latency. FastAPI's TestClient sends requests to the app inside the same process so you can check responses and timings without starting a real server. It needs the httpx package installed.

```python
import time

import numpy as np
from fastapi.testclient import TestClient

from app import app

with TestClient(app) as client:
    print(client.post("/predict", json={"amount": 45000, "txns_last_hour": 12}).json())
    print(client.post("/predict", json={"amount": 800, "txns_last_hour": 1}).json())
    print("Bad input status:", client.post("/predict", json={"amount": -5, "txns_last_hour": 1}).status_code)

    timings = []
    for _ in range(200):
        start = time.perf_counter()
        client.post("/predict", json={"amount": 2500, "txns_last_hour": 3})
        timings.append((time.perf_counter() - start) * 1000)

print(f"p50 latency: {np.percentile(timings, 50):.1f} ms")
print(f"p95 latency: {np.percentile(timings, 95):.1f} ms")

```

Example output on one laptop. The two predictions and the 422 status are fixed while the latency numbers depend on your machine.

```text
{'fraud_probability': 0.969, 'block': True}
{'fraud_probability': 0.0, 'block': False}
Bad input status: 422
p50 latency: 2.0 ms
p95 latency: 2.5 ms
```

The negative amount is rejected with status 422 by Pydantic before the model ever runs. A p95 of a few milliseconds is fine here but this test skips the network so real latency will be higher.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> UPI and card payment fraud checks run in real time while the payment is being authorised. The fraud service has a strict time budget of a fraction of a second. If it does not answer in time the payment system falls back to a rule based decision so a slow model never blocks every payment.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete real-time prediction API using FastAPI. Save it as app.py next to the fraud_pipeline.joblib file created in section 6.1 and start it with uvicorn app:app --port 8000.

```python
from contextlib import asynccontextmanager

import joblib
import pandas as pd
from fastapi import FastAPI
from pydantic import BaseModel, Field

models = {}


@asynccontextmanager
async def lifespan(app: FastAPI):
    models["fraud"] = joblib.load("fraud_pipeline.joblib")
    yield
    models.clear()


app = FastAPI(lifespan=lifespan)


class Transaction(BaseModel):
    amount: float = Field(gt=0, le=1_000_000)
    txns_last_hour: int = Field(ge=0)


@app.post("/predict")
def predict(txn: Transaction):
    features = pd.DataFrame([txn.model_dump()]).astype(float)
    probability = float(models["fraud"].predict_proba(features)[0, 1])
    return {"fraud_probability": round(probability, 3), "block": probability >= 0.5}

```

### 7.2 Code explanation

- The lifespan function runs once when the server starts and loads the model into the models dictionary. Every request then reuses that loaded model.
- Transaction is a Pydantic model so FastAPI reads the JSON body validates it and returns a 422 error for bad input such as a negative amount.
- model_dump turns the validated request into a dictionary which becomes a one row DataFrame with the same column names used in training.
- The response returns both the probability and the block decision so the caller can log the score and act on the decision.

### 7.3 Best coding practices

- Always load the model once at startup never on every individual request.
- Validate input with a Pydantic schema so malformed requests are rejected before reaching the model.
- Set a timeout in the calling service and define a safe fallback answer for when the model is slow or down.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- FastAPI and Flask popular Python frameworks for building real-time prediction APIs.
- TensorFlow Serving and NVIDIA Triton Inference Server specialized high performance model servers.
- BentoML Ray Serve and KServe for packaging models as scalable services.

### 8.2 Frameworks

Cloud platforms offer managed real-time endpoints such as Amazon SageMaker endpoints Google Vertex AI online prediction and Azure Machine Learning online endpoints which handle scaling and health checks for you.

### 8.3 Tools

Load balancers and container orchestration tools like Kubernetes are commonly used to scale real-time prediction services reliably.

### 8.4 When to use each

Use real-time prediction when an instant response is genuinely required. Use batch prediction covered in the previous lesson otherwise.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides instant predictions essential for interactive applications.
- Always up to date since it uses the freshest available input at request time.

### 9.2 Drawbacks

- Requires always-on infrastructure that is more expensive and complex than batch processing.
- Every failure affects users immediately requiring careful reliability engineering.

### 9.3 Trade-offs

Real-time prediction gives instant always-fresh answers. But it trades away the simplicity and lower cost that batch prediction offers when instant answers are not required.

### 9.4 Common mistakes

- Loading the model fresh on every single request instead of once at server startup causing unnecessary latency.
- Building a real-time system for a use case that actually could have used simpler cheaper batch prediction.

---

## 10. Best Practices

### 10.1 Industry standards

Reserve real-time prediction for use cases genuinely requiring an instant response using batch prediction otherwise.

### 10.2 Optimization techniques

Keep the model loaded in memory precompute slow features and keep per request work small. For larger models consider exporting to ONNX Runtime and batching concurrent requests together on the server.

### 10.3 Performance recommendations

Scale horizontally with multiple server instances behind a load balancer to handle high request volumes reliably.

---

## 11. Real Company Usage

### 11.1 Uber Michelangelo

Uber's engineering blog describes its Michelangelo platform which serves both batch and online predictions. Online models answer requests such as estimated delivery times in Uber Eats by combining precomputed features with fresh ones at request time.

### 11.2 Netflix

Netflix's published personalization architecture separates offline nearline and online computation. The online layer must respond quickly when a member opens the app so heavy work is pushed offline.

### 11.3 Payment fraud

Payment networks and gateways score transactions while they are being authorised. Public material from providers such as Stripe Radar describes scoring every payment in real time before it is approved.

### 11.4 Production architecture

Production real-time prediction systems commonly run several server instances behind a load balancer with autoscaling health checks a feature store for fast lookups and dashboards that track p95 latency and error rate.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a real-time prediction API using FastAPI and measure its response latency under load.

### 12.2 Step-by-step implementation

1. Train and save a model as a pipeline.
2. Build a FastAPI endpoint that loads the pipeline once and serves predictions.
3. Send several test requests and measure the response latency.
4. Discuss how the design would need to change to handle much higher traffic.

### 12.3 Production-ready approach

A production-ready approach deploys the real-time prediction service behind a load balancer with monitoring and automatic scaling in place.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is accidentally reloading the model on every request instead of once at startup causing unnecessarily high latency.

### 13.2 Debugging techniques

If latency is higher than expected check whether the model is being loaded fresh on every request rather than kept in memory.

### 13.3 Monitoring

Monitor latency error rate and request volume continuously for any real-time prediction service.

### 13.4 Logging

Log every request and response along with timing information to support debugging and performance analysis.

### 13.5 Security

Validate and rate-limit incoming requests to protect the real-time prediction service from malformed or abusive traffic.

### 13.6 Cost optimization

Use auto-scaling to match server capacity to actual traffic avoiding the cost of running unnecessarily large infrastructure at all times.

---

## 14. Summary

### 14.1 Key takeaways

- Real-time prediction serves individual requests instantly typically within milliseconds.
- It requires always-on infrastructure unlike scheduled batch processing.
- It is essential for interactive time-sensitive applications.

### 14.2 Important points to remember

- Load the model once at startup never on every request.
- Scale horizontally to handle high traffic reliably.
- Reserve real-time prediction for genuinely time-sensitive use cases.

### 14.3 Quick revision

Real-time prediction serves individual requests instantly by keeping a model always loaded and ready essential for interactive applications. The next lesson covers monitoring watching that this deployed system stays healthy over time.

