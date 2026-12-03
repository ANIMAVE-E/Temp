# Kubernetes Features

*Kubernetes › Kubernetes Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-kubernetes-features

Vanya was a DevOps engineer at an edtech company in Hyderabad that hosted results for coaching institutes and state level mock exams. The team had moved its 14 services to Amazon EKS the year before and felt quite modern about it. In reality they used Kubernetes like Docker on more machines. Database passwords were baked into images. Releases meant deleting a Deployment and creating it again. A reporting script still ran from crontab on a lonely EC2 instance. Scaling meant someone typing `kubectl scale` when Grafana turned red.

On results day for a large mock test, concurrent users jumped from about 2,000 to 45,000 in four minutes at 10 AM. The results API was fixed at 4 pods. By the time someone scaled it to 20, students had stared at errors for 18 minutes, the support inbox had 3,400 angry emails, and two institutes asked for a refund on their ₹2 lakh contracts. In the post mortem, Vanya wrote one uncomfortable line: *every problem we had today is solved by a Kubernetes feature we already pay for and never turned on*.

![Map of this topic. At the top is Kubernetes Features. Below it are six parts: self healing, probes and replacements. Autoscaling, the HorizontalPodAutoscaler. Rolling updates, deploy and roll back. Config and discovery, Services, ConfigMaps and Secrets. Storage, jobs and security, PVCs, CronJobs and RBAC. And interview questions, what they really ask.](../images/kubernetes-kubernetes-features/1796028307943-97403040.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Kubernetes Features Really Means

> 💡 **In one line**
> 
> Kubernetes features are built in capabilities such as self healing, autoscaling, rolling updates, service discovery, configuration, storage, batch jobs and access control, each exposed as an API object you describe in YAML.

The previous topic listed the jobs every orchestrator must do. This topic shows the concrete Kubernetes object behind each job, because in interviews and in production nobody says "self healing" in the abstract. They say *liveness probe*, *HPA*, *maxUnavailable*, *CronJob*.

The important mindset: almost none of these features are on by default in a useful way. Kubernetes cannot guess your health endpoint, your CPU target or your safe rollout speed. You switch each feature on by writing a few lines of YAML.

---

## 2. Self Healing: Restarts, Probes and Replacements

Here is the results API Deployment after Vanya's clean up. We will keep coming back to this one file.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: results-api
  namespace: exams
spec:
  replicas: 4
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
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
          image: registry.example.com/results-api:3.1.4
          ports:
            - containerPort: 8080
          envFrom:
            - configMapRef:
                name: results-config
            - secretRef:
                name: results-db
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
            failureThreshold: 30
            periodSeconds: 2
          readinessProbe:
            httpGet:
              path: /ready
              port: 8080
            periodSeconds: 5
          livenessProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 10
            failureThreshold: 3
```

*results-api.yaml: replicas, rollout strategy, config, resources and three probes in one Deployment.*

Self healing works at three levels:

- **Container restarts:** the kubelet restarts a crashed container on the same node, with a growing back off delay if it keeps crashing.
- **Probes:** `startupProbe` gives a slow starting app up to 60 seconds here (30 tries every 2 seconds). `readinessProbe` removes a pod from the Service while it cannot serve. `livenessProbe` restarts a container that is alive but stuck.
- **Pod replacement:** if a pod or its whole node disappears, the ReplicaSet creates a new pod and the scheduler places it on a healthy node.

When the liveness probe fails, `kubectl describe pod` shows events like these. The output is from an EKS 1.33 cluster; your timings will differ.

```plaintext
Events:
  Type     Reason     Age                From     Message
  ----     ------     ----               ----     -------
  Warning  Unhealthy  32s (x3 over 52s)  kubelet  Liveness probe failed: HTTP probe failed with statuscode: 500
  Normal   Killing    32s                kubelet  Container results-api failed liveness probe, will be restarted
  Normal   Pulled     31s                kubelet  Container image "registry.example.com/results-api:3.1.4" already present on machine
  Normal   Started    31s                kubelet  Started container results-api
```

---

## 3. Automatic Scaling with the HorizontalPodAutoscaler

The HorizontalPodAutoscaler, or HPA, changes the replica count of a Deployment based on metrics. It needs metrics-server (or another metrics API) installed in the cluster, and it needs CPU requests on the pods, because utilisation is measured against the request.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: results-api
  namespace: exams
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
          averageUtilization: 60
```

*hpa.yaml: keep average CPU near 60% of the request, with 4 to 40 pods.*

The HPA uses a simple formula: `desired = ceil(current replicas x current usage / target)`. With 4 pods at 85% CPU and a 60% target, that is ceil(4 x 85 / 60) = 6 pods.

```bash
kubectl get hpa results-api -n exams
```

```plaintext
NAME          REFERENCE                TARGETS        MINPODS   MAXPODS   REPLICAS   AGE
results-api   Deployment/results-api   cpu: 85%/60%   4         40        6          12d
```

The HPA adds pods. If the nodes are full, those pods stay *Pending* until a node autoscaler adds machines. On EKS that is usually Karpenter or the Cluster Autoscaler. On GKE and AKS the cluster autoscaler is a built in option you switch on.

---

## 4. Rolling Updates and Rollbacks

Vanya's old release process deleted the Deployment and created it again, which meant every release had about 4 minutes with zero pods. The `strategy` block above fixes that. `maxSurge: 1` allows one extra pod during a rollout, and `maxUnavailable: 0` means the count of ready pods never drops below 4.

![Rolling update from top to bottom: the old ReplicaSet has 4 pods on version 3.1.4. kubectl set image creates a new ReplicaSet. One pod on version 3.2.0 starts, because maxSurge 1 allows a fifth pod. Its readiness probe passes and the pod joins the Service, highlighted in yellow. One version 3.1.4 pod is removed, bringing the count back to 4 serving pods. A dashed arrow labelled repeat until done loops back to starting the next new pod. Finally the rollout is complete with 4 of 4 pods on version 3.2.0, shown in black.](../images/kubernetes-kubernetes-features/1796028309030-343251958.png)

*A rolling update swaps pods one at a time and only moves on when the new pod is ready.*

```bash
kubectl set image deployment/results-api results-api=registry.example.com/results-api:3.2.0 -n exams
kubectl rollout status deployment/results-api -n exams
```

```plaintext
deployment.apps/results-api image updated
Waiting for deployment "results-api" rollout to finish: 1 out of 4 new replicas have been updated...
Waiting for deployment "results-api" rollout to finish: 2 out of 4 new replicas have been updated...
Waiting for deployment "results-api" rollout to finish: 3 out of 4 new replicas have been updated...
Waiting for deployment "results-api" rollout to finish: 1 old replicas are pending termination...
deployment "results-api" successfully rolled out
```

If version 3.2.0 turns out to be bad, one command goes back to the previous ReplicaSet, which Kubernetes kept around for exactly this reason.

```bash
kubectl rollout undo deployment/results-api -n exams
```

```plaintext
deployment.apps/results-api rolled back
```

> 💡 **Why readiness matters for rollouts**
> 
> A rolling update trusts the readiness probe. If there is no readiness probe, a pod counts as ready the moment its container starts, even if the app needs 40 seconds to warm up. The rollout then removes old pods too early and users see errors during a perfectly normal release.

---

## 5. Service Discovery and Configuration

Pods get new IP addresses every time they are recreated, so nothing should ever point at a pod IP. A **Service** gives a stable virtual IP and a DNS name, and CoreDNS inside the cluster answers lookups for it. Settings live outside the image in a **ConfigMap**, and sensitive values in a **Secret**.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: results-config
  namespace: exams
data:
  RESULTS_CACHE_TTL: "300"
  LOG_LEVEL: info
---
apiVersion: v1
kind: Service
metadata:
  name: results-api
  namespace: exams
spec:
  selector:
    app: results-api
  ports:
    - port: 80
      targetPort: 8080
```

*config.yaml: plain settings in a ConfigMap, and a Service that routes port 80 to the pods on 8080.*

```bash
kubectl create secret generic results-db -n exams --from-literal=DB_PASSWORD='use-a-real-one'
kubectl run dnstest -n exams --image=busybox:1.36 --rm -it --restart=Never -- nslookup results-api
```

*Create the Secret without writing the password into a file, then check that the Service name resolves.*

On a kind cluster the output looks like this; the IP addresses on your cluster will differ.

```plaintext
secret/results-db created
Server:		10.96.0.10
Address:	10.96.0.10:53

Name:	results-api.exams.svc.cluster.local
Address: 10.96.142.37

pod "dnstest" deleted
```

> **Note**
> 
> A Kubernetes Secret is only base64 encoded by default, not encrypted. Turn on encryption at rest (EKS supports KMS envelope encryption) and restrict who can read Secrets with RBAC, or pull secrets from AWS Secrets Manager or HashiCorp Vault.

---

## 6. Storage, Batch Jobs, Security and Extensibility

Vanya's nightly report script moved from a lonely VM into the cluster as a CronJob. Note the `timeZone` field, which is stable in current Kubernetes versions, so 1:30 AM really means India time.

```yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: nightly-report
  namespace: exams
spec:
  schedule: "30 1 * * *"
  timeZone: "Asia/Kolkata"
  concurrencyPolicy: Forbid
  jobTemplate:
    spec:
      backoffLimit: 2
      template:
        spec:
          restartPolicy: OnFailure
          containers:
            - name: report
              image: registry.example.com/report-job:1.4.0
              args: ["--date", "yesterday"]
```

*cron.yaml: run the report every night at 1:30 AM IST, never two at once, retry twice.*

Here is the full feature list with the object behind each one, and what it replaced at Vanya's company.

| Feature | Kubernetes objects | What it replaced |
|---|---|---|
| Self healing | Probes, ReplicaSet | Someone watching Grafana |
| Autoscaling | HPA, plus Karpenter or Cluster Autoscaler | Manual kubectl scale |
| Rolling updates | Deployment strategy, rollout undo | Delete and recreate |
| Service discovery | Service, CoreDNS | IP addresses in env files |
| Configuration | ConfigMap, Secret | Passwords baked into images |
| Storage | PersistentVolumeClaim, StorageClass | EBS volumes attached by hand |
| Batch work | Job, CronJob | crontab on a single VM |
| Access control | RBAC Roles and RoleBindings | Everyone using cluster-admin |
| Network rules | NetworkPolicy | Every pod can reach every pod |
| Extensibility | CustomResourceDefinitions, operators | Custom scripts around the cluster |

---

## 7. Vanya's Results Day, Replayed Properly

The next big results day came two months later, with about 52,000 students online at 10 AM. This time the chain below ran on its own.

![Autoscaling on results day, in two rows. First row: results go live and CPU climbs to 85 percent. metrics-server reports pod CPU. The HPA asks for more replicas, highlighted in yellow. Second row: new pods are Pending because there is no room on the nodes. Karpenter adds EC2 nodes, highlighted in yellow. The pods become ready and the Service sends traffic to them, shown in black.](../images/kubernetes-kubernetes-features/1796028310271-937965005.png)

*Pod autoscaling and node autoscaling work as a pair.*

1. **9:45 AM:** a CronJob warmed the results cache, and the HPA held 4 pods at its minimum.
2. **10:00 AM:** CPU rose past the 60% target, and the HPA scaled results-api step by step up to 31 pods.
3. **10:02 AM:** pods that did not fit went Pending, and Karpenter launched 5 new EC2 nodes within about 90 seconds.
4. **10:20 AM:** a bug fix shipped as a rolling update with zero dropped requests, and readiness probes kept unready pods out of the Service.
5. **1:00 PM:** traffic fell, the HPA scaled back down, and Karpenter removed the extra nodes so the bill went back to normal.

The p95 latency stayed under 300 ms all morning. Error minutes: zero. Support emails about results: 11, all about wrong roll numbers.

---

## 8. Common Myths

**✅ Pros**

- Reality: most features need YAML from you, such as probes, requests and an HPA.
- Reality: the HPA scales pods; a node autoscaler such as Karpenter scales machines.
- Reality: Secrets are base64 encoded; you must add encryption and RBAC.
- Reality: rolling updates are only safe with a readiness probe that reflects real health.

**❌ Cons**

- Myth: moving to Kubernetes gives you autoscaling and self healing for free.
- Myth: the HPA adds new servers when traffic grows.
- Myth: a Kubernetes Secret is encrypted and safe by default.
- Myth: every Deployment update is zero downtime automatically.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| HPA without CPU requests | The HPA cannot compute utilisation and shows unknown targets | Set CPU requests on every container the HPA watches |
| Liveness probe checks the database | A slow database restarts every pod at once | Keep liveness to the process itself; put dependencies in readiness |
| Using the latest image tag | Rollouts and rollbacks are unpredictable | Use fixed version tags or image digests |
| Committing Secret YAML to Git | Passwords leak to everyone with repo access | Use kubectl create secret, Sealed Secrets or an external secret store |
| Setting maxReplicas too low | The HPA hits the ceiling during a spike | Load test and set maxReplicas with headroom |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to see whether you have actually run workloads or only read the Kubernetes home page.

| Question | What a strong answer includes |
|---|---|
| Liveness vs readiness vs startup probe? | Restart vs remove from traffic vs protect slow starts, with a real example |
| How does the HPA decide the replica count? | Metrics from metrics-server, the ratio formula, min and max, needs requests |
| How do you get zero downtime releases? | RollingUpdate with maxUnavailable 0, readiness probes, rollout undo |
| Are Kubernetes Secrets secure? | Base64 only by default, encryption at rest, RBAC, external secret stores |
| HPA vs Cluster Autoscaler? | One scales pods, the other adds or removes nodes when pods are Pending |

#### A weak answer and a strong one

> Kubernetes has many features like autoscaling, self healing and load balancing, which is why everyone uses it.

> The features I lean on most are probes for self healing, the HPA for scaling pods on CPU or custom metrics, Karpenter for nodes, and RollingUpdate with maxUnavailable 0 so releases never drop below capacity. Config goes in ConfigMaps and Secrets, with encryption at rest because Secrets are only base64 by default. On a results day last year that setup scaled us from 4 to 31 pods with zero error minutes.

The strong answer names real objects, shows that the candidate knows the sharp edges, and finishes with a measurable result.

---

## 11. Try This Today

Use minikube on your laptop, free, in about 30 minutes.

1. Start a cluster and enable metrics: `minikube start` then `minikube addons enable metrics-server`.
2. Create an app: `kubectl create deployment web --image=nginx:1.27 --replicas=2`, then `kubectl set resources deployment web --requests=cpu=50m` and `kubectl expose deployment web --port=80`.
3. Apply the HPA below, then generate load with `kubectl run load --image=busybox:1.36 --restart=Never -- /bin/sh -c "while true; do wget -q -O- http://web; done"`.
4. Watch `kubectl get hpa web -w` until replicas rise, then delete the load pod and watch them fall after a few minutes.
5. Roll out a new version with `kubectl set image deployment/web nginx=nginx:1.28`, watch `kubectl rollout status deployment/web`, then run `kubectl rollout undo deployment/web`.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: web
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: web
  minReplicas: 2
  maxReplicas: 6
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 50
```

*hpa-web.yaml: apply it with kubectl apply -f hpa-web.yaml.*

---

## 12. Key Takeaways

- Every Kubernetes feature is an API object you describe in YAML, and most need you to switch them on.
- Probes plus ReplicaSets give self healing; readiness also decides who gets traffic.
- The HPA scales pods using requests and metrics; a node autoscaler like Karpenter adds machines.
- RollingUpdate with maxUnavailable 0 and good readiness probes makes releases safe, and rollout undo is one command.
- Services, ConfigMaps, Secrets, CronJobs, PVCs, RBAC and NetworkPolicies cover discovery, config, batch, storage and security.
- Next up is **Kubernetes Architecture Overview**, which opens the cluster and shows the control plane and node components that make all these features work.
