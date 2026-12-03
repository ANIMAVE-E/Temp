# Problems Kubernetes Solves

*Kubernetes › Kubernetes Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-problems-kubernetes-solves

Harsh was an SRE at a parcel delivery company in Gurugram. Around 3,000 delivery riders used the company app every day, and behind it ran about 30 VMs with services placed by hand. On a Tuesday afternoon, the tracking API developed a memory leak. It sat on the same 16 GB VM as the route planner, and as the leak grew past 14 GB, the Linux OOM killer stepped in and killed the wrong process: the route planner.

For 35 minutes riders could not get their routes. While fixing that, Harsh found two more problems. Four services had the old IP address of the payments VM hardcoded, because it had been replaced the week before. And a reporting job had been "running" for six hours while doing nothing at all, so no alert had fired.

At the postmortem the team counted the root causes: wrong service placement, no memory boundaries, hardcoded addresses and a process that looked healthy but was not. Someone said all four were "Kubernetes problems". Harsh wanted to know exactly which Kubernetes feature solved which problem. This lesson is that list.

![Map of this topic. A black header node reads Problems Kubernetes Solves and points to six parts. Finding services, no more hardcoded IPs. Config outside images, ConfigMaps and Secrets. Running but dead, probes catch it. What it does not solve, the honest list. Noisy neighbours, requests and limits. And interview questions, what they really ask.](../images/kubernetes-problems-kubernetes-solves/1796028473284-649841460.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. The Short Version

> 💡 **In one line**
> 
> Kubernetes solves the daily problems of running many services on many servers, such as finding each other, recovering from crashes and hangs, sharing machines safely and keeping config out of images, by turning each one into a declared setting that controllers enforce.

Every problem below was solvable before Kubernetes with enough scripts, cron jobs and wiki pages. What Kubernetes changes is that the solution becomes a few lines of YAML that behave the same in every cluster.

| Problem | Kubernetes feature | Where you set it |
|---|---|---|
| Services cannot find each other when IPs change | Services and cluster DNS | Service object |
| Process is up but hung or not ready | Liveness and readiness probes | Container spec |
| One app eats a whole server's memory | Resource requests and limits | Container spec |
| Someone must pick a server for each app | The scheduler | Automatic, guided by requests |
| A server dies and its apps go with it | Controllers reschedule pods | Deployment replicas |
| Config and passwords baked into images | ConfigMaps and Secrets | Separate objects, mounted or injected |
| Servers drift from what anyone remembers | Declarative desired state | YAML in Git, applied to the API |

---

## 2. Problem: Where Is That Service Now?

Pods get new IP addresses every time they are recreated, so hardcoding pod IPs would be even worse than Harsh's VM IPs. Kubernetes solves this with a **Service**: a stable name and virtual IP in front of every pod that carries a matching label. Cluster DNS, run by **CoreDNS**, turns the name into that IP.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: payments
  namespace: shipping
spec:
  selector:
    app: payments
  ports:
    - port: 80
      targetPort: 8080
```

*payments-svc.yaml: port 80 on the Service forwards to port 8080 on every pod labelled app: payments.*

```bash
kubectl get svc payments -n shipping
kubectl get endpointslices -n shipping -l kubernetes.io/service-name=payments
```

*See the stable ClusterIP, then the actual pod IPs behind it.*

On Harsh's EKS cluster the output looks like this; your IPs will differ.

```plaintext
NAME       TYPE        CLUSTER-IP     EXTERNAL-IP   PORT(S)   AGE
payments   ClusterIP   10.100.42.17   <none>        80/TCP    12d
NAME             ADDRESSTYPE   PORTS   ENDPOINTS                           AGE
payments-7xk2p   IPv4          8080    10.0.12.84,10.0.31.207,10.0.44.19   12d
```

Any pod in the `shipping` namespace can now call `http://payments`, and pods elsewhere use the full name `payments.shipping.svc.cluster.local`. When a payments pod is replaced, the endpoint list updates on its own and nobody edits a config file.

![Request flow in two rows. Top row: the tracking-api pod calls http://payments. CoreDNS, in yellow, answers with 10.100.42.17. The Service ClusterIP is a stable virtual IP. Bottom row: kube-proxy rules, in yellow, pick one ready pod. The request lands on a payments pod at 10.0.31.207 on port 8080, shown in black.](../images/kubernetes-problems-kubernetes-solves/1796028474106-997532539.png)

*The name never changes. DNS gives the Service IP, and node level rules send traffic to a ready pod.*

---

## 3. Problem: The Process That Is Running but Dead

Harsh's reporting job was alive as far as the operating system knew, so nothing restarted it. Kubernetes asks the app itself through **probes**.

```yaml
readinessProbe:
  httpGet:
    path: /ready
    port: 8080
  periodSeconds: 5
livenessProbe:
  httpGet:
    path: /healthz
    port: 8080
  initialDelaySeconds: 20
  periodSeconds: 10
  failureThreshold: 3
```

*Part of a container spec. The full Deployment appears in section 5.*

- **Readiness probe:** if `/ready` fails, the pod is removed from the Service's endpoints. No traffic, but no restart. Good for warm up or a lost database connection.
- **Liveness probe:** if `/healthz` fails 3 times in a row, 10 seconds apart, the kubelet kills and restarts the container. Good for deadlocks and hangs.
- **initialDelaySeconds:** gives the app 20 seconds to start before liveness checks begin, so a slow start is not mistaken for a hang. Very slow apps should use a startup probe instead.

> **Note**
> 
> A liveness probe should check only the app itself. If it also checks the database, a database blip makes every pod restart at once, which turns a small problem into an outage.

---

## 4. Problem: One App Eats the Whole Server

On a shared VM, nothing stops one process from taking all the memory. In Kubernetes each container declares **requests**, what the scheduler reserves for it, and **limits**, the ceiling the kernel enforces through cgroups. This also solves the placement problem: the scheduler only puts a pod on a node with enough unreserved CPU and memory, so nobody picks servers by hand.

| Setting | Used by | What happens when exceeded |
|---|---|---|
| requests.cpu | Scheduler, and CPU sharing under load | Nothing bad; the pod may use spare CPU |
| requests.memory | Scheduler for placement | Pods using more than their request are evicted first when the node runs short |
| limits.cpu | Kernel throttling | The container is slowed down, not killed |
| limits.memory | Kernel OOM killer | The container is killed (OOMKilled) and restarted |

When the tracking API leaked memory on Kubernetes, this is what Harsh saw. The output is from `kubectl get pods` and part of `kubectl describe pod` on EKS; your values will differ.

```bash
kubectl get pods -n shipping -l app=tracking-api
kubectl describe pod tracking-api-5f7b9c8d4d-q2lmx -n shipping
```

```plaintext
NAME                            READY   STATUS    RESTARTS     AGE
tracking-api-5f7b9c8d4d-q2lmx   1/1     Running   1 (3m ago)   145m

    State:          Running
      Started:      Tue, 17 Nov 2026 14:07:51 +0530
    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
    Restart Count:  1
    Limits:
      memory:  512Mi
    Requests:
      cpu:     250m
      memory:  384Mi
```

Exit code 137 means the process received signal 9, SIGKILL, from the kernel. Only the tracking API container died. Everything else on that node kept its memory.

![Memory limit in two rows. Top row: the memory leak grows in tracking-api. It hits its limit, 512Mi in the spec, shown in yellow. The kernel OOM kill hits only this container. Bottom row: the kubelet restarts it, shown in yellow, and RESTARTS goes to 1. Final black node: neighbours untouched, route-planner keeps running.](../images/kubernetes-problems-kubernetes-solves/1796028474789-337207324.png)

*A memory limit turns a server wide outage into one container restart.*

---

## 5. Problem: Config Baked Into Images

Harsh's old images had URLs and passwords inside `.env` files copied in at build time, so changing one value meant a new build. Kubernetes keeps configuration in **ConfigMaps** and sensitive values in **Secrets**, and injects them when the pod starts. One image then runs in dev, staging and production.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: tracking-config
  namespace: shipping
data:
  PAYMENTS_URL: http://payments.shipping.svc.cluster.local
  LOG_LEVEL: info
---
apiVersion: v1
kind: Secret
metadata:
  name: tracking-db
  namespace: shipping
type: Opaque
stringData:
  DB_PASSWORD: change-me
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: tracking-api
  namespace: shipping
spec:
  replicas: 3
  selector:
    matchLabels:
      app: tracking-api
  template:
    metadata:
      labels:
        app: tracking-api
    spec:
      containers:
        - name: tracking-api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/tracking-api:5.2.0
          ports:
            - containerPort: 8080
          envFrom:
            - configMapRef:
                name: tracking-config
            - secretRef:
                name: tracking-db
          readinessProbe:
            httpGet:
              path: /ready
              port: 8080
            periodSeconds: 5
          livenessProbe:
            httpGet:
              path: /healthz
              port: 8080
            initialDelaySeconds: 20
            periodSeconds: 10
            failureThreshold: 3
          resources:
            requests:
              cpu: 250m
              memory: 384Mi
            limits:
              memory: 512Mi
```

*tracking.yaml: config, a secret and the Deployment that uses both, with the probes and limits from earlier sections.*

`envFrom` turns every key into an environment variable. Notice the payments URL uses the Service name, not an IP. In a real setup the password would not live in Git; teams create it from a vault or use a tool like External Secrets Operator.

> **Note**
> 
> Secrets are only base64 encoded by default, not encrypted. Turn on encryption at rest for etcd (EKS supports it with AWS KMS) and restrict who can read Secrets with RBAC.

---

## 6. What Kubernetes Does Not Solve

An honest list matters as much as the feature list, because teams that expect magic end up blaming the platform.

| Problem | Why Kubernetes does not fix it | What does |
|---|---|---|
| Buggy code or memory leaks | It restarts the container, the leak comes back | Profiling, fixes, tests |
| Slow database queries | The database is outside its control loop | Indexes, query tuning |
| Insecure defaults | Pods can talk to all pods and may run as root | Network policies, Pod Security Admission, RBAC |
| Losing data in pods | Container file systems are temporary | Persistent volumes, backups |
| Overspending | Oversized requests waste nodes | Right sizing, autoscaling, cost reports |

---

## 7. Harsh's Tuesday, Replayed

Four months later the same services ran on EKS. A new leak appeared in the tracking API on another Tuesday afternoon.

1. **The leak:** one tracking API pod climbed to its 512Mi limit and was OOMKilled. The kubelet restarted it in seconds.
2. **No collateral damage:** the route planner pods on the same node kept running, so riders kept getting routes.
3. **Traffic stayed safe:** the restarting pod failed readiness for a few seconds and the other two replicas took its requests.
4. **The alert was useful:** a Prometheus alert on container restarts pointed straight at the leaking pod.
5. **The real fix:** the team found the leak in a cache that never expired and shipped version 5.2.1 with a rolling update.

> 💡 **What changed**
> 
> The leak still happened, because Kubernetes does not fix code. What changed was the blast radius. A 35 minute outage for 3,000 riders became one container restart and a ticket the next morning.

---

## 8. Common Myths

**✅ Pros**

- Reality: restarts buy time; the bug still needs a fix in code.
- Reality: limits and probes do nothing until you write them in the spec.
- Reality: Secrets need encryption at rest and RBAC to be truly protected.
- Reality: Kubernetes is open by default; security takes deliberate setup.

**❌ Cons**

- Myth: self healing means bugs no longer matter.
- Myth: Kubernetes protects every app from noisy neighbours automatically.
- Myth: a Kubernetes Secret is encrypted and safe by default.
- Myth: moving to Kubernetes makes the system secure.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No memory limits | One leaking pod can starve a whole node | Set memory requests and limits on every container |
| Liveness probe checks the database | A database blip restarts every pod at once | Check only the app in liveness; use readiness for dependencies |
| Calling pods by IP | Calls break whenever a pod is replaced | Call the Service name |
| Passwords in ConfigMaps | Anyone who can read config sees them | Use Secrets with RBAC and encryption at rest |
| Ignoring the RESTARTS column | A crash loop hides behind Running status | Alert on restart counts and read the last state |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do services find each other? | Service with a label selector, ClusterIP, CoreDNS names, EndpointSlices |
| Liveness vs readiness? | Liveness restarts a stuck container; readiness removes the pod from traffic |
| Requests vs limits? | Requests for scheduling; memory limit kills, CPU limit throttles |
| What does OOMKilled with exit code 137 mean? | The container passed its memory limit and the kernel sent SIGKILL |
| What does Kubernetes not solve? | Bad code, database tuning, security by default, data backups |

#### A weak answer and a strong one

> Kubernetes solves scaling and high availability problems.

> It solves specific operational problems. Services and CoreDNS replace hardcoded IPs. Liveness and readiness probes catch hung or warming up apps. Memory limits contain a leak to one container, which shows up as OOMKilled with exit code 137. ConfigMaps and Secrets keep config out of images. It does not fix bad code or make the cluster secure by default.

The strong answer pairs each problem with the exact feature and adds the limits, which shows real production experience.

---

## 11. Try This Today

Reproduce Harsh's leak safely on a free kind or minikube cluster in about 15 minutes.

- **Create a pod with a small limit:** run the `polinux/stress` image with a 100Mi memory limit, command `stress` and arguments `--vm 1 --vm-bytes 150M --vm-hang 1`, which tries to use more than the limit, as in the official Kubernetes docs example.
- **Watch it fail:** `kubectl get pods --watch` shows OOMKilled and then CrashLoopBackOff as restarts repeat.
- **Read the evidence:** `kubectl describe pod` shows Last State Terminated, Reason OOMKilled, Exit Code 137.
- **Test discovery:** create a Deployment and a Service named `web`, then run `nslookup web.default.svc.cluster.local` from a busybox pod.

---

## 12. Key Takeaways

- Services and CoreDNS give every app a stable name, so nothing depends on pod or server IPs.
- Readiness probes control traffic; liveness probes restart containers that are alive but stuck.
- Requests guide the scheduler; a memory limit contains a leak to one container (OOMKilled, exit 137).
- ConfigMaps and Secrets keep settings out of images, but Secrets need encryption and RBAC.
- Kubernetes shrinks the blast radius of failures; it does not fix bad code or secure itself by default.
- Next up is **Container Orchestration**, which steps back to the general idea behind all these features and how orchestrators make their decisions.
