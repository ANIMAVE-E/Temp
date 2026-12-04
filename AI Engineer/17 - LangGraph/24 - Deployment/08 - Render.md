# Render

*AI Engineer › LangGraph › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/render

Railway the previous topic offered a fast low configuration path to production with usage based pricing. Render is a very similar platform. It deploys the same Docker image built earlier in this module but adds a free tier for small services and a declarative blueprint file called render.yaml for defining infrastructure as code.

For a small internal tool a hobby project or an early prototype like the ones this course has built Render's free tier can run a real public LangGraph service at no cost. The free tier has limits that this lesson spells out so you know when to move off it.

![Render deploys from a blueprint file free tier for small services](../images/render/1786094009006-320774759.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A solo developer wanted to share a small LangGraph demo publicly without paying for hosting. Deploying the Dockerfile from earlier in this module to Render's free tier gave them a real public URL at zero cost. That was enough for a low traffic demo and they could move to a paid plan later if the project ever needed more capacity.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A small demo a prototype or a low traffic internal tool should not need paid production grade infrastructure just to be reachable publicly.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Render deploys the same Docker image built earlier in this module. It offers a free tier for small services and a render.yaml blueprint file for defining infrastructure as code.

---

## 2. Core Concepts

### 2.1 A free tier for small services

Render's free tier includes free web services and a free PostgreSQL database for low traffic demos or internal tools. Railway from the previous topic works on a small paid plan with usage based billing instead. The free web services share a monthly budget of instance hours across your workspace.

### 2.2 render.yaml as infrastructure as code

A render.yaml blueprint file declares the web service its Dockerfile from earlier in this module and any attached databases in one version controlled file. It sits at the root of the repository and is reviewed alongside the code. In the dashboard you create a Blueprint from the repository and Render keeps the resources in sync with the file on every push.

### 2.3 Managed PostgreSQL and Redis

Render offers managed PostgreSQL and a Redis compatible store called Render Key Value which covers Module 22's persistence technologies. Both can be declared in the same blueprint as the service. Put the database in the same region as the web service so they talk over Render's private network.

### 2.4 The free tier's tradeoff

Free web services spin down after about 15 minutes without traffic. The next request wakes them up and that cold start can take close to a minute. A free PostgreSQL database also expires 30 days after creation unless you upgrade it. These are fair tradeoffs for a demo but they rule the free tier out for anything users depend on.

| Platform | Distinguishing Strength |
|---|---|
| Railway from the previous topic | Fast git connected deploys and usage based pricing |
| Render this topic | A free tier and a declarative render.yaml blueprint |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow deploying a graph to Render**
> 
> - Write a render.yaml blueprint declaring the web service and its Dockerfile from earlier in this module.
> - Add a PostgreSQL or Key Value instance to the same blueprint for Module 22's persistence needs.
> - Create a Blueprint in the Render dashboard from the GitHub repository and Render provisions everything the file declares.
> - The service redeploys automatically on every push.

![Railway offering usage-based pricing versus Render offering a free tier with predictable paid plans](../images/render/1786094011235-581539789.png)

---

## 4. Architecture & System Design

### 4.1 Infrastructure declared alongside the code

The render.yaml blueprint lives in the same repository as the graph's service code. Infrastructure changes go through the same pull request review as any other code change and the file always shows how production is set up.

---

## 5. Examples

### 5.1 A simple example

A minimal render.yaml deploying the graph's Dockerfile as a free web service. Without plan: free a web service in a blueprint defaults to a paid instance type.

```yaml
services:
  - type: web
    name: langgraph-api
    runtime: docker
    plan: free
    dockerfilePath: ./Dockerfile
```

### 5.2 A slightly bigger example

A render.yaml that also provisions a PostgreSQL database for Module 22's business data. The fromDatabase block injects the database's connection string into the service as DATABASE_URL.

```yaml
services:
  - type: web
    name: langgraph-api
    runtime: docker
    plan: free
    dockerfilePath: ./Dockerfile
    envVars:
      - key: DATABASE_URL
        fromDatabase:
          name: agent-data-db
          property: connectionString

databases:
  - name: agent-data-db
    plan: free
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A common open source pattern looks like this. The maintainer hosts a public demo of a LangGraph based tool on Render's free tier. The render.yaml blueprint is committed to the repository so any contributor can see exactly how the demo is deployed. The demo moves to a paid plan only once its traffic grows beyond what the free tier handles.

---

## 6. Code Implementation

A render.yaml blueprint deploying the graph's Docker image next to a managed PostgreSQL database in the Singapore region which is Render's closest region to India.

```yaml
services:
  - type: web
    name: langgraph-api
    runtime: docker
    plan: free
    region: singapore
    dockerfilePath: ./Dockerfile
    healthCheckPath: /health
    envVars:
      - key: DATABASE_URL
        fromDatabase:
          name: agent-data-db
          property: connectionString

databases:
  - name: agent-data-db
    plan: free
    region: singapore
```

---

## 7. Libraries & Ecosystem

- The render.yaml blueprint format for declaring services and databases as infrastructure as code.
- The same Dockerfile built earlier in this module. Render detects the port the container listens on and also sets a PORT variable you can use.
- Render's managed PostgreSQL and Key Value services covering Module 22's persistence technologies.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- A free tier lets a small demo or internal tool run publicly at zero cost which is exactly this topic's real-life example.
- render.yaml keeps infrastructure changes version controlled and reviewable alongside the code.
- Managed PostgreSQL and Key Value are provisioned from the same blueprint as the service.

### 8.2 Limitations

- Free web services spin down after inactivity and the cold start makes them unsuitable for a latency sensitive production service.
- Free PostgreSQL databases expire after 30 days so they cannot hold data you need to keep.
- Less fine grained infrastructure control than AWS Azure or GCP from earlier in this module.

### 8.3 Alternatives to consider

For a service that needs lower latency for users spread across the world with a similarly simple experience Fly.io the next topic runs the app in several regions at once.

---

## 9. Best Practices

- Commit render.yaml to the repository so infrastructure changes are reviewed through normal pull requests.
- Use the free tier only for demos or low traffic internal tools and move to a paid instance once the service must stay available.
- Keep the web service and its database in the same region.
- Reuse the same Dockerfile built earlier in this module. No Render specific changes are needed.

---

## 10. Real Company Usage

Open source maintainers and solo developers often use Render's free tier to host public demos of LangGraph based tools at zero cost.

Small teams keep their render.yaml blueprint committed next to the service code and review infrastructure changes like any other code change.

Teams usually upgrade from the free tier once cold starts or the 30 day database limit become a real problem rather than in advance.

---

## 11. Hands-on Project

Here is a working render.yaml blueprint for the full stack. It deploys the same FastAPI service built earlier in this module next to a free PostgreSQL database for Module 22's business data and a free Key Value instance for caching.

```yaml
services:
  - type: web
    name: langgraph-api
    runtime: docker
    plan: free
    region: singapore
    dockerfilePath: ./Dockerfile
    healthCheckPath: /health
    envVars:
      - key: DATABASE_URL
        fromDatabase:
          name: agent-data-db
          property: connectionString
      - key: REDIS_URL
        fromService:
          type: keyvalue
          name: agent-cache
          property: connectionString

  - type: keyvalue
    name: agent-cache
    plan: free
    region: singapore
    ipAllowList: []

databases:
  - name: agent-data-db
    plan: free
    region: singapore
```

Commit this render.yaml and create a Blueprint from the repository in the Render dashboard. Render provisions the web service the database and the Key Value instance. The empty ipAllowList blocks access from outside Render so only services on the private network can reach the cache. Opening the service URL at /health returns {"status": "ok"} and a /db-check endpoint that opens a psycopg2 connection with DATABASE_URL confirms the connection string was injected.

---

## 12. Production Tips & Debugging

- Set healthCheckPath to Module 23's health endpoint so Render only routes traffic to a deploy that passes the check.
- Move off the free tier before a service is relied on for anything latency sensitive.
- Use Render's log stream and the Events tab to see why a deploy failed or why a service restarted.
- Keep render.yaml under version control and review infrastructure changes as carefully as application code.

> **Common mistake**
> 
> Leaving a production important service on the free tier. Spin down after a quiet period causes a long visible delay for the next user and the free database disappears after 30 days.

---

## 13. Summary

Render deploys the same Docker image built earlier in this module. It offers a free tier for small services and a render.yaml blueprint file for defining infrastructure as code.

- render.yaml keeps infrastructure changes version controlled next to the service code.
- The free tier suits demos and low traffic tools and trades a cold start and a 30 day database for zero cost.
- The next topic Fly.io covers a similarly simple platform built around running close to users in many regions.

