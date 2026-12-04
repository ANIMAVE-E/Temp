# Docker Compose

*AI Engineer › FastAPI › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/docker-compose-2

Docker, from the previous topic, packages one application. A real FastAPI application usually also needs a database and Redis, from the earlier Database and Caching modules, running alongside it. Docker Compose describes all of these services in one file and runs them together.

One command starts every piece, on a shared network where each container can reach the others by service name.

![A docker-compose.yml defining app, database, and Redis together, one command starting everything](../images/docker-compose-2/1786061723005-566884582.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A new developer joining a team spent their entire first day installing PostgreSQL and Redis by hand, matching the versions used in production and fixing port clashes, before they could even run the application. The team then added a compose.yaml defining the app, database and Redis together. The next new joiner cloned the repository, ran docker compose up and had the whole stack running in a few minutes, with the same database version as everyone else.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A real application depends on several services working together. Starting and configuring each one by hand is tedious and error prone, versions drift between developer machines, and onboarding slows down.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Docker Compose defines related services, their configuration, networking and storage in one version controlled file, and starts or stops them all with one command.

---

## 2. Core Concepts

### 2.1 The compose file

The file is called compose.yaml (the older name docker-compose.yml still works). Under services, each entry is one container: either an image to pull, such as postgres:16, or a build: . that builds your own Dockerfile. The old top level version: key is obsolete. Current Docker Compose ignores it and prints a warning, so leave it out.

### 2.2 Service networking by name

Compose creates a private network for the project, and every service is reachable from the others by its service name. The app connects to db:5432 and cache:6379. Inside a container, localhost means that container itself, so a DATABASE_URL pointing at localhost fails even though it worked when the app ran directly on your laptop.

### 2.3 Environment variables per service

Each service gets its own environment block, the same idea as the Configuration module. Compose also reads a .env file next to compose.yaml and substitutes values written as ${POSTGRES_PASSWORD}, so passwords stay out of the committed file. env_file: can load a whole file of variables into one service.

### 2.4 Volumes for data persistence

A container's own file system lives only as long as that container. Stopping and starting it keeps the data, but docker compose down removes the containers, and a fresh container starts empty. A named volume such as db_data lives outside the container, so the database survives down and up. Only docker compose down -v deletes named volumes.

| Without Compose | With Compose |
|---|---|
| Starting each service separately by hand | docker compose up starts everything together |
| Fragile IP addresses and ports | Services reach each other by name, such as db and cache |
| Versions drift between developer machines | Image tags in one versioned file |
| App starts before the database is ready | depends_on with condition: service_healthy waits for a health check |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, using Docker Compose**
> 
> - Define every service the app needs, the app, the database and Redis, in compose.yaml.
> - Configure environment variables, a named volume for the database and a health check.
> - Make the app depend on the database with condition: service_healthy.
> - Run docker compose up --build to build the app image and start everything.
> - Use docker compose logs -f app to follow logs and docker compose down to stop the stack.

![Starting each service manually being tedious and error prone, docker compose up starting everything together, correctly wired](../images/docker-compose-2/1786061724977-228732039.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

The FastAPI container reaches the database and Redis containers by their service names on the project network. Only the app publishes a port to the host, so the database is not exposed to the outside world.

![A FastAPI container talking to db and redis by their service names](../images/docker-compose-2/1786061726591-417135686.png)

---

## 5. Examples

### 5.1 A simple example

A compose file running a FastAPI app alongside PostgreSQL, with a health check so the app starts only after the database accepts connections.

```yaml
services:
  app:
    build: .
    ports:
      - "8000:8000"
    environment:
      DATABASE_URL: postgresql+psycopg://user:pass@db:5432/mydb
    depends_on:
      db:
        condition: service_healthy

  db:
    image: postgres:16
    environment:
      POSTGRES_USER: user
      POSTGRES_PASSWORD: pass
      POSTGRES_DB: mydb
    volumes:
      - db_data:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U user -d mydb"]
      interval: 5s
      timeout: 3s
      retries: 10

volumes:
  db_data:
```

### 5.2 A slightly bigger example

The app side of the same setup. It reads the connection string from the environment, so the code never hardcodes a host name.

```python
import os

from fastapi import FastAPI
from sqlalchemy import create_engine, text

engine = create_engine(os.environ["DATABASE_URL"], pool_pre_ping=True)

app = FastAPI()


@app.get("/health")
def health():
    with engine.connect() as conn:
        conn.execute(text("SELECT 1"))
    return {"status": "ok", "database": "reachable"}
```

The postgresql+psycopg:// prefix tells SQLAlchemy to use the psycopg 3 driver, and the host part of the URL is db, the service name from the compose file.

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A team used one compose.yaml as their standard local development setup, so every engineer ran the same app, PostgreSQL and Redis versions with one command. A second file, compose.override.yaml, which Compose merges automatically, mounted the source code and turned on --reload for local work, while the base file stayed close to what ran in staging.

---

## 6. Code Implementation

The full stack: FastAPI, PostgreSQL with a health check and a named volume, and Redis.

```yaml
services:
  app:
    build: .
    ports:
      - "8000:8000"
    environment:
      DATABASE_URL: postgresql+psycopg://user:pass@db:5432/mydb
      REDIS_URL: redis://cache:6379/0
    depends_on:
      db:
        condition: service_healthy
      cache:
        condition: service_started
    restart: unless-stopped

  db:
    image: postgres:16
    environment:
      POSTGRES_USER: user
      POSTGRES_PASSWORD: pass
      POSTGRES_DB: mydb
    volumes:
      - db_data:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U user -d mydb"]
      interval: 5s
      timeout: 3s
      retries: 10

  cache:
    image: redis:7

volumes:
  db_data:
```

---

## 7. Libraries & Ecosystem

- Docker Compose v2, which runs as docker compose (with a space) and ships with Docker Desktop and the Docker Engine plugin. The old standalone docker-compose command is the retired v1.
- Docker, from the previous topic, which builds and runs each container.
- Official postgres and redis images from Docker Hub, used directly instead of building your own.
- Tools such as Kompose that convert a compose file into Kubernetes manifests when a project outgrows a single machine.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- One command starts an entire multi service development environment.
- Service name networking removes fragile IP and port configuration.
- The compose file documents exactly which services and versions the app needs.
- Health checks and depends_on conditions control start up order.

### 8.2 Limitations

- Runs on a single machine. It has no multi host scheduling, autoscaling or rolling deploys.
- depends_on only controls start order. Without a health check condition the app can start before the database is ready.
- Forgetting a named volume for the database means data is lost when containers are removed.
- A large compose file with many services becomes hard to maintain without careful organization.

### 8.3 Alternatives to consider

For production workloads across several machines, Kubernetes, Amazon ECS or a managed platform is the step beyond Compose. Many teams still use Compose locally and in CI while production runs on one of those.

---

## 9. Best Practices

- Always use a named volume for any service that stores data, such as a database.
- Pin image tags to a major version, such as postgres:16, and never rely on latest.
- Add a health check to the database and use condition: service_healthy for the app.
- Keep passwords in a .env file that is not committed, and reference them with ${VAR}.
- Publish only the ports you need to the host. The app talks to the database over the internal network.

---

## 10. Real Company Usage

The official Docker documentation presents Compose as the tool for defining and running multi container applications, and its getting started guide uses exactly this app plus database pattern.

Many open source projects ship a compose file so contributors can run the full stack locally with one command, which makes onboarding docs much shorter.

Small production deployments on a single VPS often use Compose with restart: unless-stopped, the setup covered in the Deploy to VPS topic later in this module.

---

## 11. Hands-on Project

Run a FastAPI app with PostgreSQL using Docker Compose and prove the data survives a restart.

```yaml
services:
  app:
    build: .
    ports:
      - "8000:8000"
    environment:
      DATABASE_URL: postgresql+psycopg://user:pass@db:5432/mydb
    depends_on:
      db:
        condition: service_healthy

  db:
    image: postgres:16
    environment:
      POSTGRES_USER: user
      POSTGRES_PASSWORD: pass
      POSTGRES_DB: mydb
    volumes:
      - db_data:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U user -d mydb"]
      interval: 5s
      timeout: 3s
      retries: 10

volumes:
  db_data:
```

Use this file with the Dockerfile from the previous topic and the main.py from section 5.2, adding sqlalchemy and psycopg[binary] to requirements.txt. Run docker compose up --build and watch the app wait until the db health check passes. Open localhost:8000/health. Then run docker compose down followed by docker compose up and confirm the database still has its data. Finally run docker compose down -v and notice the volume, and the data, is gone.

---

## 12. Production Tips & Debugging

- If the app crashes on start with connection refused, the database was not ready yet. Add a health check and condition: service_healthy.
- If a service cannot reach another, check it uses the service name, not localhost, and the container port, not the published host port.
- If data disappears, check the volume is a named volume and that nobody ran docker compose down -v.
- Use docker compose ps to see health status, docker compose logs -f db for database errors and docker compose exec db psql -U user mydb to look inside.

> **Common mistake**
> 
> Forgetting a named volume for the database service. The data lives in the container's own file system, and it is lost as soon as docker compose down removes the container or a new image recreates it.

---

## 13. Summary

Docker Compose defines and runs multiple related services together, with networking, configuration and storage described in one file.

- Services reach each other by name, and localhost inside a container means that container itself.
- Use named volumes for data and health checks for start up order.
- The next topic covers Nginx, which commonly sits in front of a deployed FastAPI application.

