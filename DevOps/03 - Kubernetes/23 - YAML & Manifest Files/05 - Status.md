# Status

*Kubernetes › YAML & Manifest Files*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-status

Esha was an SRE at a stock trading app in Mumbai. On a Monday the support team found that brokerage charges on intraday orders were being shown slightly too high. A fix was ready by 8:50 AM, and at 9:05 AM, ten minutes before the market opened, the pipeline ran `kubectl apply`. It turned green in 14 seconds and the release channel said "charges-api 5.1.2 deployed". Everyone went back to watching the opening bell.

At 10:02 AM a trader posted a screenshot on social media. The charges were still wrong. The new Pods had been crashing since 9:05 because of a missing environment variable, and the old Pods had quietly kept serving the old code. For 47 minutes about 18,000 active users saw the wrong numbers while every dashboard said the deploy had succeeded. The cluster had known the truth all along. It was written in the Deployment's `status`, and nobody read it.

![Map of this topic. A black header node reads Status and points to a dashed box with six parts. What status is, what is really happening. Shape per kind, Pod, Deployment and Node. Conditions, with type, reason and message. Who writes it, the status subresource. Status at work, Esha's silent rollout. And interview questions, what they ask.](../images/kubernetes-status/1796029769174-348784850.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Status Actually Is

> 💡 **In one line**
> 
> status is the part of a Kubernetes object that controllers and the kubelet write to report what is really happening, so you can compare it with the spec you asked for.

The earlier topics covered the parts you write. `metadata` says which object this is, and `spec` says what you want. `status` is the cluster talking back: how many Pods are ready, which IP a Pod got, whether a node is under memory pressure, whether a rollout is stuck.

The most important habit in this topic is simple. A successful `kubectl apply` only means the API server stored your spec. It says nothing about whether the change worked. That answer lives in status, and it usually arrives seconds or minutes later.

---

## 2. Every Kind Reports Its Own Status

Just like spec, status has a different shape for each kind. These are the fields you will read most often.

| Kind | Useful status fields | Question it answers |
|---|---|---|
| Pod | phase, conditions, podIP, containerStatuses | Is it scheduled, running, ready, restarting? |
| Deployment | replicas, updatedReplicas, readyReplicas, availableReplicas, conditions | Has the new version rolled out? |
| Node | conditions, capacity, allocatable, nodeInfo | Is the node healthy and how much can it hold? |
| Service of type LoadBalancer | loadBalancer.ingress | Which external IP or hostname did the cloud give? |
| PersistentVolumeClaim | phase, capacity | Is the claim Bound and how big is it really? |
| Job | succeeded, failed, conditions | Did it complete, and how many attempts failed? |

Pod `phase` deserves a warning. It has only five values: Pending, Running, Succeeded, Failed and Unknown. A Pod whose container keeps crashing usually still shows phase Running, because the Pod itself is alive and the kubelet keeps restarting the container. Phase alone never tells you a Pod is healthy.

---

## 3. Reading a Deployment's Status

This is the status Esha found on the Deployment at 10:05 AM. The output is from an EKS cluster on Kubernetes 1.34; times are in UTC, so 03:35 is 9:05 AM in Mumbai.

```bash
kubectl get deployment charges-api -n trade -o yaml | sed -n '/^status:/,$p'
```

*Print everything from the status line to the end of the object.*

```plaintext
status:
  availableReplicas: 6
  conditions:
  - lastTransitionTime: "2026-11-24T03:31:12Z"
    lastUpdateTime: "2026-11-24T03:31:12Z"
    message: Deployment has minimum availability.
    reason: MinimumReplicasAvailable
    status: "True"
    type: Available
  - lastTransitionTime: "2026-11-24T03:45:40Z"
    lastUpdateTime: "2026-11-24T03:45:40Z"
    message: ReplicaSet "charges-api-5d8c7b9f6d" has timed out progressing.
    reason: ProgressDeadlineExceeded
    status: "False"
    type: Progressing
  observedGeneration: 23
  readyReplicas: 6
  replicas: 8
  unavailableReplicas: 2
  updatedReplicas: 2
```

- **replicas: 8:** 6 old Pods plus 2 extra new ones allowed by maxSurge.
- **updatedReplicas: 2:** only 2 Pods run the new template.
- **readyReplicas and availableReplicas: 6:** all 6 ready Pods are the old version.
- **Available True:** the app had enough ready Pods, so it looked healthy.
- **Progressing False, ProgressDeadlineExceeded:** the rollout made no progress for 600 seconds, the default progressDeadlineSeconds.

Every number needed to catch the problem was there by 9:15 AM. The rollout had simply stalled with the old Pods still serving.

---

## 4. Conditions: The Common Language of Status

Most built in kinds and many custom resources report health as a list of **conditions**. Each one has the same fields:

- **type:** what is being reported, such as Ready, Available or Progressing.
- **status:** the string True, False or Unknown.
- **reason:** a short CamelCase word that scripts can match on.
- **message:** a sentence meant for humans.
- **lastTransitionTime:** when status last flipped between True and False.

A one line jsonpath turns any object's conditions into a readable list. Here it is for one of the crashing Pods:

```bash
kubectl get pod charges-api-5d8c7b9f6d-7xkqp -n trade -o jsonpath='{range .status.conditions[*]}{.type}={.status}{"\n"}{end}'
kubectl get pods -n trade -l app=charges-api -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.phase}{"\t"}{.status.containerStatuses[0].state.waiting.reason}{"\t"}{.status.containerStatuses[0].restartCount}{"\n"}{end}'
```

```plaintext
PodReadyToStartContainers=True
Initialized=True
Ready=False
ContainersReady=False
PodScheduled=True

charges-api-5d8c7b9f6d-7xkqp	Running	CrashLoopBackOff	9
charges-api-5d8c7b9f6d-m2v4n	Running	CrashLoopBackOff	9
charges-api-7f6b9c4d8-2hjlw	Running		0
charges-api-7f6b9c4d8-5wq8r	Running		0
```

The second command shows the trap clearly. Phase is Running for every Pod, but the new ones are waiting in CrashLoopBackOff with 9 restarts. The output is trimmed to four of the eight Pods.

> **Note**
> 
> Use `kubectl wait` for conditions in scripts, for example `kubectl wait --for=condition=Ready pod -l app=charges-api -n trade --timeout=2m`. But do not use `--for=condition=Available` on a Deployment as a release check. As Esha's output shows, old Pods keep Available True even when the new version never comes up.

---

## 5. Who Writes Status: The Status Subresource

Status is not just another field you can edit. For most kinds the API server exposes it through a separate endpoint ending in `/status`. Writes to the main endpoint ignore changes to status, and writes to `/status` ignore changes to spec.

![A top to bottom view. You and the pipeline write spec and metadata through the main endpoint. Controllers and the kubelet write status only, through the status subresource. Both go to the API server, in yellow, which serves the main endpoint and /status. The API server stores one object in etcd, in black, with two writers.](../images/kubernetes-status/1796029770645-756576755.png)

*Users own spec. Controllers own status. The split is enforced by the API itself.*

```bash
kubectl get --raw /apis/apps/v1/namespaces/trade/deployments/charges-api/status | head -c 300
kubectl auth can-i update deployments/status -n trade
```

*Read the status subresource directly, and check whether you are allowed to write it.*

This split lets RBAC give a controller permission to update `deployments/status` without letting it change your spec, and the other way round for people. You can edit status by hand with `kubectl edit --subresource=status`, but the owning controller will overwrite it on its next sync. Status is a report, not a setting.

---

## 6. Is the Status Fresh? observedGeneration

Status lags behind spec. Right after an apply, the status you read may describe the old spec. Two numbers tell you whether it is current: `metadata.generation` goes up on every spec change, and the controller copies it to `status.observedGeneration` once it has acted on that spec.

![A top to bottom flow for a safe release. Apply new spec, and generation goes up. Wait for status, until observedGeneration matches. Read conditions, in yellow, looking at the Progressing reason. On the edge labelled rolled out, meaning the reason is NewReplicaSetAvailable, the pipeline passes, in black, and the new version is live. On the edge labelled deadline hit, meaning the reason is ProgressDeadlineExceeded, the pipeline fails, and it runs undo and alerts the team.](../images/kubernetes-status/1796029773248-806583444.png)

*A release check is a read of status, not the exit code of kubectl apply.*

`kubectl rollout status` does exactly this for Deployments, StatefulSets and DaemonSets. It waits until observedGeneration catches up, all replicas are updated and available, and then exits 0. If the Progressing condition reports ProgressDeadlineExceeded, it exits with an error:

```plaintext
Waiting for deployment "charges-api" rollout to finish: 2 out of 6 new replicas have been updated...
error: deployment "charges-api" exceeded its progress deadline
```

---

## 7. Esha's Silent Rollout, Fixed Properly

Esha rewrote the release step so the pipeline could only turn green when status agreed with spec.

```bash
#!/usr/bin/env bash
set -euo pipefail

app="charges-api"
ns="trade"
image="${1:?usage: release.sh IMAGE}"

kubectl set image "deployment/$app" -n "$ns" "api=$image"

if ! kubectl rollout status "deployment/$app" -n "$ns" --timeout=8m; then
  echo "Rollout failed. Conditions:"
  kubectl get "deployment/$app" -n "$ns" \
    -o jsonpath='{range .status.conditions[*]}{.type}={.status} {.reason}: {.message}{"\n"}{end}'
  kubectl rollout undo "deployment/$app" -n "$ns"
  kubectl rollout status "deployment/$app" -n "$ns" --timeout=5m
  exit 1
fi

gen="$(kubectl get "deployment/$app" -n "$ns" -o jsonpath='{.metadata.generation}')"
seen="$(kubectl get "deployment/$app" -n "$ns" -o jsonpath='{.status.observedGeneration}')"
updated="$(kubectl get "deployment/$app" -n "$ns" -o jsonpath='{.status.updatedReplicas}')"
wanted="$(kubectl get "deployment/$app" -n "$ns" -o jsonpath='{.spec.replicas}')"

if [[ "$gen" != "$seen" || "$updated" != "$wanted" ]]; then
  echo "Status does not match spec: generation $gen, observed $seen, updated $updated of $wanted"
  exit 1
fi

echo "Release of $image is live on $updated Pods"
```

*release.sh: change the image, wait on status, undo on failure, then double check the numbers.*

1. **Shorter deadline:** set `progressDeadlineSeconds: 300` on the Deployment so a stuck rollout is flagged in 5 minutes, not 10.
2. **Wait on status:** the pipeline blocks on `rollout status` instead of trusting `kubectl apply`.
3. **Undo on failure:** a failed rollout is rolled back automatically and the conditions are printed in the job log.
4. **Check freshness:** generation must equal observedGeneration and every replica must be updated.
5. **Alert on conditions:** a Prometheus alert on `kube_deployment_status_condition{condition="Progressing",status="false"}` from kube-state-metrics catches stuck rollouts started by anyone.

> 💡 **What changed**
> 
> The broken release was just as broken the second time someone shipped a bad config. What changed was who noticed. The pipeline now reads the same status Esha read at 10:05, and a stalled rollout turns the job red within minutes instead of being found by a customer.

Two weeks later a release missed a secret again. This time the job failed at 9:09 AM, rolled back by itself and posted the CrashLoopBackOff reason in Slack. The market opened at 9:15 with correct charges and no one outside the team ever knew.

---

## 8. Common Myths

**✅ Pros**

- Reality: apply succeeding only means the spec was stored.
- Reality: a crashing Pod can show phase Running for hours.
- Reality: controllers overwrite hand edits to status on their next sync.
- Reality: status can be stale until observedGeneration matches generation.

**❌ Cons**

- Myth: if kubectl apply exits 0, the deploy worked.
- Myth: phase Running means the Pod is healthy.
- Myth: you can fix a wrong status by editing it.
- Myth: status always describes the spec you just applied.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trusting the apply exit code | Broken releases show as green | Block on kubectl rollout status with a timeout |
| Reading only Pod phase | Crash looping Pods look fine | Check the Ready condition and containerStatuses |
| Using Available as a release check | Old Pods keep it True during a failed rollout | Use rollout status or the Progressing reason |
| Editing status by hand | The controller overwrites it | Change spec or fix the real cause |
| Committing status into Git | Noisy diffs and confusing reviews | Strip status before saving manifests |

---

## 10. Interview Questions on This Topic

Status questions are a favourite in SRE and platform interviews, because they show whether you have run real deploys.

| Question | What a strong answer includes |
|---|---|
| Who writes spec and who writes status? | Users write spec; controllers and the kubelet write status through the /status subresource |
| How do you know a rollout really finished? | rollout status, updatedReplicas equal to replicas, Progressing reason NewReplicaSetAvailable |
| What does ProgressDeadlineExceeded mean? | No rollout progress within progressDeadlineSeconds; old Pods may still serve |
| Why can a Pod be Running but not Ready? | Phase is coarse; Ready depends on probes and container states like CrashLoopBackOff |
| What is observedGeneration for? | Shows whether status reflects the latest spec generation |

#### A weak answer and a strong one

> Status shows if the object is running or not. I check it with kubectl get pods.

> Status is observed state written by controllers through the status subresource, while I own spec. I never trust apply alone. I wait on rollout status, compare generation with observedGeneration and read conditions like Progressing and its reason. I once traced a 47 minute incident to a rollout stuck at ProgressDeadlineExceeded while Available stayed True, and we made the pipeline fail and undo on that.

The strong answer separates ownership, names the exact fields and shows the candidate has been burned by the Available versus Progressing trap.

---

## 11. Try This Today

Reproduce a stuck rollout in about 15 minutes on a free kind cluster or a Killercoda playground.

- **Deploy:** `kubectl create deployment web --image=nginx:1.27 --replicas=3`, then `kubectl patch deployment web -p '{"spec":{"progressDeadlineSeconds":60}}'`.
- **Break it:** `kubectl set image deployment/web nginx=nginx:does-not-exist`, then run `kubectl rollout status deployment/web` and wait for the deadline error.
- **Read status:** print the conditions with the jsonpath from this lesson. Note that Available stays True while Progressing turns False.
- **Recover:** `kubectl rollout undo deployment/web` and watch updatedReplicas, readyReplicas and observedGeneration settle.

---

## 12. Key Takeaways

- status is observed state written by controllers and the kubelet, never your settings.
- Each kind has its own status shape, and conditions give a common type, status, reason and message format.
- Pod phase Running and Deployment Available True can both hide a broken release.
- Compare generation with observedGeneration and block on rollout status before calling a deploy done.
- The /status subresource keeps users on spec and controllers on status.
- Next up is **Templates**, which shows how to stop copying the same manifest for every service and environment.
