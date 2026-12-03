# kubectl describe

*Kubernetes › Observability*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-kubectl-describe

Kartik was a platform engineer at a logistics company in Pune that planned delivery routes for about 1,800 riders every morning. At 9 AM the dispatch team pressed one button, and the route planner service, 8 Pods on Amazon EKS, split the day's 26,000 parcels into routes. On the Monday after release 2.9.0, the button spun and spun. `kubectl get pods` showed most Pods in CrashLoopBackOff.

Kartik did what most people do first and read the logs. They showed the app loading map data for all of Maharashtra, then simply stopping. No error, no stack trace. For 40 minutes the team read code looking for a deadlock while riders waited at the hubs and about 3,000 deliveries slipped to the afternoon.

The real answer took one command and ten seconds to read, and it was not in the logs at all. It was in the record Kubernetes itself keeps about every object. This topic is about that command, `kubectl describe`, and how to read its output like someone who has done it at 9 AM with the business watching.

![Map of this topic. A black header node reads kubectl describe and points to six parts. Reading a Pod, state, last state and limits. Other resources, nodes, Services and PVCs. The Events section, what Kubernetes saw. describe at work, Kartik's dispatch morning. Pending Pods, decoding FailedScheduling. And interview questions, what they really ask.](../images/kubernetes-kubectl-describe/1796029619860-91167712.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl describe Does

> 💡 **In one line**
> 
> kubectl describe shows a readable summary of one Kubernetes object, its settings, its current status and the recent Events the control plane recorded about it, all on one page.

`kubectl logs` answers "what did my app print?". `kubectl describe` answers "what did Kubernetes see and do?". That includes things your app can never log: the scheduler failing to find a node, the kubelet failing to pull an image, or the kernel killing a container for using too much memory.

```bash
kubectl -n logistics describe pod route-planner-5d8f6c9b7-k2xvp
kubectl -n logistics describe pods -l app=route-planner
kubectl -n logistics describe deployment route-planner
```

*Describe one Pod by name, every Pod matching a label, or a Deployment.*

If no object matches the exact name, describe treats the name as a prefix. `kubectl describe pods route-planner` describes every Pod whose name starts with `route-planner`.

---

## 2. Where the Output Comes From

Everything describe prints comes from the API server. It does not talk to the node or the container.

![How kubectl describe builds its output, top to bottom. A black node, kubectl describe pod, you ask about one object. GET the object, spec and status from the API. LIST its Events, matched by involvedObject, highlighted in yellow. Format as text, sections not raw YAML. A black node at the end, one readable page with state plus recent history.](../images/kubernetes-kubectl-describe/1796029625463-551472425.png)

*describe joins the object and its Events into one view. kubectl get shows only the object.*

| Command | Shows | Best for |
|---|---|---|
| kubectl get pod -o wide | One line: status, restarts, node, IP | Spotting which Pods are unhealthy |
| kubectl describe pod | Readable spec, status, last state and Events | Finding out why |
| kubectl get pod -o yaml | The exact stored object, no Events | Copying fields, scripts, exact values |
| kubectl logs | What the container printed | App level errors |
| kubectl events --for pod/NAME | Only the Events, sorted by time | Watching what happens next |

---

## 3. Reading a Pod's describe Output

This is the real shape of what Kartik saw on one route planner Pod on EKS. Your names, IPs and times will differ.

```bash
kubectl -n logistics describe pod route-planner-5d8f6c9b7-k2xvp
```

```plaintext
Name:             route-planner-5d8f6c9b7-k2xvp
Namespace:        logistics
Priority:         0
Service Account:  route-planner
Node:             ip-10-20-3-114.ap-south-1.compute.internal/10.20.3.114
Start Time:       Mon, 23 Nov 2026 09:02:41 +0530
Labels:           app=route-planner
                  pod-template-hash=5d8f6c9b7
Annotations:      <none>
Status:           Running
IP:               10.20.3.87
IPs:
  IP:           10.20.3.87
Controlled By:  ReplicaSet/route-planner-5d8f6c9b7
Containers:
  route-planner:
    Container ID:   containerd://4b1f0c7e9a2d6f38b5e1c0a97d4e2b6f8c3a1d5e7f9b0c2d4e6f8a1b3c5d7e9f
    Image:          registry.example.in/route-planner:2.9.0
    Image ID:       registry.example.in/route-planner@sha256:9c1e4b7a2f6d8e0c3b5a7f9e1d2c4b6a8f0e2d4c6b8a0f2e4d6c8b0a2f4e6d8c
    Port:           8080/TCP
    Host Port:      0/TCP
    State:          Waiting
      Reason:       CrashLoopBackOff
    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Mon, 23 Nov 2026 09:12:05 +0530
      Finished:     Mon, 23 Nov 2026 09:13:47 +0530
    Ready:          False
    Restart Count:  5
    Limits:
      memory:  1Gi
    Requests:
      cpu:      500m
      memory:   1Gi
    Readiness:  http-get http://:8080/healthz delay=0s timeout=1s period=10s #success=1 #failure=3
    Environment:
      SPRING_PROFILES_ACTIVE:  prod
    Mounts:
      /var/run/secrets/kubernetes.io/serviceaccount from kube-api-access-7x2qd (ro)
Conditions:
  Type                        Status
  PodReadyToStartContainers   True
  Initialized                 True
  Ready                       False
  ContainersReady             False
  PodScheduled                True
QoS Class:                   Burstable
Node-Selectors:              <none>
Tolerations:                 node.kubernetes.io/not-ready:NoExecute op=Exists for 300s
                             node.kubernetes.io/unreachable:NoExecute op=Exists for 300s
Events:
  Type     Reason     Age                 From               Message
  ----     ------     ----                ----               -------
  Normal   Scheduled  12m                 default-scheduler  Successfully assigned logistics/route-planner-5d8f6c9b7-k2xvp to ip-10-20-3-114.ap-south-1.compute.internal
  Normal   Pulled     3m (x6 over 12m)    kubelet            Container image "registry.example.in/route-planner:2.9.0" already present on machine
  Normal   Created    3m (x6 over 12m)    kubelet            Created container route-planner
  Normal   Started    3m (x6 over 12m)    kubelet            Started container route-planner
  Warning  BackOff    40s (x21 over 10m)  kubelet            Back-off restarting failed container route-planner in pod route-planner-5d8f6c9b7-k2xvp_logistics(8e3c1a52-7b4d-4f0e-9a61-2c5d7e8f9b10)
```

Read it top to bottom in this order:

- **Node and Controlled By:** which machine it runs on and which ReplicaSet owns it. If every bad Pod shares one node, suspect the node.
- **State:** what the container is doing now. *Waiting, CrashLoopBackOff* means the kubelet is pausing between restarts.
- **Last State:** how the previous run ended. *OOMKilled* with *Exit Code 137* means the kernel killed it for going over its memory limit. 137 is 128 plus signal 9, SIGKILL.
- **Limits and Requests:** the memory limit here is 1Gi, which the new map data clearly needs more than.
- **Conditions:** `PodScheduled True` but `Ready False`: the Pod has a node, but no traffic goes to it.
- **Events:** the timeline. Six starts in twelve minutes and a BackOff warning repeated 21 times.

> **Note**
> 
> An OOM kill comes from outside the app, so the app gets no chance to log anything. That is exactly why Kartik's logs just stopped. When logs end suddenly with no error, check Last State in describe.

---

## 4. The Events Section

Events are short records written by the scheduler, the kubelet and controllers. Each has a **Type** (Normal or Warning), a **Reason**, an **Age**, a **From** and a **Message**. *(x21 over 10m)* means the same event happened 21 times in 10 minutes and was merged into one line.

| Reason | From | What it usually means |
|---|---|---|
| FailedScheduling | default-scheduler | No node fits: requests, taints, affinity or volume zone |
| Failed (ErrImagePull) | kubelet | Wrong image name or tag, or a missing pull secret |
| BackOff | kubelet | Container keeps exiting, or image pulls keep failing |
| Unhealthy | kubelet | Readiness or liveness probe failing, with the HTTP code or error |
| FailedMount | kubelet | Missing Secret or ConfigMap, or a volume that cannot attach |
| Killing | kubelet | Container is being stopped, for example by a failed liveness probe |

Events do not last. The API server keeps them for one hour by default (the `--event-ttl` flag). If you describe a Pod the next morning, the Events section may just say `<none>`. To watch new events as they arrive, use `kubectl events`.

```bash
kubectl -n logistics events --for pod/route-planner-5d8f6c9b7-k2xvp --watch
kubectl -n logistics get events --field-selector type=Warning --sort-by=.lastTimestamp
```

*Follow one Pod's events live, or list only Warning events in the namespace, oldest first.*

---

## 5. Pending Pods and FailedScheduling

A Pending Pod has no container yet, so `kubectl logs` has nothing to show. describe is the only place the answer appears. After Kartik raised the memory request, two new Pods stayed Pending.

```plaintext
Events:
  Type     Reason            Age   From                Message
  ----     ------            ----  ----                -------
  Warning  FailedScheduling  2m    default-scheduler   0/6 nodes are available: 2 node(s) had untolerated taint {dedicated: analytics}, 4 Insufficient memory. preemption: 0/6 nodes are available: 2 Preemption is not helpful for scheduling, 4 No preemption victims found for incoming pod.
  Normal   TriggeredScaleUp  2m    cluster-autoscaler  pod triggered scale-up: [{eks-general-7ac6b2e1-91d4-0f3b-2c8e-5d1a9b7e3f60 6->7 (max: 10)}]
```

Read the scheduler message as a count of reasons per node. Of 6 nodes, 2 are reserved for analytics by a taint this Pod does not tolerate, and 4 do not have 2Gi of unrequested memory left. The second event shows the cluster autoscaler adding a seventh node, so the Pods will start in a few minutes without anyone touching them.

---

## 6. Describing Other Resources

describe works on almost every kind. These four save the most time.

| Resource | Look at | Typical finding |
|---|---|---|
| Node | Conditions, Allocated resources, Non-terminated Pods | MemoryPressure True, or requests at 95% of allocatable |
| Deployment | Replicas line, Conditions, NewReplicaSet, Events | Progressing False with ProgressDeadlineExceeded |
| Service | Selector and Endpoints | Endpoints <none> because the selector has a typo |
| PersistentVolumeClaim | Status, StorageClass, Events | Pending because no StorageClass or wrong zone |

```bash
kubectl describe node ip-10-20-3-114.ap-south-1.compute.internal | sed -n '/Allocated resources:/,/hugepages-2Mi/p'
```

*Show only the Allocated resources block of a node.*

```plaintext
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests        Limits
  --------           --------        ------
  cpu                3410m (87%)     6 (153%)
  memory             13512Mi (93%)   15Gi (105%)
  ephemeral-storage  0 (0%)          0 (0%)
  hugepages-1Gi      0 (0%)          0 (0%)
  hugepages-2Mi      0 (0%)          0 (0%)
```

At 93% of memory already requested, a new Pod asking for 2Gi cannot fit on this node, which matches the Insufficient memory message. The scheduler uses requests, not real usage, so a node can look busy here while `kubectl top node` shows it half idle.

> 💡 **The mental model**
> 
> Logs are the app's diary. describe is the cluster's case file on one object: what was asked for, what is true now, and what happened along the way. When the app is silent, the case file usually is not.

---

## 7. Kartik's Monday, Replayed Properly

Here is how the dispatch outage goes once Kartik starts with describe.

![Triage flow. A black node, Pod not healthy, run kubectl describe pod, branches three ways. Pending with a FailedScheduling event leads to compare requests with node room. CrashLoopBackOff with Last State OOMKilled, highlighted in yellow, leads to measure memory then raise the limit. ImagePullBackOff with a Failed pull event leads to fix the image tag or pull secret. All three lead to a black node, apply and watch Events again.](../images/kubernetes-kubectl-describe/1796029626908-479064688.png)

*The status in kubectl get picks the branch. describe gives the reason.*

1. **See the pattern:** `kubectl -n logistics get pods` shows 6 of 8 Pods in CrashLoopBackOff.
2. **Describe one:** Last State is OOMKilled, exit code 137, limit 1Gi.
3. **Confirm it is all of them:** run the triage script below on the namespace.
4. **Measure:** `kubectl top pod -n logistics` on the two Pods still alive shows about 1.4Gi in use while loading the new map data.
5. **Fix:** raise the request and limit to 2Gi and apply.
6. **Watch:** describe the new Pods, see FailedScheduling, then TriggeredScaleUp, then Started.

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:?usage: triage.sh NAMESPACE}"

kubectl -n "$ns" get pods --no-headers \
  | awk '$3 != "Running" && $3 != "Completed" {print $1}' \
  | while read -r pod; do
      echo "=== $pod"
      kubectl -n "$ns" describe pod "$pod" | grep -E -A3 '^ +Last State:' || true
      kubectl -n "$ns" describe pod "$pod" | sed -n '/^Events:/,$p'
    done
```

*triage.sh: prints Last State and Events for every Pod that is not Running or Completed.*

```yaml
spec:
  template:
    spec:
      containers:
        - name: route-planner
          resources:
            requests:
              cpu: 500m
              memory: 2Gi
            limits:
              memory: 2Gi
```

*memory-patch.yaml: the resource change, applied with kubectl patch deployment route-planner -n logistics --patch-file memory-patch.yaml*

The patched Pods were all Running by 9:58 AM. Dispatch generated routes for the remaining riders, and the afternoon backlog was cleared by 3 PM. The team added one rule to the incident runbook: when logs stop without an error, describe before you debug.

---

## 8. Common Myths

**✅ Pros**

- Reality: describe reads only from the API server; the node and container are never contacted.
- Reality: Events expire after about an hour by default, so describe early.
- Reality: describe output is for humans and can change between versions; scripts should use -o json or jsonpath.
- Reality: Pending Pods have no logs at all; their story is only in Events.

**❌ Cons**

- Myth: describe connects to the container to read its state.
- Myth: describe shows the full history of a Pod since it was created.
- Myth: describe output is a stable format you can parse in scripts.
- Myth: kubectl logs will explain why a Pod is Pending.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reading only logs when a Pod restarts | OOM kills and probe failures stay invisible | Check Last State and Events in describe |
| Reading only the top of the output | The answer in Events at the bottom is missed | Scroll to Events first, then read upward |
| Describing the Deployment for a crash | It shows rollout status, not container state | Describe the failing Pod itself |
| Coming back the next day | Events have expired and the clue is gone | Save describe output during the incident |
| Parsing describe in scripts | Output format changes and breaks the script | Use kubectl get -o json or jsonpath |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| describe vs get -o yaml? | describe is human readable and adds Events; get -o yaml is the exact object without Events |
| A Pod is Pending. What do you check? | describe Events for FailedScheduling, then requests, taints, affinity and PVC zone |
| What does Exit Code 137 with OOMKilled mean? | Killed by SIGKILL for crossing the memory limit; 128 plus 9 |
| Why can't you see events from yesterday? | Events are stored with a TTL, one hour by default |
| Service returns connection refused. Where do you look? | describe service: Selector and Endpoints, then readiness of the Pods |

#### A weak answer and a strong one

> I would run kubectl describe to see the details of the Pod.

> I run kubectl get pods to see the status, then describe the failing Pod and go straight to Last State and Events. OOMKilled with exit 137 means the memory limit is too low, FailedScheduling tells me which nodes were rejected and why, and Failed pull events point to the image or pull secret. Events expire after an hour, so I save the output. That is how we found an OOM kill in ten seconds after the logs had shown nothing for forty minutes.

---

## 11. Try This Today

- **Cluster:** start a free local cluster with `kind create cluster` or `minikube start`.
- **Break memory:** apply the `hog.yaml` Pod below with `kubectl apply -f hog.yaml`. It tries to use 128M with a 64Mi limit. Describe it and find OOMKilled and exit code 137.
- **Break scheduling:** create a Pod that requests `memory: 500Gi` and read the FailedScheduling message.
- **Break the image:** `kubectl run typo --image=nginx:9.99` and find the Failed and BackOff events.
- **Watch:** keep `kubectl events --watch` open in another terminal while you do all three.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: hog
spec:
  containers:
    - name: hog
      image: polinux/stress
      command: ["stress"]
      args: ["--vm", "1", "--vm-bytes", "128M", "--vm-hang", "1"]
      resources:
        limits:
          memory: 64Mi
```

*hog.yaml: a Pod that always goes over its memory limit, adapted from the official Kubernetes memory example.*

---

## 12. Key Takeaways

- kubectl describe joins an object's spec, status and recent Events into one readable page from the API server.
- For Pods, read State, Last State, limits, Conditions and Events; OOMKilled with exit code 137 is a memory limit problem.
- Pending Pods have no logs; the FailedScheduling event lists exactly why each node was rejected.
- Events expire after about an hour by default, so describe and save output early in an incident.
- Next up is **kubectl exec**, which lets you run commands inside a running container to check files, environment and network from the inside.
