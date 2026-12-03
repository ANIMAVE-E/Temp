# oc describe

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-describe

Rudra worked on the platform team of a private bank in Mumbai. The bank ran its UPI notification service, `notify-api`, on an OpenShift 4.18 cluster, sending payment alerts by SMS and email to about 40 lakh customers. One Tuesday evening at 9:14 PM a developer rolled out version 2.8.0. The three new pods never became ready, the old pods were already scaled down because of a bad rollout setting, and alerts started piling up in the queue.

Rudra ran `oc get pods` again and again. Every pod showed `ContainerCreating`. Then came `oc logs`, which only said the container was waiting to start. Rudra restarted the rollout twice and even asked the infra team whether a worker node was sick. After 48 minutes and about 1.2 lakh queued alerts, a senior engineer leaned over and typed one command: `oc describe pod`. The last line of the output said exactly what was wrong. This lesson is about that command and how to read it.

![Map of this topic. A black header node reads oc describe and points to six parts. What describe does, one readable report. Syntax and forms, name, prefix, label and file. Beyond pods, nodes, routes and deployments. The Events section, where the answer hides. Rudra's stuck rollout, 48 minutes in ContainerCreating. Interview questions, what they really ask.](../images/openshift-oc-describe/1796027066680-734458698.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What oc describe Actually Does

> 💡 **In one line**
> 
> `oc describe` fetches an object, plus the events and related objects around it, and prints them as one human readable report, so you can see not just what an object is but what has been happening to it.

`oc get` answers the question "what exists and what state is it in". `oc get -o yaml` shows the raw object exactly as the API server stores it. `oc describe` sits in between. It reads the same object, pulls in extra information the raw YAML does not contain, and lays it out in labelled sections that a tired engineer can scan at midnight.

The most valuable extra is the **Events** list at the bottom. Events are short records written by the scheduler, the kubelet and controllers: a pod was scheduled, an image was pulled, a volume failed to mount, a probe failed. They are separate objects in the cluster, so `oc get pod -o yaml` never shows them. `oc describe` finds them for you and shows them in time order.

`oc describe` is read only. It never changes anything, so you can run it freely on production as long as your role allows `get` on the object and on events.

> oc get tells you something is wrong. oc describe usually tells you why.

---

## 2. Syntax and the Forms You Will Use

The basic form is `oc describe TYPE NAME`. It behaves the same as `kubectl describe`, and adds describers for OpenShift types such as Routes, BuildConfigs, ImageStreams and Projects.

```bash
oc describe pod notify-api-7c9d8f6b4-q2xkz -n upi-notify
oc describe pod/notify-api-7c9d8f6b4-q2xkz -n upi-notify
oc describe pods notify-api -n upi-notify
oc describe pods -l app=notify-api -n upi-notify
oc describe -f deployment.yaml
oc describe nodes -l node-role.kubernetes.io/worker
oc describe pod notify-api-7c9d8f6b4-q2xkz --show-events=false
```

*Exact name, TYPE/NAME form, name prefix, label selector, objects from a file, all worker nodes, and the same report without events.*

- **Exact name:** describes one object. `pod NAME` and `pod/NAME` mean the same thing.
- **Name prefix:** if no object matches the name exactly, `oc describe pods notify-api` describes every pod whose name starts with `notify-api`. Handy when pod names carry random suffixes.
- **-l selector:** describes every object that matches a label, such as all pods of one app.
- **-f file:** describes the live objects named in a YAML file, useful right after you applied it.
- **No name at all:** `oc describe pods` describes every pod in the project. On a busy project this is a wall of text, so narrow it down.
- **-A:** searches all projects. Use it carefully on large clusters.

---

## 3. How describe Builds Its Report

When you run the command, `oc` does more than one API call. It reads the object, then asks for events whose `involvedObject` points at that object, and for some types it reads related objects too. A Deployment describe looks up its ReplicaSets. A Service describe looks up its endpoints. A node describe lists the pods running on it to add up their requests.

![How oc describe builds its output, top to bottom. The yellow start node is the command oc describe pod notify-api-7c9d8f6b4-q2xkz. It goes to the API server, which checks your RBAC first. The API server serves two calls: GET the pod object with its spec and status, and LIST related events matched by involvedObject. Both feed the describer inside oc, which formats each section. The black final node is the readable report with status, conditions and events.](../images/openshift-oc-describe/1796027067922-738326349.png)

*One command, several API calls, one report.*

Two practical results follow from this. First, if your role can read pods but not events, the report still prints but the Events section stays empty, which can fool you into thinking nothing happened. Second, events are short lived. The Kubernetes API server keeps them for one hour by default and clusters can tune that, so describe a failing object early, before its history disappears.

---

## 4. Reading a Pod Description Section by Section

This is the report that ended Rudra's incident. It comes from the OpenShift 4.18 cluster in the story; names, IPs and times on your cluster will differ. A few lines are trimmed for space.

```bash
oc describe pod notify-api-7c9d8f6b4-q2xkz -n upi-notify
```

```plaintext
Name:             notify-api-7c9d8f6b4-q2xkz
Namespace:        upi-notify
Priority:         0
Service Account:  notify-api
Node:             worker-2.ocp.bank.internal/10.20.4.12
Start Time:       Tue, 24 Nov 2026 21:14:07 +0530
Labels:           app=notify-api
                  pod-template-hash=7c9d8f6b4
Annotations:      openshift.io/scc: restricted-v2
Status:           Pending
IP:
Controlled By:    ReplicaSet/notify-api-7c9d8f6b4
Containers:
  notify-api:
    Image:          image-registry.openshift-image-registry.svc:5000/upi-notify/notify-api:2.8.0
    Port:           8080/TCP
    State:          Waiting
      Reason:       ContainerCreating
    Ready:          False
    Restart Count:  0
    Requests:
      cpu:     250m
      memory:  512Mi
    Mounts:
      /etc/smtp from smtp-creds (ro)
Conditions:
  Type                        Status
  PodReadyToStartContainers   False
  Initialized                 True
  Ready                       False
  ContainersReady             False
  PodScheduled                True
Volumes:
  smtp-creds:
    Type:        Secret (a volume populated by a Secret)
    SecretName:  notify-smtp-creds
    Optional:    false
QoS Class:       Burstable
Events:
  Type     Reason       Age                  From               Message
  ----     ------       ----                 ----               -------
  Normal   Scheduled    48m                  default-scheduler  Successfully assigned upi-notify/notify-api-7c9d8f6b4-q2xkz to worker-2.ocp.bank.internal
  Warning  FailedMount  2m3s (x31 over 48m)  kubelet            MountVolume.SetUp failed for volume "smtp-creds" : secret "notify-smtp-creds" not found
```

- **Node and Start Time:** the pod was scheduled, so this is not a capacity problem.
- **Annotations:** on OpenShift you will see `openshift.io/scc`, the Security Context Constraint that admitted the pod. Useful when permission errors appear.
- **Controlled By:** tells you which ReplicaSet owns the pod, and from there which Deployment.
- **State and Reason:** `Waiting` with `ContainerCreating` means the kubelet has not even started the container. That is why `oc logs` had nothing to show.
- **Conditions:** `PodScheduled True` but `PodReadyToStartContainers False` points to something on the node: volumes, image or networking.
- **Volumes:** lists every volume and its source. Here the Secret `notify-smtp-creds` is required because Optional is false.
- **Events:** the kubelet has tried to mount the volume 31 times in 48 minutes, and the Secret does not exist.

> **Note**
> 
> Read the Events section from the bottom. The newest and usually most relevant lines are at the end, and a count such as `x31 over 48m` tells you the problem is repeating, not a one off blip.

---

## 5. Describing Nodes, Deployments and Routes

Pods are the most common target, but a few other describes save a lot of time on OpenShift.

#### A node: is it full?

```bash
oc describe node worker-2.ocp.bank.internal | grep -A 7 'Allocated resources'
```

*Shows how much of the node's CPU and memory is already promised to pods through requests.*

```plaintext
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests       Limits
  --------           --------       ------
  cpu                3410m (97%)    6 (171%)
  memory             13612Mi (94%)  18Gi (127%)
  ephemeral-storage  0 (0%)         0 (0%)
```

The scheduler places pods by *requests*, not by live usage. A node at 97% CPU requests cannot take a new pod asking for 250m, even if `oc adm top node` shows it mostly idle. The node describe also shows Taints, Conditions such as `MemoryPressure` and `DiskPressure`, and the list of non terminated pods.

#### A Deployment: is the rollout stuck?

```bash
oc describe deployment notify-api -n upi-notify | grep -E 'Replicas|Available|Progressing|NewReplicaSet'
```

```plaintext
Replicas:               3 desired | 3 updated | 3 total | 0 available | 3 unavailable
  Available      False   MinimumReplicasUnavailable
  Progressing    True    ReplicaSetUpdated
NewReplicaSet:   notify-api-7c9d8f6b4 (3/3 replicas created)
```

#### A Route: is traffic reaching any pod?

```bash
oc describe route notify-api -n upi-notify
```

```plaintext
Name:			notify-api
Namespace:		upi-notify
Requested Host:		notify-api-upi-notify.apps.ocp.bank.internal
			   exposed on router default (host router-default.apps.ocp.bank.internal) 3 days ago
Path:			<none>
TLS Termination:	edge
Insecure Policy:	Redirect
Endpoint Port:		8080-tcp

Service:	notify-api
Weight:		100 (100%)
Endpoints:	<none>
```

`Endpoints: <none>` is the key line. The Route and the Service are fine, but no pod is ready, so the router has nowhere to send requests. Users would see the OpenShift "Application is not available" page.

---

## 6. oc describe Compared With Its Neighbours

| Command | What it shows | Best for | Blind spot |
|---|---|---|---|
| oc get pods | One line per object: status, restarts, age | Spotting which object is unhealthy | Never says why |
| oc describe pod NAME | Readable report with conditions and events | Finding why a pod is stuck | Events expire, output is not scriptable |
| oc get pod NAME -o yaml | The full raw object | Exact field values and scripting with jq or yq | No events, hard to scan |
| oc logs NAME | What the app printed to stdout and stderr | App errors after the container started | Empty if the container never started |
| oc get events --sort-by=.lastTimestamp | All recent events in the project | Seeing problems across many objects | Noisy, not tied to one object |
| oc explain pod.spec | Field documentation from the API schema | Learning what a field means | Shows nothing about live objects |

A good habit is a fixed order: `oc get` to find the broken object, `oc describe` to learn why, and `oc logs` only once the container has actually run.

---

## 7. Rudra's Rollout, Replayed Properly

Here is the same incident run the right way. It takes about four minutes instead of 48.

1. **Find the broken pods:** `oc get pods -n upi-notify` shows three pods in `ContainerCreating`.
2. **Ask why:** `oc describe pods -l app=notify-api -n upi-notify | tail -5` shows FailedMount: secret `notify-smtp-creds` not found.
3. **Check what exists:** `oc get secrets -n upi-notify | grep smtp` shows the Secret was created as `notify-smtp-credentials`, the name used in staging.
4. **Fix the reference:** correct the Secret name in the Deployment in Git and let the pipeline apply it, or for an emergency use `oc set volume` and back port the change.
5. **Verify:** `oc rollout status deployment/notify-api -n upi-notify` reports success, and `oc describe route notify-api` now lists three endpoints.
6. **Prevent it:** add a pipeline check that every Secret a Deployment mounts exists in the target project before the rollout starts.

![Decision flow for a pod that is not running. The black top node says pod not Running, run oc describe pod. It branches into three white states. Pending, no node assigned, leads to the yellow node Events: FailedScheduling, caused by CPU, memory or taints. ContainerCreating, stuck on the node, leads to Events: FailedMount, a missing Secret or PVC. CrashLoopBackOff, starts then dies, leads to Last State and exit code, then oc logs --previous.](../images/openshift-oc-describe/1796027069097-62575944.png)

*Which part of the describe output to read first, by pod state.*

For incident tickets, Rudra's team now saves the describe output of every unhealthy pod before anyone restarts anything. This small script does it and passes shellcheck.

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:?usage: $0 <project>}"
out="describe-${ns}-$(date +%Y%m%d-%H%M).txt"

oc get pods -n "$ns" --field-selector=status.phase!=Running,status.phase!=Succeeded -o name |
  while read -r pod; do
    echo "===== $pod ====="
    oc describe -n "$ns" "$pod"
  done > "$out"

echo "Saved to $out"
```

*Saves a describe of every pod that is not Running or Succeeded, so the evidence survives restarts and event expiry.*

> 💡 **What changed**
> 
> Rudra had the same cluster, the same access and the same broken pods. The difference was asking the cluster why, instead of asking it what. oc describe puts the kubelet's own complaint right in front of you.

---

## 8. Common Myths

**✅ Pros**

- Reality: describe is read only and safe to run on production with the right role.
- Reality: oc logs is empty until a container starts; describe covers everything before that.
- Reality: events expire, so an empty Events section can just mean the history is gone.
- Reality: for scripts, use -o json or -o jsonpath on oc get; describe output is for humans.

**❌ Cons**

- Myth: describe can change or restart the object, so avoid it on production.
- Myth: oc logs always tells you why a pod is failing.
- Myth: no events listed means nothing ever went wrong with the pod.
- Myth: you should grep describe output inside automation scripts.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Restarting pods before describing them | Events and the old pod's state are lost | Describe first, save the output, then act |
| Reading only the top of the output | The real error sits in Events at the bottom | Jump to Events, read from the newest line up |
| Running describe without -n | NotFound error because you are in another project | Pass -n or check oc project first |
| Describing the Deployment for a pod error | Mount and pull errors appear on the pod, not the Deployment | Describe the failing pod itself |
| Parsing describe output in scripts | Format changes between versions break the script | Use oc get -o jsonpath or -o json with jq |

---

## 10. Interview Questions on This Topic

Interviewers use describe to check whether you have debugged real clusters or only read about them.

| Question | What a strong answer includes |
|---|---|
| Difference between oc describe and oc get -o yaml? | Describe is readable and adds events and related objects; YAML is the raw stored object |
| A pod is stuck in Pending. What do you check? | Describe events for FailedScheduling, node requests, taints, PVC binding |
| Why might the Events section be empty? | Events expired (one hour by default), or no RBAC to read events |
| Pod in CrashLoopBackOff. Where do you look? | Last State, Reason and Exit Code in describe, then oc logs --previous |
| What does describe node tell you? | Allocated requests and limits, conditions, taints, pods on the node |

#### A weak answer and a strong one

> I use oc describe to see the details of a pod when something is wrong.

> oc get shows me which pod is unhealthy, and oc describe tells me why, mainly through the Events section that the raw YAML does not include. For a ContainerCreating pod I look for FailedMount or image pull events; for Pending, FailedScheduling and the node's allocated requests. Events expire after about an hour by default, so I save the describe output before restarting anything. Last month that showed a Secret name mismatch in two minutes.

The strong answer names the section that matters, links pod states to specific events and mentions a real habit that protects evidence.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local on your laptop. This takes about 15 minutes.

- **Break a mount:** create a Deployment that mounts a Secret named `does-not-exist`, then run `oc describe pod` and find the FailedMount event.
- **Break an image:** set the image to `nginx:no-such-tag` and look for `ErrImagePull` and `Back-off pulling image` in Events.
- **Break scheduling:** request `cpu: 64` and read the FailedScheduling message, which says how many nodes were checked and why each was rejected.
- **Compare:** run `oc get pod NAME -o yaml` on the same pod and notice that none of those events appear there.

---

## 12. Key Takeaways

- `oc describe` combines an object, its events and related objects into one readable report.
- The Events section at the bottom usually holds the answer; read it from the newest line up.
- Use it whenever a container has not started, because `oc logs` has nothing to show yet.
- Describe nodes for allocated requests, Deployments for rollout state and Routes for endpoints.
- Events expire, so describe early and save the output before restarting anything.
- Next up is **oc create**, which shows how to create new objects from files or straight from the command line, and when that is the right tool.
