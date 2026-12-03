# Deployment Failures

*CI/CD › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-deployment-failures

Siya was the SRE at a food delivery startup in Hyderabad. Friday dinner time, between 7 and 10 PM, brought about 60% of the week's orders. One Friday at 7:12 PM a developer merged a small change to the orders API, and the pipeline went green in 6 minutes: build, test, push image, `kubectl apply`, done. Everyone moved on.

At 7:15 the support dashboard lit up. Customers saw "Something went wrong" at checkout. The new pods started, but the code expected a new environment variable for the payment gateway that nobody had added to the production secret. The deployment had no readiness probe, so Kubernetes treated each new pod as ready the moment its container started and retired the old, healthy pods. For 18 minutes, every order failed. About 4,200 orders were lost, worth roughly ₹6 lakh, and the pipeline still showed a proud green tick. This lesson is how Siya made sure a broken release could never look green again.

![Map of this topic. A black header node reads Deployment Failures and points to six parts. Where deploys break, from image to traffic. Wait and roll back, a safer deploy job. Green but broken, readiness probes. Migrations and config, secrets and schema. Reading pod states, Pending, BackOff and OOM. And interview questions, what they really ask.](../images/ci-cd-deployment-failures/1796025576704-759579263.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Deployment Failure Really Is

> 💡 **In one line**
> 
> A deployment failure is any release where the new version does not end up running healthy and serving traffic, whether the pipeline stops with an error or, worse, reports success while users see errors.

Build and test failures stop before anything reaches users. Deployment failures happen at the riskiest moment, when real traffic is involved. They come in two shapes. **Loud failures** stop the deploy step: the image cannot be pulled, the rollout times out, the manifest is rejected. **Silent failures** pass the pipeline but break the product, like Siya's Friday.

Loud failures are annoying but safe. Silent ones are what cost money. So the first job of a good deploy stage is to turn silent failures into loud ones, and the second is to recover fast when one happens.

---

## 2. Where a Deploy Can Break

On Kubernetes, a release is a chain of steps after the pipeline changes the image tag. Each step has its own typical failure.

![The path of a release in two rows. Top row: update the manifest with a new image tag. Then schedule the pod, which needs enough CPU and memory to fit on a node. Then pull the image, highlighted in yellow, which needs the tag to exist and registry auth to work. Bottom row: start the container, highlighted in yellow, which needs config and secrets and must not crash. Then pass readiness, highlighted in yellow, where the probe returns 200. Finally, in black, the pod receives traffic and old pods retire.](../images/ci-cd-deployment-failures/1796025577468-350538633.png)

*A rollout is only done when new pods are ready and serving. Anything earlier is still in progress.*

| Pod status or event | What it means | First command to run |
|---|---|---|
| Pending, FailedScheduling | No node has enough CPU or memory, or a node rule blocks it | kubectl describe pod |
| ErrImagePull, ImagePullBackOff | Wrong tag, wrong registry path or no pull permission | kubectl describe pod |
| CreateContainerConfigError | A referenced Secret or ConfigMap or key is missing | kubectl describe pod |
| CrashLoopBackOff | The app starts and exits again and again | kubectl logs --previous |
| Running but 0/1 READY | Readiness probe is failing | kubectl describe pod, then app logs |
| OOMKilled in last state | Container went over its memory limit | kubectl describe pod, check limits |

---

## 3. Green Pipeline, Broken App

Siya's pipeline had two gaps. It ran `kubectl apply` and finished immediately, because `apply` only submits the change and does not wait for pods. And without a readiness probe, Kubernetes had no way to know the new pods could not take orders.

Here is the deployment after the fix, with each safety setting doing a real job.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders-api
  namespace: prod
spec:
  replicas: 4
  progressDeadlineSeconds: 300
  revisionHistoryLimit: 5
  selector:
    matchLabels:
      app: orders-api
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  template:
    metadata:
      labels:
        app: orders-api
    spec:
      containers:
        - name: orders-api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/orders-api:1.42.0
          ports:
            - containerPort: 8080
          envFrom:
            - secretRef:
                name: orders-api-env
          readinessProbe:
            httpGet:
              path: /healthz/ready
              port: 8080
            initialDelaySeconds: 5
            periodSeconds: 5
            failureThreshold: 3
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 512Mi
```

*A rolling update that never drops below 4 ready pods, waits for readiness and gives up after 5 minutes.*

- **readinessProbe:** a pod only joins the Service after `/healthz/ready` returns success. Siya's team made that endpoint check the database and the payment config, not just return 200.
- **maxUnavailable: 0 and maxSurge: 1:** Kubernetes adds one new pod at a time and removes an old pod only after a new one is ready. A broken version can never replace healthy pods.
- **progressDeadlineSeconds: 300:** if the rollout makes no progress for 5 minutes, the Deployment is marked as failed with `ProgressDeadlineExceeded`.
- **revisionHistoryLimit: 5:** keeps old ReplicaSets so `kubectl rollout undo` has something to go back to.

> **Note**
> 
> Kubernetes does not roll back automatically when the progress deadline passes. It only marks the rollout as failed. The rollback has to come from your pipeline, a tool like Argo Rollouts, or a person.

---

## 4. Reading Pod States in a Failed Rollout

When a deploy step fails, start with the rollout and the pods. These outputs are from an EKS cluster during a bad release; your names and numbers will differ.

```bash
kubectl rollout status deployment/orders-api -n prod --timeout=5m
```

```plaintext
Waiting for deployment "orders-api" rollout to finish: 1 out of 4 new replicas have been updated...
error: deployment "orders-api" exceeded its progress deadline
```

```bash
kubectl get pods -n prod -l app=orders-api
```

```plaintext
NAME                          READY   STATUS             RESTARTS      AGE
orders-api-7d9f8c6b5d-2xkqp   1/1     Running            0             3h12m
orders-api-7d9f8c6b5d-8mwtj   1/1     Running            0             3h12m
orders-api-7d9f8c6b5d-q4zrd   1/1     Running            0             3h11m
orders-api-7d9f8c6b5d-vb7lc   1/1     Running            0             3h11m
orders-api-6c4b7f9d8f-hn5wz   0/1     CrashLoopBackOff   5 (41s ago)   5m3s
```

Because of `maxUnavailable: 0`, all four old pods are still serving. Only the one new pod is failing. Now ask that pod why it keeps exiting. `--previous` shows the logs of the crashed container, not the fresh one that is starting.

```bash
kubectl logs orders-api-6c4b7f9d8f-hn5wz -n prod --previous --tail=5
```

```plaintext
2026-11-28T13:42:07Z INFO  starting orders-api version=1.43.0
2026-11-28T13:42:07Z ERROR config: required environment variable PAYMENT_GATEWAY_URL is not set
2026-11-28T13:42:07Z INFO  shutting down
```

For problems before the container starts, events tell the story:

```bash
kubectl get events -n prod --sort-by=.lastTimestamp | tail -4
```

```plaintext
LAST SEEN   TYPE      REASON      OBJECT                            MESSAGE
6m          Normal    Scheduled   pod/orders-api-6c4b7f9d8f-hn5wz   Successfully assigned prod/orders-api-6c4b7f9d8f-hn5wz to ip-10-0-2-41.ap-south-1.compute.internal
5m          Normal    Pulled      pod/orders-api-6c4b7f9d8f-hn5wz   Container image "123456789012.dkr.ecr.ap-south-1.amazonaws.com/orders-api:1.43.0" already present on machine
41s         Warning   BackOff     pod/orders-api-6c4b7f9d8f-hn5wz   Back-off restarting failed container orders-api in pod orders-api-6c4b7f9d8f-hn5wz_prod(6f1b2c3d-8e9a-4b7c-9d1e-2f3a4b5c6d7e)
```

---

## 5. A Triage Path You Can Follow at 7 PM

Under pressure, people jump to restarting things. A fixed order of checks is faster.

![A triage tree. A black node, rollout stuck, run kubectl get pods, splits into three branches. Pending, check describe and the FailedScheduling event. ImagePullBackOff, highlighted in yellow, check the tag or registry auth. CrashLoopBackOff, check logs with the previous flag. All three branches lead to a black node: fix forward or undo, then verify the rollout.](../images/ci-cd-deployment-failures/1796025578361-870307596.png)

*The pod status tells you which branch you are on. Each branch has one main command.*

1. **Protect users first:** if users are affected, run `kubectl rollout undo` before you debug. You can debug the bad version later.
2. **Read the status:** `kubectl get pods` tells you which stage failed.
3. **Ask the right source:** describe and events for scheduling, pull and config errors; `logs --previous` for crashes.
4. **Fix the real cause:** a missing secret key, a wrong tag, a memory limit that is too low.
5. **Redeploy through the pipeline:** never hand edit production, so the fix is recorded and repeatable.

```bash
kubectl rollout history deployment/orders-api -n prod
kubectl rollout undo deployment/orders-api -n prod
kubectl rollout status deployment/orders-api -n prod --timeout=5m
```

```plaintext
deployment.apps/orders-api
REVISION  CHANGE-CAUSE
41        <none>
42        <none>

deployment.apps/orders-api rolled back
deployment "orders-api" successfully rolled out
```

---

## 6. A Deploy Job That Waits and Rolls Back

The pipeline must not finish until the release is proven healthy. Here is the GitHub Actions job Siya built.

```yaml
name: deploy

on:
  workflow_dispatch:
    inputs:
      tag:
        description: Image tag to deploy
        required: true

permissions:
  contents: read
  id-token: write

jobs:
  deploy:
    runs-on: ubuntu-latest
    environment: production
    env:
      TAG: ${{ inputs.tag }}
      IMAGE: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/orders-api
    steps:
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/gha-orders-deploy
          aws-region: ap-south-1
      - name: Configure kubectl
        run: aws eks update-kubeconfig --name prod --region ap-south-1
      - name: Roll out new image
        run: |
          kubectl set image deployment/orders-api orders-api="$IMAGE:$TAG" -n prod
          kubectl rollout status deployment/orders-api -n prod --timeout=5m
      - name: Smoke test
        run: curl --fail --silent --show-error --retry 5 --retry-delay 5 --retry-all-errors https://orders.example.com/healthz/ready
      - name: Roll back on failure
        if: failure()
        run: |
          kubectl rollout undo deployment/orders-api -n prod
          kubectl rollout status deployment/orders-api -n prod --timeout=5m
```

*The job waits for the rollout, runs a smoke test against the real endpoint and rolls back by itself if either step fails.*

- **kubectl rollout status --timeout=5m:** blocks until all new pods are ready, and exits non zero if the rollout fails or the timeout passes.
- **Smoke test:** `curl --fail` turns any HTTP error into a failed step. The retries cover the few seconds while load balancers catch up.
- **if: failure():** runs the rollback only when an earlier step failed, then waits again so the job reports the real final state.
- **Image tag in env:** the input goes through an environment variable instead of being pasted straight into the script, which avoids shell injection.

If you deploy with Helm, the same idea is built in. `helm upgrade --install` with `--wait` and a `--timeout` waits for readiness, and the rollback on failure flag (called `--atomic` in Helm 3 and `--rollback-on-failure` in Helm 4) undoes a failed upgrade.

---

## 7. Config, Secrets and Database Migrations

Many deploy failures are not about the code at all. They are about what the code expects to find.

| Cause | How it shows up | Prevention |
|---|---|---|
| New env var not in the Secret | CrashLoopBackOff, or CreateContainerConfigError for a missing key | Ship config changes before or with the code, check in CI |
| Migration drops a column old pods use | Old pods start failing during the rollout | Expand first, deploy, then contract in a later release |
| Migration runs twice from many pods | Lock errors or half applied schema | Run migrations once, as a separate pipeline step or Job |
| Different config between staging and prod | Works in staging, fails in prod | Same manifests, only values differ, reviewed in Git |

The **expand and contract** pattern matters because during a rolling update, old and new versions run side by side. A schema change must work for both. Add the new column first, deploy code that uses it, and remove the old column only once no running version needs it.

---

## 8. Siya's Next Friday

Siya rolled out the changes over one week, one service at a time. Two Fridays later, a release with a wrong secret name went out at 7:20 PM, almost the same mistake as before.

1. The new pod hit `CreateContainerConfigError` and never became ready.
2. Because of `maxUnavailable: 0`, all four old pods kept serving orders.
3. `kubectl rollout status` failed after the timeout and the pipeline turned red.
4. The rollback step ran `kubectl rollout undo` and confirmed the old version was healthy.
5. A Slack alert with the failing pod name reached the developer, who fixed the secret name in 10 minutes and redeployed.

> 💡 **What changed**
> 
> The mistake happened again, because people make mistakes. What changed is that the system caught it before customers did. Zero orders were lost, and the pipeline was honest: red meant broken and green meant healthy.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a green deploy step only means the pipeline waited for health if you made it wait.
- Reality: Kubernetes marks a stuck rollout as failed but does not roll back on its own.
- Reality: rolling back first and debugging later is the fastest way to protect users.
- Reality: readiness probes decide traffic; liveness probes only restart containers.

**❌ Cons**

- Myth: if kubectl apply succeeded, the release succeeded.
- Myth: Kubernetes automatically returns to the last good version.
- Myth: you should find the root cause before touching production.
- Myth: a liveness probe is enough to keep bad pods out of traffic.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying with the latest tag | No way to know or undo what is running | Use an immutable tag such as the commit SHA or a version |
| No readiness probe | Broken pods get traffic the moment they start | Add a probe that checks real dependencies |
| kubectl apply without rollout status | Pipeline goes green before pods are healthy | Always wait with a timeout |
| Reading kubectl logs without --previous | You see the new, starting container, not the crash | Use --previous for CrashLoopBackOff |
| Fixing production by hand | The next deploy brings the bug back | Fix in Git and redeploy through the pipeline |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| The pipeline is green but users see errors. How? | apply does not wait, no readiness probe, no smoke test |
| A pod is in CrashLoopBackOff. What do you do? | logs --previous, describe, check config and limits, roll back if users are hit |
| How do you make deployments roll back automatically? | rollout status with timeout, smoke test, rollout undo on failure, or Helm and Argo Rollouts |
| What does maxUnavailable: 0 give you? | Old pods stay until new ones are ready, so a bad version never reduces capacity |
| How do you deploy a schema change safely? | Expand and contract, migrations run once, both versions work |

#### A weak answer and a strong one

> If a deployment fails I check the logs and fix the bug, then deploy again.

> First I protect users with kubectl rollout undo if traffic is affected. Then I read the pod status: Pending points to scheduling, ImagePullBackOff to the tag or registry, CrashLoopBackOff to logs with --previous. Long term, I make the pipeline wait with rollout status, run a smoke test and roll back automatically, and I use readiness probes with maxUnavailable 0 so a bad version never takes traffic.

The strong answer separates recovery from diagnosis and ends with how the failure is prevented next time.

---

## 11. Try This Today

Break and recover a deployment on your laptop with kind, which is free.

- **Create a cluster:** `kind create cluster`, then `kubectl create deployment web --image=nginx:1.27 --replicas=2`.
- **Break it:** `kubectl set image deployment/web nginx=nginx:does-not-exist`, then watch `kubectl get pods` show ImagePullBackOff.
- **Wait like a pipeline:** run `kubectl rollout status deployment/web --timeout=60s` and note the exit code with `echo $?`.
- **Recover:** `kubectl rollout undo deployment/web` and check that the old pods are healthy. Then delete the cluster with `kind delete cluster`.

---

## 12. Key Takeaways

- The worst deployment failures are silent: the pipeline is green but users see errors.
- kubectl apply only submits a change. Wait with kubectl rollout status and a timeout.
- Readiness probes plus maxUnavailable 0 stop a broken version from replacing healthy pods.
- Pod status points to the cause: Pending, ImagePullBackOff, CreateContainerConfigError, CrashLoopBackOff, OOMKilled.
- Roll back first when users are affected, then debug, then fix through the pipeline.
- Next up is **Pipeline Timeout**, which covers jobs that hang or run out of time and how to find where the minutes go.
