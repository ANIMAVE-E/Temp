# Serverless Deployment

*AI Engineer › Deployment & LLMOps › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/serverless-deployment

Kubernetes covered in the previous lesson keeps your model containers running but you still pay for the cluster and its nodes even at 3 AM when nobody is calling the model. This lesson covers Serverless Deployment where the cloud provider owns the machines and starts copies of your code or container only when requests arrive. You pay for the time your code actually runs and nothing while it is idle.

![Model code without any server or container to manage directly the cloud provider running it only when a request arrives you pay only for the exact time the code actually ran](../images/serverless-deployment/1785947375982-536249867.png)

*This is exactly what Serverless Deployment provides: model code that runs on demand with no infrastructure to manage and no cost while idle.*

---

## 1. Introduction

### 1.1 What is it?

Serverless Deployment means you hand the cloud provider a function or a container image and it decides where and when to run it. There are still servers underneath. You simply never create or patch them. The platform starts instances when requests come in and stops them when traffic goes away. That last behaviour is called scaling to zero.

For AI engineers serverless comes in three common forms. Function platforms such as AWS Lambda and Azure Functions run a handler function on CPU. Serverless container platforms such as Google Cloud Run and Azure Container Apps run any container image and can scale it to zero. Serverless GPU platforms such as Modal and RunPod Serverless or Hugging Face Inference Endpoints with scale to zero switched on run model code on GPUs that are billed only while they work.

### 1.2 Why does it exist?

Most internal model APIs are idle most of the day. A document classifier used by an operations team might get a few hundred requests during office hours and nothing at night. Running even one always-on machine for it means paying for 24 hours to do perhaps 20 minutes of real work. Serverless exists so that infrequent and bursty workloads cost roughly what they use.

### 1.3 Why should you learn it?

Choosing between an always-on deployment and a serverless one is one of the first cost and latency decisions you make for any model. Knowing what cold starts and execution limits and per-request billing really mean lets you pick the right option and explain the choice to your team. Cost Monitoring later in this course builds on the billing model you learn here.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Owning a car means paying the EMI and insurance even on days it sits in the parking. Booking a cab means paying only for the rides you take. For a few rides a week the cab is cheaper. For someone who drives four hours every day owning the car wins. Serverless is the cab. An always-on deployment is the owned car.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Pune based insurance startup ran a claim document classifier on a small Kubernetes node pool. The model received about 2,000 requests a day almost all between 10 AM and 6 PM. The nodes cost the same at midnight as at noon. Moving the classifier to a serverless container platform with scale to zero cut the monthly bill by more than half. The trade-off was a delay of a few seconds on the first request of the morning while a new instance loaded the model.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Kubernetes covered in the previous lesson is built for steady traffic and gives you full control. Serverless is needed for the other end of the spectrum. It suits traffic that is low or unpredictable or spiky where paying for idle capacity would waste most of the money.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Function as a Service | A platform such as AWS Lambda that runs one handler function per request and manages everything else |
| Serverless container | A platform such as Cloud Run that runs your own container image on demand and can scale it to zero |
| Cold start | The extra delay when a new instance must start and load the model before it can answer |
| Warm instance | An instance that already has the model in memory and can answer immediately |
| Scale to zero | Running no instances at all when there is no traffic so idle cost is zero |
| Concurrency | How many requests one instance handles at the same time. Lambda handles one per instance while Cloud Run can handle many |
| Provisioned or minimum instances | Instances you pay to keep warm so that users do not hit cold starts |

### 3.2 Fundamental principles

With Kubernetes you decide how many replicas exist and the nodes are yours. With serverless the platform decides how many instances exist based on incoming requests. Each instance is disposable. It may be reused for many requests or thrown away after a few minutes of idleness. Your code therefore must load the model once per instance and keep no important state between requests.

Billing follows the same idea. Lambda charges per request plus memory multiplied by execution time in GB-seconds. Cloud Run and serverless GPU platforms charge per second of instance time. If no request arrives you pay nothing for compute.

![Kubernetes covered in the previous lesson requiring you to manage containers and cluster capacity yourself compared with Serverless Deployment where the cloud provider manages all infrastructure and you just provide code](../images/serverless-deployment/1785947379216-475257661.png)

*This comparison shows exactly what Serverless Deployment removes compared to managing your own Kubernetes cluster.*

### 3.3 Important components

- The deployable unit which is either a handler function or a container image holding the model server.
- The trigger which is usually an HTTPS endpoint or API gateway but can also be a queue message or a file landing in storage.
- The platform scaler which starts new instances when requests queue up and removes idle ones.
- Model storage such as the container image itself or object storage like S3 from which each new instance loads weights.
- Platform limits on memory and timeout and package size and GPU availability that decide which models fit at all.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - You package the model code as a function or a container image and deploy it.
> - A request reaches the platform endpoint.
> - If a warm instance is free the request goes straight to it.
> - If not the platform starts a new instance. The instance runs your start-up code and loads the model. This is the cold start.
> - The handler runs the prediction and returns the response.
> - The instance stays warm for a while in case more requests come and is shut down after a period of no traffic.

### 4.2 Internal processing

A cold start has two parts. First the platform must create the sandbox and pull your code or image. Then your own start-up code runs and loads the model into memory. For a small scikit-learn model the second part takes milliseconds. For a 500 MB transformer loaded from S3 it can take several seconds. For a multi-gigabyte LLM on a serverless GPU it can take from tens of seconds to a few minutes. This is why model loading must happen once per instance at start-up and never inside the per-request handler.

![Model code uploaded to a serverless platform a request arriving triggering the platform to run the code on demand the platform automatically provisioning whatever compute is needed a prediction returning and resources released right afterward](../images/serverless-deployment/1785947381006-319294766.png)

*This flow is exactly the practical process behind how serverless deployment runs model code only when actually needed.*

### 4.3 Data flow

Request data flows from the client through the platform endpoint to one instance and the response flows back the same way. Because instances come and go you should treat local disk and memory as a cache only. Anything that must survive such as request logs or user feedback or results of long jobs goes to an external store like a database or object storage or a queue. Long running work such as summarising a 200 page PDF is better sent to a queue and processed asynchronously because function platforms enforce a maximum run time.

![Why Serverless Deployment matters for certain model workloads specifically including no server or container infrastructure to manage directly automatically scaling to zero when there is no traffic at all and paying only for actual usage not idle reserved capacity](../images/serverless-deployment/1785947382827-221111067.png)

*Recognizing these benefits together is exactly why serverless deployment fits infrequent or unpredictable model workloads so well.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A client calls an HTTPS endpoint. The platform routes the call to a warm instance or starts a new one. Each instance loads model weights from its image or from object storage at start-up and then serves predictions. Logs and metrics go to the provider's monitoring service. When traffic drops to zero the instances are removed and the compute bill stops.

![A client sending an occasional or unpredictable request the request triggering a serverless function running the model code the cloud provider provisioning compute automatically only for that request a prediction returning and the underlying compute released immediately afterward](../images/serverless-deployment/1785947384881-356397056.png)

*This end-to-end view is exactly how serverless deployment handles unpredictable traffic without any idle always-on infrastructure.*

### 5.2 Component interaction

- This lesson is an alternative to Kubernetes from the previous lesson. Many teams run steady customer-facing models on Kubernetes and rare internal ones on serverless.
- Docker from earlier in this module still matters because serverless container platforms run the same images you built there.
- The next lesson covers GPU Deployment where you run large models on GPU machines. Serverless GPU platforms sit between the two ideas.
- Cost Monitoring later in the course tracks how per-request billing adds up as traffic grows.

### 5.3 Scalability considerations

Serverless platforms scale out quickly by adding instances but each new instance pays a cold start. A sudden spike of 500 requests can therefore produce many slow first responses at once. Account level concurrency limits also apply. AWS Lambda for example has a regional concurrency quota that you may need to raise. Cloud Run lets you set how many requests one instance handles at once and a maximum instance count so that a spike cannot run up an unlimited bill or overload your database.

### 5.4 Where it fits in production

Serverless fits internal tools and batch style triggers and prototypes and APIs with low or spiky traffic. It fits poorly for large models that need GPUs on function platforms and for strict latency targets where cold starts are unacceptable and for steady heavy traffic where an always-on deployment is cheaper per request. A common middle path is a serverless container platform with one minimum instance so the first user never waits for a cold start.

---

## 6. Examples

### 6.1 Beginner example

Here is an AWS Lambda style handler. The model is loaded lazily into a global variable the first time it is needed so warm requests reuse it. The sleep stands in for reading real weights from disk. Running it locally shows the cold start on the first request only.

```python
import json
import time

_model = None


def load_model():
    time.sleep(0.5)
    positive_words = {"good", "great", "love", "fast"}

    def predict(text):
        words = set(text.lower().split())
        return "positive" if words & positive_words else "negative"

    return predict


def get_model():
    global _model
    if _model is None:
        _model = load_model()
    return _model


def handler(event, context):
    try:
        text = json.loads(event.get("body") or "{}")["text"]
    except (json.JSONDecodeError, KeyError):
        return {"statusCode": 400, "body": json.dumps({"error": "send JSON with a text field"})}
    label = get_model()(text)
    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps({"label": label}),
    }


if __name__ == "__main__":
    for i, text in enumerate(["delivery was fast", "app keeps crashing", "great support"], start=1):
        start = time.perf_counter()
        response = handler({"body": json.dumps({"text": text})}, None)
        took = time.perf_counter() - start
        print(f"request {i}: {response['body']} in {took:.1f} s")
    print(handler({"body": "not json"}, None)["statusCode"])
```

Output:

```text
request 1: {"label": "positive"} in 0.5 s
request 2: {"label": "negative"} in 0.0 s
request 3: {"label": "positive"} in 0.0 s
400

```

Only request 1 paid the load time. On a real platform the same pattern holds per instance. Every new instance pays the load once and then serves warm requests quickly. The bad JSON request gets a clear 400 response instead of a crash.

### 6.2 Intermediate example

The real question is when serverless stops being cheaper. This script compares a Lambda style function with 2 GB memory and 300 ms per request against one small always-on instance. The rates are example list prices in US dollars and you should check current prices for your region. Free tiers and gateway charges are ignored.

```python
PRICE_PER_GB_SECOND = 0.0000166667
PRICE_PER_MILLION_REQUESTS = 0.20
ALWAYS_ON_PER_HOUR = 0.0832

MEMORY_GB = 2
SECONDS_PER_REQUEST = 0.3
DAYS = 30


def serverless_monthly(requests_per_day):
    requests = requests_per_day * DAYS
    compute = requests * MEMORY_GB * SECONDS_PER_REQUEST * PRICE_PER_GB_SECOND
    calls = requests / 1_000_000 * PRICE_PER_MILLION_REQUESTS
    return compute + calls


def always_on_monthly():
    return ALWAYS_ON_PER_HOUR * 24 * DAYS


print(f"{'requests/day':>12} {'serverless $':>13} {'always on $':>12}")
for per_day in [1_000, 10_000, 50_000, 100_000, 500_000]:
    print(f"{per_day:>12,} {serverless_monthly(per_day):>13.2f} {always_on_monthly():>12.2f}")

per_request = serverless_monthly(1) / DAYS
break_even = always_on_monthly() / DAYS / per_request
print(f"break even at about {break_even:,.0f} requests per day")
```

Output:

```text
requests/day  serverless $  always on $
       1,000          0.31        59.90
      10,000          3.06        59.90
      50,000         15.30        59.90
     100,000         30.60        59.90
     500,000        153.00        59.90
break even at about 195,764 requests per day

```

At a few thousand requests a day serverless costs almost nothing. Somewhere near 2 lakh requests a day the always-on machine becomes cheaper. Change the memory or the time per request and the break even point moves a lot which is why you should measure both before deciding.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A fintech team in Bengaluru runs three models. The fraud scoring model handles thousands of requests per minute so it stays on Kubernetes with always-on replicas. A KYC document classifier runs on Cloud Run with one minimum instance because branch staff use it all day but in bursts. A monthly report summariser runs as a serverless job triggered when a file lands in storage. Each model sits on the deployment style that matches its traffic.

---

## 7. Code Implementation

### 7.1 Complete implementation

Serverless container platforms such as Cloud Run run an ordinary web server inside your image. Here is a FastAPI model server written for that setting. The model loads once in the lifespan hook when the instance starts. Inputs are validated and a health route reports readiness. The test client at the bottom runs the full start-up and request cycle locally.

```python
import os
import time
from contextlib import asynccontextmanager

from fastapi import FastAPI
from pydantic import BaseModel, Field

state = {}


def load_model():
    positive_words = {"good", "great", "love", "fast"}
    return lambda text: "positive" if set(text.lower().split()) & positive_words else "negative"


@asynccontextmanager
async def lifespan(app):
    started = time.perf_counter()
    state["model"] = load_model()
    state["load_seconds"] = round(time.perf_counter() - started, 3)
    yield
    state.clear()


app = FastAPI(lifespan=lifespan)


class Review(BaseModel):
    text: str = Field(min_length=1, max_length=2000)


@app.get("/health")
def health():
    return {"ready": "model" in state}


@app.post("/v1/predict")
def predict(review: Review):
    return {"label": state["model"](review.text), "model_version": os.getenv("MODEL_VERSION", "dev")}


if __name__ == "__main__":
    from fastapi.testclient import TestClient

    with TestClient(app) as client:
        print(client.get("/health").json())
        print(client.post("/v1/predict", json={"text": "Great product"}).json())
        print(client.post("/v1/predict", json={"text": ""}).status_code)
```

Output:

```text
{'ready': True}
{'label': 'positive', 'model_version': 'dev'}
422

```

To deploy it you build the image as in the Docker lesson and run a command like the one below. The flags cap cost and control cold starts.

```bash
gcloud run deploy review-sentiment \
  --image asia-south1-docker.pkg.dev/my-project/models/review-sentiment:1.0.0 \
  --region asia-south1 \
  --memory 2Gi --cpu 2 \
  --concurrency 8 \
  --min-instances 0 --max-instances 5 \
  --timeout 60 \
  --set-env-vars MODEL_VERSION=1.0.0

```

### 7.2 Code explanation

- The lifespan function runs once per instance at start-up so the model loads during the cold start and never again for that instance.
- The Review model rejects empty or very long text with a 422 response before the model is called.
- The /health route lets the platform and your monitoring check that the instance has finished loading.
- MODEL_VERSION comes from an environment variable so every response says which model answered.
- --min-instances 0 allows scale to zero. Set it to 1 if the first user of the day must not wait.
- --concurrency 8 lets one instance serve eight requests at once. Keep it low for CPU heavy models so requests do not slow each other.
- --max-instances 5 is a cost and safety cap during traffic spikes.

### 7.3 Best coding practices

- Load the model once per instance at start-up and never inside the request handler.
- Keep the image or package small. Download large weights at start-up from object storage close to the region or bake them into the image only if pulls stay fast.
- Do not keep important state in memory or on local disk between requests. Write it to a database or storage.
- Validate inputs and return clear 4xx errors so bad requests do not look like platform failures.
- Set timeouts and maximum instances explicitly instead of trusting defaults.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- AWS Lambda with the Powertools for AWS Lambda library for logging and metrics and tracing in handlers.
- Mangum which adapts a FastAPI app so it can run inside a Lambda handler.
- The Serverless Framework and AWS SAM and AWS CDK for packaging and deploying functions as code.
- Modal and RunPod Serverless which run Python model code on GPUs with per-second billing and scale to zero.

### 8.2 Frameworks

Each major cloud has both styles. AWS offers Lambda for functions and SageMaker Serverless Inference for CPU model endpoints with a memory cap of 6 GB. Google offers Cloud Run for containers and it can attach NVIDIA GPUs to instances. Azure offers Azure Functions and Azure Container Apps. Hugging Face Inference Endpoints can scale a model endpoint to zero after a period of inactivity.

### 8.3 Tools

Use the provider console or CLI to watch cold start counts and durations. CloudWatch Logs show an Init Duration line for each Lambda cold start. Load testing tools such as k6 or Locust help you see how latency behaves when many cold instances start at once.

### 8.4 When to use each

| Situation | Better choice |
|---|---|
| Low or spiky traffic with a small CPU model | Function platform such as Lambda |
| Existing Docker image with low or bursty traffic | Serverless container such as Cloud Run |
| GPU model used occasionally | Serverless GPU platform such as Modal or an endpoint with scale to zero |
| Steady high traffic or strict latency targets | Always-on deployment on Kubernetes or a managed endpoint |
| Very large LLM that takes minutes to load | Always-on GPU deployment covered in the next lesson |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- No servers or clusters to patch and upgrade.
- Scale to zero means no compute bill during idle hours.
- Automatic scale out for sudden bursts.
- Per-request or per-second billing that tracks real usage.

### 9.2 Drawbacks

- Cold starts add latency to the first request on each new instance.
- Hard limits apply. AWS Lambda allows at most 15 minutes per invocation and 10,240 MB of memory and offers no GPUs.
- At steady high traffic per-request pricing becomes more expensive than an always-on machine.
- Less control over hardware and networking and harder local debugging.

### 9.3 Trade-offs

Serverless trades cold start latency and platform limits for zero idle cost and no infrastructure work. Minimum instances reduce the latency problem but bring back some idle cost. The right setting depends on how much a slow first response hurts your users compared with the cost of keeping one instance warm.

### 9.4 Common mistakes

- Loading the model inside the handler so every request pays the full load time.
- Putting a multi-gigabyte model on a function platform where package size and memory and start time limits make it impractical.
- Leaving maximum instances unlimited so a traffic spike or a retry loop produces a surprise bill.
- Assuming a file written to local disk will still be there on the next request.
- Choosing serverless for steady heavy traffic without doing the break even calculation.

---

## 10. Best Practices

### 10.1 Industry standards

Teams usually define functions and services as code with SAM or CDK or Terraform and deploy them from a pipeline. They set explicit memory and timeout and maximum instance values and they decide on minimum instances based on a written latency target.

### 10.2 Optimization techniques

Shrink what a cold start must do. Use smaller or quantized models where accuracy allows. Remove unused dependencies from the package. Keep weights in the same region as the platform. Increase memory on Lambda because CPU scales with memory and model loading often finishes much faster.

### 10.3 Performance recommendations

If cold starts break your latency target use provisioned concurrency on Lambda or minimum instances on Cloud Run or a keep-warm setting on serverless GPU platforms. These are the supported ways to keep instances ready and they are more reliable than sending periodic ping requests.

---

## 11. Real Company Usage

### 11.1 AWS Lambda

AWS Lambda is the best known function platform. Its documented limits of 15 minutes per invocation and 10,240 MB of memory and no GPU support are why it suits small CPU models and pre and post processing steps around larger models.

### 11.2 Google Cloud Run

Cloud Run runs any container image with scale to zero and lets you set per instance concurrency and minimum instances. Google also supports attaching NVIDIA GPUs to Cloud Run instances for model inference.

### 11.3 Amazon SageMaker Serverless Inference

SageMaker Serverless Inference hosts a model endpoint without managing instances. It is CPU only and documents a memory limit of 6 GB so it fits small and medium models with intermittent traffic.

### 11.4 Modal

Modal is a serverless platform where Python functions run on GPUs that start on demand and are billed per second. It is widely used for batch inference and occasional LLM workloads.

### 11.5 Hugging Face Inference Endpoints

Hugging Face Inference Endpoints deploy a model from the Hub on managed hardware and offer a scale to zero setting that shuts the endpoint down after a period with no requests.

### 11.6 Pay per token LLM APIs

Hosted LLM APIs from OpenAI and Anthropic and Google and services like Amazon Bedrock are serverless from your point of view. You send requests and pay per token with no machines to manage. Many teams start here before hosting their own models.

### 11.7 Production architecture

A typical production setup puts an API gateway with authentication in front of a serverless function or container. Weights live in object storage or inside the image. Logs and metrics go to the provider monitoring service. Long jobs go through a queue. Steady high volume models run separately on Kubernetes or managed endpoints.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Deploy the FastAPI review classifier from section 7.1 as a serverless container. Measure its cold start and warm latency and then decide with real numbers whether it should stay serverless.

### 12.2 Step-by-step implementation

1. Build the image from the Docker lesson and push it to a container registry.
2. Deploy it with minimum instances 0 and maximum instances 3.
3. Wait 20 minutes with no traffic and then time the first request. Note the cold start.
4. Send 50 more requests and record the warm latency.
5. Redeploy with minimum instances 1 and repeat the first request test.
6. Use the script in section 6.2 with your measured memory and time per request to find your break even traffic.

### 12.3 Production-ready approach

A production ready version adds authentication at the gateway and explicit timeouts and instance caps. It logs the model version and whether each request hit a cold instance. It sets an alert on cold start rate and P95 latency and reviews the break even calculation whenever traffic grows.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include functions that time out while loading a large model and code that depends on a file written to local disk during an earlier request. Another is out of memory errors because the configured memory is smaller than the loaded model plus request data.

### 13.2 Debugging techniques

Reproduce the handler locally with a fake event as in section 6.1. Then check the platform logs for the failing request. On Lambda look for Init Duration lines to separate cold start time from handler time and for Task timed out or memory messages.

### 13.3 Monitoring

Track invocations and errors and throttles and duration. Also track the share of requests that hit a cold start. A rising cold start share usually means traffic is too sparse to keep instances warm or that a deploy just replaced all instances.

### 13.4 Logging

Write structured JSON logs that include a request ID and the model version and whether the instance was cold. Instances disappear quickly so logs must go to the central log service and never only to local files.

### 13.5 Security

Give each function an execution role with only the permissions it needs such as read access to one model bucket. Store API keys in a secrets manager and not in environment variables in source code. Put authentication in front of any public endpoint because anyone who finds an open URL can run up your bill.

### 13.6 Cost optimization

Right size memory by testing a few settings since more memory can finish faster and cost the same or less. Cap maximum instances. Use minimum instances only where latency demands it. Recheck the break even point as traffic grows because a model that started serverless may become cheaper on an always-on deployment.

---

## 14. Summary

### 14.1 Key takeaways

- Serverless runs your function or container only when requests arrive and scales to zero when idle.
- You pay per request or per second of use so low and spiky traffic is cheap.
- Cold starts come from starting an instance and loading the model. Load the model once per instance.
- Platform limits on memory and run time and GPUs decide which models fit.

### 14.2 Important points to remember

- Use serverless for low or bursty traffic and always-on deployments for steady heavy traffic.
- Use minimum or provisioned instances when cold starts break your latency target.
- Always set maximum instances and timeouts.
- The next lesson covers GPU Deployment where large models run on GPU machines.

### 14.3 Quick revision

Serverless Deployment hands infrastructure to the cloud provider. Instances start on demand and load the model once and serve requests and disappear when traffic stops. It saves money for infrequent workloads but brings cold starts and platform limits. The next lesson covers GPU Deployment where large models run on GPU machines.

