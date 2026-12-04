# Fly.io

*AI Engineer › LangGraph › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/fly-io

Railway and Render the previous two topics usually run a service from one region you pick. Fly.io is built around running the same Docker image from earlier in this module in several geographic regions at once. A user in Europe and a user in India each reach an instance that is close to them.

This matters for a graph's API service from Module 23 when its users are spread across the world and network latency noticeably affects the experience. Each extra round trip across continents can add 150 to 250 milliseconds on top of the model's own response time.

![Fly.io runs the container close to each user multiple regions low latency](../images/fly-io/1786094063091-747934067.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team's LangGraph service ran from a single US region on Render from the previous topic. It felt slow for their users in India and Europe because every request crossed an ocean before the model even started. They deployed the same Dockerfile to Fly.io with Machines in three regions. Each user's request now reached a nearby instance and network latency for international users dropped sharply.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A service running from a single region adds avoidable network latency for users who are physically far from that region.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Fly.io runs the same Docker image from earlier in this module in multiple regions at once so users worldwide reach a nearby instance rather than one distant region.

---

## 2. Core Concepts

### 2.1 fly.toml and regions

A fly.toml file describes the app. It names the app and its primary_region and says how HTTP traffic reaches the container. The file does not list every region. You add Machines in more regions with flyctl for example fly scale count 3 --region bom,fra,iad which places one Machine in Mumbai one in Frankfurt and one in Virginia.

### 2.2 Automatic routing to the nearest region

Fly.io announces the same Anycast IP address from all its regions. The Fly Proxy receives each request at the nearest edge and forwards it to the closest Machine that is running and has capacity. The graph's service code does not need to know anything about regions. Fly.io sets a FLY_REGION environment variable inside each Machine if you want to log where a request was served.

### 2.3 Machines Fly.io's lightweight instances

Fly.io runs the Docker image as Machines which are fast starting lightweight virtual machines. With auto stop and auto start turned on the proxy stops idle Machines and starts them again when traffic returns. This works much like Cloud Run's scale to zero from four topics ago but across many regions.

### 2.4 When multi-region genuinely matters

Multi region deployment is worth the added complexity when users are spread globally. For a service whose users are all in one country a single region platform like Railway or Render stays simpler. The hard part is data. The database usually lives in one primary region so a Machine far from it still pays the latency on every write.

| Platform | Distinguishing Strength |
|---|---|
| Railway or Render from the previous two topics | Simple deployment in one chosen region |
| Fly.io this topic | Machines in many regions close to global users |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow deploying a graph across regions with Fly.io**
> 
> - Run fly launch which detects the Dockerfile from earlier in this module and writes a fly.toml with a primary region.
> - Run fly deploy which builds the image and starts Machines in the primary region.
> - Run fly scale count with a list of regions to add Machines near other users.
> - The Fly Proxy routes each incoming request to the nearest running Machine.

![A user in Europe reaching the nearest Fly.io region a user in Asia reaching a different nearby region](../images/fly-io/1786094065397-644603950.png)

---

## 4. Architecture & System Design

### 4.1 Distributed instances one logical service

Machines running the same image in different regions present as one logical app with one hostname. Each user is routed to whichever Machine is closest. Data is the part that does not move automatically. A common pattern keeps the primary database in one region with read replicas elsewhere. A Machine that receives a write far from the primary can return a fly-replay response header that tells the proxy to replay the request in the primary region.

---

## 5. Examples

### 5.1 A simple example

A fly.toml deploying the graph's image to a single region which matches what Railway or Render do by default.

```toml
app = "langgraph-api"
primary_region = "bom"

[http_service]
  internal_port = 8000
  auto_stop_machines = "stop"
  auto_start_machines = true
```

### 5.2 A slightly bigger example

Scaling the same app to three regions with one command so Fly.io routes users to the nearest one.

```bash
fly deploy
fly scale count 3 --region bom,fra,iad
fly status
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A typical global setup looks like this. A documentation assistant built on LangGraph runs on Fly.io with Machines in North America Europe and Asia. Each request is routed to the nearest Machine. The team measures latency per region using the FLY_REGION value in their logs and adds a region only when the numbers show a real gain.

---

## 6. Code Implementation

A fly.toml for the graph's Docker image. Mumbai (bom) is the primary region and idle Machines stop automatically.

```toml
app = "langgraph-api"
primary_region = "bom"

[build]
  dockerfile = "Dockerfile"

[http_service]
  internal_port = 8000
  force_https = true
  auto_stop_machines = "stop"
  auto_start_machines = true
  min_machines_running = 0

[[http_service.checks]]
  method = "GET"
  path = "/health"
  interval = "15s"
  timeout = "5s"
  grace_period = "10s"
```

---

## 7. Libraries & Ecosystem

- The flyctl CLI (the fly command) for launching deploying scaling across regions and reading logs.
- The same Dockerfile built earlier in this module with no Fly.io specific changes.
- Fly.io's Managed Postgres for Module 22's persistence needs. Older guides use Fly Postgres apps which you operate yourself.
- The fly-replay response header for sending writes to the region that holds the primary database.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Cuts latency for a globally distributed user base which is exactly this topic's real-life example.
- Routing to the nearest region needs no region awareness in the graph's service code.
- Machines can stop when idle much like Cloud Run keeping cost reasonable for quieter regions.

### 8.2 Limitations

- Unnecessary complexity for a service whose users are already concentrated in one region.
- Multi region data needs deliberate design. Module 22's PostgreSQL and Redis still have one primary location.
- The LLM provider's API is often in a single region anyway so the model call itself does not get faster.

### 8.3 Alternatives to consider

For a service whose users are in one country or one region Railway or Render the previous two topics stay simpler without multi region complexity.

---

## 9. Best Practices

- Choose multi region deployment only when users are actually spread globally.
- Start with one primary region and add regions as real usage data shows where users are.
- Design Module 22's persistence layer for multi region access before scaling data heavy features across many regions.

---

## 10. Real Company Usage

Products with a global user base use Fly.io to reduce network latency for international users which is exactly this topic's real-life example.

Teams start with a single primary region and expand only once real usage data justifies more regions.

Combining auto stopping Machines with careful region selection is a reasonable way to balance latency and cost.

---

## 11. Hands-on Project

Here is a small FastAPI service that reports which region served each request. Deploy it to two regions and call it from different places to see the routing.

```python
import os

from fastapi import FastAPI

app = FastAPI()


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/region")
def region():
    return {"running_in": os.environ.get("FLY_REGION", "unknown")}
```

With the fly.toml from Section 6 in the same folder these commands deploy it and add a second region.

```bash
fly launch --no-deploy
fly deploy
fly scale count 2 --region bom,iad
curl https://langgraph-api.fly.dev/region
```

Called from India the last command returns {"running_in": "bom"} and from the United States it returns {"running_in": "iad"}. Requests reach different nearby Machines with no region aware logic in the service itself. If an app name is already taken fly launch asks for another so use the hostname it prints.

---

## 12. Production Tips & Debugging

- Set min_machines_running above zero in the primary region if cold starts are unacceptable there which mirrors Cloud Run's guidance from four topics ago.
- Use fly logs and fly status to debug a specific Machine in a specific region.
- Use fly secrets set for the provider API key so it never sits in fly.toml.
- Plan database replication and fly-replay for writes before running data dependent features in many regions.

> **Common mistake**
> 
> Deploying a service across many regions before having users in most of them. It adds operational complexity and cost with no real latency benefit for the actual user base.

---

## 13. Summary

Fly.io runs the same Docker image from earlier in this module in multiple regions at once so users worldwide reach a nearby instance rather than one distant region.

- The Fly Proxy routes requests to the nearest running Machine with no region awareness needed in the service code.
- Regions are added with fly scale count while fly.toml holds the primary region and service settings.
- The final topic in this module Serverless Deployment covers running a graph as a function rather than a long running service.

