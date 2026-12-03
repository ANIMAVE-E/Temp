# Pod Creation Flow

*Kubernetes › Kubernetes Internals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-pod-creation-flow

Charvi was a platform engineer at a food delivery company in Hyderabad. Every Friday evening the orders jumped from about 2,000 a minute to 9,000, and the Horizontal Pod Autoscaler added 40 new pods to the `menu-api` Deployment. On paper this was fine. In reality the new pods took close to 4 minutes to become Ready, and for those 4 minutes the old pods were drowning. Customers saw a spinning menu, and the support team counted more than 1,200 abandoned carts in one evening.

The team's first guess was "Kubernetes is slow". Someone suggested buying bigger nodes, which would have added about ₹1.8 lakh a month to the AWS bill. Charvi was not convinced. A pod does not appear by magic; it passes through the API server, etcd, the scheduler, the kubelet, the container runtime and the network plugin. If Charvi could see how long each step took, the slow step would show itself. That is exactly what this lesson teaches.

![Map of this topic. A black header node reads Pod Creation Flow and points to a dashed box with six parts. The API server gate, covering authentication, admission and validation. etcd and watches, how components hear news. The scheduler, which filters, scores and binds. kubelet and runtime, covering the sandbox, network and containers. Reading the timeline with events, conditions and crictl. And interview questions, what they really ask.](../images/kubernetes-pod-creation-flow/1796029318844-158175874.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Pod Creation Flow Is

> 💡 **In one line**
> 
> The pod creation flow is the chain of steps from the moment a Pod object is sent to the API server until its containers are running and Ready on a node, with each Kubernetes component doing one job and handing off through the API server.

No component in Kubernetes calls another component directly to say "please create this pod". Instead, every component **watches** the API server for objects it cares about, does its own small job, and writes the result back. The scheduler only decides where a pod goes. The kubelet only runs pods that are assigned to its node. The container runtime only runs containers when the kubelet asks.

This design is why Kubernetes heals itself: if any piece restarts, it simply reads the current state again and carries on. It is also why debugging feels confusing at first. The work is spread across many components, so you need to know the order.

---

## 2. Who Creates the Pod in the First Place

You rarely create bare pods. In Charvi's cluster the HPA changed `replicas` on the Deployment, and a chain of controllers did the rest.

- **HPA:** updates `spec.replicas` on the Deployment from 10 to 50.
- **Deployment controller:** inside kube-controller-manager, it makes sure the current ReplicaSet wants 50 pods.
- **ReplicaSet controller:** sees 10 pods exist but 50 are wanted, and creates 40 Pod objects through the API server.
- **Everything after that:** is the same flow as a pod you create by hand with `kubectl apply`.

Here is the Deployment Charvi's team used, trimmed to the parts that matter for creation time.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: menu-api
  namespace: default
spec:
  replicas: 3
  selector:
    matchLabels:
      app: menu-api
  template:
    metadata:
      labels:
        app: menu-api
    spec:
      initContainers:
        - name: wait-for-redis
          image: busybox:1.36
          command: ["sh", "-c", "until nc -z redis 6379; do sleep 2; done"]
      containers:
        - name: menu-api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/menu-api:2.4.1
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
          startupProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 2
            failureThreshold: 30
          readinessProbe:
            httpGet:
              path: /ready
              port: 8080
            periodSeconds: 5
```

*Every field here affects a different step: requests feed the scheduler, the image feeds the pull, the init container and probes decide when the pod is Ready.*

---

## 3. Step One: Through the API Server Gate

Every write passes through kube-apiserver, and it goes through the same gates in the same order.

![Top to bottom flow inside the API server. kubectl apply sends the Pod as JSON. Authentication asks who is calling. Authorization checks whether RBAC allows creating pods. Mutating admission, in yellow, adds defaults and injected sidecars. Validation, in yellow, checks the schema and runs validating webhooks. Finally the Pod is stored in etcd, shown in black, existing but with nodeName still empty.](../images/kubernetes-pod-creation-flow/1796029320649-248404836.png)

*A pod is only stored after it passes every gate. A slow webhook here slows every single pod.*

- **Authentication:** a client certificate, bearer token or cloud IAM identity proves who you are.
- **Authorization:** RBAC checks that this user or service account may `create` `pods` in this namespace.
- **Mutating admission:** built in plugins add defaults such as the service account token volume, and webhooks may inject sidecars, for example a service mesh proxy.
- **Validation:** the object is checked against the schema, then validating admission policies and webhooks run, for example a policy that blocks the `latest` tag.
- **Persist:** the Pod is written to etcd. Its phase is `Pending` and `spec.nodeName` is empty.

At this point `kubectl` returns success, but nothing is running yet. The pod is only a record.

---

## 4. Step Two: The Scheduler Picks a Node

kube-scheduler watches for pods with an empty `nodeName`. For each one it runs two phases.

- **Filter:** drop nodes that cannot run the pod: not enough free CPU or memory requests, taints the pod does not tolerate, node selectors or affinity that do not match, ports already in use, volume zone limits.
- **Score:** rank the remaining nodes, for example spreading pods across zones, preferring nodes with balanced resource use or nodes that already have the image.
- **Bind:** write a Binding to the API server, which sets `spec.nodeName` on the pod and marks the `PodScheduled` condition True.

The scheduler never talks to the node. It only writes one field. If no node passes the filter, the pod stays Pending with a `FailedScheduling` event, which is the subject of a later lesson.

---

## 5. Step Three: The kubelet Brings the Pod to Life

![Two rows and a final step. First row, left to right: the scheduler sees a new Pod, filter and score picks the best node, shown in yellow, and binding sets nodeName. An arrow leads to the second row: the kubelet sees its Pod, the sandbox and CNI step creates the pause container and gives the Pod IP, shown in yellow, then pull and start runs init containers and then the app. Finally the Pod is Ready and its status goes to the API server, shown in black.](../images/kubernetes-pod-creation-flow/1796029321441-104345923.png)

*The scheduler only writes nodeName. The kubelet on that node does all the real work.*

The kubelet on every node watches for pods whose `nodeName` is its own name. When one appears, it talks to the container runtime, usually containerd or CRI-O, through the Container Runtime Interface (CRI).

1. **RunPodSandbox:** the runtime creates the pod sandbox, a small pause container that holds the shared network namespace.
2. **CNI ADD:** the runtime calls the CNI plugin, such as the Amazon VPC CNI, Calico or Cilium, which gives the pod its IP address.
3. **Image pull:** for each container, the image is pulled unless it is already present and the pull policy allows reuse.
4. **Init containers:** they run one at a time, and each must exit 0 before the next one starts.
5. **App containers:** the runtime creates and starts them; volumes, secrets and config maps are mounted first.
6. **Probes:** the startup probe runs first; once it passes, readiness decides when the pod joins Service endpoints.
7. **Status:** the kubelet reports conditions and the pod IP back to the API server.

> **Note**
> 
> Only when the `Ready` condition is True does the EndpointSlice controller add the pod IP to its Services. A running container that is not Ready gets no traffic.

---

## 6. Reading the Timeline Yourself

Charvi's breakthrough came from reading the timeline instead of guessing. Start by watching a pod come up.

```bash
kubectl rollout restart deployment/menu-api
kubectl get pods -l app=menu-api -w
```

*`-w` streams every status change as it happens.*

```plaintext
NAME                        READY   STATUS              RESTARTS   AGE
menu-api-7d9f6c8b5-x2kqp    0/1     Pending             0          0s
menu-api-7d9f6c8b5-x2kqp    0/1     Pending             0          0s
menu-api-7d9f6c8b5-x2kqp    0/1     Init:0/1            0          1s
menu-api-7d9f6c8b5-x2kqp    0/1     PodInitializing     0          4s
menu-api-7d9f6c8b5-x2kqp    0/1     Running             0          3m41s
menu-api-7d9f6c8b5-x2kqp    1/1     Running             0          3m58s
```

The pod sat in `PodInitializing` for over three and a half minutes. The events show why. On Charvi's EKS cluster the output looked like this; your node names will differ.

```bash
kubectl describe pod menu-api-7d9f6c8b5-x2kqp | sed -n '/^Events:/,$p'
```

```plaintext
Events:
  Type    Reason     Age    From               Message
  ----    ------     ----   ----               -------
  Normal  Scheduled  3m58s  default-scheduler  Successfully assigned default/menu-api-7d9f6c8b5-x2kqp to ip-10-0-2-41.ap-south-1.compute.internal
  Normal  Pulled     3m57s  kubelet            Container image "busybox:1.36" already present on machine
  Normal  Started    3m55s  kubelet            Started container wait-for-redis
  Normal  Pulling    3m54s  kubelet            Pulling image "123456789012.dkr.ecr.ap-south-1.amazonaws.com/menu-api:2.4.1"
  Normal  Pulled     42s    kubelet            Successfully pulled image "123456789012.dkr.ecr.ap-south-1.amazonaws.com/menu-api:2.4.1" in 3m12s (3m12s including waiting). Image size: 1843201234 bytes.
  Normal  Started    41s    kubelet            Started container menu-api
```

Scheduling took under a second. The image pull took 3 minutes 12 seconds for a 1.8 GB image on a fresh node. For a different view, the pod conditions show when each stage finished.

```bash
kubectl get pod menu-api-7d9f6c8b5-x2kqp -o jsonpath='{range .status.conditions[*]}{.type}{"\t"}{.status}{"\t"}{.lastTransitionTime}{"\n"}{end}'
```

```plaintext
PodReadyToStartContainers	True	2026-11-27T13:30:03Z
Initialized	True	2026-11-27T13:30:06Z
Ready	True	2026-11-27T13:33:58Z
ContainersReady	True	2026-11-27T13:33:58Z
PodScheduled	True	2026-11-27T13:30:02Z
```

#### Looking from the node

If you can reach the node, `crictl` talks to the runtime directly, and the kubelet logs show sandbox and CNI errors that never reach events.

```bash
sudo crictl pods --name menu-api-7d9f6c8b5-x2kqp
sudo crictl images | grep menu-api
sudo journalctl -u kubelet --since "10 min ago" | grep x2kqp | tail -5
```

---

## 7. Which Step Is Slow? A Reference

| Step | Component | Status you see | Common slow or stuck cause |
|---|---|---|---|
| Admission | kube-apiserver and webhooks | kubectl hangs or errors | Slow or down webhook, policy rejects the pod |
| Scheduling | kube-scheduler | Pending, no node | Not enough requests capacity, taints, affinity |
| Sandbox and IP | kubelet, runtime, CNI | ContainerCreating | Subnet out of IPs, CNI plugin errors |
| Volumes | kubelet, CSI driver | ContainerCreating | EBS volume in another zone, attach delay |
| Image pull | kubelet, runtime | ContainerCreating, ErrImagePull | Huge image, registry auth, rate limits |
| Init containers | kubelet | Init:0/1 | Dependency not reachable yet |
| Probes | kubelet | Running but 0/1 | App warms up slowly, probe path wrong |

---

## 8. Charvi's Fix, Done Properly

With the timeline in hand, the fix was cheap and specific. No bigger nodes were needed.

1. **Shrink the image:** a multi stage build on a slim JRE base cut `menu-api` from 1.8 GB to 310 MB.
2. **Keep pinned tags with IfNotPresent:** version tags like `2.4.1` never change, so a node that already has the image skips the pull.
3. **Pre pull on new nodes:** a small DaemonSet pulls the current image as soon as a node joins, before the HPA needs it.
4. **Tune the probes:** a startup probe every 2 seconds instead of one long initial delay let the pod turn Ready as soon as the app was warm.
5. **Measure again:** `kubectl get pods -w` during the next Friday peak.

The next Friday, new pods went from created to Ready in about 35 seconds. Abandoned carts during the scale up dropped to a few dozen, and the ₹1.8 lakh node upgrade was cancelled.

> 💡 **What changed**
> 
> Kubernetes was never slow. One step of the flow, the image pull, ate almost all of the time. Knowing the order of the steps turned a vague complaint into a single number Charvi could fix.

---

## 9. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: the scheduler only writes spec.nodeName; the kubelet on the node starts containers.
- Reality: kubectl returns as soon as the Pod is stored in etcd, long before anything runs.
- Reality: components watch the API server; they never call each other directly.
- Reality: a Running pod gets traffic only after its readiness check passes.

**❌ Cons**

- Myth: the scheduler starts the containers on the chosen node.
- Myth: when kubectl apply succeeds, the pod is already running.
- Myth: the scheduler sends the pod straight to the kubelet over the network.
- Myth: Running status means the pod is serving users.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Shipping 1 GB plus images | Every new node waits minutes on the pull | Use multi stage builds and slim bases |
| Using the latest tag | Pull policy defaults to Always, so every start pulls | Pin version tags or digests |
| Long initialDelaySeconds on readiness | Pod waits even when the app is already up | Use a startup probe with a short period |
| Ignoring events | Teams guess and buy bigger nodes | Read kubectl describe events first |
| Webhooks with no timeout plan | A down webhook blocks every pod creation | Set timeoutSeconds and a sensible failurePolicy |

---

## 10. Interview Questions on This Topic

"What happens when you run kubectl apply on a pod?" is one of the most common Kubernetes interview questions.

| Question | What a strong answer includes |
|---|---|
| Walk me through pod creation | API server gates, etcd, scheduler bind, kubelet, CRI, CNI, probes, Ready |
| What does the scheduler actually change? | Only spec.nodeName through a Binding, after filter and score |
| What is the pause container? | Pod sandbox that holds the shared network namespace |
| Pod stuck in ContainerCreating, where do you look? | describe events, kubelet logs, CNI IPs, volume attach, image pull |
| How do components communicate? | Watches on the API server, only the API server talks to etcd |

#### A weak answer and a strong one

> kubectl sends the pod to Kubernetes, the scheduler puts it on a node and Docker runs it.

> The API server authenticates, authorizes, runs mutating and validating admission and stores the Pod in etcd with no nodeName. The scheduler watches for unscheduled pods, filters and scores nodes and writes a Binding. The kubelet on that node sees it, asks containerd for a sandbox, the CNI plugin gives an IP, images are pulled, init containers run, then app containers, and the pod joins Service endpoints when readiness passes. I once cut pod start time from 4 minutes to 35 seconds after the events showed a 3 minute image pull.

The strong answer names every hop in order and ends with real debugging, which invites follow up questions the candidate can handle.

---

## 11. Try This Today

Watch the whole flow on your laptop in about 20 minutes, for free.

- **Create a cluster:** install kind and run `kind create cluster --name flow`.
- **Watch in one terminal:** `kubectl get events -w`.
- **Create a pod in another:** `kubectl run web --image=nginx:1.27`, then `kubectl get pod web -w`.
- **Read the timeline:** run `kubectl describe pod web` and match each event to a step in this lesson.
- **Break one step:** run `kubectl run broken --image=nginx:no-such-tag` and see where the flow stops.
- **Look from the node:** `docker exec -it flow-control-plane crictl pods` shows the sandboxes the runtime created.

---

## 12. Key Takeaways

- A pod is first a record in etcd; everything after that happens through watches on the API server.
- Admission runs before storage, so a slow webhook slows every pod in the cluster.
- The scheduler filters, scores and binds by setting spec.nodeName, and does nothing else.
- The kubelet creates the sandbox, the CNI plugin gives the IP, then images, init containers, app containers and probes follow.
- Events and pod conditions show exactly which step is slow, so measure before you buy bigger nodes.
- Next up is **Service Discovery Flow**, which follows a Ready pod's IP into EndpointSlices, kube-proxy rules and DNS so other pods can find it.
