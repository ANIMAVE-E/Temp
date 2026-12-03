# Rolling Updates

*SRE › Kubernetes & Cloud Reliability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/sre-rolling-updates

Anaya was an SRE at an insurance tech company in Chennai. The quote API, a Spring Boot service on AKS in the Central India region, ran as 8 pods and handled about 3,000 requests a minute in the evening, when people compare policies after work. Releases went out at 6 PM, because that was when the developers finished testing.

Release 2.15.0 went badly in two ways. First, nobody had set a readiness probe or a rollout strategy, so Kubernetes used the defaults: it took down 2 old pods at once and sent traffic to new pods the moment their containers started, while the JVM was still warming up. Old pods were killed in the middle of requests. Second, the new version was missing a secret for one payment partner, and every purchase through that partner failed. All 8 pods were replaced in four minutes, and rolling back took 12 more, because the team rebuilt the old image through the pipeline instead of using the rollback Kubernetes already had.

By 6:20 PM about 1,900 quote requests had failed and 260 people had abandoned a policy purchase. Nothing in Kubernetes was broken. The update strategy was simply never designed. This lesson shows how rolling updates really work and how Anaya turned them into a safe, boring release.

![Map of this topic. At the top is Rolling Updates. Below it are six parts: how it moves, old and new ReplicaSets. Surge and unavailable, the two speed knobs. Graceful shutdown, preStop and SIGTERM. kubectl rollout, status, history and undo. Release replayed, Anaya's 6 PM deploy. And interview questions, what they really ask.](../images/sre-rolling-updates/1796027161651-866067965.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Rolling Update Is

> 💡 **In one line**
> 
> A rolling update replaces the pods of a running service a few at a time, starting new ones and retiring old ones only as the new ones prove ready, so the service stays up while its version changes.

**RollingUpdate** is the default strategy for a Kubernetes Deployment. The only other built in strategy is **Recreate**, which stops every old pod before starting new ones. Blue green and canary releases are patterns built on top, often with tools like Argo Rollouts or Flagger.

| Strategy | How it works | Downtime | Extra capacity | Good for |
|---|---|---|---|---|
| Rolling update | Replace pods in small batches | None if probes are right | Up to maxSurge pods | Most stateless services |
| Recreate | Stop all old, then start all new | Yes, during the switch | None | Apps that cannot run two versions together |
| Blue green | Run a full new copy, switch traffic at once | None | Double, for a while | Instant switch and instant rollback |
| Canary | Send a small share of traffic to the new version first | None | A few pods | Catching bugs that probes cannot see |

For an SRE, a rolling update is a reliability tool, not just a deploy method. It decides how much capacity you lose during a release and how fast a bad version spreads.

---

## 2. How a Rolling Update Moves

A Deployment never edits pods in place. When the pod template changes, for example a new image tag, the Deployment controller creates a **new ReplicaSet** and slowly scales it up while scaling the old one down.

![Rolling update steps in two rows. Top row, left to right: a new image is applied and a new ReplicaSet is created. Surge pods start, within maxSurge. Readiness passes, plus minReadySeconds, shown in yellow. Bottom row: old pods are scaled down, within maxUnavailable. Then, in black, repeat until done, 8 of 8 pods on the new version.](../images/sre-rolling-updates/1796027163234-934992797.png)

*New pods must prove they are ready before old pods are removed.*

- **Ready:** a new pod counts only after its readiness probe passes. Without a probe, ready means the container started, which is how Anaya's pods got traffic too early.
- **minReadySeconds:** how long a new pod must stay ready before it counts as available. It catches pods that pass once and then crash.
- **Old ReplicaSets:** are kept at zero replicas, up to `revisionHistoryLimit` (default 10). They are what makes a fast rollback possible.

---

## 3. maxSurge and maxUnavailable

Two settings control the speed and safety of every rollout. Both default to 25%.

- **maxSurge:** how many extra pods may exist above the desired count. Percentages round *up*.
- **maxUnavailable:** how many pods may be unavailable below the desired count. Percentages round *down*.

| Setting with 8 replicas | Pods at most | Ready pods at least | What it means |
|---|---|---|---|
| Default 25% / 25% | 10 | 6 | Fast, but capacity drops by a quarter |
| maxSurge 2, maxUnavailable 0 | 10 | 8 | Full capacity all the time, needs room for 2 more pods |
| maxSurge 0, maxUnavailable 1 | 8 | 7 | No extra nodes needed, slow and loses one pod of capacity |
| maxSurge 100%, maxUnavailable 0 | 16 | 8 | Close to blue green, needs double capacity |

Anaya's service ran at about 70% CPU at peak, so losing a quarter of its pods meant the remaining six ran hot. For a busy service, `maxUnavailable: 0` is the safer choice, as long as the cluster has room for the surge pods or a node autoscaler can add it.

> **Note**
> 
> Both values cannot be zero at the same time, because the rollout would have no way to move. Kubernetes rejects that combination.

---

## 4. Shutting Down Old Pods Gracefully

Starting new pods safely is half the job. The other half is removing old pods without cutting off requests in flight.

![Pod shutdown in two rows. Top row, left to right: the pod is marked Terminating and deletion starts. It leaves the endpoints and proxies update, in yellow. The preStop hook runs, sleeping 10 s, also yellow. Bottom row: SIGTERM is sent to the app, which finishes open requests. Then, in black, SIGKILL if it is still alive after the grace period.](../images/sre-rolling-updates/1796027164094-95978875.png)

*Endpoint removal and the preStop hook happen at the same time, so the sleep gives proxies time to catch up.*

- **The race:** removing the pod from endpoints and sending the shutdown signal happen in parallel. Load balancers and kube-proxy may still send requests for a few seconds after the pod starts stopping.
- **preStop sleep:** a short sleep holds the app open while the rest of the cluster stops sending it traffic. Newer Kubernetes versions also offer a built in sleep action, so the image does not need a shell.
- **SIGTERM:** the app should stop accepting new work and finish open requests. Spring Boot does this with `server.shutdown=graceful`.
- **terminationGracePeriodSeconds:** the total budget, default 30 seconds, and it includes the preStop time. After it, the container gets SIGKILL.

---

## 5. The Safe Manifest

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: quote-api
  namespace: quote
spec:
  replicas: 8
  revisionHistoryLimit: 10
  progressDeadlineSeconds: 300
  minReadySeconds: 15
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 2
      maxUnavailable: 0
  selector:
    matchLabels:
      app: quote-api
  template:
    metadata:
      labels:
        app: quote-api
    spec:
      terminationGracePeriodSeconds: 45
      containers:
        - name: api
          image: policyhub.azurecr.io/quote-api:2.15.1
          ports:
            - name: http
              containerPort: 8080
          readinessProbe:
            httpGet:
              path: /actuator/health/readiness
              port: http
            periodSeconds: 5
            failureThreshold: 3
          lifecycle:
            preStop:
              exec:
                command: ["sh", "-c", "sleep 10"]
```

*quote-api: full capacity during rollouts, a readiness gate, a stability wait and graceful shutdown.*

- **maxSurge 2, maxUnavailable 0:** two new pods at a time, never fewer than 8 ready.
- **minReadySeconds 15:** a new pod must stay ready for 15 seconds before an old one is removed.
- **progressDeadlineSeconds 300:** if the rollout makes no progress for 5 minutes, the Deployment reports it as failed. The default is 600.
- **readinessProbe:** Spring Boot's readiness endpoint, which only turns ready after startup and config checks pass.
- **preStop and 45 second grace:** 10 seconds for proxies to catch up, then up to 35 seconds to finish requests.

---

## 6. Driving and Rolling Back With kubectl

These commands cover almost every rollout task. The outputs come from Anaya's AKS cluster; your names will differ.

```bash
kubectl -n quote set image deployment/quote-api api=policyhub.azurecr.io/quote-api:2.15.1
kubectl -n quote annotate deployment/quote-api kubernetes.io/change-cause="release 2.15.1" --overwrite
kubectl -n quote rollout status deployment/quote-api
```

*`set image` changes the template, the annotation records why, and `rollout status` waits for the result.*

```plaintext
deployment.apps/quote-api image updated
deployment.apps/quote-api annotated
Waiting for deployment "quote-api" rollout to finish: 2 out of 8 new replicas have been updated...
Waiting for deployment "quote-api" rollout to finish: 6 out of 8 new replicas have been updated...
Waiting for deployment "quote-api" rollout to finish: 2 old replicas are pending termination...
deployment "quote-api" successfully rolled out
```

```bash
kubectl -n quote rollout history deployment/quote-api
kubectl -n quote rollout undo deployment/quote-api
kubectl -n quote rollout undo deployment/quote-api --to-revision=5
```

*`undo` goes back one revision, or to a chosen one with `--to-revision`.*

```plaintext
deployment.apps/quote-api 
REVISION  CHANGE-CAUSE
5         release 2.14.3
6         release 2.15.0
7         release 2.15.1

deployment.apps/quote-api rolled back
```

Other useful ones: `kubectl rollout pause` and `resume` to batch several changes into one rollout, and `kubectl rollout restart` to replace every pod with the same image, for example after a Secret changes.

#### A deploy script that rolls itself back

```bash
#!/usr/bin/env bash
set -euo pipefail

NS="quote"
DEPLOY="quote-api"
TAG="${1:?usage: deploy.sh <image-tag>}"
IMAGE="policyhub.azurecr.io/quote-api:${TAG}"

kubectl -n "$NS" set image "deployment/${DEPLOY}" "api=${IMAGE}"
kubectl -n "$NS" annotate "deployment/${DEPLOY}" kubernetes.io/change-cause="release ${TAG}" --overwrite

if ! kubectl -n "$NS" rollout status "deployment/${DEPLOY}" --timeout=6m; then
  echo "Rollout of ${TAG} failed, rolling back" >&2
  kubectl -n "$NS" rollout undo "deployment/${DEPLOY}"
  kubectl -n "$NS" rollout status "deployment/${DEPLOY}" --timeout=6m
  exit 1
fi
echo "Release ${TAG} is live"
```

*deploy.sh: release a tag, wait for it, and undo automatically if it never becomes healthy.*

---

## 7. Anaya's Release, Replayed

A month later, release 2.16.0 shipped with the same kind of mistake: a missing secret. This time the safety net was in place.

1. **6:00 PM:** the pipeline runs `deploy.sh 2.16.0`. Two surge pods start; all 8 old pods keep serving.
2. **6:01 PM:** the new pods fail their config check, so readiness never passes and they get no traffic.
3. **6:05 PM:** with no progress for 300 seconds, the Deployment reports `ProgressDeadlineExceeded` and `rollout status` exits with an error.
4. **6:05 PM:** the script runs `rollout undo`; the two bad pods are removed.
5. **6:10 PM:** the developers fix the secret and release 2.16.1, which rolls out cleanly in about 3 minutes.

```plaintext
deployment.apps/quote-api image updated
deployment.apps/quote-api annotated
Waiting for deployment "quote-api" rollout to finish: 2 out of 8 new replicas have been updated...
error: deployment "quote-api" exceeded its progress deadline
Rollout of 2.16.0 failed, rolling back
deployment.apps/quote-api rolled back
deployment "quote-api" successfully rolled out
```

*What the pipeline log showed for the failed release.*

Zero failed requests. Users never saw version 2.16.0 at all.

> 💡 **What changed**
> 
> The release process stopped trusting a new version by default. New pods had to prove themselves through readiness and a stability wait, old pods stayed until they did, and a failed rollout undid itself instead of waiting for a human.

---

## 8. Common Myths

**✅ Pros**

- Reality: a rolling update is only zero downtime when readiness probes and graceful shutdown are set.
- Reality: readiness catches startup and config failures; logic bugs that pass readiness need a canary.
- Reality: rollback is one command because old ReplicaSets are kept at zero replicas.
- Reality: maxUnavailable 0 keeps full capacity but needs spare room for surge pods.

**❌ Cons**

- Myth: Kubernetes rolling updates are zero downtime out of the box.
- Myth: if the rollout succeeds, the new version must be correct.
- Myth: rolling back means rebuilding and redeploying the old image.
- Myth: maxUnavailable 0 is free and has no cost.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No readiness probe | Pods get traffic before the app can serve | Gate traffic on a real readiness endpoint |
| No preStop or graceful shutdown | Requests in flight are cut off | Short preStop sleep and handle SIGTERM |
| Default 25% on a busy service | Capacity drops a quarter at peak | Use maxUnavailable 0 with a small surge |
| Deploying the latest tag | Rollout history cannot tell versions apart | Use unique, immutable image tags |
| Not watching rollout status in CI | A stuck rollout looks like a success | Wait with a timeout and undo on failure |

---

## 10. Interview Questions on This Topic

Rollout questions test whether you understand what users experience during a deploy.

| Question | What a strong answer includes |
|---|---|
| How does a rolling update work? | New ReplicaSet scaled up, old scaled down, gated by readiness |
| maxSurge vs maxUnavailable? | Extra pods allowed above desired vs pods allowed missing; rounding up and down |
| Why do users see 502s during deploys? | No readiness probe, no preStop, endpoint removal racing with shutdown |
| How do you roll back? | kubectl rollout undo, revision history, change-cause annotation |
| What is progressDeadlineSeconds? | Time without progress before the rollout is marked failed, default 600 |

#### A weak answer and a strong one

> Kubernetes does rolling updates automatically, so there is no downtime. If something breaks I redeploy the old version.

> A rolling update creates a new ReplicaSet and swaps pods in batches set by maxSurge and maxUnavailable. It is only zero downtime if readiness gates traffic and old pods shut down gracefully with a preStop sleep and SIGTERM handling. For our busy quote API we use maxSurge 2 and maxUnavailable 0, and our deploy script waits on rollout status and runs rollout undo on failure. A broken release last month never reached a single user.

The strong answer explains the mechanism, names what makes it safe and shows a tested rollback, which is what an SRE interviewer is listening for.

---

## 11. Try This Today

On a free kind or minikube cluster, watch a rollout and a rollback happen.

- **Deploy:** create a Deployment with `kubectl create deployment web --image=nginx:1.26 --replicas=4`.
- **Roll forward:** run `kubectl set image deployment/web nginx=nginx:1.27` and watch `kubectl get rs -w` as one ReplicaSet grows and the other shrinks.
- **Break it:** set the image to `nginx:does-not-exist` and see the rollout stall while old pods keep running.
- **Recover:** run `kubectl rollout undo deployment/web` and check `kubectl rollout history deployment/web`.
- **Tune it:** patch the strategy to `maxUnavailable: 0` and repeat, counting ready pods during the rollout.

---

## 12. Key Takeaways

- A rolling update swaps pods in batches through a new ReplicaSet, and keeps old ReplicaSets for rollback.
- maxSurge and maxUnavailable set speed and capacity; maxUnavailable 0 protects busy services.
- Readiness probes and minReadySeconds stop traffic reaching pods that are not ready.
- preStop sleeps and SIGTERM handling stop old pods from dropping requests in flight.
- Watch rollout status in CI with a timeout and run rollout undo automatically on failure.
- Next up is **Autoscaling**, which shows how Kubernetes adds and removes pods and nodes as load changes.
