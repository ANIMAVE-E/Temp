# Why Kubernetes?

*Kubernetes › Kubernetes Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-why-kubernetes

Esha was the only DevOps engineer at an edtech company in Pune that ran mock tests and published board exam results for coaching centres. Twelve services ran on nine EC2 instances with Docker Compose. Most days about 2,000 students were online. On result day in May, 41,000 logged in within ten minutes of the 10 AM announcement.

Scaling meant launching new instances, copying the Compose file, starting containers and adding each machine to the load balancer by hand. It took Esha 50 minutes, and for most of that time the results page showed errors. The rest of the year told a different story: the servers were sized for result day, so average CPU sat at 14% while the AWS bill stayed at ₹6.8 lakh a month. Every Thursday release also meant a 10 minute downtime window at midnight.

The founder asked Esha to write a one page answer to a simple question: why should a 40 person company move to Kubernetes, and is it worth it? This lesson follows that answer, including the part where Kubernetes is the wrong choice.

![Map of this topic. A black header node reads Why Kubernetes and points to six parts. Self healing, no 3 AM restarts. Cost and portability, pack servers and run on any cloud. Scaling on demand, the HPA at work. When not to use it, simpler options first. Releases without downtime, rolling updates and rollback. And interview questions, what they really ask.](../images/kubernetes-why-kubernetes/1796028323265-554665438.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Why Kubernetes, in Short

> 💡 **In one line**
> 
> Teams choose Kubernetes because it turns running many containers into a declared, automated system that heals itself, scales with traffic, releases without downtime and works the same way on every major cloud.

Each of those benefits existed before Kubernetes, but in separate tools glued together with scripts. Kubernetes puts them behind one API with one way of describing applications: YAML manifests that live in Git. That is the real reason it won. It is not the best tool for any single job, it is a good tool for all of them at once, and it is the same everywhere.

| Pain Esha had | What Kubernetes gives | Object or tool involved |
|---|---|---|
| Crashed containers stay down | Automatic restarts and replacement | Deployment, kubelet, probes |
| 50 minutes to scale by hand | Scaling on CPU or custom metrics | HorizontalPodAutoscaler, node autoscaler |
| Midnight downtime for releases | Rolling updates and one command rollback | Deployment strategy, kubectl rollout |
| Servers idle at 14% CPU | Many apps packed onto fewer nodes | Resource requests, scheduler |
| Locked to one way of running on AWS | Same manifests on EKS, AKS, GKE or on premises | Kubernetes API, Helm charts |

---

## 2. Reason 1: Self Healing

On a plain server, a crashed process stays down until someone notices. In Kubernetes, the kubelet on each node restarts failed containers, and controllers replace pods that disappear, even when a whole node dies. Health checks called **probes** make this smarter: a liveness probe restarts a container that is running but stuck, and a readiness probe keeps traffic away from a pod until it can actually serve.

For Esha this meant something very practical. A memory leak in the mock test service used to page someone at 3 AM. On Kubernetes, the container hits its memory limit, gets restarted, and the alert becomes a morning ticket instead of a night call.

> **Note**
> 
> Self healing hides symptoms, it does not fix bugs. If a pod restarts 40 times a day, the restart count in `kubectl get pods` is telling you to go fix the code.

---

## 3. Reason 2: Scaling on Demand

The **HorizontalPodAutoscaler (HPA)** changes the number of pod replicas based on metrics. It needs the Metrics Server installed in the cluster, and every container needs CPU requests, because utilisation is measured as a percentage of the request.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: results-api
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: results-api
  minReplicas: 4
  maxReplicas: 40
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
```

*hpa.yaml: keep average CPU near 70% of requests, with between 4 and 40 pods.*

```bash
kubectl apply -f hpa.yaml
kubectl get hpa results-api
```

*Create the autoscaler and check what it is doing.*

Twenty minutes after results went live, the output on Esha's EKS cluster looked like this; your numbers will differ.

```plaintext
horizontalpodautoscaler.autoscaling/results-api created
NAME          REFERENCE                TARGETS        MINPODS   MAXPODS   REPLICAS   AGE
results-api   Deployment/results-api   cpu: 68%/70%   4         40        26         3d
```

Pods need nodes to run on. When new pods cannot fit, they sit in `Pending`, and a node autoscaler such as the Cluster Autoscaler or Karpenter adds EC2 instances. When traffic drops, both layers shrink back.

![Scaling flow in two rows. Top row: traffic jumps when results go live at 10 AM, in black. Metrics Server sees pod CPU at 95 percent. The HPA controller, in yellow, has a target of 70 percent CPU. Bottom row: the Deployment goes from 4 to 26 replicas. Pending pods, no room on nodes. The node autoscaler, in yellow, adds EC2 nodes. The final black node reads all pods running, CPU back near 70 percent.](../images/kubernetes-why-kubernetes/1796028324165-336969978.png)

*Two layers of scaling: the HPA adds pods, the node autoscaler adds machines for them.*

---

## 4. Reason 3: Releases Without Downtime

A Deployment replaces old pods with new ones gradually. With `maxUnavailable: 0` it never drops below the desired count, and the readiness probe makes sure a new pod gets traffic only once it answers on `/healthz`.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: results-api
spec:
  replicas: 8
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 25%
      maxUnavailable: 0
  selector:
    matchLabels:
      app: results-api
  template:
    metadata:
      labels:
        app: results-api
    spec:
      containers:
        - name: results-api
          image: 123456789012.dkr.ecr.ap-south-1.amazonaws.com/results-api:3.8.0
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 5
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
```

*deployment.yaml: up to 2 extra pods during a rollout (25% of 8) and none taken away early.*

```bash
kubectl set image deployment/results-api results-api=123456789012.dkr.ecr.ap-south-1.amazonaws.com/results-api:3.9.0
kubectl rollout status deployment/results-api
```

*Switch to version 3.9.0 and follow the rollout. In a Git based workflow you change the tag in the YAML instead.*

```plaintext
deployment.apps/results-api image updated
Waiting for deployment "results-api" rollout to finish: 2 out of 8 new replicas have been updated...
Waiting for deployment "results-api" rollout to finish: 6 out of 8 new replicas have been updated...
Waiting for deployment "results-api" rollout to finish: 1 old replicas are pending termination...
deployment "results-api" successfully rolled out
```

If 3.9.0 misbehaves, `kubectl rollout undo deployment/results-api` goes back to the previous version in the same gradual way. Esha's Thursday midnight window simply stopped existing.

---

## 5. Reason 4: Cost and Portability

**Better packing.** On VMs, each service usually gets its own machines, sized for its worst day. Kubernetes looks at the CPU and memory *requests* of every pod and fills nodes like a game of Tetris, so twelve services can share a few nodes. Combined with autoscaling, the cluster is big only when it needs to be.

**Portability.** A Deployment, Service or HPA written for EKS works on AKS, GKE, OpenShift or a cluster in your own data centre, because they all expose the same Kubernetes API. Cloud specific parts remain, such as load balancer annotations and storage classes, but the core of your app does not change.

**Ecosystem.** Because everyone shares the API, tools work everywhere: Helm for packaging, Argo CD and Flux for GitOps, Prometheus for metrics, cert-manager for TLS certificates. Hiring is easier too, since the skill transfers between companies.

There is a cost on the other side of the scale. On Amazon EKS, each cluster's control plane costs $0.10 per hour in standard support, about $73 a month, before any worker nodes. The bigger cost is people: someone must understand networking, upgrades and security in the cluster.

---

## 6. When Kubernetes Is Not the Answer

A good answer to "why Kubernetes" includes "and when not". Interviewers listen for this, and so should founders.

| Option | Good fit | Weak spot |
|---|---|---|
| VMs with scripts | One or two apps, rare changes | Manual scaling, recovery and releases |
| Docker Compose | Local development, a single small server | One machine, no real failover |
| ECS, Cloud Run, Azure Container Apps | Small teams who want containers without running a platform | Tied to one cloud, smaller ecosystem |
| Kubernetes (EKS, AKS, GKE, OpenShift) | Many services, frequent releases, several teams | Learning curve and ongoing platform work |

![Decision flow from top to bottom. First question, in yellow: many services and frequent releases? If no, keep it simple with Compose, Cloud Run or ECS. If yes, second question: need portability or the Kubernetes ecosystem? If no, use managed containers such as ECS Fargate or Azure Container Apps. If yes, third question: can someone own the platform? If no, a grey node suggests hands off Kubernetes such as GKE Autopilot or EKS Auto Mode. If yes, the final black node says use Kubernetes, managed EKS, AKS or GKE.](../images/kubernetes-why-kubernetes/1796028324942-667477898.png)

*A rough way to decide. Most small teams should stop at one of the first two answers.*

---

## 7. Esha's Result Day, Replayed

Esha's company moved to EKS over two months, one service at a time. The next result day went like this.

1. **9:30 AM:** the team raised `minReplicas` on the results API from 4 to 10 in Git, so the warm up happened before the rush.
2. **10:00 AM:** 38,000 students arrived. CPU rose, the HPA asked for more replicas, and Karpenter added six nodes in about two minutes.
3. **10:20 AM:** the results API settled at 26 pods with CPU near the 70% target and response times under 300 ms.
4. **11:40 AM:** a bug fix rolled out with zero downtime while traffic was still high.
5. **2:00 PM:** traffic fell, pods scaled down, and the extra nodes were removed on their own.

> 💡 **What changed**
> 
> Esha did not work faster on result day. Esha mostly watched dashboards. The scaling, healing and release steps that took 50 nervous minutes were now written down once in YAML. The monthly bill also dropped from ₹6.8 lakh to about ₹4.3 lakh because the cluster no longer sat at result day size all year.

---

## 8. Common Myths

**✅ Pros**

- Reality: Kubernetes saves money only when you set requests and autoscaling properly.
- Reality: managed services remove most of the control plane work, not the app work.
- Reality: for one or two simple apps, ECS or Cloud Run is often the better choice.
- Reality: manifests are portable, but load balancers, storage and IAM still differ per cloud.

**❌ Cons**

- Myth: moving to Kubernetes cuts the cloud bill automatically.
- Myth: with EKS or GKE you never think about the cluster again.
- Myth: every company with containers should be on Kubernetes.
- Myth: you can move between clouds with zero changes.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Adopting Kubernetes for a single small app | Months of platform work for little benefit | Start with ECS, Cloud Run or Container Apps |
| Creating an HPA without CPU requests | The HPA shows unknown targets and never scales | Set requests on every container first |
| Rolling updates without a readiness probe | Traffic hits pods that are still starting | Add a readiness probe on a real health endpoint |
| Scaling pods but not nodes | New pods stay Pending during a spike | Run the Cluster Autoscaler or Karpenter |
| Moving everything in one weekend | Many unknowns fail at the same time | Migrate one service at a time |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why would a team adopt Kubernetes? | Self healing, autoscaling, rolling updates, bin packing, one API across clouds |
| When would you not use it? | Small app or team, no platform owner; suggest ECS, Cloud Run or Container Apps |
| How does the HPA decide replicas? | Metrics Server data compared with a target as a percentage of requests |
| How do you release with zero downtime? | RollingUpdate with maxUnavailable 0, readiness probes, rollout undo |
| Does Kubernetes reduce cost? | Only with right sized requests, autoscaling and fewer idle nodes |

#### A weak answer and a strong one

> Kubernetes is used because it is the industry standard and everyone is using it for scaling.

> We moved because we had twelve services, weekly releases and a 20 times traffic spike on result days. Kubernetes gave us self healing, HPA plus Karpenter for scaling, and rolling updates with readiness probes, so release downtime went to zero. For a team with one or two apps I would pick ECS or Cloud Run instead, because the platform work is real.

The strong answer ties each benefit to a real problem and shows judgement by naming when not to use it.

---

## 11. Try This Today

Watch the HPA work on a free local kind cluster in about 30 minutes.

- **Create a cluster:** `kind create cluster --name why`.
- **Install Metrics Server:** apply the official manifest from the kubernetes-sigs/metrics-server GitHub releases, then add the `--kubelet-insecure-tls` argument, which kind needs.
- **Deploy:** `kubectl create deployment web --image=nginx:1.27`, then `kubectl set resources deployment web --requests=cpu=50m`.
- **Autoscale:** `kubectl autoscale deployment web --cpu-percent=50 --min=1 --max=5`, then send load with a busybox pod running `wget` in a loop.
- **Watch:** `kubectl get hpa web --watch` and see replicas climb, then fall a few minutes after you stop the load.

---

## 12. Key Takeaways

- Kubernetes bundles self healing, autoscaling, safe rollouts and bin packing behind one API.
- The HPA scales pods using metrics; a node autoscaler such as Karpenter scales the machines.
- Rolling updates with readiness probes and maxUnavailable 0 remove release downtime.
- The same manifests run on EKS, AKS, GKE and OpenShift, which builds a huge shared ecosystem.
- It costs money and attention; small teams with simple apps are often better off on ECS, Cloud Run or Container Apps.
- Next up is **Problems Kubernetes Solves**, which takes the specific production pains one by one and shows the Kubernetes feature built for each.
