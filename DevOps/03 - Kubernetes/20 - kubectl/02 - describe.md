# describe

*Kubernetes › kubectl*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-describe

Harsh worked as a platform engineer at an insurance tech company in Gurugram. On a Friday evening the team shipped a brand new service, `claims-api`, for a hospital partner who planned to start sending claims at 8 PM. About 1,200 cashless claims were already queued on the partner side. At 7:05 PM the deployment went out with 3 replicas, and all 3 pods sat in *Pending*.

For the next 50 minutes Harsh did what many people do under pressure. `kubectl get pods` said Pending. Harsh deleted the pods, they came back Pending. Harsh restarted the deployment, still Pending. A senior engineer joined the call, ran one command, and read a single line out loud: *0/4 nodes are available: 4 Insufficient memory.* Someone had copied a 6Gi memory request from a load test config. The answer had been sitting in the cluster the whole time. Harsh just had not asked for it with `kubectl describe`.

![Map of this topic. At the top is kubectl describe in a black box. Below it, inside a dashed frame, are six parts. What it gathers, the object plus related events, in yellow. Reading a pod, state, limits and conditions. The Events section, the reason behind a status, in yellow. Nodes and Services, capacity and endpoints. describe versus get, humans versus scripts. And interview questions, what they really ask, in grey.](../images/kubernetes-describe/1796029375874-374998990.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What kubectl describe Does

> 💡 **In one line**
> 
> `kubectl describe` prints a detailed, human readable report about one or more objects, combining the object's own fields with related information such as recent events, so you can see not just what state something is in but why.

`kubectl get` tells you *what*: a pod is Pending, a deployment is 0/3. `kubectl describe` tells you *why*: the scheduler could not find a node with enough memory, the readiness probe is getting 503, the image tag does not exist. It is read only and safe on production, like get.

```bash
kubectl describe pod claims-api-7c9d5b6f4-8hx2m -n claims
kubectl describe pods -n claims -l app=claims-api
kubectl describe pods claims-api -n claims
kubectl describe node ip-10-0-31-77.ap-south-1.compute.internal
```

*The third line uses a name prefix: describe matches every pod whose name starts with claims-api. Without a name at all it describes every object of that kind in the namespace.*

---

## 2. How describe Builds Its Report

Unlike get, describe usually makes more than one API call. For a pod, it fetches the pod itself and then lists the events whose `involvedObject` points at that pod. For a deployment it also looks up the ReplicaSets it owns. For a node it lists the pods running there so it can add up their requests and limits. The describe printer then merges everything into fixed sections.

![How kubectl describe pod builds its report. At the top, kubectl describe pod for one claims-api pod. It makes two calls: GET the pod for its spec and status, and LIST its events matched by involvedObject, in yellow. Both feed the describe printer, which merges them into sections. The final readable report, in black, shows details first and the Events table last.](../images/kubernetes-describe/1796029377349-610921852.png)

*describe joins the object with its related events, which is why it can explain a status that get only names.*

Events are separate objects stored for a limited time. By default the API server keeps them for one hour (the `--event-ttl` flag on kube-apiserver), and managed services may differ. So if a pod failed yesterday, describe may show `Events: <none>` even though something clearly went wrong. That is why you describe early in an incident, not the next morning.

---

## 3. Reading a Pod Description

Here is the pod from Harsh's incident, trimmed to the useful parts. This came from an EKS cluster with four m6i.large nodes; your names, IDs and numbers will differ.

```bash
kubectl describe pod claims-api-7c9d5b6f4-8hx2m -n claims
```

```plaintext
Name:             claims-api-7c9d5b6f4-8hx2m
Namespace:        claims
Priority:         0
Service Account:  default
Node:             <none>
Labels:           app=claims-api
                  pod-template-hash=7c9d5b6f4
Status:           Pending
IP:
IPs:              <none>
Controlled By:    ReplicaSet/claims-api-7c9d5b6f4
Containers:
  claims-api:
    Image:      123456789012.dkr.ecr.ap-south-1.amazonaws.com/claims-api:2.14.0
    Port:       8080/TCP
    Host Port:  0/TCP
    Limits:
      memory:  8Gi
    Requests:
      cpu:        500m
      memory:     6Gi
    Environment:  <none>
Conditions:
  Type           Status
  PodScheduled   False
QoS Class:       Burstable
Events:
  Type     Reason            Age                  From               Message
  ----     ------            ----                 ----               -------
  Warning  FailedScheduling  3m12s (x4 over 18m)  default-scheduler  0/4 nodes are available: 4 Insufficient memory. preemption: 0/4 nodes are available: 4 No preemption victims found for incoming pod.
```

Read it top to bottom, then jump to the end.

- **Node: <none>:** the pod was never placed on a node, so this is a scheduling problem, not an app problem.
- **Controlled By:** tells you which ReplicaSet owns the pod, so you know the fix belongs in the deployment, not the pod.
- **Containers:** shows the exact image, ports, requests and limits that were applied, plus State, Last State and Restart Count once the container has started.
- **Conditions:** PodScheduled, Initialized, ContainersReady and Ready show how far the pod got.
- **Events:** the most important part. Read the last rows first; `(x4 over 18m)` means the same event repeated four times in 18 minutes.

---

## 4. The Events Section

Most debugging with describe comes down to reading the Reason and Message columns correctly. These are the ones you will see again and again.

| Reason | From | What it usually means |
|---|---|---|
| FailedScheduling | default-scheduler | No node fits: not enough CPU or memory, taints, node selectors or affinity |
| Failed with ErrImagePull | kubelet | Wrong image name or tag, or no permission to pull from the registry |
| BackOff | kubelet | Image pull or container restart is being retried with growing delays |
| Unhealthy | kubelet | A liveness, readiness or startup probe is failing |
| FailedMount | kubelet | A volume, Secret or ConfigMap could not be mounted |
| Killing | kubelet | The container is being stopped, often after a failed liveness probe |

If you only want events, the dedicated command gives a cleaner view and can follow new ones as they arrive.

```bash
kubectl events -n claims --for pod/claims-api-7c9d5b6f4-8hx2m
kubectl events -n claims --types=Warning --watch
```

> **Note**
> 
> OOMKilled does not usually appear as an event. Look for it under the container's `Last State: Terminated` with `Reason: OOMKilled` in the describe output, together with a rising Restart Count.

---

## 5. Describing Nodes, Services and Deployments

#### Nodes

Once the pod said Insufficient memory, the next question was how full the nodes were. `kubectl describe node` shows Conditions (MemoryPressure, DiskPressure, PIDPressure, Ready), Capacity, Allocatable, the list of non terminated pods and a summary of what they have reserved.

```bash
kubectl describe node ip-10-0-31-77.ap-south-1.compute.internal | grep -A 8 'Allocated resources'
```

```plaintext
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests      Limits
  --------           --------      ------
  cpu                1250m (64%)   2 (103%)
  memory             3172Mi (44%)  5Gi (72%)
  ephemeral-storage  0 (0%)        0 (0%)
  hugepages-1Gi      0 (0%)        0 (0%)
  hugepages-2Mi      0 (0%)        0 (0%)
```

This node has about 7Gi allocatable and 3172Mi already requested, so roughly 4Gi is free for new requests. A pod asking for 6Gi can never fit, no matter how many times you delete it. The scheduler works on requests, not on live usage.

#### Services

For a Service, the line that matters most is `Endpoints`. If it says `<none>`, the selector matches no ready pods.

```bash
kubectl describe svc claims-api -n claims
```

```plaintext
Name:              claims-api
Namespace:         claims
Selector:          app=claims
Type:              ClusterIP
IP:                172.20.88.14
Port:              http  80/TCP
TargetPort:        8080/TCP
Endpoints:         <none>
Session Affinity:  None
Events:            <none>
```

Here the selector says `app=claims` but the pods are labelled `app=claims-api`, so traffic has nowhere to go.

#### Deployments

`kubectl describe deploy` shows the Replicas line (desired, updated, total, available, unavailable), the rollout strategy, conditions such as `Available` and `Progressing`, the old and new ReplicaSets, and ScalingReplicaSet events from the deployment controller.

---

## 6. describe Compared With get -o yaml

|  | kubectl describe | kubectl get -o yaml |
|---|---|---|
| Made for | Humans reading during debugging | Exact data, scripts and tools |
| Includes events | Yes, recent related events | No, events are separate objects |
| Extra context | Yes, such as node allocation totals | No, only the stored object |
| Output stability | Can change between kubectl versions | Follows the API schema |
| Good for grep and jsonpath | No, do not parse it in scripts | Yes |
| Typical use | Why is this Pending or failing? | What exactly is in spec and status? |

A good habit: use describe to understand, and get with `-o jsonpath` or `-o yaml` to automate or to check one exact field.

---

## 7. Harsh's Incident, Replayed Properly

Two months later a different service got stuck the same way. This time Harsh followed a fixed path and had pods running in 6 minutes.

![A debugging path with kubectl describe. At the top, kubectl get says Pending, 0/1 or BackOff. That leads to kubectl describe pod, read the Events from the bottom, in yellow. From there three branches: FailedScheduling, so describe the node and fix requests. Unhealthy, so check the probe path and port. ErrImagePull, so check the tag and the pull secret. All three branches lead to the final box in black: fix, then watch with kubectl get pods -w.](../images/kubernetes-describe/1796029378333-921416778.png)

*get names the symptom, describe gives the reason, and the reason decides the fix.*

1. **Spot the symptom:** `kubectl get pods -n claims` shows three pods in Pending.
2. **Ask why:** `kubectl describe pod` on one of them and read the last event: FailedScheduling, Insufficient memory.
3. **Check capacity:** `kubectl describe node` on two nodes shows about 4Gi of memory free for new requests on each.
4. **Compare with the request:** the Containers section shows a 6Gi memory request, far above what the service needs.
5. **Fix the source:** correct the requests in the manifest in git and apply it through the normal pipeline.
6. **Confirm:** `kubectl get pods -n claims -w` until all three show 1/1 Running, then describe one to see Scheduled and Started events.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  namespace: claims
spec:
  replicas: 3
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
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/claims-api:2.14.0
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
            limits:
              memory: 1536Mi
```

*The corrected deployment: requests based on real usage from load tests, with a memory limit above the request.*

> 💡 **What changed**
> 
> Harsh stopped treating the pod as the problem and started asking the cluster for its reasons. Deleting a Pending pod changes nothing because the scheduler will reach the same answer. describe shows that answer in plain English.

---

## 8. Common Myths

**✅ Pros**

- Reality: describe is read only and safe to run on production.
- Reality: events expire, by default after about an hour, so describe early.
- Reality: describe output is for people; scripts should use get with jsonpath.
- Reality: the scheduler decides on requests, so a quiet node can still be full.

**❌ Cons**

- Myth: describe changes or refreshes the object it looks at.
- Myth: describe will always show what went wrong, even days later.
- Myth: describe output is a stable format you can parse with awk.
- Myth: a node with low CPU and memory usage always has room for new pods.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting Pending pods again and again | The scheduler reaches the same result each time | Describe the pod and read FailedScheduling |
| Reading only the top of the output | The Events table at the bottom is missed | Jump to Events first, then read upward |
| Describing the deployment for a pod error | Pod level events like probe failures are not there | Describe the failing pod itself |
| Running describe the next day | Events have expired and show none | Describe during the incident, save the output |
| Parsing describe in scripts | Scripts break when kubectl changes the layout | Use get -o jsonpath or -o json |
| Forgetting -n | Error from server (NotFound) | Pass the namespace every time |

---

## 10. Interview Questions on This Topic

describe shows up in nearly every Kubernetes troubleshooting question, often as "what would you run first?"

| Question | What a strong answer includes |
|---|---|
| Difference between get and describe? | get shows state and fields; describe adds related events and context for humans |
| A pod is Pending. What do you do? | describe pod, read FailedScheduling, check requests, taints, selectors, describe node |
| Service returns nothing. How do you check? | describe svc, look at Selector and Endpoints, compare with pod labels |
| Why might describe show no events? | Events expire, by default after about an hour |
| Where do you see OOMKilled? | Last State Terminated with Reason OOMKilled and the restart count |

#### A weak answer and a strong one

> I use kubectl describe to see more details about the pod when something is wrong.

> get tells me the symptom, describe tells me the reason. For a Pending pod I describe it and read the Events from the bottom. If it says Insufficient memory, I compare the pod's requests with Allocated resources from describe node. Events expire after about an hour by default, so I describe early and save the output. For scripts I switch to get with jsonpath because describe's layout is not stable.

The strong answer gives a concrete path, names the exact sections it reads and shows awareness of the limits of the tool.

---

## 11. Try This Today

Break things on purpose on a free local cluster and read the reasons with describe. It takes about 30 minutes.

- **Create a cluster:** install kind and run `kind create cluster --name lab`, or use `minikube start`.
- **Break scheduling:** create a deployment, then raise its memory request far above your machine, for example with `kubectl set resources deployment web --requests=memory=64Gi`. Describe the new Pending pod.
- **Break the image:** `kubectl create deployment bad --image=nginx:does-not-exist` and read the ErrImagePull and BackOff events.
- **Break a Service:** expose web with a wrong selector, describe the Service and find `Endpoints: <none>`.
- **Compare:** run `kubectl get pod NAME -o yaml` on the same pod and note what describe added.

---

## 12. Key Takeaways

- get shows what state an object is in; describe explains why.
- describe combines the object with related events and context such as node allocation totals.
- Read the Events table first, and remember events expire after about an hour by default.
- For Pending pods, compare requests with Allocated resources from describe node.
- Use describe to understand and get -o jsonpath to automate.
- Next up is **apply**, which shows how to change the cluster safely from files so fixes like Harsh's live in git and not in a terminal history.
