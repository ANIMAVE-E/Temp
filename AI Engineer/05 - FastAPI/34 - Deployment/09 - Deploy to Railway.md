# Deploy to Railway

*AI Engineer › FastAPI › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/deploy-to-railway

This is the final topic of the Deployment module. The previous topic deployed the FastAPI app to Render. Railway is another managed platform with a different style. You build a project on a visual canvas. Each box on the canvas is a service such as your API or a PostgreSQL database. Services in one project talk over a private network.

Railway can build your Dockerfile from earlier in this module. If there is no Dockerfile its builder detects a Python app and builds it on its own. You will learn how Railway finds the port and how it shares the database URL with your app. You will also see how its usage based billing differs from Render's fixed plans.

![A git repository connected to Railway auto-detecting and deploying with minimal configuration](../images/deploy-to-railway/1786061994509-539736656.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A hackathon team in Bengaluru has six hours left and a working FastAPI app on one laptop. They open Railway and create a project from their GitHub repository. Railway finds the Dockerfile and builds it. They add PostgreSQL from the canvas and add one reference variable so the API gets the database URL. They click Generate Domain and share the link with the judges. The whole deploy takes less than fifteen minutes.

### 1.2 The business problem

> 💡 **The business problem**
> 
> Some teams want the shortest path from a Git push to a live URL. They also want a database and a worker next to the API without writing much configuration. Paying only for the CPU and memory they actually use matters when traffic is small and uneven.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Railway hides most infrastructure work but it still has rules you must know. Your app must listen on the PORT that Railway gives it. Database values reach your app only through variables you connect on purpose. Usage based billing means a busy or leaky service costs more. Knowing these rules makes the deploy smooth and the bill predictable.

---

## 2. Core Concepts

### 2.1 Builds from a Dockerfile or the auto builder

When Railway finds a Dockerfile at the root of the repository it builds with it. Without one its builder looks at files such as requirements.txt or pyproject.toml and builds a Python image for you. Railpack is the current builder and older projects may still use Nixpacks. For a course project use the Dockerfile you already tested so local and cloud builds match.

### 2.2 Variables and reference variables

Each service has its own variables set in the Variables tab or through the CLI. Railway also adds a PORT variable and expects the app to listen on 0.0.0.0. A database service exposes its own values such as DATABASE_URL. Your API does not get those values automatically. You add a reference variable on the API service like DATABASE_URL set to the Postgres service value. Railway then fills in the real value at deploy time.

### 2.3 Databases as services

PostgreSQL and Redis and MySQL and MongoDB can be added to a project in a few clicks. Each one runs as its own service with a volume for its data. Railway gives two URLs. DATABASE_URL uses the private host on the railway.internal network and is the one your API should use. DATABASE_PUBLIC_URL goes through a public proxy and is meant for tools on your laptop.

### 2.4 Comparing Railway and Render directly

Both platforms build from Git and give HTTPS out of the box. Render uses plan based pricing and a render.yaml Blueprint. Railway bills mainly for the CPU and memory and network each service uses and keeps optional config in railway.toml or railway.json. Render's free web services sleep when idle. On Railway you can turn on serverless sleeping for a service to save cost.

| Point | Render | Railway |
|---|---|---|
| Config file | render.yaml Blueprint | Optional railway.toml or railway.json per service |
| Build | Your Dockerfile or a native Python build | Your Dockerfile or the auto builder |
| Database link | fromDatabase in render.yaml | Reference variable such as the Postgres DATABASE_URL |
| Billing | Mostly fixed price per plan | Mostly usage based on CPU and memory and network |
| Public URL | Given to every web service | Click Generate Domain or add a custom domain |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow deploying to Railway**
> 
> - Create a new project and choose Deploy from GitHub repo.
> - Railway detects the Dockerfile and starts the first build.
> - Add a PostgreSQL service to the same project from the canvas.
> - On the API service add a reference variable DATABASE_URL pointing to the Postgres DATABASE_URL.
> - Open the service Settings and click Generate Domain to get a public HTTPS URL.
> - Push to the linked branch and Railway builds and deploys the new version.

When a health check path is set Railway waits for the new deployment to answer it before switching traffic. If the check never passes the old deployment keeps running and the new one is marked as failed. Without a health check Railway switches as soon as the container starts which can send traffic to an app that is still booting.

![Render being repository plus explicit config Railway being fast auto-detection with minimal setup](../images/deploy-to-railway/1786061996420-411070994.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A Railway project is the unit you deploy. Inside it the FastAPI service and the PostgreSQL service sit on the same private network. The API connects to postgres.railway.internal using the private DATABASE_URL. Only services that you give a public domain can be reached from the internet. The database has no public domain and stays reachable through the TCP proxy only if you keep it turned on.

![A Railway project containing the FastAPI service and a provisioned PostgreSQL plugin](../images/deploy-to-railway/1786061998156-405871572.png)

Projects also have environments such as production and staging. Each environment has its own copy of every service and its own variables. A pull request can get a temporary environment of its own when PR environments are turned on. This fits well with the staging ideas in the Environment Management topic of the next module.

---

## 5. Examples

### 5.1 A simple example

A railway.toml file at the repository root keeps the build and deploy settings in Git. This one tells Railway to use the Dockerfile and to check /health before switching traffic. It also runs Alembic migrations before each new version starts.

```toml
[build]
builder = "DOCKERFILE"
dockerfilePath = "Dockerfile"

[deploy]
preDeployCommand = ["alembic upgrade head"]
healthcheckPath = "/health"
healthcheckTimeout = 100
restartPolicyType = "ON_FAILURE"
restartPolicyMaxRetries = 3
```

### 5.2 A slightly bigger example

After you add the reference variable your API gets a URL that points to the private host. This small script reads it the way your settings code would and shows which host and database it will use. The default value matches what Railway's Postgres service usually produces.

```python
import os
from urllib.parse import urlparse

raw = os.getenv(
    "DATABASE_URL",
    "postgresql://postgres:secret@postgres.railway.internal:5432/railway",
)
url = urlparse(raw)
print(url.hostname, url.port, url.path.lstrip("/"))
print("private network" if url.hostname.endswith(".railway.internal") else "public proxy")
```

Output:

```text
postgres.railway.internal 5432 railway
private network
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A small team runs an internal ticket triage API on Railway with three services. The FastAPI API and a background worker share the same code and Dockerfile with different start commands. PostgreSQL holds the tickets. The worker has no public domain so it cannot be reached from outside. Their monthly bill follows real usage. One month it doubled and the metrics tab showed the worker stuck in a retry loop. Fixing that bug brought the bill back down.

---

## 6. Code Implementation

The app reads DATABASE_URL from the environment like any other setting from the Configuration module. The Dockerfile from the Render topic already starts Uvicorn on 0.0.0.0 with the PORT variable so it works on Railway without changes.

```python
import os
from fastapi import FastAPI

DATABASE_URL = os.getenv("DATABASE_URL", "")

app = FastAPI()


@app.get("/health")
def health_check():
    return {"status": "ok", "database_configured": bool(DATABASE_URL)}
```

Keep the health check cheap. If /health opens a database connection a short database restart will fail every health check and block your deploys even though the API code is fine.

---

## 7. Libraries & Ecosystem

- Railway projects and services and environments managed from the web canvas.
- The Railway CLI. railway link connects a folder to a project and railway up deploys it and railway logs streams logs.
- railway run starts a local command with the project variables loaded which is handy for running a migration against staging.
- Database services for PostgreSQL and Redis and MySQL and MongoDB with volumes for their data.
- railway.toml or railway.json for build and deploy settings kept in Git.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Very fast first deploy from a repository with automatic build detection.
- Databases and workers live next to the API on a private network.
- Usage based billing can be cheap for small apps with low or uneven traffic.
- Environments and PR environments make staging setups easy.

### 8.2 Limitations

- Less low level control than AWS or a VPS.
- Usage based billing is harder to predict. A memory leak or a busy loop shows up straight away on the bill.
- Variables from a database do not reach your app until you add reference variables. Forgetting this is a common first day error.
- Database backups and high availability need checking on your plan. Do not assume they match a managed AWS database.

### 8.3 Alternatives to consider

Pick Railway when you want the quickest setup and your traffic is modest. Pick Render when you prefer fixed monthly prices and one Blueprint file for everything. Pick AWS or a VPS from earlier in this module when you need full control or strict compliance or very large scale. Since all three run the same Docker image you can move later without rewriting the app.

---

## 9. Best Practices

- Use the same tested Dockerfile locally and on Railway.
- Listen on 0.0.0.0 and the PORT variable.
- Connect databases with reference variables and use the private URL from your API.
- Set a health check path so bad deploys never take traffic.
- Set usage alerts or a spending limit in the workspace settings so a bug cannot run up a surprise bill.

---

## 10. Real Company Usage

Railway is popular with hackathon teams and indie developers and small start ups because the first deploy is so quick. Its website lists customer stories that you can check directly. Avoid relying on second hand lists of company names.

As traffic grows some teams stay on Railway and others move the same image to AWS or Kubernetes for finer control or lower cost at scale. The Docker image and the environment variable based settings from this course make that move mostly a change of configuration.

---

## 11. Hands-on Project

Deploy the FastAPI app from section 6 to Railway with a PostgreSQL database.

1. Push the app and the Dockerfile and the railway.toml from section 5.1 to a GitHub repository. Remove the preDeployCommand line if your project has no Alembic setup yet.
2. In Railway create a project from that repository and wait for the first build.
3. Add a PostgreSQL service to the project.
4. On the API service add the reference variable DATABASE_URL pointing to the Postgres DATABASE_URL.
5. Click Generate Domain and open /health. It should return database_configured as true.
6. Install the CLI and run railway logs to watch the next deploy after you push a small change.

---

## 12. Production Tips & Debugging

- If the app is up but the URL returns an application failed to respond error check that Uvicorn listens on 0.0.0.0 and the PORT variable.
- If the build fails read the build logs first. A missing file in the Docker context is the usual cause.
- If DATABASE_URL is empty in the app you have not added the reference variable on the API service.
- If the app cannot connect to the database from your laptop use DATABASE_PUBLIC_URL because the private host only works inside Railway.
- Watch the metrics tab for memory that keeps rising. On usage based billing it costs money as well as stability.

> **Common mistake**
> 
> Expecting the database URL to appear in the API service on its own after adding PostgreSQL. Railway keeps each service's variables separate. Until you add a reference variable the API reads an empty DATABASE_URL and fails at the first query.

---

## 13. Summary

Railway deploys the FastAPI app from a Git repository with very little setup. Services in a project share a private network. Database values reach the API through reference variables. Billing follows real usage.

- Build with the Dockerfile you already tested and listen on 0.0.0.0 and PORT.
- Use the private DATABASE_URL inside Railway and the public one only from your laptop.
- Set a health check and a spending limit before real users arrive.
- This completes the Deployment module. The next module covers Best Practices and starts with Folder Structure.

