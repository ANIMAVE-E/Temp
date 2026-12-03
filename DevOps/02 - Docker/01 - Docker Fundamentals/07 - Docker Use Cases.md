# Docker Use Cases

*Docker › Docker Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-use-cases

Yuvan was one of three platform engineers at an edtech company in Hyderabad, looking after the tools that 40 developers used every day. In a quarterly review the CTO said one line: "Use Docker wherever it actually helps. Not everywhere, only where it helps." Yuvan left the meeting with a list of complaints the team had been collecting for months.

New hires took two full days to install Postgres, Redis and the right Node.js version before the API would even start. One in six CI builds failed for no code reason, because the shared Jenkins machine had Node 18 and Node 20 fighting each other. The data team's recommendation model scored 0.81 on one laptop and 0.77 on another. And an old PHP 7.4 admin portal lived on a CentOS 7 server that had stopped getting updates in June 2024, and nobody wanted to touch it.

There was also a request from the content team to "put our video editor in Docker". Yuvan had to decide which of these problems Docker solves well, which it solves badly, and which it does not solve at all. This lesson walks through the same decisions.

![Map of this topic. A black header box says Docker Use Cases and points to a dashed group of six boxes in two rows. Top row: Local development, one compose up. CI and production, one image everywhere. Data and ML, reproducible results. Bottom row: Legacy and tools, old apps and throwaway databases. Wrong tool cases, when to skip Docker. Interview questions, what they really ask.](../images/docker-docker-use-cases/1796022631411-737129657.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Where Docker Earns Its Place

> 💡 **In one line**
> 
> Docker pays off when the same software has to run the same way on many machines or many times, such as every developer laptop, every CI build and every production server.

Every use case below is the same idea from the last lesson, one standard image, applied to a different pain. If a problem is not about consistency, packaging or isolation, Docker probably is not the fix.

| Use case | Pain it removes | Typical tools |
|---|---|---|
| Local development | Days of setup and "works on my machine" | Docker Compose, Docker Desktop |
| CI pipelines | Runner drift and flaky builds | GitHub Actions, GitLab CI, Jenkins agents |
| Production services | Different builds on different servers | Kubernetes, Amazon ECS, Cloud Run |
| Data science and ML | Results that change between machines | Pinned images, NVIDIA Container Toolkit |
| Legacy applications | Old runtimes tied to dying servers | Official older base images, volumes |
| Throwaway tools | Installing things you need for 10 minutes | docker run --rm |

---

## 2. Local Development Environments

This is usually where an engineer first meets Docker. Instead of a wiki page with 23 install steps, the repository ships a `compose.yaml` that describes the app and everything it depends on.

```yaml
services:
  api:
    build: .
    ports:
      - "3000:3000"
    environment:
      DATABASE_URL: postgres://app:app@db:5432/app
      REDIS_URL: redis://cache:6379
    depends_on:
      db:
        condition: service_healthy
      cache:
        condition: service_started
  db:
    image: postgres:17
    environment:
      POSTGRES_USER: app
      POSTGRES_PASSWORD: app
      POSTGRES_DB: app
    volumes:
      - pgdata:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U app"]
      interval: 5s
      retries: 10
  cache:
    image: redis:7
volumes:
  pgdata:
```

*compose.yaml in the repo root. The API reaches the database by its service name, db, on Compose's private network.*

- **build: .:** builds the API from the Dockerfile in the repo, so every developer runs the same Node.js version.
- **depends_on with service_healthy:** waits until Postgres answers `pg_isready`, not just until its container starts.
- **volumes: pgdata:** keeps database data when containers are recreated. `docker compose down -v` wipes it on purpose.
- **Local passwords:** are fine here because they never leave the laptop. Production secrets never go in this file.

```bash
docker compose up -d --build
docker compose ps
```

```plaintext
NAME               IMAGE          COMMAND                  SERVICE   CREATED          STATUS                    PORTS
learnhub-api-1     learnhub-api   "docker-entrypoint.s…"   api       21 seconds ago   Up 9 seconds              0.0.0.0:3000->3000/tcp
learnhub-cache-1   redis:7        "docker-entrypoint.s…"   cache     21 seconds ago   Up 20 seconds             6379/tcp
learnhub-db-1      postgres:17    "docker-entrypoint.s…"   db        21 seconds ago   Up 20 seconds (healthy)   5432/tcp
```

That output is from Docker Compose v2 on Ubuntu 24.04, in a folder named learnhub, which is why the names start that way. Only the API publishes a port to the laptop; Postgres and Redis stay private to the Compose network.

---

## 3. CI Pipelines and Production Services

On a CI runner, Docker removes the question "which tools are installed on this machine". The build happens inside the image, and the exact image that passed the tests is the one that ships.

```yaml
name: ci
on:
  push:
    branches: [main]
  pull_request:
jobs:
  build-test:
    runs-on: ubuntu-24.04
    permissions:
      contents: read
      packages: write
    steps:
      - uses: actions/checkout@v4
      - name: Build image
        run: docker build -t ghcr.io/learnhub/api:${{ github.sha }} .
      - name: Run tests inside the image
        run: docker run --rm ghcr.io/learnhub/api:${{ github.sha }} npm test
      - name: Log in to GHCR
        if: github.ref == 'refs/heads/main'
        uses: docker/login-action@v3
        with:
          registry: ghcr.io
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}
      - name: Push the tested image
        if: github.ref == 'refs/heads/main'
        run: docker push ghcr.io/learnhub/api:${{ github.sha }}
```

*.github/workflows/ci.yml. The tag is the commit SHA, so every image maps to exactly one commit.*

In production the same image runs as many copies behind a load balancer. With microservices, each service has its own image and its own release cycle, and an orchestrator such as Kubernetes or Amazon ECS keeps the right number running.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
spec:
  replicas: 3
  selector:
    matchLabels:
      app: api
  template:
    metadata:
      labels:
        app: api
    spec:
      containers:
        - name: api
          image: ghcr.io/learnhub/api:7f3a9c2e1b4d
          ports:
            - containerPort: 3000
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*A Kubernetes Deployment that runs three copies of the image CI produced. You will write these properly in the Kubernetes course.*

![Two rows. Top row from left to right: the laptop runs docker compose up. The CI runner builds and tests the image once, in yellow. The registry stores it as ghcr.io api tagged with the commit SHA. An arrow goes down to the bottom row: staging runs the same image with test data, then production runs it as Kubernetes pods, in black.](../images/docker-docker-use-cases/1796022632160-998461493.png)

*One image travels from the laptop to production without being rebuilt.*

---

## 4. Data Science and Machine Learning

For a data team the pain is not speed, it is trust. A model that scores 0.81 on one laptop and 0.77 on another usually means different library versions, different BLAS builds or different random seeds. A pinned image fixes the first two.

```dockerfile
FROM python:3.12-slim
WORKDIR /work
COPY requirements.lock .
RUN pip install --no-cache-dir -r requirements.lock
COPY . .
CMD ["python", "train.py", "--seed", "42"]
```

*requirements.lock pins every package to an exact version, for example scikit-learn==1.5.2.*

```bash
docker build -t recsys:2026.11 .
docker run --rm recsys:2026.11 python -c "import sklearn, numpy; print(sklearn.__version__, numpy.__version__)"
```

```plaintext
1.5.2 2.1.3
```

Everyone now prints the same versions, so a different score points to data or code, not to the laptop. For GPU training on a Linux server, install the **NVIDIA Container Toolkit** on the host and add `--gpus all` to `docker run`. The GPU driver stays on the host; the CUDA libraries go in the image.

---

## 5. Legacy Apps and Throwaway Tools

#### Rescuing an old app

The PHP 7.4 portal could not wait for a rewrite, and its CentOS 7 server was a security risk. The official `php:7.4-apache` image still exists, so the app can move to a patched, modern host while it keeps its old runtime inside a container.

```dockerfile
FROM php:7.4-apache
RUN docker-php-ext-install mysqli pdo_mysql
COPY src/ /var/www/html/
RUN chown -R www-data:www-data /var/www/html
EXPOSE 80
```

*A stopgap, not a cure. PHP 7.4 itself no longer gets security fixes, so plan the upgrade.*

#### Tools you need for ten minutes

Need a Postgres to test a migration, or a specific Terraform version to format some files? Run it, use it, and let `--rm` remove it.

```bash
docker run --rm -d --name pg-test -e POSTGRES_PASSWORD=test -p 5433:5432 postgres:17
docker run --rm -v "$PWD":/work -w /work hashicorp/terraform:1.9.8 fmt -recursive
docker stop pg-test
```

*Port 5433 on the laptop avoids clashing with a Postgres that may already use 5432.*

---

## 6. When Docker Is the Wrong Tool

Knowing where not to use Docker is what the CTO was really asking for.

| Situation | Why Docker struggles | Better option |
|---|---|---|
| Desktop GUI apps like a video editor | Containers are built for servers, not screens and GPUs on a laptop | Install the app normally |
| iOS or macOS builds | Xcode needs macOS, and containers share a Linux kernel | macOS CI runners |
| A small static website | A container adds a server to patch for files that never change | Object storage plus a CDN |
| Large production databases | Backups, failover and tuning are hard to get right yourself | A managed service such as Amazon RDS |
| Custom kernel modules | Containers cannot bring their own kernel | VMs or bare metal |

![A decision chart from top to bottom. First question in yellow: needs a GUI or macOS? If yes, run it natively, not in a container. If no, the next question: runs on many machines or many times? If no, a plain script may be enough. If yes, the next question: big stateful database? If yes, prefer a managed service such as Amazon RDS. If no, containerize it, shown in black.](../images/docker-docker-use-cases/1796022632831-228061136.png)

*A quick filter Yuvan used before containerizing anything.*

---

## 7. Yuvan's Plan, Done Properly

1. **Start with local development:** add `compose.yaml` to the API repo and test it with the next new hire.
2. **Move CI into images:** build once per commit, run tests inside the image, push only from main.
3. **Ship to production by SHA tag** so staging and production run the same bytes.
4. **Give the data team a pinned training image** and a fixed seed.
5. **Lift the PHP portal** onto a patched Ubuntu 24.04 host in a container, with an upgrade ticket opened the same day.
6. **Say no to the video editor** and explain why with the table above.

Six weeks later, a new hire went from laptop to a running API in 40 minutes. Flaky CI failures dropped from one in six builds to about one in fifty, and those were real test failures. Both data scientists got 0.79 on the same data, and the CentOS 7 server was switched off.

> 💡 **What changed**
> 
> Yuvan did not containerize everything. Each yes and each no was tied to a specific pain, which is exactly how to answer the CTO, and an interviewer.

---

## 8. Common Myths

**✅ Pros**

- Reality: Docker helps most where consistency across many machines matters.
- Reality: containers run fine in production; most of Kubernetes is built on them.
- Reality: databases can run in containers, but managed services often save more effort.
- Reality: a container keeps an old runtime working but does not patch it.

**❌ Cons**

- Myth: every application should be put in Docker.
- Myth: Docker is only for local development.
- Myth: databases can never run in containers.
- Myth: containerizing a legacy app makes it secure.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rebuilding the image in every pipeline stage | The image you deploy is not the one you tested | Build once, promote the same tag |
| Using depends_on without a health check | The app starts before the database accepts connections | Use condition: service_healthy |
| Copying production secrets into compose.yaml | Secrets end up in Git history | Use a secrets manager or env files kept out of Git |
| Treating a containerized legacy app as finished | The old runtime keeps collecting vulnerabilities | Open an upgrade plan the same week |
| Forgetting --rm on throwaway containers | Dozens of stopped containers fill the disk | Add --rm or run docker container prune |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where have you used Docker? | A specific use case, the pain it removed and a number |
| How does Docker help CI? | Same build environment on every runner, build once and promote the tested image |
| Would you run a production database in Docker? | It is possible, but weigh backups and failover against a managed service |
| When would you not use Docker? | GUI apps, macOS builds, static sites, custom kernels |
| How do you make ML results reproducible? | Pinned image, locked dependencies, fixed seeds, same data version |

#### A weak answer and a strong one

> We use Docker everywhere because it is the industry standard and makes things faster.

> We used Docker in three places. Compose cut onboarding from two days to 40 minutes. CI builds one image per commit and deploys that same tag, which stopped flaky builds caused by runner drift. And we lifted an old PHP 7.4 app off an end of life CentOS 7 server as a stopgap. We chose not to containerize our production database and stayed on a managed service.

The strong answer gives reasons, numbers and a deliberate no, which shows judgement rather than enthusiasm.

---

## 11. Try This Today

Free, on any machine with Docker installed, in about 30 minutes.

- **Local stack:** save the compose.yaml above, swap the api service for `image: nginx` with port `8080:80`, and run `docker compose up -d` then `docker compose ps`.
- **Throwaway database:** start the `pg-test` container above and connect with `docker exec -it pg-test psql -U postgres`.
- **Version check:** run `docker run --rm python:3.12-slim python -c "import sys; print(sys.version)"` on two different machines and compare.
- **Decide:** list three apps at your job or college and run each through the decision chart in section 6.

---

## 12. Key Takeaways

- Docker pays off when the same software must run the same way on many machines or many times.
- Compose turns a long setup guide into one `docker compose up`.
- In CI, build one image per commit, test it and ship that exact image.
- Pinned images make ML results comparable; containers can also keep legacy apps alive while you plan an upgrade.
- GUI apps, macOS builds, static sites and big databases are often better served without Docker.
- Next up is **Docker Client**, which opens the hood on the `docker` command itself and how it talks to the daemon.
