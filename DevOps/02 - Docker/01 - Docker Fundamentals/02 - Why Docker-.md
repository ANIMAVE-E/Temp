# Why Docker?

*Docker › Docker Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-why-docker

Anvi was a platform engineer at an edtech company in Jaipur. The company ran 14 services on 9 EC2 instances, and every deploy was a 45 minute ritual of SSH sessions and shell scripts. In March, a release went out on the evening exam results were published. It broke the results page, and rolling back by hand took 70 minutes while about 3,000 students refreshed a blank screen and parents called the support line.

At the post mortem the CTO asked a fair question. "Everyone keeps saying we should use Docker. Why? Give me real reasons, with numbers, by Monday." Anvi knew the buzzwords but not how to turn them into a case a CTO would sign off. Those 9 servers cost about ₹50,000 a month, new joiners took two days to set up the code base, and nobody could say for sure which version of anything was running where.

This topic is the case Anvi built. Each reason below is a real benefit you can show with a command, not a slogan.

![Map of this topic. A black header node reads Why Docker? and points into a dashed box of six parts. One artifact everywhere, build once and run anywhere. Versions side by side, Python 3.10 and 3.12. One command onboarding, docker compose up. Fast deploys and rollbacks, by switching the image tag. Anvi's case, 9 servers down to 5. Interview questions, what they really ask.](../images/docker-why-docker/1796022782362-938116206.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Why Docker, in One Line

> 💡 **In one line**
> 
> Teams use Docker because it turns an application and its whole environment into one versioned image, so the exact thing that was tested is the exact thing that runs, starts in seconds, sits next to other apps without conflicts, and can be rolled back by changing a tag.

Every benefit in this topic comes from that single idea. Once the environment lives inside the image, it stops being something each server, laptop and CI runner has to get right on its own.

The previous topic explained *what* Docker is. This one is about *why* teams adopt it, and also when they should not.

---

## 2. The Same Artifact From Laptop to Production

Before Docker, Anvi's team built a jar or a zip, copied it to each server and hoped the servers matched. With Docker, CI builds one image, gives it a version tag and pushes it to a registry. Every environment pulls that same image.

![Build once, run anywhere. A Dockerfile in the Git repo goes to CI, which builds the image once as payments:v1.4.3, highlighted in yellow. CI pushes it to a registry, Amazon ECR in Mumbai. The registry serves the same image to three places: a laptop, QA, and production, which is shown in black.](../images/docker-why-docker/1796022783043-692692473.png)

*One build, many places. QA tests the very image production will run.*

Images also have a content digest, a SHA256 hash of their contents. A tag like `v1.4.3` can in theory be pushed again, but a digest never changes. Deploying by digest guarantees byte for byte the same image.

```bash
docker image inspect --format '{{index .RepoDigests 0}}' 123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments:v1.4.3
```

*Prints the digest of an image you have pulled. 123456789012 is a placeholder AWS account ID.*

```plaintext
123456789012.dkr.ecr.ap-south-1.amazonaws.com/payments@sha256:4c8e2f91a7d03b6e5f1c9a2d8b7e40f3a6c5d1e9b2f8a07c3d6e5b4a1f9c2e7d
```

> **Note**
> 
> "It works on my machine" mostly disappears, because the machine is now part of the image. What still differs between environments is configuration, such as database URLs and secrets, which you pass in at run time.

---

## 3. Different Versions Side by Side

Anvi's oldest service needed Python 3.10. The new recommendation engine needed 3.12. On a plain server, two Python versions plus two sets of system libraries is a classic source of breakage. With Docker each service carries its own runtime.

```bash
docker run --rm python:3.10.14-slim python --version
docker run --rm python:3.12.4-slim python --version
```

*Each command starts a throwaway container from a pinned image. Neither version is installed on the host.*

```plaintext
Python 3.10.14
Python 3.12.4
```

The same goes for Java 17 and 21, Node 20 and 22, or two different PostgreSQL versions for two products. The host only needs Docker.

---

## 4. Onboarding in One Command

New joiners at Anvi's company used to follow a 40 step wiki page to install Python, PostgreSQL and Redis at the right versions. Docker Compose replaces that page with one file in the repo.

```yaml
services:
  api:
    build: .
    ports:
      - "8000:8000"
    environment:
      DATABASE_URL: postgresql://app:app@db:5432/courses
      REDIS_URL: redis://cache:6379/0
    depends_on:
      db:
        condition: service_healthy
      cache:
        condition: service_started
  db:
    image: postgres:16.4
    environment:
      POSTGRES_USER: app
      POSTGRES_PASSWORD: app
      POSTGRES_DB: courses
    volumes:
      - pgdata:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U app -d courses"]
      interval: 5s
      timeout: 3s
      retries: 10
  cache:
    image: redis:7.4
volumes:
  pgdata:
```

*compose.yaml. Three services: the app built from the local Dockerfile, PostgreSQL with a health check, and Redis. These passwords are for local development only.*

```bash
docker compose up -d
docker compose ps --format 'table {{.Service}}\t{{.Status}}'
```

```plaintext
SERVICE   STATUS
api       Up 12 seconds
cache     Up 13 seconds
db        Up 13 seconds (healthy)
```

Output from a laptop with Docker Desktop; your times will differ. The new joiner clones the repo, runs one command and has the full stack running in a few minutes instead of two days.

---

## 5. Faster Deploys and One Minute Rollbacks

With images, a deploy is just "run the new tag" and a rollback is just "run the old tag". Nothing is installed or compiled on the server. Here is a GitHub Actions workflow that builds and pushes an image whenever a version tag is pushed.

```yaml
name: build-and-push
on:
  push:
    tags: ["v*"]
permissions:
  contents: read
  id-token: write
jobs:
  image:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/gha-ecr-push
          aws-region: ap-south-1
      - id: ecr
        uses: aws-actions/amazon-ecr-login@v2
      - uses: docker/setup-buildx-action@v3
      - uses: docker/build-push-action@v6
        with:
          push: true
          tags: ${{ steps.ecr.outputs.registry }}/payments:${{ github.ref_name }}
```

*.github/workflows/image.yml. It logs in to AWS with OIDC instead of stored keys, then builds and pushes payments:v1.4.3 when the tag v1.4.3 is pushed.*

On the server, a rollback is three commands.

```bash
REG=123456789012.dkr.ecr.ap-south-1.amazonaws.com
docker stop payments && docker rm payments
docker run -d --name payments --restart unless-stopped -p 8080:8080 "$REG/payments:v1.4.2"
```

*The old image is usually still cached on the server, so this takes seconds. Orchestrators like Kubernetes or Amazon ECS do the same thing automatically.*

![Deploy and rollback decision. Deploy v1.4.3 with docker run and the new tag. Then a health check, highlighted in yellow, asks whether it is healthy within 2 minutes. If yes, keep v1.4.3 and remove the old container, shown in black. If no, roll back by running v1.4.2 again, highlighted in yellow, and the service is restored in about one minute, shown in black.](../images/docker-why-docker/1796022783687-925740322.png)

*A rollback is not a rebuild. It is running an image you already trust.*

---

## 6. Better Use of Servers

Containers share the host kernel, so they do not pay for a full guest operating system each. You can safely pack several services on one machine and give each a hard limit.

```bash
docker run -d --name courses --memory 384m --cpus 0.5 courses:v2.8.0
docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}'
```

*`--memory` and `--cpus` set cgroup limits, so one greedy service cannot starve the others.*

```plaintext
NAME       CPU %     MEM USAGE / LIMIT
payments   2.41%     318.6MiB / 512MiB
courses    1.07%     211.4MiB / 384MiB
notify     0.12%     64.2MiB / 128MiB
```

Output from one of Anvi's pilot servers; yours will differ. Three services that each had a whole VM to themselves now share one, with clear limits.

---

## 7. Anvi's Case, Made Properly

Anvi did not send the CTO a list of buzzwords. Anvi ran a two week pilot with three services and measured everything.

1. Wrote a Dockerfile for each of the three services and a compose.yaml for local development.
2. Added the build and push workflow so every version tag produced one image in Amazon ECR.
3. Deployed the images on two existing EC2 instances with memory and CPU limits.
4. Practised a rollback on purpose, twice, and timed it.
5. Put the before and after numbers in one table.

| Measure | Before | After the pilot |
|---|---|---|
| Deploy time per service | About 45 minutes | About 6 minutes |
| Rollback time | 70 minutes in March | Under 1 minute |
| New joiner setup | About 2 days | About 20 minutes |
| Servers for all 14 services | 9 EC2 instances | 5 projected |
| Monthly server bill | About ₹50,000 | About ₹28,000 projected |

The CTO approved moving all 14 services over the next quarter. Results night in June went out with a Docker deploy, and a small bug in the PDF download was rolled back in 50 seconds before most students even noticed.

> 💡 **What changed**
> 
> The reasons were the same ones everyone repeats: consistency, speed, density. What convinced the CTO was that Anvi tied each reason to a command that could be shown and a number that could be checked.

---

## 8. When Docker Is Not the Right Tool

A good engineer knows the limits too. Docker is a strong default for server side apps, but not for everything.

| Situation | Docker fit | Why |
|---|---|---|
| Web APIs and microservices | Excellent | Stateless, many deploys, many environments |
| CI build and test jobs | Excellent | Clean, repeatable environment every run |
| Production databases | Possible, with care | Needs volumes, backups and tuning; managed services like Amazon RDS are often simpler |
| Desktop GUI apps | Poor | Containers are built for headless processes |
| Apps needing a different kernel | Poor | Containers share the host kernel; use a VM |
| One tiny script on one server | Often overkill | A systemd unit may be simpler |

#### Common myths

**✅ Pros**

- Reality: Docker gives consistency and fast rollbacks, but you still need monitoring, backups and security.
- Reality: containers share the host kernel, so isolation is weaker than a VM unless you harden them.
- Reality: a team of three with two services benefits from Compose and images too.
- Reality: Docker changes how you ship, not how well your code is written.

**❌ Cons**

- Myth: once we use Docker, operations problems go away.
- Myth: containers are as isolated as virtual machines by default.
- Myth: Docker is only worth it for big companies with hundreds of services.
- Myth: moving to Docker will make a slow app fast.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Building a new image on each server | Every environment may get a slightly different image | Build once in CI and pull everywhere |
| Deploying the latest tag | No way to know or roll back what is running | Use version tags or digests |
| Baking secrets into the image | Anyone who can pull the image can read them | Pass secrets at run time from a secret store |
| No memory limits | One leaking container takes down the whole host | Set --memory and --cpus, or limits in your orchestrator |
| Adopting Docker without measuring | No proof it helped, hard to get buy in | Record deploy, rollback and setup times before and after |

---

## 10. Interview Questions on This Topic

Interviewers ask "why Docker" to see if you understand the trade offs, not just the commands.

| Question | What a strong answer includes |
|---|---|
| Why would a team adopt Docker? | One image from CI to prod, version isolation, fast rollbacks, better density |
| How does Docker help rollbacks? | Old images stay in the registry; run the previous tag or digest |
| Tag vs digest? | Tags can be moved; a digest is a content hash and never changes |
| When would you not use Docker? | GUI apps, apps needing another kernel, or when a managed service is simpler |
| How did containers cut costs? | Shared kernel, many services per host, limits through cgroups |

#### A weak answer and a strong one

> Docker is good because it is fast and everyone uses it, and it solves the works on my machine problem.

> Docker lets CI build one versioned image that QA and production pull unchanged, so we test exactly what we ship. Each service carries its own runtime, so Python 3.10 and 3.12 run side by side. Rollback is running the previous tag, which took us under a minute instead of over an hour. With memory and CPU limits we moved 14 services from 9 instances towards 5. I would still use a VM or a managed service for things like a different kernel or a production database.

The strong answer gives reasons, numbers and limits. Showing you know when not to use a tool is a senior signal.

---

## 11. Try This Today

About 30 minutes on any machine with Docker installed, free.

- **Two versions:** run `docker run --rm python:3.10.14-slim python --version` and the 3.12.4 one, and confirm neither is installed on your host.
- **One command stack:** save the compose.yaml above with a tiny Dockerfile for any app, or remove the api service, then run `docker compose up -d` and `docker compose ps`.
- **Practise a rollback:** run `nginx:1.26` as a container named web, replace it with `nginx:1.27`, then roll back to 1.26 and time how long it takes.
- **Set limits:** start a container with `--memory 128m` and watch it in `docker stats`.
- **Clean up:** `docker compose down -v` and `docker system prune`.

---

## 12. Key Takeaways

- Docker's core value is one versioned image that runs the same in every environment.
- Each service carries its own runtime, so conflicting versions live happily on one host.
- Compose turns a long setup wiki into one command for new joiners.
- Deploys become "run the new tag" and rollbacks become "run the old tag".
- Know the limits: GUI apps, other kernels and some stateful systems may fit better elsewhere.
- Next up is **Problems Docker Solves**, which walks through specific failures like dependency conflicts and environment drift, and exactly how containers prevent each one.
