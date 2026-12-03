# Deployment health

*OpenShift › Deployments*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-deployment-health

Krishna was a platform engineer at a health insurance company in Pune. The claims team ran `claims-api` on an OpenShift 4.17 cluster with 4 replicas behind a Route. On a Friday at 6:10 PM the pipeline shipped version 2.8.0. The Jenkins job turned green in 40 seconds, the team posted a thumbs up in Slack, and everybody went home.

The job was green because `oc apply` returned 0. That only meant the API server had accepted the new YAML. The new pods never started: version 2.8.0 read a database password from a Secret called `claims-db-v2`, and nobody had created that Secret in production. The rollout stopped halfway, with 3 old pods serving traffic and 2 new pods stuck. On Monday at 9 AM, hospitals and agents started the usual weekly rush of 18,000 claim uploads. Three pods could not keep up, p95 latency went from 300 ms to 4.2 seconds, and it took 55 minutes before anyone looked at the Deployment and saw that the rollout had been stuck since Friday.

Nothing in OpenShift had hidden the problem. The Deployment had been reporting it the whole weekend. Nobody was reading it. This lesson is about reading it.

![Map of this topic. A black header node reads Deployment health and points to six parts in a dashed box. Reading the numbers, READY and AVAILABLE. Tuning the gates, deadline and ready time. Conditions, is the rollout stuck? Pipeline and alerts, Krishna's stuck rollout fixed. Watching a rollout, status and events. Interview questions, what they really ask.](../images/openshift-deployment-health/1796026327745-637847084.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Deployment Health Means

> 💡 **In one line**
> 
> Deployment health is the answer to two questions the Deployment controller keeps updating in the object's status: are enough pods available to serve users right now, and is the latest rollout actually moving forward or stuck.

A Deployment does not run pods itself. It owns ReplicaSets, one per version of the pod template, and the ReplicaSets own the pods. The Deployment controller watches all of them and writes a summary into `.status`: replica counts and a short list of **conditions**. Everything you see in `oc get`, `oc describe`, the web console Topology view and monitoring alerts comes from that status.

So "is my Deployment healthy?" really means three checks: the counts match what you asked for, the `Available` condition is True, and the `Progressing` condition is not False. Krishna's Deployment passed the first two partly and failed the third for 63 hours.

> **Note**
> 
> OpenShift still understands the older DeploymentConfig object, but it has been deprecated since OpenShift 4.14. New apps should use the standard Kubernetes Deployment, which is what this lesson covers.

---

## 2. Reading the Numbers in oc get deployment

This is what Krishna's Deployment looked like on Monday morning. The output is from an OpenShift 4.17 cluster; your names and ages will differ.

```bash
oc get deployment claims-api -n claims-prod
```

```plaintext
NAME         READY   UP-TO-DATE   AVAILABLE   AGE
claims-api   3/4     2            3           41d
```

| Column | What it counts | Healthy value | What Krishna saw |
|---|---|---|---|
| READY | Pods passing readiness, out of desired replicas | 4/4 | 3/4, one pod short |
| UP-TO-DATE | Pods built from the latest pod template | 4 | 2, the rollout stopped halfway |
| AVAILABLE | Ready pods that have stayed ready for minReadySeconds | 4 | 3, all from the old version |
| AGE | Time since the Deployment object was created | Anything | 41d, says nothing about the rollout |

Why 3 and 2? With 4 replicas and the default rolling update settings, `maxSurge` and `maxUnavailable` are both 25 percent, which is 1 pod each. OpenShift may run 5 pods in total and must keep at least 3 available. So it scaled the old ReplicaSet down to 3, scaled the new one up to 2, and then waited for the new pods to become ready. They never did, so the rollout froze in that state.

---

## 3. Conditions: Available, Progressing and ReplicaFailure

Counts tell you the shape. Conditions tell you the story. A Deployment can carry three condition types.

| Condition | Status and common reason | What it means |
|---|---|---|
| Available | True, MinimumReplicasAvailable | At least replicas minus maxUnavailable pods are available |
| Available | False, MinimumReplicasUnavailable | Fewer pods than that minimum are serving, users feel it |
| Progressing | True, ReplicaSetUpdated or NewReplicaSetAvailable | Rollout is moving, or it finished cleanly |
| Progressing | False, ProgressDeadlineExceeded | No progress for progressDeadlineSeconds, the rollout is stuck |
| ReplicaFailure | True, FailedCreate | Pods could not even be created, often a quota or admission error |

```bash
oc get deployment claims-api -n claims-prod \
  -o jsonpath='{range .status.conditions[*]}{.type}{"\t"}{.status}{"\t"}{.reason}{"\n"}{end}'
```

*Prints one line per condition: type, status and reason.*

```plaintext
Available	True	MinimumReplicasAvailable
Progressing	False	ProgressDeadlineExceeded
```

This is the trap Krishna fell into. `Available` was True, because 3 pods is exactly the minimum allowed with 4 replicas and `maxUnavailable: 1`. Any check that only looked at Available said everything was fine. `Progressing` was False, and that was the real signal.

![Rollout progress flow from top to bottom. A white node reads new ReplicaSet created, the rollout starts the clock. Next, new pods start while old pods scale down slowly. A yellow decision asks whether the new pods became available before the deadline. If yes, a black node shows Progressing True with reason NewReplicaSetAvailable. If no and 600 seconds passed, a grey node shows Progressing False with reason ProgressDeadlineExceeded.](../images/openshift-deployment-health/1796026328456-401523474.png)

*Progressing turns False only after the deadline passes with no progress at all.*

Two details matter here. The deadline resets every time the rollout makes progress, such as one more new pod becoming available, so a slow but moving rollout is not marked stuck. And OpenShift does not roll back on its own when the deadline passes. It only reports the condition. Rolling back is your job, or your pipeline's job.

---

## 4. Watching a Rollout and Finding the Cause

#### oc rollout status

`oc rollout status` follows the rollout and exits when it finishes or fails. The exit code is what makes it useful in scripts: 0 on success, non zero when the deadline is exceeded or the timeout runs out.

```bash
oc rollout status deployment/claims-api -n claims-prod --timeout=5m
```

```plaintext
Waiting for deployment "claims-api" rollout to finish: 2 out of 4 new replicas have been updated...
Waiting for deployment "claims-api" rollout to finish: 2 out of 4 new replicas have been updated...
error: deployment "claims-api" exceeded its progress deadline
```

#### oc describe deployment

```bash
oc describe deployment claims-api -n claims-prod | grep -E '^Replicas|^RollingUpdateStrategy|Available|Progressing'
```

```plaintext
Replicas:               4 desired | 2 updated | 5 total | 3 available | 2 unavailable
RollingUpdateStrategy:  25% max unavailable, 25% max surge
  Available      True    MinimumReplicasAvailable
  Progressing    False   ProgressDeadlineExceeded
```

#### ReplicaSets, pods and events

The Deployment says something is wrong. The pods say what. Go one level down at a time.

```bash
oc get rs -n claims-prod -l app=claims-api
oc get pods -n claims-prod -l app=claims-api
```

```plaintext
NAME                    DESIRED   CURRENT   READY   AGE
claims-api-5c7d9f8b6d   3         3         3       12d
claims-api-7f4b8c6d59   2         2         0       63h
NAME                          READY   STATUS                       RESTARTS   AGE
claims-api-5c7d9f8b6d-4hxkq   1/1     Running                      0          12d
claims-api-5c7d9f8b6d-9ztmw   1/1     Running                      0          12d
claims-api-5c7d9f8b6d-r7pld   1/1     Running                      0          12d
claims-api-7f4b8c6d59-bx2fn   0/1     CreateContainerConfigError   0          63h
claims-api-7f4b8c6d59-qk8vs   0/1     CreateContainerConfigError   0          63h
```

```bash
oc get events -n claims-prod --field-selector involvedObject.name=claims-api-7f4b8c6d59-bx2fn
```

```plaintext
LAST SEEN   TYPE      REASON   OBJECT                            MESSAGE
2m14s       Warning   Failed   pod/claims-api-7f4b8c6d59-bx2fn   Error: secret "claims-db-v2" not found
```

The common pod states behind a stuck rollout are few, and each points to a different fix.

| Pod state | Usual cause | First thing to check |
|---|---|---|
| ImagePullBackOff | Wrong tag, private registry without a pull secret | oc describe pod, the Events at the bottom |
| CreateContainerConfigError | Missing Secret or ConfigMap, or a missing key in one | Event message names the missing object |
| CrashLoopBackOff | App exits on start, bad config, failing liveness probe | oc logs pod --previous |
| Running but 0/1 | Readiness probe failing | Unhealthy events and the app's health endpoint |
| Pending | No node has enough CPU or memory, or a quota blocks it | Events with FailedScheduling |

---

## 5. Tuning the Health Gates

Three fields decide how a rollout judges health. Krishna set all three on purpose after the incident.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  namespace: claims-prod
spec:
  replicas: 4
  progressDeadlineSeconds: 300
  minReadySeconds: 20
  revisionHistoryLimit: 5
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  selector:
    matchLabels:
      app: claims-api
  template:
    metadata:
      labels:
        app: claims-api
    spec:
      containers:
        - name: claims-api
          image: image-registry.openshift-image-registry.svc:5000/claims-prod/claims-api:2.8.0
          ports:
            - name: http
              containerPort: 8080
          env:
            - name: DB_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: claims-db-v2
                  key: password
          readinessProbe:
            httpGet:
              path: /health/ready
              port: http
            periodSeconds: 5
            failureThreshold: 3
```

*The health related fields are at the top of spec. The readiness probe decides when a pod counts as ready.*

- **progressDeadlineSeconds:** how long the rollout may go without progress before Progressing turns False. The default is 600. Krishna's pods normally become ready in about 40 seconds, so 300 is generous and still catches a stuck rollout twice as fast.
- **minReadySeconds:** a new pod must stay ready this long before it counts as available. The default is 0. With 20, a pod that passes readiness and then crashes 10 seconds later never counts, so the rollout does not move on to the next pod.
- **maxUnavailable: 0:** the rollout never drops below 4 available pods. A broken release now leaves all 4 old pods serving and only 1 extra new pod stuck, so capacity is never lost.

The readiness probe is the foundation of all of this. Without one, a pod counts as ready the moment its container starts, and every number above becomes far too optimistic. The next topic covers readiness probes in depth.

---

## 6. Krishna's Fix: A Pipeline Gate and an Alert

Krishna made two changes. First, the pipeline would wait for the rollout instead of trusting `oc apply`. Second, a stuck rollout would page someone even if the pipeline was skipped.

![Deployment pipeline gate from top to bottom. A white node reads oc apply, new image and config. Next, a yellow node, oc rollout status with a timeout. A yellow decision checks the exit code. If 0, a black node runs a smoke test and then marks the job green. If not 0, a white node collects evidence with describe, events and pods, and then a grey node runs oc rollout undo and fails the job loudly.](../images/openshift-deployment-health/1796026329086-432130654.png)

*The job turns green only when OpenShift itself says the rollout finished.*

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="claims-prod"
app="claims-api"

oc apply -n "$ns" -f deploy/claims-api.yaml

if ! oc rollout status "deployment/$app" -n "$ns" --timeout=6m; then
  echo "Rollout of $app failed, collecting evidence"
  oc describe "deployment/$app" -n "$ns"
  oc get pods -n "$ns" -l "app=$app" -o wide
  oc get events -n "$ns" --sort-by=.lastTimestamp | tail -20
  oc rollout undo "deployment/$app" -n "$ns"
  oc rollout status "deployment/$app" -n "$ns" --timeout=6m
  exit 1
fi

curl -fsS --max-time 10 "https://claims-api.apps.prod.example.in/health/ready"
echo "Rollout of $app is healthy"
```

*deploy.sh. The timeout is slightly longer than progressDeadlineSeconds, so OpenShift usually reports the failure first.*

For the alert, the team already had monitoring for user defined projects enabled. kube-state-metrics exposes every Deployment condition as a metric, so one rule catches any stuck rollout in the namespace.

```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: claims-deployment-health
  namespace: claims-prod
spec:
  groups:
    - name: deployment-health
      rules:
        - alert: DeploymentRolloutStuck
          expr: kube_deployment_status_condition{namespace="claims-prod",condition="Progressing",status="false"} == 1
          for: 5m
          labels:
            severity: critical
          annotations:
            summary: "Rollout of {{ $labels.deployment }} is stuck"
        - alert: DeploymentPodsUnavailable
          expr: kube_deployment_status_replicas_unavailable{namespace="claims-prod"} > 0
          for: 15m
          labels:
            severity: warning
          annotations:
            summary: "{{ $labels.deployment }} has unavailable pods"
```

*Two alerts: a stuck rollout pages quickly, a missing pod for 15 minutes warns.*

The release after that had a typo in an image tag. Here is how it went:

1. **6:05 PM:** the pipeline applies the new YAML. With `maxUnavailable: 0`, all 4 old pods keep serving.
2. **6:05 to 6:10 PM:** the one new pod sits in ImagePullBackOff. `oc rollout status` keeps waiting.
3. **6:10 PM:** the 300 second deadline passes, Progressing turns False and `oc rollout status` exits with an error.
4. **6:10 PM:** the script prints the events, showing the failed pull and the wrong tag, and runs `oc rollout undo`.
5. **6:11 PM:** the job is red in Jenkins with the cause in the log. Users saw nothing.
6. **6:25 PM:** the developer fixes the tag and the next run goes green with READY 4/4 and Progressing True.

> 💡 **What changed**
> 
> The cluster behaved exactly as it did on the bad Friday. The difference was that Krishna's pipeline and alerts now listened to the Progressing condition instead of the exit code of oc apply. A broken release went from 63 hours of hidden damage to 6 minutes and zero users affected.

---

## 7. Common Myths

**✅ Pros**

- Reality: oc apply succeeding only means the API server stored the object; pods may never start.
- Reality: Available can be True while a rollout is stuck, so always check Progressing too.
- Reality: OpenShift only reports ProgressDeadlineExceeded; the rollback must come from you or your pipeline.
- Reality: Running only means a container process started; READY and AVAILABLE say whether it serves users.

**❌ Cons**

- Myth: a green oc apply means the release is live.
- Myth: Available True means the Deployment is healthy.
- Myth: OpenShift rolls back automatically when a rollout fails.
- Myth: if pods show Running, the app is fine.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Ending the pipeline at oc apply | Broken releases show green | Gate on oc rollout status with a timeout |
| Checking only the Available condition | Half finished rollouts look healthy | Alert on Progressing False as well |
| No readiness probe on the container | Pods count as ready before the app works | Add a readiness probe to every serving container |
| Leaving maxUnavailable at 25 percent for small apps | A bad release removes real capacity | Use maxUnavailable: 0 with maxSurge: 1 |
| Running oc rollout status with no timeout in CI | A stuck job waits until the CI tool kills it | Pass --timeout a bit above the deadline |

---

## 9. Interview Questions on This Topic

Interviewers like this topic because it separates people who have run real releases from people who have only applied YAML.

| Question | What a strong answer includes |
|---|---|
| How do you know a rollout succeeded? | oc rollout status exit code, UP-TO-DATE equals replicas, Progressing True with NewReplicaSetAvailable |
| What is progressDeadlineSeconds? | Time without progress before Progressing turns False; default 600; no automatic rollback |
| Difference between READY and AVAILABLE? | Available pods must stay ready for minReadySeconds |
| Available is True but users see errors after a release. What do you check? | Progressing condition, ReplicaSets, pod states, events, then rollout undo |
| How do you avoid losing capacity in a bad rollout? | maxUnavailable 0, maxSurge 1, readiness probes, minReadySeconds |

#### A weak answer and a strong one

> I run oc get pods after deploying and check that the pods are Running.

> I gate the pipeline on oc rollout status with a timeout just above progressDeadlineSeconds. If it fails, the script dumps describe and events and runs oc rollout undo. I also alert on kube_deployment_status_condition with Progressing False, because Available alone stays True during a half finished rollout. That gap once hid a missing Secret for a whole weekend in a team I worked with.

The strong answer names the exact signals, explains why Available is not enough and shows the candidate has handled the failure in practice.

---

## 10. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or OpenShift Local on your laptop. You will break a rollout on purpose and watch every health signal change.

- **Step 1:** create a Deployment: `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24 --replicas=3`, then `oc rollout status deployment/web`.
- **Step 2:** shorten the deadline: `oc patch deployment web -p '{"spec":{"progressDeadlineSeconds":60}}'`.
- **Step 3:** break it with a tag that does not exist: `oc set image deployment/web httpd-24=registry.access.redhat.com/ubi9/httpd-24:no-such-tag`.
- **Step 4:** run `oc rollout status deployment/web --timeout=3m` and `echo $?`. After about a minute you should see the progress deadline error and a non zero exit code.
- **Step 5:** read the conditions with `oc describe deployment web`, find the pull error with `oc get events`, then fix it with `oc rollout undo deployment/web` and clean up with `oc delete deployment web`.

---

## 11. Key Takeaways

- Deployment health lives in .status: replica counts plus the Available, Progressing and ReplicaFailure conditions.
- Available can be True during a stuck rollout; Progressing False with ProgressDeadlineExceeded is the signal that matters.
- OpenShift never rolls back by itself; gate pipelines on oc rollout status and undo on failure.
- progressDeadlineSeconds, minReadySeconds and maxUnavailable decide how strict and how safe a rollout is.
- When a rollout is stuck, go down a level at a time: Deployment, ReplicaSets, pods, events.
- Next up is **Readiness probes**, which explains how OpenShift decides a pod is ready for traffic and why every number in this lesson depends on it.
