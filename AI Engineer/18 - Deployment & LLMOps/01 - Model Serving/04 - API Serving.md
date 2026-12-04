# API Serving

*AI Engineer › Deployment & LLMOps › Model Serving* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/api-serving

The previous lessons in this module covered three ways of running inference. Batch Inference scores large datasets on a schedule. Real-Time Inference answers one request at a time with low latency. Streaming Inference sends output token by token. This lesson looks at the layer all three need in practice. API Serving means putting a model behind a network API such as REST or gRPC so that any client application can call it.

![A client application needing a prediction a REST or gRPC API sitting in front of the model handling every request predictions returned over a standard well-understood web interface](../images/api-serving/1785947021357-425855175.png)

*This is exactly what API Serving provides: a standard well-understood interface between a client application and a served model.*

---

## 1. Introduction

### 1.1 What is it?

API Serving means running a model inside a server process that listens for network requests. A client sends input in an agreed format such as JSON over HTTP. The server validates it and runs the model and sends back a structured response. The client never sees the model's code or weights. It only sees the API contract.

### 1.2 Why does it exist?

A model loaded inside one Python application can only be used by that application. Other teams would have to copy the model and its dependencies into their own code. An API puts the model in one place so a web app and a mobile backend and a batch job written in any language can all reach the same version over the network.

### 1.3 Why should you learn it?

Almost every model you deploy as an AI engineer will be reached through an API. This includes your own fine tuned models and open source LLMs served with tools such as vLLM. It also includes agents like the LangGraph graphs you built earlier. Knowing how to design that API well decides how easy your model is to use and how safe it is to change. You already know FastAPI basics from the FastAPI section so this lesson focuses on what is different when the thing behind the endpoint is a model.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A restaurant menu lets any customer order the same dish the same way no matter who is cooking that day. The kitchen can change its chef or its recipe as long as the dish on the menu stays the same. An API is the menu for a model. Clients order a prediction in a fixed format and the team behind it can retrain or swap the model without the clients changing anything.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A food delivery startup had a review sentiment model loaded inside its Django web app. The customer support team then wanted the same sentiment scores inside their Node.js ticketing tool. Copying the model meant two versions drifting apart and two teams retraining separately. Wrapping the model in one REST API let both services call the same model and get the same answer. Only one team had to maintain it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Batch and real-time and streaming inference describe how predictions are produced and returned. API Serving is the contract that makes them reachable. It decides what input clients must send and what they get back. It also defines the errors they see and how the model can change without breaking them.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| REST API | A web API that uses HTTP methods such as POST with JSON bodies for requests and responses |
| gRPC | A framework from Google that sends compact binary Protocol Buffers messages over HTTP/2 and suits service to service calls |
| Request schema | The structure and limits a client's input must follow such as a Pydantic model |
| Response schema | The fixed shape of what the API returns including fields like model_version |
| Health endpoint | A simple route such as /health that load balancers and Kubernetes call to check the server is ready |
| API versioning | Putting a version such as /v1 in the path so breaking changes can ship as /v2 without breaking old clients |
| OpenAI compatible API | The /v1/chat/completions request and response format that many LLM servers copy so the same client library works with all of them |

### 3.2 Fundamental principles

Keep the contract stable and the model replaceable. Clients depend only on the request and response schema. Behind it you can retrain the model or quantise it or move it to a GPU without any client noticing. Load the model once when the server starts and not on every request because loading can take seconds or minutes for large models.

![Calling a model function directly inside one application being simple but not shareable across services compared with API Serving giving a standard interface any application or service can call remotely](../images/api-serving/1785947023653-860351556.png)

*This comparison shows exactly why real systems wrap a model in an API rather than embedding it directly in just one application.*

### 3.3 Important components

- The API server such as FastAPI on uvicorn that receives HTTP requests and routes them.
- The request and response schemas that define exactly what clients send and receive.
- The model object loaded once at startup and shared by all requests.
- A health endpoint and logging so the platform and your team can see whether the service is working.
- Error handling that turns failures into clear status codes such as 422 for bad input and 503 or 504 when the model is unavailable or slow.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A client sends a request to the model's API endpoint.
> - The API server validates and parses the request.
> - The underlying model runs inference and produces a prediction.
> - The API returns a structured response back to the client.

### 4.2 Internal processing

Inside the server a request passes through several steps. The framework parses the JSON body and validates it against the request schema. Bad input is rejected with a 422 before the model ever runs. Valid input reaches your endpoint function which calls the already loaded model. In FastAPI a normal def endpoint runs in a thread pool so a slow CPU bound model call does not block the event loop. An async def endpoint should only await non blocking work such as a call to a remote LLM API. The result is checked against the response schema and returned as JSON.

![A client sending a request to the model's API endpoint the API server validating and parsing the request the underlying model running inference and producing a prediction the API returning a structured response back to the client](../images/api-serving/1785947025370-748268969.png)

*This flow is exactly the practical process behind every API-served model prediction regardless of the specific inference pattern used.*

### 4.3 Data flow

Data flows from the client to the API layer and then to the model and back as a response. This separation matters in production. Clients written in any language can call the model. The schema makes integration predictable and easy to document because FastAPI generates OpenAPI docs at /docs automatically. The model can be retrained or replaced without changing client code as long as the contract stays the same.

![Why API Serving matters for real production systems including any application or service being able to call the model regardless of language a standard interface making integration predictable and well documented and the model being updatable independently without changing client code](../images/api-serving/1785947027305-32983592.png)

*Recognizing these benefits together is exactly why API Serving is the standard way to expose a model to real client applications.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Several client applications send requests to one shared API layer. In production that layer usually runs as several identical server processes behind a load balancer. Each process holds its own copy of the model in memory. Every client receives predictions through the same consistent interface whichever process handles its request.

![Multiple client applications needing model predictions requests sent to a shared API serving layer in front of the model the API server running inference and formatting a structured response every client receiving predictions through the same consistent interface](../images/api-serving/1785947029114-819219279.png)

*This end-to-end view is exactly how API Serving lets many different client applications share one consistent way of reaching a model.*

### 5.2 Component interaction

- The next lesson covers Model Endpoints which are the concrete URLs and managed endpoints clients use to reach a served model.
- Batch and real-time and streaming inference from earlier in this module all sit behind an API layer like this one.
- Docker and Kubernetes in the next module package and run this API server.
- Authentication and Rate Limiting are covered later in the Security and Governance module and protect this same API layer.

### 5.3 Scalability considerations

Model servers scale horizontally. You run several replicas of the same API server and put a load balancer in front which you will study later in the Inference Optimization module. Each replica loads the model so memory per replica sets how many fit on a machine. For LLMs a dedicated serving engine such as vLLM groups concurrent requests into batches on the GPU which raises throughput far more than adding Python worker processes.

### 5.4 Where it fits in production

Nearly every production model deployment exposes an API layer. Managed platforms such as Amazon SageMaker endpoints and Hugging Face Inference Endpoints give you this layer without writing a server. Writing your own with FastAPI gives you full control over validation and auth and response shape.

---

## 6. Examples

### 6.1 Beginner example

The smallest model API has one POST endpoint and one request schema. FastAPI's TestClient lets you call it without starting a server which is handy for learning and for tests.

```python
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel

app = FastAPI()

class PredictionRequest(BaseModel):
    text: str

@app.post("/predict")
def predict(request: PredictionRequest) -> dict:
    label = "positive" if "good" in request.text.lower() else "negative"
    return {"label": label}

client = TestClient(app)
response = client.post("/predict", json={"text": "The delivery was good"})
print(response.status_code, response.json())

# Output:
# 200 {'label': 'positive'}

```

### 6.2 Intermediate example

Real clients send bad input. Pydantic Field limits reject empty or oversized text with a 422 before the model runs. HTTPException returns a clear message for rules Pydantic cannot express.

```python
from fastapi import FastAPI, HTTPException
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field

app = FastAPI()
MAX_CHARS = 500

class PredictionRequest(BaseModel):
    text: str = Field(min_length=1, max_length=MAX_CHARS)

class PredictionResponse(BaseModel):
    label: str

@app.post("/predict", response_model=PredictionResponse)
def predict(request: PredictionRequest) -> PredictionResponse:
    if request.text.strip() == "":
        raise HTTPException(status_code=400, detail="text must contain more than spaces")
    label = "positive" if "good" in request.text.lower() else "negative"
    return PredictionResponse(label=label)

client = TestClient(app)
for body in [{"text": "good service"}, {"text": "   "}, {"text": ""}, {"message": "hi"}]:
    r = client.post("/predict", json=body)
    detail = r.json().get("detail")
    reason = detail if isinstance(detail, str) else (detail[0]["msg"] if detail else "")
    print(r.status_code, r.json() if r.status_code == 200 else reason)

# Output:
# 200 {'label': 'positive'}
# 400 text must contain more than spaces
# 422 String should have at least 1 character
# 422 Field required

```

Each failure gets a different status code and a message the client team can act on. A request with the wrong field name fails with Field required instead of crashing inside the model.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A company exposes one recommendation model through a single REST API. Its web app and mobile app and internal analytics service all call the same /v1/recommendations endpoint. When the data science team ships a better model they deploy it behind the same contract and the response's model_version field changes. No client code changes and analysts can still tell which model produced each result.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete model serving API. It loads a small scikit-learn sentiment model once at startup through FastAPI's lifespan handler. It exposes a health endpoint and accepts a batch of up to 32 texts. Each response includes the model version. The demo at the bottom calls it through TestClient. To serve it for real save it as app.py and run uvicorn app:app --port 8000.

```python
from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.testclient import TestClient
from pydantic import BaseModel, Field
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import make_pipeline

MODEL_VERSION = "sentiment-2026-11-01"
models = {}

def load_model():
    texts = ["great food and fast delivery", "loved the taste", "very good packing",
             "cold food and late delivery", "terrible taste", "very bad packing"]
    labels = ["positive", "positive", "positive", "negative", "negative", "negative"]
    return make_pipeline(TfidfVectorizer(), LogisticRegression()).fit(texts, labels)

@asynccontextmanager
async def lifespan(app: FastAPI):
    models["sentiment"] = load_model()
    yield
    models.clear()

app = FastAPI(title="Review Sentiment API", lifespan=lifespan)

class PredictRequest(BaseModel):
    texts: list[str] = Field(min_length=1, max_length=32)

class Prediction(BaseModel):
    label: str
    score: float

class PredictResponse(BaseModel):
    model_version: str
    predictions: list[Prediction]

@app.get("/health")
def health() -> dict:
    return {"status": "ok", "model_loaded": "sentiment" in models}

@app.post("/v1/predict", response_model=PredictResponse)
def predict(request: PredictRequest) -> PredictResponse:
    model = models["sentiment"]
    probabilities = model.predict_proba(request.texts)
    classes = model.classes_
    predictions = [
        Prediction(label=classes[row.argmax()], score=round(float(row.max()), 2))
        for row in probabilities
    ]
    return PredictResponse(model_version=MODEL_VERSION, predictions=predictions)

if __name__ == "__main__":
    with TestClient(app) as client:
        print(client.get("/health").json())
        r = client.post("/v1/predict", json={"texts": ["fast delivery and great taste", "late and cold"]})
        print(r.json())
        print(client.post("/v1/predict", json={"texts": []}).status_code)

# Output:
# {'status': 'ok', 'model_loaded': True}
# {'model_version': 'sentiment-2026-11-01', 'predictions': [{'label': 'positive', 'score': 0.55}, {'label': 'negative', 'score': 0.57}]}
# 422

```

### 7.2 Code explanation

- lifespan runs load_model once before the server accepts requests and clears it on shutdown so no request pays the loading cost.
- PredictRequest limits the batch to between 1 and 32 texts which protects the server from huge requests. The empty list returns 422.
- response_model makes FastAPI validate and document the output shape and model_version tells clients which model answered.
- predict is a plain def because scikit-learn is CPU bound. FastAPI runs it in a thread pool so it does not block other requests.
- The scores are low because the toy model is trained on only six sentences. A real model would be trained offline and loaded from a file or a model registry.

### 7.3 Best coding practices

- Validate incoming requests with strict schemas including length and batch limits.
- Load models once at startup and never inside the request handler.
- Version the route such as /v1 and return the model version in every response.
- Use def for CPU bound model calls and async def only for awaiting remote calls.
- Return clear structured errors with correct status codes.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- FastAPI with uvicorn for Python model APIs with built in validation and OpenAPI docs.
- grpcio and Protocol Buffers for fast internal service to service calls.
- vLLM and Hugging Face Text Generation Inference for serving open LLMs with an OpenAI compatible API.
- NVIDIA Triton Inference Server and TorchServe for serving many model formats over HTTP and gRPC.
- BentoML and Ray Serve for packaging and scaling model services in Python.

### 8.2 Frameworks

FastAPI is the common choice for custom Python model APIs because validation and docs come built in. Flask still works but you add validation yourself. For LLMs you usually do not write the inference server at all. You run vLLM or a managed endpoint and put a thin FastAPI layer in front for auth and logging and business rules.

### 8.3 Tools

curl and Postman are handy for trying an endpoint by hand. FastAPI's interactive docs at /docs let you send test requests from the browser. Load testing tools such as Locust or k6 tell you how many requests per second one replica can handle before latency climbs.

### 8.4 When to use each

Use REST with JSON when clients are varied such as browsers and mobile apps and partner systems. Use gRPC between internal services when you need lower overhead and strict typed contracts. Use an OpenAI compatible API for LLM serving so existing client libraries work without changes.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Any application or service can call the model regardless of its language.
- A standard interface makes integration predictable and easy to document.
- The model can be retrained or replaced behind the same contract.
- One place to add auth and logging and rate limits and monitoring.

### 9.2 Drawbacks

- An API layer adds network latency compared to a direct function call. This is usually a few milliseconds inside one data centre.
- It is a new service that must be deployed and secured and monitored.
- Schema changes must be managed carefully because many clients depend on them.

### 9.3 Trade-offs

API Serving trades a little latency and some operational work for a model that every service can share and that you can update in one place. For almost every team that trade is worth it.

### 9.4 Common mistakes

- Loading the model inside the request handler so every call takes seconds.
- Skipping request limits so one client can send a huge batch that runs the server out of memory.
- Calling a blocking model function inside an async def endpoint which freezes all other requests.
- Changing the response shape without a new version and breaking existing clients.
- Exposing the API publicly without authentication or rate limiting.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice is to wrap every production model in a versioned API with a documented schema and a health check. OpenAPI for REST and Protocol Buffers for gRPC are the usual ways to publish that contract.

### 10.2 Optimization techniques

Accept batches of inputs in one request when clients have many items. One call with 32 texts is much cheaper than 32 separate calls because the model can process them together.

### 10.3 Performance recommendations

Measure latency at the 95th and 99th percentile and not only the average. Keep payloads small. Choose gRPC for latency sensitive internal calls and keep CPU heavy work out of the event loop.

---

## 11. Real Company Usage

### 11.1 OpenAI

The OpenAI API is itself a model served through a public REST API. Its chat completions format became so common that many other servers copy it.

### 11.2 Google

Google released gRPC as open source in 2015 based on its internal RPC system. TensorFlow Serving which Google also open sourced exposes models over both gRPC and REST.

### 11.3 Uber

Uber's Michelangelo platform described in its public engineering blog serves trained models through an online prediction service that other Uber services call over the network.

### 11.4 Hugging Face

Hugging Face Inference Endpoints and its Text Generation Inference server expose models as HTTP APIs including an OpenAI compatible chat API.

### 11.5 NVIDIA

NVIDIA Triton Inference Server serves models from many frameworks over HTTP and gRPC using a standard inference protocol shared with KServe.

### 11.6 vLLM

vLLM is an open source LLM serving engine. Running vllm serve with a model name starts an OpenAI compatible server so code written for the OpenAI SDK can point at your own model by changing base_url.

### 11.7 Production architecture

A typical production architecture has a load balancer in front of several API server replicas. Behind them sits either an in process model or a dedicated inference server such as vLLM or Triton. Auth and logging and rate limiting live in the API layer so they apply to every client in the same way.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a ticket summary API for a support team. It puts an LLM behind your own REST endpoint with API key checks and input limits and clear errors. The LLM can be OpenAI or any OpenAI compatible server such as vLLM because the base URL comes from an environment variable.

### 12.2 Step-by-step implementation

1. Define SummaryRequest with length limits and SummaryResponse with the summary and model and token count.
2. Create one AsyncOpenAI client at startup with a timeout and a small retry count.
3. Write an async endpoint that awaits the LLM call since it is network bound.
4. Check an x-api-key header against keys loaded from the environment.
5. Map timeouts and rate limits and connection failures to 504 and 429 and 502.
6. Run it with uvicorn and call it with curl from a second terminal.

```python
import os
import secrets
from fastapi import Depends, FastAPI, Header, HTTPException
from openai import APIConnectionError, APITimeoutError, AsyncOpenAI, RateLimitError
from pydantic import BaseModel, Field

llm = AsyncOpenAI(
    base_url=os.getenv("LLM_BASE_URL", "https://api.openai.com/v1"),
    api_key=os.getenv("LLM_API_KEY", "missing-key"),
    timeout=20.0,
    max_retries=2,
)
LLM_MODEL = os.getenv("LLM_MODEL", "gpt-4o-mini")
CLIENT_KEYS = set(filter(None, os.getenv("CLIENT_KEYS", "").split(",")))

app = FastAPI(title="Ticket Summary API")

def check_key(x_api_key: str = Header(default="")) -> str:
    if not any(secrets.compare_digest(x_api_key, k) for k in CLIENT_KEYS):
        raise HTTPException(status_code=401, detail="invalid API key")
    return x_api_key

class SummaryRequest(BaseModel):
    ticket_text: str = Field(min_length=10, max_length=8000)

class SummaryResponse(BaseModel):
    summary: str
    model: str
    total_tokens: int

@app.get("/health")
def health() -> dict:
    return {"status": "ok"}

@app.post("/v1/summaries", response_model=SummaryResponse)
async def summarise(request: SummaryRequest, _: str = Depends(check_key)) -> SummaryResponse:
    try:
        completion = await llm.chat.completions.create(
            model=LLM_MODEL,
            temperature=0,
            max_completion_tokens=150,
            messages=[
                {"role": "system", "content": "Summarise the support ticket in two sentences for an agent."},
                {"role": "user", "content": request.ticket_text},
            ],
        )
    except APITimeoutError:
        raise HTTPException(status_code=504, detail="model timed out")
    except RateLimitError:
        raise HTTPException(status_code=429, detail="model is busy, retry later")
    except APIConnectionError:
        raise HTTPException(status_code=502, detail="model service unreachable")
    return SummaryResponse(
        summary=completion.choices[0].message.content,
        model=completion.model,
        total_tokens=completion.usage.total_tokens,
    )

```

Run it and call it like this after setting LLM_API_KEY and CLIENT_KEYS in your environment.

```bash
uvicorn summary_api:app --port 8000

curl -X POST http://localhost:8000/v1/summaries \
  -H "Content-Type: application/json" \
  -H "x-api-key: team-a-key" \
  -d '{"ticket_text": "I was charged twice for order 5521. Please refund one payment."}'

```

A call without the x-api-key header returns 401. A valid call returns a JSON object with a two sentence summary and the model name and total tokens. If the model takes longer than 20 seconds after retries the client gets a 504 with model timed out instead of hanging. To use a self hosted model set LLM_BASE_URL to your vLLM server such as http://localhost:8001/v1 and LLM_MODEL to the model it serves. No code change is needed.

### 12.3 Production-ready approach

A production ready version adds per key rate limits and structured logs with a request id. It also has a /health route for the load balancer and tests that use TestClient with the LLM call mocked. The API schema is published through the OpenAPI docs FastAPI generates so client teams can generate their own SDKs.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is changing the request or response schema without a new version and silently breaking existing clients. Another is a blocking model call inside an async def endpoint which makes the whole server stall under load.

### 13.2 Debugging techniques

When a client integration fails reproduce the exact request with curl and compare it with the schema in /docs. Read the 422 response body because it names the field and the rule that failed. For slow requests time the model call separately from the rest of the handler.

### 13.3 Monitoring

Monitor request volume and latency percentiles and error rate split by status code. A rise in 422s means a client changed its input. A rise in 5xx or 504 means the model or its server is struggling.

### 13.4 Logging

Log a request id with the status and latency and model version for every call. Be careful with logging full inputs and outputs since they may contain personal data. Mask or sample them instead.

### 13.5 Security

Require authentication on every model API. Compare keys in constant time with secrets.compare_digest and keep them in environment variables or a secrets manager rather than in code.

### 13.6 Cost optimization

Accept batches and cache results for repeated identical inputs. For LLM APIs cap max_completion_tokens and input length since cost grows with tokens.

---

## 14. Summary

### 14.1 Key takeaways

- API Serving puts a model behind a REST or gRPC contract that any client can call.
- Load the model once at startup and validate every request against a strict schema.
- Version the API and return the model version so the model can change safely.

### 14.2 Important points to remember

- Use def for CPU bound model calls and async def for awaiting remote LLM calls.
- Return clear status codes and secure the API with authentication before exposing it.
- The next lesson covers Model Endpoints which are the concrete addresses clients use to reach a served model.

### 14.3 Quick revision

API Serving exposes a model through a stable REST or gRPC contract with validation and versioning and clear errors. Clients in any language can then use it while the model behind it changes freely. The next lesson covers Model Endpoints which are the concrete addresses clients use to reach a served model.

