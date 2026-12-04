# Model Endpoints

*AI Engineer › Deployment & LLMOps › Model Serving* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/model-endpoints

The previous lesson API Serving showed how to put a model behind a REST or gRPC interface. This lesson covers Model Endpoints. An endpoint is the stable address clients call such as a URL or a named managed endpoint. Behind it one or more deployed model versions answer requests. Getting endpoints right is what lets you ship a new model without breaking anyone.

![An API serving layer covered in the previous lesson a model endpoint being the specific address clients actually call directly one clear stable web address reaching a specific model version](../images/model-endpoints/1785947110399-551344064.png)

*This is exactly what a Model Endpoint is: the specific stable address a client actually calls to reach a served model.*

---

## 1. Introduction

### 1.1 What is it?

A Model Endpoint is a named stable address that clients call to get predictions. Examples are https://ml.example.in/v1/churn or a managed endpoint named churn-prod on Amazon SageMaker. The endpoint is not the model itself. It is a pointer and a router. Behind it there can be one model version or several versions sharing traffic by weight.

### 1.2 Why does it exist?

Models change often while clients should change rarely. If every new model version came with a new URL every client team would need a code change and a release for each retrain. An endpoint separates the address clients depend on from the version that answers. You can then swap or test or roll back versions behind it.

### 1.3 Why should you learn it?

Managed platforms such as SageMaker and Vertex AI and Azure Machine Learning all organise serving around endpoints and deployments. Kubernetes based servers such as KServe do the same. Understanding endpoints and traffic splitting lets you roll out models safely and is a common topic in ML system design interviews. This lesson closes the Model Serving module before you package and run these services with Docker and Kubernetes in the next module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A bank's customer care number stays the same for years even though the people and systems answering it keep changing. When the bank tests a new call centre it routes only some callers there first. A model endpoint works the same way. The address stays fixed while the model version behind it changes and new versions can receive a small share of calls first.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A telecom company in India retrained its churn model every month. Each retrain used to be deployed at a new URL. The app team and the CRM team had to update their configuration each time and once a team forgot and kept calling a three month old model for weeks. Moving to one endpoint named churn-prod with versions behind it fixed this. New versions now start on 10 percent of traffic and are promoted only if their error rate and latency stay within limits.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> API Serving defines how a request and response look. Model Endpoints define where clients send them and which model version answers. Without a stable endpoint every model update becomes a client update and safe rollouts and quick rollbacks become very hard.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Endpoint | A stable named address such as a URL that clients call for predictions |
| Deployment or variant | One model version running behind an endpoint with its own compute such as a SageMaker production variant |
| Traffic splitting | Sending a set share of requests to each deployment by weight such as 90 and 10 |
| Canary release | Giving a new version a small share of real traffic first and increasing it only if metrics stay healthy |
| Shadow deployment | Sending a copy of live requests to a new version without returning its answers to clients so you can compare safely |
| Sticky routing | Hashing a user id so the same user always reaches the same version during a split |
| Pinned version | A versioned address or model snapshot name that never changes what it serves |

### 3.2 Fundamental principles

Keep the address stable and move versions behind it. Clients call one endpoint and the platform decides which deployment answers. Every response should say which version served it so results can be traced. Clients that need an exact version for testing or audits can call a pinned version address instead.

![API Serving covered in the previous lesson being the general concept of exposing a model over the web compared with Model Endpoints being the specific concrete addresses clients actually call to reach that API](../images/model-endpoints/1785947112539-473518150.png)

*This comparison shows exactly how Model Endpoints make the general API Serving concept concrete and addressable.*

### 3.3 Important components

- The endpoint address itself which clients store in their configuration.
- One or more deployments of different model versions each with its own compute.
- A router that applies the traffic weights or the sticky routing rule.
- Version information in every response such as an X-Model-Version header.
- Metrics per deployment so the versions can be compared fairly during a split.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A model version is deployed and attached to the endpoint.
> - Clients send requests to the endpoint address.
> - The router picks a deployment using the traffic weights or a sticky rule.
> - That deployment runs inference and the response carries its version.
> - Metrics are recorded per version so the team can promote or roll back.

### 4.2 Internal processing

Inside a managed endpoint the platform runs a router in front of the deployments. On SageMaker each request goes to a production variant chosen by weight and the response reports it in InvokedProductionVariant. On Vertex AI an endpoint has a traffic split map from deployed model to percentage. In your own FastAPI service the router is a small function that picks a model object before calling predict.

![A model deployed and given a stable endpoint clients sending requests directly to that endpoint's address the endpoint routing the request to the correct model version a prediction returning from the exact model version that endpoint points to](../images/model-endpoints/1785947114541-569376397.png)

*This flow is exactly the practical process behind how a client reliably reaches a specific model version through its endpoint.*

### 4.3 Data flow

Endpoints matter in production for three reasons. A stable address lets clients integrate once. Several versions can run at the same time behind one address. Traffic can move between them gradually so a bad model reaches only a few users before you catch it. Rolling back is then just a weight change and needs no client release.

![Why well-managed model endpoints matter for real production including a stable address letting clients integrate without worrying about internal changes multiple endpoints being able to point to different model versions at the same time and traffic being able to shift between endpoints gradually supporting safe rollouts](../images/model-endpoints/1785947116381-473436543.png)

*Recognizing these benefits together is exactly why teams manage endpoints carefully rather than treating them as an implementation detail.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Several client applications all call the same endpoint address. Behind it the router sends most requests to the stable version and a small share to the candidate. Each version runs on its own replicas. Clients that need a fixed version for testing call its pinned address directly.

![Several client applications calling specific model versions each client pointing to a specific stable model endpoint address each endpoint routing to the model version it was configured for predictions returned reliably from the exact version each client expects](../images/model-endpoints/1785947118222-259196838.png)

*This end-to-end view is exactly how model endpoints let multiple clients each reliably reach the specific model version they depend on.*

### 5.2 Component interaction

- The next module covers Deployment starting with Docker and Kubernetes which package and run the services behind these endpoints.
- This builds directly on API Serving from the previous lesson.
- Model Versioning and Rollbacks later in the course manage which version an endpoint points to and how to undo a bad release.
- A B Testing in the Evaluation and Reliability module uses traffic splitting to compare versions on business metrics.

### 5.3 Scalability considerations

Each deployment behind an endpoint scales on its own. During a 90 and 10 split the candidate needs far fewer replicas than the stable version. Plan capacity for the moment you shift to 50 and 100 percent so the candidate does not slow down just as it takes more traffic.

### 5.4 Where it fits in production

Production systems give each use case one endpoint such as churn-prod or support-summariser. They change the versions behind it through deployments rather than handing clients new addresses.

---

## 6. Examples

### 6.1 Beginner example

When you split traffic yourself route by a hash of the user id and not by a random number. The same user then always sees the same version which keeps their experience consistent and makes the comparison fair.

```python
import hashlib

def bucket(user_id: str) -> int:
    digest = hashlib.sha256(user_id.encode()).hexdigest()
    return int(digest[:8], 16) % 100

def pick_version(user_id: str, candidate_percent: int) -> str:
    return "v2" if bucket(user_id) < candidate_percent else "v1"

print("user-42 ->", [pick_version("user-42", 10) for _ in range(3)])

counts = {"v1": 0, "v2": 0}
for n in range(10000):
    counts[pick_version(f"user-{n}", 10)] += 1
print(counts)

# Output:
# user-42 -> ['v1', 'v1', 'v1']
# {'v1': 8969, 'v2': 1031}

```

user-42 lands on v1 every time and across 10,000 users close to 10 percent go to v2. A random number per request would send the same user to different versions on every call.

### 6.2 Intermediate example

Managed platforms do the split for you. This boto3 example creates one SageMaker endpoint with two production variants weighted 90 and 10. It then calls the endpoint and later moves the weights to 50 and 50 without touching any client. It needs an AWS account and two models already registered in SageMaker so treat it as a reference.

```python
import json
import boto3

sm = boto3.client("sagemaker", region_name="ap-south-1")
runtime = boto3.client("sagemaker-runtime", region_name="ap-south-1")

sm.create_endpoint_config(
    EndpointConfigName="churn-config-2026-11",
    ProductionVariants=[
        {"VariantName": "v1", "ModelName": "churn-model-v1", "InstanceType": "ml.m5.large",
         "InitialInstanceCount": 2, "InitialVariantWeight": 0.9},
        {"VariantName": "v2", "ModelName": "churn-model-v2", "InstanceType": "ml.m5.large",
         "InitialInstanceCount": 1, "InitialVariantWeight": 0.1},
    ],
)
sm.create_endpoint(EndpointName="churn-prod", EndpointConfigName="churn-config-2026-11")

response = runtime.invoke_endpoint(
    EndpointName="churn-prod",
    ContentType="application/json",
    Body=json.dumps({"tenure_months": 4, "monthly_bill": 799}),
)
print(response["InvokedProductionVariant"], json.loads(response["Body"].read()))

sm.update_endpoint_weights_and_capacities(
    EndpointName="churn-prod",
    DesiredWeightsAndCapacities=[
        {"VariantName": "v1", "DesiredWeight": 0.5},
        {"VariantName": "v2", "DesiredWeight": 0.5},
    ],
)

```

InvokedProductionVariant in the response tells you which version answered. update_endpoint_weights_and_capacities changes the split in place while the endpoint keeps serving.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team ships a retrained model by attaching it to the existing endpoint at 1 percent of traffic. They watch its error rate and latency and business metrics for a day. They then move to 10 and 50 and 100 percent. If any step breaks a limit they set the candidate's weight back to zero. Clients see the same address throughout and only the X-Model-Version header changes.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a self built endpoint in FastAPI. One stable address /v1/churn serves two model versions. Sticky routing sends 10 percent of users to v2 and every response carries an X-Model-Version header. A pinned address lets testers call a specific version directly and returns 404 for an unknown one.

```python
import hashlib
import os
from fastapi import FastAPI, Header, HTTPException, Response
from fastapi.testclient import TestClient
from pydantic import BaseModel

class ChurnModelV1:
    version = "churn-v1"
    def predict(self, tenure_months: int, monthly_bill: float) -> float:
        return 0.8 if tenure_months < 6 else 0.2

class ChurnModelV2:
    version = "churn-v2"
    def predict(self, tenure_months: int, monthly_bill: float) -> float:
        risk = 0.7 if tenure_months < 6 else 0.15
        return round(min(risk + (0.1 if monthly_bill > 1000 else 0.0), 1.0), 2)

MODELS = {"v1": ChurnModelV1(), "v2": ChurnModelV2()}
CANDIDATE_PERCENT = int(os.getenv("CANDIDATE_PERCENT", "10"))

def pick_version(user_id: str) -> str:
    bucket = int(hashlib.sha256(user_id.encode()).hexdigest()[:8], 16) % 100
    return "v2" if bucket < CANDIDATE_PERCENT else "v1"

app = FastAPI(title="Churn Endpoint")

class ChurnRequest(BaseModel):
    tenure_months: int
    monthly_bill: float

@app.post("/v1/churn")
def churn(body: ChurnRequest, response: Response, x_user_id: str = Header()) -> dict:
    key = pick_version(x_user_id)
    model = MODELS[key]
    response.headers["X-Model-Version"] = model.version
    return {"churn_probability": model.predict(body.tenure_months, body.monthly_bill)}

@app.post("/v1/churn/versions/{key}")
def churn_pinned(key: str, body: ChurnRequest, response: Response) -> dict:
    if key not in MODELS:
        raise HTTPException(status_code=404, detail=f"unknown model version {key}")
    model = MODELS[key]
    response.headers["X-Model-Version"] = model.version
    return {"churn_probability": model.predict(body.tenure_months, body.monthly_bill)}

if __name__ == "__main__":
    client = TestClient(app)
    body = {"tenure_months": 3, "monthly_bill": 499}
    for user in ["user-2", "user-7", "user-42"]:
        r = client.post("/v1/churn", json=body, headers={"x-user-id": user})
        print(user, r.headers["x-model-version"], r.json())
    r = client.post("/v1/churn/versions/v2", json=body)
    print("pinned", r.headers["x-model-version"], r.json())
    print(client.post("/v1/churn/versions/v9", json=body).status_code)

# Output:
# user-2 churn-v2 {'churn_probability': 0.7}
# user-7 churn-v1 {'churn_probability': 0.8}
# user-42 churn-v1 {'churn_probability': 0.8}
# pinned churn-v2 {'churn_probability': 0.7}
# 404

```

### 7.2 Code explanation

- MODELS holds both versions in memory. In a real service each would be loaded from a model registry at startup.
- pick_version hashes the user id so each user consistently reaches one version. CANDIDATE_PERCENT comes from the environment so the split changes without a code change.
- The X-Model-Version header tells clients and logs which version answered.
- /v1/churn/versions/{key} is the pinned address for tests and debugging.
- The two models give different probabilities for the same input which is exactly why you need to know which one served each request.

### 7.3 Best coding practices

- Keep the endpoint address stable and change the versions behind it.
- Use sticky routing by user id rather than random routing per request.
- Return the model version with every response and log it.
- Start a new version on a small share of traffic and move up in steps.
- Keep the split percentage in configuration so it can change without a deploy.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- boto3 for creating SageMaker endpoints and changing variant weights.
- The google-cloud-aiplatform SDK for Vertex AI endpoints and traffic splits.
- The azure-ai-ml SDK for Azure Machine Learning managed online endpoints with deployments and traffic allocation.
- Service meshes such as Istio for weighted routing between services on Kubernetes.

### 8.2 Frameworks

KServe on Kubernetes exposes each model as an InferenceService and supports canary rollouts with a canaryTrafficPercent setting. Seldon Core and BentoML also support running several model versions behind one service.

### 8.3 Tools

Load balancers which you will study later in the Inference Optimization module sit in front of the replicas of each deployment and spread requests across them. API gateways often hold the public endpoint address and add auth and rate limits before traffic reaches the model.

### 8.4 When to use each

Use one endpoint with one deployment for simple internal models. Add a second deployment with a traffic split when you need canary releases. Use shadow traffic when a wrong answer would be costly and you want to compare a new version before any user sees its output.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Clients integrate once and do not change when the model changes.
- New versions can be tested on real traffic with limited risk.
- Rollback is a weight change that takes effect in seconds or minutes.
- Per version metrics make comparisons between models fair.

### 9.2 Drawbacks

- Running two versions at once costs extra compute during the rollout.
- A misconfigured split can send users to the wrong version without anyone noticing.
- Small traffic shares produce few samples so problems can take time to show up in metrics.

### 9.3 Trade-offs

Endpoints with traffic splitting trade some extra cost and setup for safe releases and fast rollbacks. For models that real users depend on this trade is almost always worth it.

### 9.4 Common mistakes

- Giving every new model version a new address so every client must update.
- Splitting traffic randomly per request so one user sees different answers on each call.
- Moving all traffic to a new version at once with no canary step.
- Forgetting to return or log the model version which makes debugging impossible.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice keeps endpoint addresses stable for the life of a use case and treats model versions as deployments behind them. Managed platforms from AWS and Google and Microsoft all follow this model.

### 10.2 Optimization techniques

Use canary steps such as 1 then 10 then 50 then 100 percent with clear limits on error rate and latency at each step. Automate the rollback so it does not depend on someone watching a dashboard.

### 10.3 Performance recommendations

Monitor latency and errors for each version separately during a split. Compare them over the same time window because traffic patterns change through the day.

---

## 11. Real Company Usage

### 11.1 Amazon SageMaker

SageMaker real time endpoints can host several production variants with weights. Weights can be changed in place with UpdateEndpointWeightsAndCapacities.

### 11.2 Google Vertex AI

A Vertex AI endpoint can have several models deployed to it and a traffic split that sets the percentage each model receives.

### 11.3 Azure Machine Learning

Azure managed online endpoints hold several deployments with a traffic allocation. They also support mirrored traffic which copies requests to a new deployment for shadow testing.

### 11.4 KServe

KServe is an open source model serving platform on Kubernetes. Its InferenceService supports canary rollouts by sending a set percentage of traffic to the latest revision.

### 11.5 OpenAI

The OpenAI API offers model aliases that move to newer snapshots over time and dated snapshot names that stay fixed. This is the stable endpoint versus pinned version idea applied to LLMs and production apps usually pin a snapshot.

### 11.6 Hugging Face

Hugging Face Inference Endpoints give each deployed model a dedicated URL. You can update the model or hardware behind it while keeping that URL.

### 11.7 Production architecture

A typical production architecture has one public endpoint per use case behind an API gateway. A stable deployment takes most traffic while a candidate gets a small sticky share. Metrics and logs are tagged with the model version.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an automated canary rollout controller. It moves a candidate version through 1 then 10 then 50 then 100 percent of traffic. At each step it checks error rate and p95 latency against limits. It rolls back on the first breach. The metrics are simulated here so you can run it anywhere. In production observe_candidate would read real numbers from your monitoring system.

### 12.2 Step-by-step implementation

1. Define the rollout steps and the limits for error rate and p95 latency.
2. At each step send the step's share of traffic to the candidate and collect its metrics.
3. Check the metrics against the limits.
4. Roll back to the stable version on the first breach or move to the next step.
5. Retire the old version once the candidate serves 100 percent.

```python
import random
from dataclasses import dataclass

STEPS = [1, 10, 50, 100]
MAX_ERROR_RATE = 0.02
MAX_P95_MS = 300

@dataclass
class StepMetrics:
    requests: int
    errors: int
    p95_ms: float

def observe_candidate(requests: int, error_chance: float, rng: random.Random) -> StepMetrics:
    errors = sum(rng.random() < error_chance for _ in range(requests))
    p95 = round(210 + rng.uniform(-10, 10), 1)
    return StepMetrics(requests, errors, p95)

def healthy(m: StepMetrics) -> bool:
    return m.errors / m.requests <= MAX_ERROR_RATE and m.p95_ms <= MAX_P95_MS

def roll_out(candidate_error_chance: float, traffic_per_step: int = 20000, seed: int = 7) -> str:
    rng = random.Random(seed)
    for percent in STEPS:
        m = observe_candidate(traffic_per_step * percent // 100, candidate_error_chance, rng)
        print(f"{percent:>3}% to v2: {m.requests} requests, error rate {m.errors / m.requests:.2%}, p95 {m.p95_ms} ms")
        if not healthy(m):
            print("Rollback: v2 breached a limit, all traffic back to v1")
            return "v1"
    print("Rollout complete: v2 serves 100% and v1 can be retired")
    return "v2"

print("Good candidate")
roll_out(candidate_error_chance=0.006)
print("\nBad candidate")
roll_out(candidate_error_chance=0.05)

# Output:
# Good candidate
#   1% to v2: 200 requests, error rate 1.00%, p95 201.7 ms
#  10% to v2: 2000 requests, error rate 1.05%, p95 203.4 ms
#  50% to v2: 10000 requests, error rate 0.66%, p95 205.3 ms
# 100% to v2: 20000 requests, error rate 0.65%, p95 208.1 ms
# Rollout complete: v2 serves 100% and v1 can be retired
#
# Bad candidate
#   1% to v2: 200 requests, error rate 5.50%, p95 201.7 ms
# Rollback: v2 breached a limit, all traffic back to v1

```

The good candidate passes every step and is promoted. The bad candidate fails at 1 percent so only 200 requests ever reached it. That is the whole point of a canary. Note that 200 requests is a small sample. Real controllers also wait for a minimum number of requests or a minimum time at each step before deciding.

### 12.3 Production-ready approach

A production ready approach keeps one stable client facing endpoint and promotes versions through automated canary steps. It reads per version metrics from monitoring and rolls back automatically. It also records every weight change with who made it and why. Tools such as Argo Rollouts and Flagger implement this pattern on Kubernetes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a client configured with a pinned version address or an old snapshot name long after the team moved on. The client keeps getting predictions from an outdated model while everyone assumes it is on the latest one.

### 13.2 Debugging techniques

When predictions look wrong check the model version header or InvokedProductionVariant in the response first. Then call the pinned address of each version with the same input to see whether the difference comes from the model or from the request.

### 13.3 Monitoring

Track request count and error rate and latency percentiles for each version separately. Add a business metric such as conversion or complaint rate when possible because a model can be fast and error free yet still give worse answers.

### 13.4 Logging

Log the endpoint name and model version and a request id for every prediction. These fields let you rebuild what any user saw and compare versions after a rollout.

### 13.5 Security

Apply the same authentication and access control to every address including pinned and testing ones. Test endpoints that skip auth are a common way for data to leak.

### 13.6 Cost optimization

Remove the old deployment once the new one serves 100 percent and has been stable for an agreed period. On managed platforms an idle deployment still bills for its instances. Scale candidates to the minimum replicas while they take a small share.

---

## 14. Summary

### 14.1 Key takeaways

- A Model Endpoint is a stable address that routes requests to one or more deployed model versions.
- Traffic splitting and canary steps let a new version prove itself on a small share of real traffic first.
- Every response should carry the model version that produced it.

### 14.2 Important points to remember

- Keep addresses stable and move versions behind them.
- Route by user id hash for consistent splits and monitor each version separately.
- The next module covers Deployment starting with Docker which packages these model services.

### 14.3 Quick revision

A Model Endpoint is the stable address clients use while model versions change behind it through weighted deployments and canary rollouts. The next module covers Deployment starting with Docker which packages these model services so they run the same everywhere.

