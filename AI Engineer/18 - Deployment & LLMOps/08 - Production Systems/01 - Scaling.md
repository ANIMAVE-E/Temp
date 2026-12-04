# Scaling

*AI Engineer › Deployment & LLMOps › Production Systems* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/scaling

Rollbacks and Audit Trails earlier in this course made deployments safe and accountable. This lesson opens the Production Systems module with Scaling: adding capacity so an LLM or ML service keeps answering quickly as traffic grows. For LLMs that capacity is mostly GPU memory and token throughput or the rate limits of a hosted model API.

![A deployment handling a small amount of traffic scaling adding capacity so it can handle much more traffic too the same reliable predictions even as demand grows large](../images/scaling/1785948473607-596875588.png)

*This is exactly what scaling provides: the same reliable predictions a deployment gave at launch even as real demand grows much larger.*

---

## 1. Introduction

### 1.1 What is it?

Scaling means changing the capacity of a deployment so it can serve more requests within its latency target. You can scale vertically by giving one instance more resources such as a bigger GPU or horizontally by running more identical replicas behind a load balancer. For very large models a single replica may itself span several GPUs using tensor parallelism from the Model Parallelism lesson.

### 1.2 Why does it exist?

Capacity sized for launch day traffic fails as demand grows. LLM requests are slow and expensive compared with normal web requests. One answer can hold a GPU for several seconds so even modest traffic needs careful capacity planning. Scaling exists so capacity grows on purpose instead of in a panic.

### 1.3 Why should you learn it?

Scaling decisions drive both user experience and the GPU bill which is often the largest cost of an AI product. This lesson is the base for High Availability in the next lesson and Autoscaling right after it which automates the scaling decisions you learn to make by hand here.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A small coffee shop that suddenly becomes popular needs more staff and equipment to keep serving customers well rather than staying exactly the same size it started at. Scaling gives a model deployment that same ability to grow its capacity alongside real increasing demand.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An edtech startup launched an AI doubt solver on a single GPU server before board exams. On the first evening thousands of students asked questions at once. Requests queued for over a minute and many timed out. The team had no measurement of how many concurrent requests one GPU could handle so they could not even say how many servers to add.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> A deployment sized only for launch traffic cannot handle growth on its own. Scaling gives you the method: measure what one replica can serve then add replicas or bigger machines and remove any shared bottleneck that stops extra capacity from helping.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Vertical scaling | Giving one instance more resources such as more CPU memory or a larger GPU |
| Horizontal scaling | Running more identical replicas behind a load balancer |
| Throughput | How much work is done per second such as requests per second or output tokens per second |
| Concurrency | How many requests are being processed at the same moment |
| Little's law | In flight requests equal arrival rate multiplied by average time in the system |
| Headroom | Spare capacity kept free so spikes and failures do not overload the system |
| Stateless service | A service that keeps no user state in memory so any replica can serve any request |
| Capacity planning | Estimating the capacity needed for future traffic from measurements and forecasts |

### 3.2 Fundamental principles

Measure before you scale. Load test one replica to find how many concurrent requests it serves within your latency target. Then Little's law tells you how many requests are in flight at peak and therefore how many replicas you need.

![Fixed capacity sized for launch day traffic only struggling or failing as demand grows compared with scaling letting capacity grow deliberately to match real increasing demand](../images/scaling/1785948475532-463178096.png)

*This comparison shows exactly why scaling matters once real traffic starts to exceed a deployment's original launch capacity.*

Horizontal scaling only works for stateless services. Keep chat history sessions and caches in a shared store such as Redis or a database so any replica can serve the next message.

Extra replicas help only until a shared component becomes the bottleneck. A vector database a relational database or a hosted model API rate limit can cap throughput no matter how many app replicas you run.

### 3.3 Important components

- Model servers such as vLLM or Text Generation Inference that batch many requests on one GPU.
- Replicas that are stateless and identical.
- A load balancer from the Load Balancing lesson that spreads requests across healthy replicas.
- Shared stores for state and caches such as Redis.
- Load tests and metrics that show the real capacity of each replica.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Load test one replica to find its safe concurrency and token throughput at your latency target.
> - Forecast peak traffic and average prompt and output length.
> - Use Little's law with headroom to compute the replicas needed.
> - Make the service stateless and add replicas behind the load balancer.
> - Load test again to confirm throughput grew and find the next bottleneck.

### 4.2 Internal processing

Inside an LLM server one GPU serves many requests at once through continuous batching from the Batching lesson. The real limit is usually GPU memory for the KV cache which grows with the number of concurrent requests and their context length. Long prompts therefore reduce how many users one replica can serve. Vertical scaling to a GPU with more memory raises this limit while horizontal scaling multiplies it by the number of replicas.

![Traffic to a model deployment growing over time the team adding more capacity either more or larger instances the system distributing requests across this increased capacity the deployment keeping serving reliably despite the larger traffic volume](../images/scaling/1785948477152-813810973.png)

*This flow is exactly the practical process behind growing a deployment's capacity to match real increasing traffic.*

### 4.3 Data flow

A request goes through the load balancer to one replica. The replica may read conversation state from Redis and context from a vector database before generating. Each of these hops has its own capacity limit. When you scale the model servers you must check that the load balancer the state store and the retrieval layer can handle the higher total load too.

![Why scaling matters for growing production systems including letting a deployment keep up with real growing user demand preventing slowdowns or failures once traffic exceeds original capacity and supporting business growth without a painful infrastructure redesign](../images/scaling/1785948478935-542412063.png)

*Recognizing these benefits together is exactly why scaling is planned for deliberately rather than treated as an afterthought.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A model deployment facing steadily increasing user demand has additional or larger instances added to increase capacity. A load balancer covered earlier distributes requests across all available capacity letting the system continue serving predictions reliably at the new larger scale.

![A model deployment facing steadily increasing user demand additional instances or larger instances added to increase capacity a load balancer covered earlier distributing requests across all available capacity the system continuing serving predictions reliably at the new larger scale](../images/scaling/1785948480600-762524915.png)

*This end-to-end view is exactly how scaling keeps a deployment reliable as real user demand grows over time.*

### 5.2 Component interaction

- The next lesson covers High Availability which uses spare replicas across zones to survive failures.
- Autoscaling comes after it and changes the replica count automatically based on load.
- This builds on Kubernetes Load Balancing Batching and Model Parallelism covered earlier in this course.

### 5.3 Scalability considerations

Horizontal scaling handles growth more flexibly than vertical scaling which hits the size of the largest available machine. For LLMs the two are combined: choose a GPU size that fits the model and a useful batch then scale out with replicas. When you use a hosted API instead scaling means raising rate limits buying provisioned throughput or spreading load across regions and providers.

### 5.4 Where it fits in production

Scaling plans are made before launches festivals sales or exam seasons when traffic is predictable. They feed directly into the Autoscaling configuration and into the budget.

---

## 6. Examples

### 6.1 Beginner example

Little's law turns a traffic forecast into a replica count. Suppose peak traffic is 40 requests per second each request takes 3 seconds and a load test showed one replica handles 16 concurrent requests within the latency target.

```python
import math

peak_requests_per_second = 40
avg_latency_seconds = 3.0
concurrent_per_replica = 16
headroom = 0.7

in_flight = peak_requests_per_second * avg_latency_seconds
replicas = math.ceil(in_flight / (concurrent_per_replica * headroom))

print(f"Requests in flight at peak: {in_flight:.0f}")
print(f"Replicas needed with 30% headroom: {replicas}")

```

Output:

```text
Requests in flight at peak: 120
Replicas needed with 30% headroom: 11
```

### 6.2 Intermediate example

This simulation shows why adding replicas stops helping once a shared component is the bottleneck. Each request uses a replica for 0.1 seconds and then a database that has only 2 connections for 0.05 seconds.

```python
import asyncio
import time

async def handle(model_slots, db_slots):
    async with model_slots:
        await asyncio.sleep(0.1)
    async with db_slots:
        await asyncio.sleep(0.05)

async def run(replicas, requests=40, db_connections=2):
    model_slots = asyncio.Semaphore(replicas)
    db_slots = asyncio.Semaphore(db_connections)
    start = time.perf_counter()
    await asyncio.gather(*(handle(model_slots, db_slots) for _ in range(requests)))
    return time.perf_counter() - start

for replicas in (1, 2, 4, 8, 16):
    seconds = asyncio.run(run(replicas))
    print(f"Replicas {replicas:>2}: 40 requests in {seconds:.1f} s")

```

Output:

```text
Replicas  1: 40 requests in 4.1 s
Replicas  2: 40 requests in 2.1 s
Replicas  4: 40 requests in 1.1 s
Replicas  8: 40 requests in 1.1 s
Replicas 16: 40 requests in 1.1 s
```

Throughput doubles from 1 to 2 to 4 replicas. After that the 2 database connections limit everything to about 1 second for 40 requests so 8 or 16 replicas add cost but no speed.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Before exam season the doubt solver team load tested one vLLM replica on an L4 GPU and found it served about 16 concurrent students within a 5 second target. Using Little's law on the forecast peak they planned 12 replicas moved chat history from process memory to Redis and raised the vector database capacity which their second load test showed was the next bottleneck.

---

## 7. Code Implementation

### 7.1 Complete implementation

The planner below sizes a self-hosted deployment from token throughput and also computes the requests per minute and tokens per minute quota you would need from a hosted API. The throughput and price numbers are illustrative so replace them with figures from your own load test and cloud bill.

```python
import math
from dataclasses import dataclass

@dataclass
class Workload:
    peak_rps: float
    avg_input_tokens: int
    avg_output_tokens: int

@dataclass
class Replica:
    name: str
    gpus: int
    output_tokens_per_second: float
    hourly_cost_inr: float

def plan(workload, replica, headroom=0.7):
    needed_tps = workload.peak_rps * workload.avg_output_tokens
    usable_tps = replica.output_tokens_per_second * headroom
    replicas = max(2, math.ceil(needed_tps / usable_tps))
    return {
        "replica": replica.name,
        "needed_output_tps": round(needed_tps),
        "replicas": replicas,
        "gpus": replicas * replica.gpus,
        "cost_per_hour_inr": round(replicas * replica.hourly_cost_inr),
    }

def api_quota(workload):
    tokens_per_request = workload.avg_input_tokens + workload.avg_output_tokens
    return {
        "requests_per_minute": round(workload.peak_rps * 60),
        "tokens_per_minute": round(workload.peak_rps * 60 * tokens_per_request),
    }

workload = Workload(peak_rps=25, avg_input_tokens=1200, avg_output_tokens=300)
options = [
    Replica("8B model on 1 x L4", gpus=1, output_tokens_per_second=1100, hourly_cost_inr=70),
    Replica("8B model on 1 x A100 80GB", gpus=1, output_tokens_per_second=4200, hourly_cost_inr=300),
]
for option in options:
    print(plan(workload, option))
print("Hosted API quota needed:", api_quota(workload))

```

Output:

```text
{'replica': '8B model on 1 x L4', 'needed_output_tps': 7500, 'replicas': 10, 'gpus': 10, 'cost_per_hour_inr': 700}
{'replica': '8B model on 1 x A100 80GB', 'needed_output_tps': 7500, 'replicas': 3, 'gpus': 3, 'cost_per_hour_inr': 900}
Hosted API quota needed: {'requests_per_minute': 1500, 'tokens_per_minute': 2250000}
```

The Kubernetes manifest then runs the chosen number of replicas. It pins the image version requests one GPU per pod and uses a readiness probe so the load balancer only sends traffic to replicas that have finished loading the model.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: llm-server
spec:
  replicas: 3
  selector:
    matchLabels:
      app: llm-server
  template:
    metadata:
      labels:
        app: llm-server
    spec:
      containers:
        - name: vllm
          image: vllm/vllm-openai:v0.10.1
          args: ["--model", "meta-llama/Llama-3.1-8B-Instruct", "--max-num-seqs", "64"]
          env:
            - name: HF_TOKEN
              valueFrom:
                secretKeyRef:
                  name: hf-token
                  key: token
          ports:
            - containerPort: 8000
          resources:
            limits:
              nvidia.com/gpu: 1
          readinessProbe:
            httpGet:
              path: /health
              port: 8000
            initialDelaySeconds: 60
            periodSeconds: 10
---
apiVersion: v1
kind: Service
metadata:
  name: llm-server
spec:
  selector:
    app: llm-server
  ports:
    - port: 80
      targetPort: 8000

```

### 7.2 Code explanation

- plan converts peak requests per second into output tokens per second because decoding tokens is what uses most GPU time.
- Headroom of 0.7 keeps each replica at about 70 percent of its measured maximum.
- max(2 ...) keeps at least two replicas so one failure does not take the service down.
- The cheaper L4 option needs more replicas but costs less per hour here which is why you compare options instead of picking the biggest GPU.
- api_quota shows that the same traffic on a hosted API needs about 1500 requests and 2.25 million tokens per minute of rate limit.
- In the manifest kubectl scale deployment llm-server --replicas=10 changes the replica count by hand and the readinessProbe on /health stops traffic reaching a pod that is still loading weights.

### 7.3 Best coding practices

- Keep services stateless so any replica can serve any request.
- Pin image tags instead of using latest so every replica runs the same code.
- Add readiness probes because LLM servers take a long time to load model weights.
- Re-run load tests after every model or prompt change since longer prompts reduce capacity.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- vLLM SGLang and Hugging Face Text Generation Inference serve LLMs with continuous batching so each GPU handles many requests.
- Kubernetes scales replicas with kubectl scale or the replicas field and Ray Serve scales Python model deployments across a cluster.
- Redis holds sessions and caches so replicas stay stateless.

### 8.2 Frameworks

Load testing tools such as Locust and k6 generate realistic traffic. vLLM ships a benchmark command and tools such as LLMPerf measure time to first token and tokens per second for LLM endpoints.

### 8.3 Tools

Cloud quota pages and GPU availability limits matter as much as code. Request GPU quota and hosted API rate limit increases well before a launch because they can take days to approve.

### 8.4 When to use each

Use vertical scaling for a quick simple capacity increase and horizontal scaling for larger more flexible longer-term growth.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Lets a deployment keep up with real growing user demand.
- Prevents slowdowns or failures once traffic exceeds original capacity.

### 9.2 Drawbacks

- Vertical scaling hits the size of the largest available GPU or machine.
- More replicas cost more and do not help once a shared component is the bottleneck.
- Scaling by hand needs someone to notice growth in time which Autoscaling addresses later.

### 9.3 Trade-offs

Scaling trades some added infrastructure cost and complexity for the ability to reliably serve much larger real traffic volumes.

### 9.4 Common mistakes

- Keeping chat history in process memory so scaling out breaks conversations.
- Sizing by requests per second while ignoring prompt and output length.
- Adding replicas without checking database vector store or API rate limits.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice favors horizontal scaling for production systems since it grows more flexibly than vertical scaling alone.

### 10.2 Optimization techniques

Load test a deployment regularly understanding its real capacity limits before actual traffic reaches them.

### 10.3 Performance recommendations

Plan capacity ahead of an expected traffic increase like a product launch rather than scaling reactively after problems appear.

---

## 11. Real Company Usage

### 11.1 vLLM and PagedAttention

The vLLM project from UC Berkeley introduced PagedAttention to manage KV cache memory in pages. Its paper reported much higher serving throughput than earlier systems which shows that memory management not just more GPUs is a key scaling lever.

### 11.2 Hosted model APIs

OpenAI Anthropic Azure OpenAI and Amazon Bedrock all publish rate limits in requests and tokens per minute and offer higher tiers or provisioned throughput for large customers. For teams using these APIs scaling is largely about quota planning.

### 11.3 Kubernetes ecosystem

Projects such as KServe and Ray Serve are used by many companies to run model replicas on Kubernetes and scale them horizontally with GPU scheduling.

### 11.4 Production architecture

A typical production architecture runs stateless app servers and GPU model servers as separate horizontally scaled groups behind load balancers with shared Redis and vector stores sized for the same peak.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Create and test a scaling plan for a small LLM chat service.

### 12.2 Step-by-step implementation

1. Run a small model behind vLLM or a mock server and load test one replica with Locust at rising concurrency.
2. Record the highest concurrency that stays within your latency target.
3. Forecast peak traffic and use Little's law with headroom to compute replicas.
4. Move any in-memory session state to Redis.
5. Scale the Kubernetes deployment to the planned replicas and load test again.
6. Write down the next bottleneck you find and how you would remove it.

### 12.3 Production-ready approach

A production-ready approach measures per replica capacity plans replicas with headroom keeps services stateless and re-tests after each model or prompt change.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are in-memory state that breaks when requests hit different replicas new replicas receiving traffic before the model has loaded and out of memory errors when long prompts fill the KV cache.

### 13.2 Debugging techniques

When adding replicas does not improve throughput look at shared components: database connections vector store latency and API rate limit errors. When one replica is slow check GPU memory use and the number of queued requests in the model server metrics.

### 13.3 Monitoring

Monitor requests per second tokens per second queue length time to first token and GPU memory and utilisation per replica. These show how close you are to the limit before users feel it.

### 13.4 Logging

Log scaling events clearly supporting later review of how capacity changes correlated with real traffic patterns.

### 13.5 Security

Ensure newly added instances inherit the same security configuration as existing ones during a scaling event.

### 13.6 Cost optimization

Compare GPU types by cost per million output tokens rather than hourly price and keep only the headroom you need. Caching and smaller models from earlier lessons often reduce load more cheaply than adding replicas.

---

## 14. Summary

### 14.1 Key takeaways

- Scaling adds capacity vertically with bigger machines or horizontally with more replicas.
- For LLMs capacity is set by GPU memory token throughput or hosted API rate limits.
- Measure one replica first and remove shared bottlenecks or extra replicas will not help.

### 14.2 Important points to remember

- Use Little's law and headroom to plan replicas from real measurements.
- Keep services stateless so horizontal scaling works.
- The next lesson covers High Availability keeping the service up when parts of it fail.

### 14.3 Quick revision

Scaling adds capacity vertically or horizontally so a model service keeps meeting its latency target as traffic grows. Measure per replica capacity plan with Little's law keep services stateless and watch for shared bottlenecks. The next lesson covers High Availability.

