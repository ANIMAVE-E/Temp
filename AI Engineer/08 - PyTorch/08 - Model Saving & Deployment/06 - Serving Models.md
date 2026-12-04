# Serving Models

*AI Engineer › PyTorch › Model Saving & Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/pytorch/serving-models

The previous lesson covered model inference. That is running new inputs through a model inside your own Python code. This final lesson of the Model Saving & Deployment module covers serving models. Serving wraps a trained model in a live API endpoint that real applications can call at any time.

![A model that only runs inference when you manually call it serving wrapping it in a live always-available API endpoint resulting in any real application can request predictions on demand](../images/serving-models/1785936615820-639011474.png)

*This is exactly what serving a model does: turning a manually run inference script into a live always-available service anyone can call.*

---

## 1. Introduction

### 1.1 What is it?

Serving a model means loading it once inside a long running process and exposing it through an API endpoint. Any application can then send an input over HTTP or gRPC and get a prediction back. Nobody has to run a script by hand.

### 1.2 Why does it exist?

Model serving exists because a real application like a website or mobile app needs a genuinely live always-available way to request predictions not a manual script someone has to run by hand for every request.

### 1.3 Why should you learn it?

This closes out the Model Saving & Deployment module. It builds on saving and loading and running inference from the earlier lessons. It turns a working model into a service that a website or mobile app can depend on. Most AI engineering roles expect you to be able to build and debug such an endpoint.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant with a kitchen always staffed and ready to take orders serves customers far better than one where a chef only cooks if manually called in for each individual order. Serving a model gives predictions that same always-ready on-demand availability.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's data scientist had a working inference script but the product team had no way to actually use it inside their live application. Wrapping that same model in a simple API endpoint let the product team request real predictions directly turning a research result into an actual product feature.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Model inference covered in the previous lesson runs one prediction when manually called. Serving a model instead wraps that same logic into a live always-on endpoint useful for turning a working model into something a real application can actually depend on.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| API endpoint | A specific callable web address an application sends a request to for a prediction |
| Model server | The running process that keeps a model loaded and ready to handle incoming requests |
| Request and response | The input sent to the endpoint and the prediction it returns |

### 3.2 Fundamental principles

Running a manual inference script covered earlier is a one-off not genuinely live. Serving a model instead is a live always-on endpoint ready for real requests.

![Running a manual inference script covered earlier being a one-off not genuinely live compared with serving a model being a live always-on endpoint ready for real requests](../images/serving-models/1785936617737-967885477.png)

*This comparison shows exactly what serving adds: a real dependable always-available service not just a script someone has to remember to run.*

### 3.3 Important components

- The model server the running process keeping a model loaded and ready.
- The API endpoint the specific address applications send requests to.
- Request handling accepting new input and returning a prediction in real time.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load a trained model once when the service starts.
> - Expose an API endpoint accepting new input requests.
> - Each incoming request runs inference on the loaded model.
> - The prediction is returned to the caller in real time.

### 4.2 Internal processing

You load the model once at startup expose an API endpoint each incoming request runs inference on that loaded model and the prediction is then returned to the caller in real time.

![Loading a trained model once when the service starts exposing an API endpoint accepting new input requests each incoming request running inference on the loaded model prediction returned to the caller in real time](../images/serving-models/1785936619363-159783183.png)

*This flow is exactly the practical process behind serving a model as a live callable service.*

### 4.3 Data flow

There are three reasons to serve a model as a live endpoint instead of a manual script. Any application can request predictions on demand. The model stays loaded in memory so each request is fast. The service can be scaled to handle real production traffic.

Inside the server each request usually passes through the same steps. The JSON body is parsed and validated. The values are turned into a tensor. Inference runs with the model in eval mode and gradients off. The output tensor is turned back into plain numbers and sent back as JSON. Most bugs in serving code live in the first and last of these steps and not in the model itself.

![Why serve a model as a live endpoint instead of a manual script including letting any application request predictions on demand anytime keeping the model loaded once ready for many fast requests and supporting real production traffic at meaningful scale](../images/serving-models/1785936620997-335220640.png)

*Recognizing these benefits together is exactly what a developer needs to see why serving is the essential final step turning a model into a genuinely usable product feature.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Real users or systems needing live model predictions have a model loaded once and exposed through a serving framework. The API endpoint accepts requests and runs inference on demand delivering predictions reliably at production scale.

![Real users or systems needing live model predictions model loaded once and exposed through a serving framework API endpoint accepts requests and runs inference on demand predictions delivered reliably at production scale](../images/serving-models/1785936622613-276505379.png)

*This end-to-end view is exactly how model serving fits into a real production application delivering predictions to genuine users.*

### 5.2 Component interaction

- The next module covers Production PyTorch techniques such as quantization and profiling.
- This closes out the Model Saving & Deployment module following saving models loading models TorchScript ONNX export and model inference.
- It also connects to quantization and knowledge distillation in the Production PyTorch module. Both make a model smaller and faster before it is served at scale.

### 5.3 Scalability considerations

A serving system scales by running multiple copies of the model server behind a load balancer. Each copy loads the model once. On GPUs a single copy can also handle more traffic with dynamic batching which groups requests that arrive close together into one forward pass.

### 5.4 Where it fits in production

Every real deployed AI feature from a recommendation widget to a fraud check is ultimately backed by a model serving system running exactly this kind of live endpoint.

---

## 6. Examples

### 6.1 Beginner example

A small FastAPI service. The model loads once in the lifespan handler when the app starts. A Pydantic model validates the request so a wrong input gets a clear 422 error instead of crashing the model. FastAPI's TestClient lets you call the endpoints without starting a real server. In production you would run it with uvicorn app_file:app.

```python
from contextlib import asynccontextmanager

import torch
import torch.nn as nn
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field

models = {}


@asynccontextmanager
async def lifespan(app: FastAPI):
    torch.manual_seed(0)
    model = nn.Linear(4, 1)
    model.eval()
    models["price"] = model
    yield
    models.clear()


app = FastAPI(lifespan=lifespan)


class PredictRequest(BaseModel):
    features: list[float] = Field(min_length=4, max_length=4)


class PredictResponse(BaseModel):
    prediction: float


@app.get("/health")
def health():
    return {"status": "ok", "model_loaded": "price" in models}


@app.post("/predict", response_model=PredictResponse)
def predict(req: PredictRequest):
    x = torch.tensor([req.features], dtype=torch.float32)
    with torch.inference_mode():
        y = models["price"](x)
    return PredictResponse(prediction=round(y.item(), 4))


if __name__ == "__main__":
    with TestClient(app) as client:
        print(client.get("/health").json())
        ok = client.post("/predict", json={"features": [1.0, 2.0, 3.0, 4.0]})
        print(ok.status_code, list(ok.json().keys()))
        bad = client.post("/predict", json={"features": [1.0, 2.0]})
        print(bad.status_code)

# Output:
# {'status': 'ok', 'model_loaded': True}
# 200 ['prediction']
# 422
```

### 6.2 Intermediate example

A simple micro batcher. Requests wait in a queue for at most a few milliseconds. The worker then runs everything it has collected through the model in one batch and hands each caller its own result. This is the same idea that dedicated serving tools call dynamic batching.

```python
import asyncio

import torch
import torch.nn as nn

torch.manual_seed(0)
model = nn.Linear(4, 1)
model.eval()


class MicroBatcher:
    def __init__(self, model, max_batch=8, max_wait_ms=5):
        self.model = model
        self.max_batch = max_batch
        self.max_wait = max_wait_ms / 1000
        self.queue = asyncio.Queue()
        self.batch_sizes = []

    async def predict(self, features):
        future = asyncio.get_running_loop().create_future()
        await self.queue.put((features, future))
        return await future

    async def run(self):
        while True:
            items = [await self.queue.get()]
            deadline = asyncio.get_running_loop().time() + self.max_wait
            while len(items) < self.max_batch:
                timeout = deadline - asyncio.get_running_loop().time()
                if timeout <= 0:
                    break
                try:
                    items.append(await asyncio.wait_for(self.queue.get(), timeout))
                except asyncio.TimeoutError:
                    break
            x = torch.tensor([f for f, _ in items], dtype=torch.float32)
            with torch.inference_mode():
                out = self.model(x).squeeze(1).tolist()
            self.batch_sizes.append(len(items))
            for (_, future), value in zip(items, out):
                future.set_result(value)


async def main():
    batcher = MicroBatcher(model)
    worker = asyncio.create_task(batcher.run())
    requests = [[float(i), 1.0, 2.0, 3.0] for i in range(20)]
    results = await asyncio.gather(*(batcher.predict(r) for r in requests))
    worker.cancel()
    print("Requests answered:", len(results))
    print("Batch sizes used:", batcher.batch_sizes)


asyncio.run(main())

# Output:
# Requests answered: 20
# Batch sizes used: [8, 8, 4]
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A recommendation service runs a model server continuously loaded and ready handling thousands of prediction requests per second from the main application each returning a personalized recommendation in milliseconds.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a stripped down version of the request handling logic without any web framework. It shows the part that every serving framework wraps.

```python
import torch
import torch.nn as nn

# A simplified illustration of a basic model serving function

class SimpleModel(nn.Module):
    def __init__(self):
        super().__init__()
        self.linear = nn.Linear(4, 1)

    def forward(self, x):
        return self.linear(x)


model = SimpleModel()
model.eval()


def handle_prediction_request(input_values):
    x = torch.tensor([input_values], dtype=torch.float32)
    with torch.no_grad():
        prediction = model(x)
    return prediction.item()

if __name__ == "__main__":
    result = handle_prediction_request([1.0, 2.0, 3.0, 4.0])
    print("Simulated API request handled, prediction:", result)
    print("In a real deployment, this function would be wrapped by a web framework's route.")
```

### 7.2 Code explanation

- The model is loaded once outside the request-handling function exactly as a real serving system would do.
- handle_prediction_request represents what a real API route would call for every incoming request.
- Running this file simulates a single request being handled exactly what a live endpoint does continuously in production.

### 7.3 Best coding practices

- Load the model once at startup never inside the request-handling function itself avoiding repeated wasteful reloading.
- Validate incoming request data before running inference protecting the service from malformed input.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- FastAPI and Flask. These are lightweight Python web frameworks commonly used to build a simple model serving endpoint.
- NVIDIA Triton Inference Server and Ray Serve and KServe. These are dedicated serving tools with features such as dynamic batching and multiple model versions.
- TorchServe was the official PyTorch serving tool. It is no longer actively maintained so new projects usually pick one of the tools above.

### 8.2 Frameworks

Cloud platforms such as Amazon SageMaker and Google Vertex AI and Azure Machine Learning offer managed endpoints. They handle scaling and health checks for a deployed model.

### 8.3 Tools

Load testing tools such as Locust and k6 simulate many simultaneous requests. They confirm a serving system handles real production traffic before launch.

### 8.4 When to use each

Use FastAPI for a small service or an internal tool. Move to Triton or Ray Serve or a managed cloud endpoint when you need GPU batching or many models or very high traffic. For large language models specialised servers such as vLLM are the usual choice.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Serving a model lets any application request predictions on demand anytime without manual intervention.
- Keeping the model loaded once supports handling many fast requests efficiently.

### 9.2 Drawbacks

- Building and maintaining a reliable serving system adds real operational complexity beyond just training a model.
- A serving system must handle real-world concerns like scaling monitoring and failure recovery.

### 9.3 Trade-offs

Model serving trades some added operational complexity for turning a trained model into something a real application can genuinely depend on.

### 9.4 Common mistakes

- Loading the model inside the request handling function so it is reloaded for every request.
- Skipping input validation so a malformed request crashes the worker.
- Forgetting model.eval() in the server so dropout makes predictions random.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice loads a model once at service startup validates every incoming request and monitors latency and error rates continuously.

### 10.2 Optimization techniques

Batch incoming requests when latency requirements allow. Consider a TorchScript or ONNX export from earlier in this module for faster serving.

### 10.3 Performance recommendations

Load test a serving system before launch confirming it handles expected production traffic volume reliably.

---

## 11. Real Company Usage

### 11.1 Netflix

Netflix has described on its tech blog how personalisation models choose the rows and artwork shown to each member. Those models sit behind internal services that the apps call.

### 11.2 Uber

Uber has written publicly about Michelangelo its machine learning platform. It deploys models to an online prediction service used for things like estimated delivery times on Uber Eats.

### 11.3 Airbnb

Airbnb has written publicly about Bighead its end to end machine learning platform. One of its parts is model serving for features such as search ranking and pricing suggestions.

### 11.4 Spotify

Spotify has written about using Kubeflow and its own ML platform to train and deploy models. Personalised features such as Discover Weekly come out of these systems.

### 11.5 Stripe

Stripe Radar scores payments for fraud while the checkout is happening. A model server that responds quickly is essential there because a slow answer delays the payment.

### 11.6 Amazon

Amazon offers SageMaker endpoints as a public managed serving service. Teams outside Amazon use it to host their own PyTorch models behind an HTTPS endpoint.

### 11.7 Production architecture

A typical production architecture runs a dedicated model serving system often with multiple scaled instances behind a load balancer handling real high-volume production traffic reliably.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small model serving function and simulate handling several requests.

### 12.2 Step-by-step implementation

1. Load a trained model once outside any request-handling function.
2. Write a function accepting new input and returning a prediction exactly as a real API route would.
3. Simulate several different requests calling the function each time.
4. Discuss what changes would be needed to turn this into a genuine callable web API.

### 12.3 Production-ready approach

A production-ready approach loads the model once at startup validates every request monitors performance continuously and load tests before launch.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is accidentally reloading the model on every single request instead of once at startup causing dramatically slower response times.

### 13.2 Debugging techniques

When a serving endpoint feels slow check whether the model is genuinely being loaded once at startup rather than repeatedly per request.

### 13.3 Monitoring

Monitor request latency error rate and throughput continuously for a live serving system setting clear alerts for any meaningful degradation.

### 13.4 Logging

Log every request and its outcome supporting debugging auditing and capacity planning for the live service.

### 13.5 Security

Validate and sanitize every incoming request and restrict access to the serving endpoint appropriately for a system handling sensitive predictions.

### 13.6 Cost optimization

Scaling a serving system to match real request volume neither over- nor under-provisioned keeps infrastructure cost proportional to genuine demand.

---

## 14. Summary

### 14.1 Key takeaways

- Serving a model wraps it in a live always-available API endpoint for real applications to call.
- The model loads once at startup ready to handle many fast requests efficiently.
- Real production serving needs careful attention to scaling monitoring and reliability.

### 14.2 Important points to remember

- Always load the model once at startup and never inside the request handling function.
- Validate incoming requests and monitor performance continuously.
- The next module covers Production PyTorch techniques such as quantization and profiling.

### 14.3 Quick revision

Serving a model wraps it in a live always-available API endpoint letting any real application request predictions on demand at production scale. The next module covers Production PyTorch techniques like quantization and profiling.

