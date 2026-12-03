# Rolling deployment

*OpenShift › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-rolling-deployment

Aarav ran the platform for a parcel delivery company in Chennai. Every warehouse scanner talked to one service, scan-api, which ran as 10 pods on OpenShift. At the 8 PM peak the warehouses scanned about 18,000 parcels an hour. One Tuesday evening a developer shipped version 5.1 with the default rolling settings, and the rollout finished in under 2 minutes. Everyone went home happy.

Twenty minutes later the scanners started failing. Each new pod passed its readiness probe, then crashed about 25 seconds later when a background job read a bad config key. Because OpenShift counted every pod as available the moment it turned ready, the rollout had already replaced all 10 old pods. Nothing healthy was left. It took 25 minutes and about 7,500 failed scans before someone ran a rollback. Aarav's job the next morning was simple to say: make the rolling deployment itself refuse to finish when the new version is broken.

![Map of this topic. A black header node reads Rolling deployment and points to six parts. Five fields: surge, unavailable and deadlines. Failed rollouts: deadline, then undo. Fitting in a quota: the peak pod count. What triggers one: template changes only. Running and watching: status and history. Interview questions: what they really ask.](../images/openshift-rolling-deployment/1796026745524-86914022.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Rolling Deployment Is

> 💡 **In one line**
> 
> A rolling deployment is the Deployment strategy that moves pods from the old ReplicaSet to a new one in small, controlled steps, keeping a minimum number of available pods at every moment and stopping on its own if the new pods never become healthy.

It is the default `RollingUpdate` strategy, and most teams never change its settings. That works until the day it does not. The defaults decide how many extra pods you need, how much capacity you lose during a release, how long a broken release can sit half done, and what counts as "healthy". This topic is about choosing those settings on purpose.

The previous topic compared strategies. Here you configure one of them properly, so that Aarav's bad release would have stopped after 2 pods instead of 10.

> A rolling deployment is only as safe as its definition of healthy.

---

## 2. The Five Fields That Shape a Rollout

| Field | Default | What it controls |
|---|---|---|
| strategy.rollingUpdate.maxSurge | 25%, rounded up | How many pods above replicas may exist during the rollout |
| strategy.rollingUpdate.maxUnavailable | 25%, rounded down | How many pods below replicas may be unavailable |
| minReadySeconds | 0 | How long a new pod must stay ready, with no container crashing, before it counts as available |
| progressDeadlineSeconds | 600 | How long the rollout may go without progress before it is marked failed |
| revisionHistoryLimit | 10 | How many old ReplicaSets are kept for rollback |

maxSurge and maxUnavailable can be numbers or percentages, and they cannot both be zero, because then the rollout could never move. Some common combinations:

| Goal | maxSurge | maxUnavailable | Trade off |
|---|---|---|---|
| Balanced default | 25% | 25% | Some extra pods and some lost capacity |
| Never lose capacity | 1 or 25% | 0 | Needs quota for extra pods |
| Tight quota, no spare room | 0 | 1 | Runs one pod short during the release |
| Fastest possible | 100% | 0 | Doubles the pods for a short time |

The field that would have saved Aarav is `minReadySeconds`. With the default of 0, a pod is available the instant its readiness probe passes. A pod that crashes 25 seconds later has already been counted, and an old pod has already been removed because of it.

---

## 3. Aarav's Tuned Deployment

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: scan-api
  namespace: warehouse
spec:
  replicas: 10
  minReadySeconds: 30
  progressDeadlineSeconds: 300
  revisionHistoryLimit: 5
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 2
      maxUnavailable: 0
  selector:
    matchLabels:
      app: scan-api
  template:
    metadata:
      labels:
        app: scan-api
    spec:
      containers:
        - name: scan-api
          image: quay.io/swiftship/scan-api:5.2.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /health/ready
              port: 8080
            periodSeconds: 5
            failureThreshold: 3
```

*scan-api with settings chosen for a service that must never drop below 10 pods.*

- **maxSurge: 2:** start at most 2 new pods at a time, so the peak is 12 pods.
- **maxUnavailable: 0:** never remove an old pod until a new one is available. Capacity stays at 10 for the whole release.
- **minReadySeconds: 30:** a new pod must stay ready for 30 seconds without a container crash. The 5.1 bug would have failed this test.
- **progressDeadlineSeconds: 300:** if no step moves forward for 5 minutes, mark the rollout as failed instead of waiting the default 10.
- **readinessProbe:** the definition of ready that minReadySeconds builds on. Without one, ready only means the process started.

![Rollout timeline in two rows. Top row from left to right: start with 10 old pods, then surge with 2 new pods for 12 in total, then a yellow step, ready plus 30 seconds, where the new pods are now available. Bottom row: scale down, where 2 old pods are removed, then repeat 5 times with 10 pods always available, then the black final node, done, with the old ReplicaSet at 0.](../images/openshift-rolling-deployment/1796026746284-31149931.png)

*With maxSurge 2 and maxUnavailable 0, every batch adds before it removes.*

Each batch takes about 40 seconds of app start up plus the 30 second wait, so the full release of 10 pods takes about 6 minutes. That is slower than the old 2 minutes, and that is the point.

---

## 4. Fitting a Rollout Inside a Quota

Most shared OpenShift clusters put a `ResourceQuota` on each project. The surge pods count against it, so do the math before you release.

```yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: compute-quota
  namespace: warehouse
spec:
  hard:
    pods: "12"
    requests.cpu: "6"
    requests.memory: 12Gi
```

*The warehouse project allows at most 12 pods.*

With 10 replicas and the default 25% surge, the peak is 10 plus 3 (2.5 rounded up), which is 13 pods. The thirteenth pod is refused, and the ReplicaSet events show it:

```bash
oc get events -n warehouse --field-selector reason=FailedCreate
```

```plaintext
LAST SEEN   TYPE      REASON         OBJECT                         MESSAGE
14s         Warning   FailedCreate   replicaset/scan-api-6f8d7c9b4   Error creating: pods "scan-api-6f8d7c9b4-q7m2x" is forbidden: exceeded quota: compute-quota, requested: pods=1, used: pods=12, limited: pods=12
```

The rollout slows down instead of breaking, but it is a warning sign. Remember that CPU and memory requests count too: 2 surge pods requesting 500m each need 1 spare CPU in the quota. Aarav chose `maxSurge: 2` exactly so the peak of 12 fits.

---

## 5. Running and Watching a Rollout

Aarav wrapped every release in a short script that the CI pipeline runs. It records why the change happened and rolls back on its own if the rollout fails.

```bash
#!/usr/bin/env bash
set -euo pipefail
NS=warehouse
TAG="$1"
oc set image deployment/scan-api scan-api="quay.io/swiftship/scan-api:${TAG}" -n "$NS"
oc annotate deployment/scan-api kubernetes.io/change-cause="release ${TAG}" --overwrite -n "$NS"
if ! oc rollout status deployment/scan-api -n "$NS" --timeout=10m; then
  echo "rollout of ${TAG} failed, rolling back"
  oc rollout undo deployment/scan-api -n "$NS"
  oc rollout status deployment/scan-api -n "$NS" --timeout=10m
  exit 1
fi
```

*release.sh, called as ./release.sh 5.2.0 from the pipeline. It passes shellcheck cleanly.*

On an OpenShift 4.17 cluster a healthy run prints something like this; your pod counts and timing will differ.

```plaintext
deployment.apps/scan-api image updated
deployment.apps/scan-api annotated
Waiting for deployment "scan-api" rollout to finish: 2 out of 10 new replicas have been updated...
Waiting for deployment "scan-api" rollout to finish: 4 out of 10 new replicas have been updated...
Waiting for deployment "scan-api" rollout to finish: 8 out of 10 new replicas have been updated...
Waiting for deployment "scan-api" rollout to finish: 2 old replicas are pending termination...
deployment "scan-api" successfully rolled out
```

```bash
oc rollout history deployment/scan-api -n warehouse
```

*The change-cause annotation shows up here, one line per kept revision.*

```plaintext
deployment.apps/scan-api 
REVISION  CHANGE-CAUSE
6         release 5.0.3
7         release 5.1.0
8         release 5.2.0
```

> **Note**
> 
> Only the last `revisionHistoryLimit` revisions are kept. Set it to 0 and you lose the ability to run `oc rollout undo` at all.

---

## 6. When a Rollout Fails: Deadline, Then Undo

Here is what happens with the new settings when a broken image is released. The first 2 new pods turn ready, crash before 30 seconds pass and never become available. Because maxUnavailable is 0, no old pod is removed. All 10 old pods keep serving.

![Decision flow from top to bottom. A white node, oc rollout status, waits for the rollout. A yellow question asks whether there was progress within progressDeadlineSeconds. If yes, the black node says rolled out with exit code 0. If no, a grey node says ProgressDeadlineExceeded, with old pods still serving. That leads to a yellow node, oc rollout undo, back to the last revision.](../images/openshift-rolling-deployment/1796026746877-705464797.png)

*A failed rollout does not roll back by itself. Something has to run undo.*

After 5 minutes without progress the Deployment condition changes, and `oc rollout status` exits with an error:

```bash
oc get deployment scan-api -n warehouse -o jsonpath='{range .status.conditions[*]}{.type}{"\t"}{.status}{"\t"}{.reason}{"\n"}{end}'
```

```plaintext
Available	True	MinimumReplicasAvailable
Progressing	False	ProgressDeadlineExceeded
```

```plaintext
error: deployment "scan-api" exceeded its progress deadline
rollout of 5.1.0 failed, rolling back
deployment.apps/scan-api rolled back
```

> 💡 **A deadline is not a rollback**
> 
> Unlike the old DeploymentConfig, a Deployment never rolls back on its own. ProgressDeadlineExceeded only marks the rollout as failed and leaves the half done state in place. Your pipeline, a person, or a tool like Argo Rollouts must run `oc rollout undo`.

#### The same bad release, replayed

1. **Release:** the pipeline runs `./release.sh 5.1.0` at 8:05 PM.
2. **Surge:** 2 new pods start, so 12 pods exist and all 10 old ones still serve scans.
3. **Crash:** the new pods crash 25 seconds after turning ready, before minReadySeconds is reached.
4. **Stall:** with maxUnavailable 0, no old pod is removed. Users see nothing.
5. **Deadline:** at 8:10 PM the rollout is marked ProgressDeadlineExceeded and `oc rollout status` fails.
6. **Undo:** the script runs `oc rollout undo`, the 2 bad pods go away and the pipeline job fails with the bad tag in its log.

Failed scans this time: zero. Aarav's developers found the config bug the next morning without anyone being paged.

---

## 7. What Does and Does Not Start a Rollout

A new ReplicaSet, and so a rollout, is created only when `spec.template` changes. Plenty of everyday actions do not touch it.

| Action | Starts a rollout? | Notes |
|---|---|---|
| oc set image or editing the container image | Yes | Template changed |
| Changing env, probes or resources in the template | Yes | Template changed |
| oc scale deployment/scan-api --replicas=14 | No | Only the ReplicaSet size changes |
| Editing a ConfigMap or Secret used as env | No | Run oc rollout restart to pick it up |
| oc rollout restart deployment/scan-api | Yes | Adds a restartedAt annotation to the template |
| Image stream tag moves with a trigger annotation | Yes | OpenShift updates the image field for you |

If a HorizontalPodAutoscaler manages the Deployment, leave `replicas` out of the YAML you apply. Otherwise every `oc apply` resets the count to the file's value in the middle of a busy hour, and the autoscaler has to scale up again.

Teams moving from DeploymentConfig will see different names for similar ideas: `updatePeriodSeconds` and `intervalSeconds` have no direct match, and `timeoutSeconds` is closest to `progressDeadlineSeconds`. maxSurge and maxUnavailable mean the same thing in both.

---

## 8. Common Myths

**✅ Pros**

- Reality: a rolling deployment marks a failed rollout but does not undo it by itself.
- Reality: ready and available are different; minReadySeconds sets the gap between them.
- Reality: surge pods count against the project ResourceQuota like any other pod.
- Reality: scaling and ConfigMap edits do not start a rollout; only template changes do.

**❌ Cons**

- Myth: a Deployment automatically rolls back a bad release.
- Myth: once the readiness probe passes, the new pod is proven healthy.
- Myth: extra pods during a rollout are free and outside the quota.
- Myth: editing a ConfigMap redeploys the app.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving minReadySeconds at 0 | Pods that crash soon after start still count | Set it to cover the risky start up window |
| Setting both maxSurge and maxUnavailable to 0 | API server rejects the Deployment | Allow at least one of them to be above 0 |
| Ignoring the quota at peak | Surge pods are forbidden and the rollout crawls | Size maxSurge to fit the quota |
| No step after rollout status fails | A half done rollout sits there for hours | Run oc rollout undo in the pipeline |
| Keeping replicas in YAML with an HPA | Every apply resets the scale | Remove replicas and let the HPA own it |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What do maxSurge and maxUnavailable do? | Pods above and below replicas, rounding up and down, not both zero |
| Ready vs available? | Available means ready for minReadySeconds with no container crash |
| What happens when progressDeadlineSeconds passes? | Progressing False, ProgressDeadlineExceeded, no automatic rollback |
| How do you release with zero capacity loss? | maxUnavailable 0 with some surge, and room in the quota |
| Why did a ConfigMap change not reach the pods? | No template change, so no rollout; use oc rollout restart |

#### A weak answer and a strong one

> Rolling deployment updates pods one by one, so there is no downtime, and if something breaks it rolls back.

> It moves pods from the old ReplicaSet to a new one within maxSurge and maxUnavailable. I set maxUnavailable 0 so capacity never drops, size maxSurge to the quota, and use minReadySeconds so a pod that crashes soon after start never counts as available. If no progress happens within progressDeadlineSeconds the Deployment reports ProgressDeadlineExceeded, but it does not roll back, so our pipeline runs oc rollout undo when rollout status fails.

The strong answer corrects the common belief about automatic rollback and shows settings chosen for a reason.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. It takes about 30 minutes.

- **Create:** a Deployment with 4 replicas of `quay.io/openshift/origin-hello-openshift`, a readiness probe on port 8080, `minReadySeconds: 20`, `progressDeadlineSeconds: 120`, maxSurge 1 and maxUnavailable 0.
- **Watch a good rollout:** run `oc rollout restart` and, in a second terminal, `oc get pods -w`. Count the pods at the peak.
- **Break one:** run `oc set image` with a tag that does not exist and watch `oc rollout status` fail after 2 minutes while the old pods keep running.
- **Recover:** run `oc rollout undo` and then `oc rollout history` to see the revisions.

---

## 12. Key Takeaways

- A rolling deployment replaces pods in steps bounded by maxSurge and maxUnavailable.
- minReadySeconds turns ready into available, and stops early crashes from counting as success.
- progressDeadlineSeconds marks a stuck rollout as failed, but nothing rolls back until you run oc rollout undo.
- Surge pods use quota, so size maxSurge to fit the project limits.
- Only template changes start a rollout; use oc rollout restart after ConfigMap or Secret changes.
- Next up is **Recreate deployment**, which covers when stopping every old pod before starting new ones is the safer choice and how to keep that outage short.
