# Twelve-factor applications

*OpenShift › Application Modernization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-twelve-factor-applications

Arnav was an SRE at an edtech company in Noida. Every Sunday at 10 AM about 40,000 students sat a mock entrance test on the exam service, a Python app running on OpenShift. The app had been lifted from VMs a year earlier, and on paper it was cloud native: it ran in containers, it had an autoscaler, and it had three environments.

Then one Sunday the autoscaler did its job. It grew the app from 3 to 12 pods at 10:05, and shrank it back at 11:40. Around 1,900 students saw *submission failed* as pods were removed mid request. When the team went to read the logs, there were none: the app wrote them to a file inside the container, and those pods no longer existed. On Monday they also found that the prod image was built separately from staging and carried a different version of a database driver. Arnav realised the app ran on a modern platform but was not built to be run by one.

![Map of this topic. At the top is Twelve-factor applications. Below it are six parts: the twelve rules mapped to OpenShift. Config in the environment with ConfigMaps and Secrets. Build, release, run, with one image everywhere. Stateless processes that scale and shut down cleanly. Logs and admin tasks, using stdout and Jobs. And interview questions, what they ask.](../images/openshift-twelve-factor-applications/1796022955742-917420341.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Twelve-Factor App Is

> 💡 **In one line**
> 
> A twelve-factor application follows twelve design rules, first written by engineers at Heroku in 2011, that make an app easy to deploy, scale and replace on a platform: one codebase, config in the environment, stateless processes, disposable pods, logs as streams and the same build in every environment.

The rules are not tied to any product, but they fit OpenShift and Kubernetes almost one to one, because those platforms assume exactly this kind of app. In 2024 the methodology was open sourced so the community can keep it current. In an application modernization project, it works as a checklist: score the app against each factor, fix the gaps, and most of the 2 AM surprises go away.

---

## 2. The Twelve Factors on OpenShift

| Factor | The rule | How you do it on OpenShift |
|---|---|---|
| I. Codebase | One repo per app, many deploys | One Git repo builds one image for every environment |
| II. Dependencies | Declare and isolate them | requirements.txt or package.json, installed inside the image |
| III. Config | Store config in the environment | ConfigMaps and Secrets injected as env variables |
| IV. Backing services | Treat them as attached resources | Databases and caches reached by URLs from Secrets |
| V. Build, release, run | Keep the stages separate | Build an image once, then release it with config |
| VI. Processes | Run as stateless processes | Pods keep no local state; sessions go to Redis |
| VII. Port binding | Export services by port | containerPort, a Service and a Route |
| VIII. Concurrency | Scale out with processes | replicas and a HorizontalPodAutoscaler |
| IX. Disposability | Fast start, graceful stop | Probes, SIGTERM handling, terminationGracePeriodSeconds |
| X. Dev/prod parity | Keep environments alike | Promote the same image digest through namespaces |
| XI. Logs | Treat logs as event streams | Write to stdout; the logging stack collects it |
| XII. Admin processes | Run one off tasks the same way | Jobs using the same image and config |

Arnav scored the exam service honestly. It passed 5 of the 12. The next sections cover the factors that hurt most.

---

## 3. Config in the Environment

The old image carried a `settings_prod.py` file with the database password inside it, so every environment needed its own image. Factor III says the image should hold code only, and everything that changes between environments comes from outside.

```bash
oc create configmap exam-config -n exam-prod --from-literal=EXAM_TIME_LIMIT_MIN=180 --from-literal=LOG_LEVEL=info
oc create secret generic exam-secrets -n exam-prod --from-file=DATABASE_URL=./database-url.txt --from-file=REDIS_URL=./redis-url.txt
```

*Plain settings go in a ConfigMap. Anything secret goes in a Secret, read from files so it never appears in shell history.*

The app just reads environment variables, which works the same on a laptop, in CI and on the cluster.

```python
import os

DATABASE_URL = os.environ["DATABASE_URL"]
REDIS_URL = os.environ["REDIS_URL"]
EXAM_TIME_LIMIT_MIN = int(os.environ.get("EXAM_TIME_LIMIT_MIN", "180"))
LOG_LEVEL = os.environ.get("LOG_LEVEL", "info")
```

*Required values fail fast at startup if missing. Optional ones have safe defaults.*

Those two lines of config are also factor IV in action: PostgreSQL and Redis are attached resources. Moving to a managed database later means changing one Secret, not the code.

---

## 4. Build, Release, Run and Dev/Prod Parity

Factor V splits the life of a deploy into three stages. **Build** turns a commit into an image. **Release** combines that image with an environment's config. **Run** starts processes from the release. The image is never rebuilt for production.

![Build, release, run in two rows. First row: a Git commit tagged v2.7.0, then build once into an image with a digest, highlighted in yellow, then staging runs the same image with staging config. Second row: oc tag promotes the same digest, then the release combines the image with prod config, highlighted in yellow, then run, the pods in the exam-prod namespace.](../images/openshift-twelve-factor-applications/1796022956502-748586452.png)

*The bytes that passed staging are exactly the bytes that run in production.*

```bash
oc tag exam-staging/exam-service:2.7.0 exam-prod/exam-service:2.7.0
```

```plaintext
Tag exam-service:2.7.0 set to exam-staging/exam-service@sha256:9c1e4b7d2a0f86c3e15d7b9a4f2e8c61d0b3a5f7e9c2d4b6a8f0e1c3d5b7a9f2.
```

`oc tag` points the prod image stream at the same digest that staging tested. That is factor X, dev/prod parity: environments differ only in config, never in code or libraries. The driver mismatch from Arnav's Sunday cannot happen any more.

---

## 5. Stateless, Scalable, Disposable Processes

Factors VI to IX decide whether the autoscaler is a friend or a threat. Pods must keep no state of their own, listen on a port, scale out by adding copies, and start and stop cleanly.

![Request path and attached resources from top to bottom. A Route for exams.example.in sends traffic to the Service exam-service on port 8080. The Service balances across stateless pods, highlighted in yellow, which the HPA scales from 3 to 12. The pods connect to PostgreSQL with a URL from a Secret, to Redis as the session store, and write stdout logs that the cluster collects.](../images/openshift-twelve-factor-applications/1796022957172-743981113.png)

*Any pod can serve any student, so adding or removing pods loses nothing.*

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: exam-service
  namespace: exam-prod
spec:
  replicas: 3
  selector:
    matchLabels:
      app: exam-service
  template:
    metadata:
      labels:
        app: exam-service
    spec:
      terminationGracePeriodSeconds: 40
      containers:
        - name: app
          image: image-registry.openshift-image-registry.svc:5000/exam-prod/exam-service:2.7.0
          command: ["gunicorn", "--bind", "0.0.0.0:8080", "--workers", "4", "--graceful-timeout", "30", "app:app"]
          ports:
            - containerPort: 8080
          envFrom:
            - configMapRef:
                name: exam-config
            - secretRef:
                name: exam-secrets
          readinessProbe:
            httpGet:
              path: /healthz/ready
              port: 8080
            periodSeconds: 5
          livenessProbe:
            httpGet:
              path: /healthz/live
              port: 8080
            periodSeconds: 10
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*Config from the environment, a port, probes and a grace period longer than gunicorn's own graceful timeout.*

- **Port binding:** the app serves HTTP itself on 8080. `oc expose deployment/exam-service --port=8080` creates the Service, and `oc create route edge --service=exam-service` publishes it over HTTPS.
- **Disposability:** on scale down, OpenShift sends SIGTERM and waits up to 40 seconds before SIGKILL. gunicorn stops taking new requests and finishes the ones in flight.
- **The real bug:** the old image started with `sh start.sh`, so SIGTERM reached the shell, not the app. After the grace period every open request was killed. Starting gunicorn directly as the container command fixed it.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: exam-service
  namespace: exam-prod
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: exam-service
  minReplicas: 3
  maxReplicas: 12
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
```

*Factor VIII: scale by adding identical processes, not by making one process bigger.*

```bash
oc get hpa exam-service -n exam-prod
```

```plaintext
NAME           REFERENCE                 TARGETS        MINPODS   MAXPODS   REPLICAS   AGE
exam-service   Deployment/exam-service   cpu: 68%/70%   3         12        9          21d
```

---

## 6. Logs and Admin Processes

Factor XI says an app should not manage log files at all. It writes one event per line to stdout, and the platform collects, stores and searches it. On OpenShift that is the cluster logging stack, and `oc logs` reads the same stream. This output is from the exam service; your fields will differ.

```bash
oc logs deployment/exam-service -n exam-prod --since=5m --tail=2
```

```plaintext
{"ts":"2026-11-22T10:14:07Z","level":"info","msg":"answer saved","exam_id":"MOCK-114","latency_ms":38}
{"ts":"2026-11-22T10:14:07Z","level":"info","msg":"answer saved","exam_id":"MOCK-114","latency_ms":41}
```

Factor XII covers one off tasks such as database migrations. They run as a Job with the same image and the same config as the app, never from someone's laptop.

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: exam-migrate-2-7-0
  namespace: exam-prod
spec:
  backoffLimit: 0
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: migrate
          image: image-registry.openshift-image-registry.svc:5000/exam-prod/exam-service:2.7.0
          command: ["alembic", "upgrade", "head"]
          envFrom:
            - secretRef:
                name: exam-secrets
```

*The migration uses the exact release it belongs to. backoffLimit 0 stops a failed migration from retrying on its own.*

---

## 7. Arnav's Fixes, Done Properly

1. **Score the app:** go through all twelve factors and write down each gap.
2. **Move config out:** delete `settings_prod.py` and create a ConfigMap and a Secret per environment.
3. **Build once:** the pipeline builds one image per Git tag and promotes it with `oc tag`.
4. **Make pods disposable:** start gunicorn directly, add probes and a 40 second grace period.
5. **Move sessions out:** keep exam progress in Redis so any pod can serve any student.
6. **Fix logs:** write JSON lines to stdout and remove the file logger.
7. **Run migrations as Jobs:** one Job per release, before the rollout.

> 💡 **What changed**
> 
> The platform was the same OpenShift cluster with the same autoscaler. What changed was the app: it now expected to be started, scaled and stopped by someone else. Two Sundays later the HPA went from 3 to 12 pods and back, and not one submission failed.

---

## 8. Common Myths

**✅ Pros**

- Reality: running in a container does not make an app twelve-factor; the design does.
- Reality: the rules are a checklist to improve against, and most teams fix the worst gaps first.
- Reality: a twelve-factor app can still be stateful, as long as the state lives in backing services.

**❌ Cons**

- Myth: if it runs on OpenShift, it is already cloud native.
- Myth: an app must meet all twelve factors before it can move.
- Myth: twelve-factor apps cannot store any data.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Building a separate image per environment | Prod runs code that staging never tested | Build once and promote the same digest |
| Baking passwords into the image | Anyone who can pull the image can read them | Use Secrets injected at run time |
| Starting the app through a shell script | SIGTERM never reaches the app and requests are cut | Run the app as the container command, or use exec |
| Writing logs to files in the container | Logs vanish with the pod | Write to stdout and let the platform collect them |
| Running migrations from a laptop | Wrong version or config hits production | Run a Job with the release image |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a twelve-factor app? | Twelve rules for apps run by a platform; name the key ones with examples |
| How do you handle config on OpenShift? | ConfigMaps and Secrets as env variables, nothing in the image |
| Why build once and promote? | Dev/prod parity, the tested digest is what runs in prod |
| What does disposability mean in practice? | Fast start, SIGTERM handling, probes, grace period |
| Where should logs go? | stdout as an event stream, collected by the logging stack |

#### A weak answer and a strong one

> A twelve-factor app is a microservice that runs in Docker and uses environment variables.

> It is a set of twelve rules for apps that a platform runs. On OpenShift, config comes from ConfigMaps and Secrets, we build one image and promote the same digest with oc tag, pods are stateless with sessions in Redis, they handle SIGTERM within the grace period, logs go to stdout and migrations run as Jobs. Fixing SIGTERM alone stopped our failed submissions during scale down.

The strong answer ties the rules to concrete OpenShift features and a real result.

---

## 11. Try This Today

Score an app you know against the twelve factors, then fix one gap. The Developer Sandbox for Red Hat OpenShift is free and enough for this.

- **Score it:** write the twelve factors in a list and mark each one pass or fail for your app.
- **Move config:** create a ConfigMap with one setting and load it with `envFrom`.
- **Test shutdown:** run `oc delete pod` while sending requests with a loop of `curl`, and check whether any fail.
- **Check logs:** confirm that `oc logs` shows your app's output; if it is empty, the app is writing to a file.

---

## 12. Key Takeaways

- The twelve factors are design rules that make an app easy for a platform to deploy, scale and replace.
- Config lives in ConfigMaps and Secrets, so one image works in every environment.
- Build once and promote the same digest; that is how staging really predicts production.
- Pods must be stateless and disposable: handle SIGTERM, use probes and keep state in backing services.
- Logs go to stdout and one off tasks run as Jobs with the release image.
- Next up is **Microservices**, which explains when to split an app into smaller services and what that costs in operations.
