# Deploy to Render

*AI Engineer › FastAPI › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/fastapi/deploy-to-render

The previous topic deployed the FastAPI app to AWS. AWS gives you full control but you have to set up the cluster and the load balancer yourself. The network rules and IAM roles are on you too. Render is a managed platform that takes most of that work away. You connect a Git repository and Render builds and runs your app for you.

This topic shows how to deploy the same Docker image from earlier in this module to Render. You will describe the whole setup in one render.yaml file. You will connect a managed PostgreSQL database and learn the limits of the free tier before you trust it with real users.

![A git repository connected to Render auto-building and deploying on every push](../images/deploy-to-render/1786061940730-741087170.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A two person team in Pune is building an MVP for a tiffin delivery service. Their FastAPI backend already runs in Docker on a laptop. Nobody on the team wants to spend a week learning ECS task definitions and VPC subnets. They connect their GitHub repository to Render and add a render.yaml file. Within an hour the API is live on an onrender.com URL with HTTPS. Every push to the main branch now builds and deploys a new version on its own.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A small team or an early product does not need every knob that AWS offers. Each hour spent on infrastructure is an hour not spent on the product. The team needs a real HTTPS deployment with a database and automatic deploys. It must be cheap to start and simple enough that one developer can own it.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Render turns deployment into configuration you keep in Git. The Dockerfile you already wrote decides how the app is built. render.yaml decides where it runs and what it is connected to. Knowing how Render handles ports and environment variables stops many surprises. Health checks and free tier sleep matter too. Learning them early stops trouble on day one.

---

## 2. Core Concepts

### 2.1 Connecting a Git repository

Render reads your code straight from GitHub or GitLab or Bitbucket. You do not push an image to a registry yourself as you did for AWS. Render clones the repository and builds the image on its own build machines. It then stores the image and starts a container from it.

### 2.2 Automatic builds on push

Each web service is linked to one branch. A push to that branch starts a new build and deploy. Auto deploy can be turned off if you prefer to deploy by hand from the dashboard or through a deploy hook URL called from your CI pipeline. A common setup is to let GitHub Actions run the tests first and only then call the deploy hook.

### 2.3 Using the Dockerfile directly

With the Docker runtime Render builds the same Dockerfile from the Docker topic of this module. There is one detail to get right. Render tells your app which port to use through the PORT environment variable and expects the server to listen on 0.0.0.0. A CMD that hardcodes 127.0.0.1 makes the deploy fail because Render never sees an open port.

### 2.4 A managed PostgreSQL alongside it

Render can create a managed PostgreSQL database in the same region as your service. It gives you an internal connection string for services inside Render and an external one for tools on your laptop. In render.yaml you can wire the internal string straight into an environment variable so the password never sits in your code.

### 2.5 Free tier behaviour

A free web service spins down after 15 minutes without traffic. The next request wakes it up and can take close to a minute to answer. A free PostgreSQL database expires 30 days after it is created at the time of writing. Both limits are fine for a demo or a college project. They are not fine for paying users. Check Render's pricing page for the current limits because they change.

| Point | AWS ECS | Render |
|---|---|---|
| Setup effort | Cluster plus task definition plus load balancer plus IAM roles | Connect a repository and add render.yaml |
| Image build | You build and push to ECR | Render builds from your Dockerfile |
| HTTPS | You attach a certificate to the load balancer | Automatic on the onrender.com URL and custom domains |
| Control | Full control of network and scaling | Fewer knobs and simpler defaults |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow deploying to Render**
> 
> - Make sure the Dockerfile starts Uvicorn on 0.0.0.0 and reads the PORT variable.
> - Add a render.yaml file to the repository root that describes the web service and the database.
> - In the Render dashboard create a new Blueprint and pick the repository.
> - Fill in any secret values that render.yaml marks with sync false.
> - Render builds the image and starts the container. It waits for the health check to pass before it sends traffic to the new version.
> - Push to the linked branch and watch Render repeat the build and deploy on its own.

Render deploys without downtime. The old container keeps serving requests until the new one passes its health check. If the new version crashes on startup the old one stays live and the failed deploy shows up in the dashboard with its logs.

![AWS ECS setup needing several configuration steps Render needing just connecting a repository](../images/deploy-to-render/1786061942634-306301071.png)

---

## 4. Architecture & System Design

### 4.1 Architecture diagram

A request from a user reaches Render's edge over HTTPS. Render ends the TLS connection and forwards plain HTTP to your container on the PORT it chose. Your FastAPI app talks to the managed PostgreSQL database over Render's private network using the internal connection string. Nothing in this path is open to the public except the HTTPS URL.

![Render running the FastAPI app and offering a managed PostgreSQL database alongside it](../images/deploy-to-render/1786061944315-243376947.png)

If you later need a background worker or a cron job you add another service to the same render.yaml. Render supports web services and private services. It also runs background workers and cron jobs. They can all share the same environment variable groups and the same database.

---

## 5. Examples

### 5.1 A simple example

The Dockerfile from earlier in this module needs one change for Render. The start command must read the PORT variable. The shell form of sh -c lets the variable expand at runtime and falls back to 8000 on your laptop.

```dockerfile
FROM python:3.12-slim

WORKDIR /code
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY ./app ./app

CMD ["sh", "-c", "uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}"]
```

### 5.2 A slightly bigger example

Render's connection string starts with postgresql://. SQLAlchemy picks a default driver for that scheme. If your project uses psycopg 3 you must name the driver in the URL. A small helper in your settings code fixes the URL once so the rest of the app never has to care.

```python
import os


def sqlalchemy_url(raw: str) -> str:
    if raw.startswith("postgres://"):
        raw = "postgresql://" + raw[len("postgres://"):]
    if raw.startswith("postgresql://"):
        raw = "postgresql+psycopg://" + raw[len("postgresql://"):]
    return raw


os.environ.setdefault("DATABASE_URL", "postgresql://shop:secret@dpg-abc123-a/shop")
print(sqlalchemy_url(os.environ["DATABASE_URL"]))
```

Output:

```text
postgresql+psycopg://shop:secret@dpg-abc123-a/shop
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> A solo developer runs a resume review API for students. It started on the free plan and the first users complained that the first request of the morning took almost a minute. That was the free service waking up. Moving the web service to a paid instance removed the sleep. Moving the database to a paid plan removed the 30 day expiry. The code and render.yaml stayed the same apart from the plan fields.

---

## 6. Code Implementation

This render.yaml is a Render Blueprint. It describes one Docker web service and one PostgreSQL database. Both sit in the Singapore region which is the closest Render region to India. The DATABASE_URL comes from the database. SECRET_KEY is generated by Render. OPENAI_API_KEY is marked sync false so Render asks you for it in the dashboard instead of reading it from Git.

```yaml
services:
  - type: web
    name: my-fastapi-app
    runtime: docker
    plan: free
    region: singapore
    dockerfilePath: ./Dockerfile
    healthCheckPath: /health
    envVars:
      - key: DATABASE_URL
        fromDatabase:
          name: my-fastapi-db
          property: connectionString
      - key: SECRET_KEY
        generateValue: true
      - key: OPENAI_API_KEY
        sync: false

databases:
  - name: my-fastapi-db
    plan: free
    region: singapore
```

Older guides use env: docker in place of runtime: docker. Render renamed that field to runtime and new Blueprints should use the new name. Keep the database and the service in the same region or the internal connection string will not work.

---

## 7. Libraries & Ecosystem

- Render web services and workers and cron jobs and managed PostgreSQL. All of them can be described in one render.yaml Blueprint.
- The Dockerfile from the Docker topic of this module. Render builds it as it is once the start command reads PORT.
- GitHub or GitLab or Bitbucket as the source of automatic deploys. A deploy hook URL lets a CI pipeline decide when to deploy.
- The Render CLI for viewing logs and starting deploys from the terminal.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Very little setup. A repository and one render.yaml file are often the whole deployment.
- Automatic HTTPS and zero downtime deploys and health checks without extra work.
- Infrastructure lives in Git next to the code so changes are reviewed like any other pull request.
- A managed database in the same private network with backups on paid plans.

### 8.2 Limitations

- Less low level control than AWS or a VPS. You cannot tune the network or the load balancer in detail.
- Free web services sleep after 15 minutes idle and free databases expire. Neither is suitable for real users.
- Costs rise as you add instances and bigger databases. At large scale a self managed setup on AWS can be cheaper.
- Region choice is limited. Singapore is the closest region for Indian users so expect some extra latency compared with Mumbai.

### 8.3 Alternatives to consider

Railway is the other popular managed platform and it is the final topic of this module. Fly.io and Google Cloud Run are worth a look too. If you need full control or have strict data location rules the AWS or VPS options from earlier in this module are still the right choice.

---

## 9. Best Practices

- Commit render.yaml so the whole setup is reviewable and repeatable.
- Bind Uvicorn to 0.0.0.0 and read the PORT variable in the start command.
- Set healthCheckPath to a cheap endpoint that does not call slow external services.
- Keep secrets out of Git. Use sync false or generateValue or environment groups in the dashboard.
- Run database migrations as a separate step before the new version takes traffic and not inside app startup.

---

## 10. Real Company Usage

Render publishes customer stories on its own website and many start ups and solo developers use it for MVPs and side projects and internal tools. Check those stories directly rather than trusting second hand lists of company names.

A common path is to start on Render to ship fast and stay as long as the bill and the feature set fit. Teams that later need private networking across clouds or custom load balancer rules or very large scale often move the same Docker image to AWS or Kubernetes. Because the image is the same that move is mostly a change of configuration and not of code.

---

## 11. Hands-on Project

Deploy a small FastAPI app with a health check to Render using a Blueprint. Put this file at app/main.py next to the Dockerfile from section 5.1.

```python
import os
from fastapi import FastAPI

app = FastAPI()


@app.get("/health")
def health():
    return {"status": "ok", "database_configured": bool(os.getenv("DATABASE_URL"))}
```

1. Run it locally with docker build and docker run and open /health to confirm it answers.
2. Add the render.yaml from section 6 to the repository root and push to GitHub.
3. In the Render dashboard choose New and then Blueprint. Pick the repository and fill in OPENAI_API_KEY when asked.
4. Open the onrender.com URL and check that /health returns database_configured as true.
5. Push a small change to main and watch the zero downtime redeploy in the Events tab.

---

## 12. Production Tips & Debugging

- If the deploy says no open port was detected check that Uvicorn listens on 0.0.0.0 and uses the PORT variable.
- If the build fails read the build log first. It is usually a missing file in the Docker build context or a package that fails to install.
- If the app cannot reach the database check that both are in the same region and that you used the internal connection string.
- If the first request is very slow on the free plan the service was asleep. A paid instance type removes this.
- Use the Shell tab or the Render CLI to read live logs while you test.

> **Common mistake**
> 
> Pasting the database password or an API key straight into render.yaml or the code. render.yaml lives in Git so anyone with read access to the repository can see it. Use fromDatabase for the connection string and sync false for secrets so the values stay in Render only.

---

## 13. Summary

Render deploys your FastAPI app straight from a Git repository using the Dockerfile you already have. One render.yaml file describes the service and its database and its environment variables. Every push redeploys without downtime.

- Listen on 0.0.0.0 and read PORT or the deploy will fail.
- Free services sleep after 15 minutes and free databases expire. Use paid plans for real users.
- Keep secrets out of Git with fromDatabase and generateValue and sync false.
- The next and final topic of this module covers Railway. It is another managed platform worth comparing with Render.

