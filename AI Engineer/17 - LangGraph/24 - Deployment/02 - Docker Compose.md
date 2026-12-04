# Docker Compose

*AI Engineer › LangGraph › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/docker-compose

Docker, the previous topic, packaged the Module 23 API service into one portable image. A real graph rarely runs alone, though. It usually needs PostgreSQL to store checkpoints and Redis for caching, the storage options from Module 22. Docker Compose starts the graph's service and these supporting containers together with one command.

Instead of starting several containers by hand and wiring their networking yourself, Compose describes the whole local stack, the API service plus its databases, in one YAML file that lives in your repository.

![Docker Compose, runs the graph service and its dependencies together, one command starts everything](../images/docker-compose/1786092566439-765580596.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A developer testing a graph with a Postgres checkpointer had a routine every morning: start a Postgres container, start a Redis container, remember the right ports and passwords, then run the FastAPI service in a third terminal. New teammates took half a day to get it right. One docker-compose.yml that starts all three with the networking already wired up turned this into a single docker compose up.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A graph's service depends on other running components such as PostgreSQL and Redis. Starting each one separately is slow and error prone, and every developer ends up with a slightly different setup.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Docker Compose turns the whole stack into code. Everyone runs the same services with the same versions, ports and settings, and the API reaches each dependency by name.

---

## 2. Core Concepts

### 2.1 A single YAML file describes every service

A compose file, usually compose.yaml or docker-compose.yml, has a services section. Each service either builds an image from a Dockerfile, like the api service built from the previous topic's Dockerfile, or uses a ready image such as postgres:17 or redis:8-alpine. Each service can set ports, environment variables, volumes and health checks. The old top level version key is no longer needed and current Compose ignores it.

### 2.2 Automatic networking between containers

Compose puts all services on one private network and gives each one a DNS name equal to its service name. Inside the api container, Postgres is simply at host postgres on port 5432, and Redis is at redis:6379. localhost inside a container means that container itself, not your laptop and not another container.

### 2.3 Volumes keep data across restarts

Containers are disposable, as the previous topic explained. A named volume such as pgdata stores Postgres data outside the container, so checkpoints survive docker compose down and up. docker compose down -v deletes the volumes too, which is useful when you want a clean database.

### 2.4 Startup order and health checks

depends_on controls start order. On its own it only waits for the dependency's container to start, not for the database inside it to accept connections. Add a healthcheck to the dependency and use condition: service_healthy, and Compose waits until Postgres and Redis report healthy before starting the api.

### 2.5 One command, the whole stack

docker compose up --build builds the api image and starts every service. docker compose logs -f api follows one service's logs, and docker compose down stops and removes the containers. The command is docker compose with a space in Compose v2. The older docker-compose with a hyphen is the retired v1 tool.

| Tool | Best fit |
|---|---|
| Docker, from the previous topic | Packaging one service into a portable image |
| Docker Compose, this topic | Running that service with its databases on one machine |
| Kubernetes, the next topic | Running many copies across many machines with self healing |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, running a graph's stack with Compose**
> 
> - Write a compose file with an api service built from the previous topic's Dockerfile.
> - Add the supporting services the graph needs, such as PostgreSQL and Redis from Module 22.
> - Give the databases health checks and a volume for data.
> - Point the api at them with environment variables that use the service names as hosts.
> - Run docker compose up --build to start everything in the right order.

![docker compose up starting the API service container alongside Redis and PostgreSQL containers together](../images/docker-compose/1786092570068-194278002.png)

---

## 4. Architecture & System Design

### 4.1 A local stack mirroring production dependencies

Running the graph against real PostgreSQL and Redis containers locally, instead of InMemorySaver and fakes, catches integration problems early: missing tables, wrong connection strings, serialisation issues in checkpoints. Use the same major versions locally as in production, for example postgres:17 in both.

Only the api needs a published port. Leave the database ports unpublished unless you want to connect from your laptop with a tool like psql. Unpublished services are still reachable by other containers on the Compose network.

---

## 5. Examples

### 5.1 A simple example

A compose file with one service is the same as a docker run command, just written down.

```yaml
services:
  api:
    build: .
    ports:
      - "8000:8000"
    env_file:
      - .env
```

### 5.2 A slightly bigger example

Section 6 adds PostgreSQL for the checkpointer and Redis for caching, each with a health check, and makes the api wait until both are healthy.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> LangGraph's self hosted Agent Server is commonly run with a compose file that starts the server image next to PostgreSQL and Redis, the same three part shape as this lesson. Many open source AI apps, such as Dify and Langfuse, also ship a docker compose file as the main way to self host them.

---

## 6. Code Implementation

Here is a compose file that runs the graph's API with PostgreSQL and Redis. Secrets such as OPENAI_API_KEY live in a .env file next to it that is never committed. The connection strings use the service names postgres and redis as hosts.

```yaml
services:
  api:
    build: .
    ports:
      - "8000:8000"
    env_file:
      - .env
    environment:
      DATABASE_URL: postgresql://agent:agent@postgres:5432/agent
      REDIS_URL: redis://redis:6379/0
    depends_on:
      postgres:
        condition: service_healthy
      redis:
        condition: service_healthy
    restart: unless-stopped

  postgres:
    image: postgres:17
    environment:
      POSTGRES_USER: agent
      POSTGRES_PASSWORD: agent
      POSTGRES_DB: agent
    volumes:
      - pgdata:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U agent -d agent"]
      interval: 5s
      timeout: 3s
      retries: 10

  redis:
    image: redis:8-alpine
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 5s
      timeout: 3s
      retries: 10

volumes:
  pgdata:
```

The demo password agent is fine for a laptop. For any shared or internet facing server, use a strong password from .env instead of writing it in the file.

---

## 7. Libraries & Ecosystem

- The docker compose CLI, bundled with Docker Desktop and available as a plugin for Docker Engine on Linux.
- The Dockerfile from the previous topic, referenced by the api service's build key.
- Official images such as postgres:17 and redis:8-alpine for the supporting services.
- langgraph-checkpoint-postgres and psycopg for the Postgres checkpointer from Module 22.
- The redis Python package for the cache.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Starts the whole stack, the api plus its databases, with one command.
- Service name networking removes manual network setup.
- Every developer runs the same environment, which fixes the problem from this topic's story.
- The compose file is versioned with the code, so changes to the stack are reviewed like any other change.

### 8.2 Limitations

- Runs on a single machine. If that machine dies, everything stops.
- No automatic scaling across machines and no rolling updates without downtime. Kubernetes, the next topic, covers those.
- Running your own Postgres in Compose means you also own backups and upgrades, which managed databases handle for you.

### 8.3 Alternatives to consider

For production on many machines with automatic recovery, Kubernetes, the next topic, is the usual step up. Many teams also keep Compose for local development but use a managed database, such as Amazon RDS or Cloud SQL, in production.

---

## 9. Best Practices

- Keep secrets in .env, add .env to .gitignore and .dockerignore, and commit a .env.example with dummy values instead.
- Add health checks to databases and use condition: service_healthy so the api never starts too early.
- Store database data in named volumes so it survives restarts.
- Pin image versions such as postgres:17 instead of latest.
- Publish only the ports you actually need on the host.

---

## 10. Real Company Usage

Open source AI tools such as Dify and Langfuse document docker compose up as their standard self hosting path, starting the app next to Postgres and Redis.

LangGraph's documentation for running the Agent Server locally with Docker uses a compose setup with Postgres and Redis next to the server container.

Small production deployments sometimes run Compose directly on one server, and move to Kubernetes or a managed container platform once they need several machines.

---

## 11. Hands-on Project

Use the compose file from section 6 and the Dockerfile from the previous topic. Here is main.py. It compiles the graph with a Postgres checkpointer inside FastAPI's lifespan, so the connection pool opens once at startup, and counts requests in Redis.

```python
import os
from contextlib import asynccontextmanager
import redis
from fastapi import FastAPI
from pydantic import BaseModel
from psycopg_pool import ConnectionPool
from langchain_core.messages import AIMessage
from langgraph.graph import StateGraph, MessagesState, START, END
from langgraph.checkpoint.postgres import PostgresSaver

DATABASE_URL = os.environ["DATABASE_URL"]
cache = redis.Redis.from_url(os.environ["REDIS_URL"], decode_responses=True)

def respond(state: MessagesState) -> dict:
    return {"messages": [AIMessage(content=f"You said: {state['messages'][-1].content}")]}

builder = StateGraph(MessagesState)
builder.add_node("respond", respond)
builder.add_edge(START, "respond")
builder.add_edge("respond", END)

@asynccontextmanager
async def lifespan(app: FastAPI):
    with ConnectionPool(DATABASE_URL, max_size=10, kwargs={"autocommit": True, "prepare_threshold": 0}) as pool:
        checkpointer = PostgresSaver(pool)
        checkpointer.setup()
        app.state.graph = builder.compile(checkpointer=checkpointer)
        yield

app = FastAPI(lifespan=lifespan)

class ChatRequest(BaseModel):
    message: str
    thread_id: str = "default"

@app.get("/health")
def health():
    return {"status": "ok", "redis": cache.ping()}

@app.post("/chat")
def chat(request: ChatRequest):
    config = {"configurable": {"thread_id": request.thread_id}}
    result = app.state.graph.invoke({"messages": [("user", request.message)]}, config=config)
    return {
        "reply": result["messages"][-1].content,
        "messages_in_thread": len(result["messages"]),
        "total_requests": cache.incr("chat_requests"),
    }
```

Update requirements.txt so the image installs the new packages.

```text
fastapi==0.165.0
uvicorn[standard]==0.55.0
langgraph==1.2.24
langchain-core==1.8.5
langgraph-checkpoint-postgres==3.2.1
psycopg[binary]==3.3.9
psycopg-pool==3.3.3
redis==8.2.0
```

Start the stack, call the API, restart only the api container and call it again.

```bash
docker compose up --build -d
curl http://localhost:8000/health
curl -X POST http://localhost:8000/chat -H "Content-Type: application/json" -d '{"message": "hello", "thread_id": "t1"}'
curl -X POST http://localhost:8000/chat -H "Content-Type: application/json" -d '{"message": "again", "thread_id": "t1"}'
docker compose restart api
curl -X POST http://localhost:8000/chat -H "Content-Type: application/json" -d '{"message": "after restart", "thread_id": "t1"}'
```

The calls return the following. The message count keeps growing after the api restarts because the checkpoints are in Postgres, not in the container. This is the difference from the previous topic, where a restart wiped the thread.

```text
{"status":"ok","redis":true}
{"reply":"You said: hello","messages_in_thread":2,"total_requests":1}
{"reply":"You said: again","messages_in_thread":4,"total_requests":2}
{"reply":"You said: after restart","messages_in_thread":6,"total_requests":3}
```

---

## 12. Production Tips & Debugging

- Run docker compose ps to see each service's state and health, and docker compose logs -f api to follow errors.
- "Connection refused" to localhost from the api means the connection string should use the service name, such as postgres, not localhost.
- If Postgres ignores a changed POSTGRES_PASSWORD, the volume already holds the old database. The variables only apply on first start, so run docker compose down -v to reset local data.
- docker compose config prints the final merged file with variables filled in, which helps spot a missing .env value.
- Move to Kubernetes, the next topic, once one machine is no longer enough.

> **Common mistake**
> 
> Using depends_on without health checks and assuming it waits for the database to be ready. It only waits for the container to start, so the api can crash on a fresh docker compose up while Postgres is still initialising. Add a healthcheck and condition: service_healthy.

---

## 13. Summary

Docker Compose runs the graph's API container together with supporting containers such as PostgreSQL and Redis from Module 22, using one file and one command, with networking already wired up.

- One compose file describes every service, its image, environment, volumes and health checks.
- Services reach each other by service name on a private network.
- Named volumes keep checkpoints across restarts, and health checks fix startup order.
- Compose suits local development and small single server deployments.
- The next topic, Kubernetes, covers running the same image across many machines with scaling and self healing.

