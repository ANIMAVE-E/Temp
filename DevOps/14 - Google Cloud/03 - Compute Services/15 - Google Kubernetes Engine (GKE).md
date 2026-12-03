# Google Kubernetes Engine (GKE)

*Google Cloud › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-google-kubernetes-engine-gke

Aadhya was the only platform engineer at a quick commerce grocery startup in Pune. Eleven microservices, from cart to delivery tracking, ran in Docker Compose across six Compute Engine VMs. A deploy meant SSH into each VM, pull the new image and restart the stack. It took about 40 minutes, and nobody wanted to do it after 8 PM.

One Saturday evening a VM died during a host problem. The orders service lived only on that VM, so for 52 minutes the app showed a spinning wheel at checkout. Around 1,900 orders were lost before anyone noticed. On Monday the CTO asked a simple question: why does one dead machine take down checkout? The VMs also cost about ₹57,000 a month while running at 18% average CPU. Aadhya had used Kubernetes on a laptop before. Now it was time to run it properly on **Google Kubernetes Engine**.

![Map of this topic. At the top is Google Kubernetes Engine (GKE). Below it are six parts: what GKE is, managed Kubernetes on Google Cloud. Who runs what, the control plane and the nodes. Autopilot or Standard, picking your mode. Deploy an app with a Deployment, a Service and an HPA. Upgrades and identity, covering release channels and Workload Identity. And interview questions, what they really ask.](../images/gcp-google-kubernetes-engine-gke/1796034357684-150129914.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What GKE Actually Is

> 💡 **In one line**
> 
> GKE is Google Cloud's managed Kubernetes service: Google runs and upgrades the Kubernetes control plane for you, and your containers run as pods on nodes that are Compute Engine VMs, managed either by you (Standard mode) or by Google (Autopilot mode).

Kubernetes is the open source system that keeps containers running. You describe what you want, such as three copies of the orders service with 1 GiB of memory each, and Kubernetes keeps reality matching that description. If a pod crashes, it starts a new one. If a node dies, it moves the pods elsewhere. That is exactly what Aadhya's Docker Compose setup could not do.

Running Kubernetes yourself is hard. You have to run etcd, the API server and the scheduler, back them up, patch them and upgrade them every few months. GKE takes that work away.

---

## 2. Who Manages What: Control Plane and Nodes

Every GKE cluster has two halves, and knowing which half belongs to whom answers most "who fixes this?" questions.

![Architecture of a GKE cluster in two rows. First row: kubectl and gcloud on your laptop or in CI talk to the control plane, shown in black, which holds the API server and etcd. Second row: three nodes in yellow, one each in zone a, zone b and zone c. Each node runs the kubelet and your pods. The control plane manages all three nodes.](../images/gcp-google-kubernetes-engine-gke/1796034358965-560591244.png)

*Google runs the control plane. Your workloads run as pods on nodes spread across zones.*

- **Control plane:** the API server, scheduler, controller manager and etcd. Google runs it in a Google managed project, patches it and keeps it available. You never SSH into it.
- **Nodes:** Compute Engine VMs that run the kubelet, the containerd runtime and your pods. In Standard mode you choose machine types and manage node pools. In Autopilot mode Google creates and sizes them for you.
- **Regional cluster:** the control plane and nodes are spread across three zones of a region such as `asia-south1` (Mumbai). One zone failing does not take down the cluster. Autopilot clusters are always regional.
- **Zonal cluster:** a single control plane in one zone. Cheaper to experiment with, but the API is unavailable during control plane upgrades or a zone outage.

GKE charges a cluster management fee of $0.10 per cluster per hour in both modes. The GKE free tier gives each billing account a monthly credit that covers the fee for one zonal or Autopilot cluster. The bigger cost is always the compute your workloads use.

---

## 3. Autopilot or Standard

This is the first decision when you create a cluster, and Google now recommends Autopilot unless you have a clear reason for Standard.

|  | Autopilot | Standard |
|---|---|---|
| Who manages nodes | Google creates, sizes, patches and repairs them | You create node pools and pick machine types |
| How you pay | Mostly for the CPU, memory and storage your pods request | For every node VM, whether pods use it or not |
| Location | Always regional | Zonal or regional |
| SSH into nodes | Not allowed | Allowed |
| Privileged pods and host access | Blocked by default security rules | Allowed if you choose |
| Best for | Most web apps and APIs, small platform teams | Custom kernels, special drivers, tight bin packing control |

Aadhya was one engineer looking after eleven services. Managing node pools, OS patches and node sizing was the work to get rid of, so Autopilot was the easy pick. Because Autopilot bills on pod requests, the 18% idle CPU on the old VMs would stop costing money.

> **Note**
> 
> In Autopilot, the resource requests in your YAML are your bill. If you leave them out, GKE applies default requests that may be larger than you need. Always set CPU and memory requests explicitly.

---

## 4. Creating a Cluster and Connecting to It

You can create clusters from the console, Terraform or the `gcloud` CLI. The CLI shows exactly what is happening. These commands work in Cloud Shell, which already has gcloud and kubectl installed.

```bash
gcloud services enable container.googleapis.com
gcloud container clusters create-auto shop-cluster \
  --region=asia-south1 \
  --release-channel=regular
```

*`create-auto` makes an Autopilot cluster. For Standard mode the command is `gcloud container clusters create` with flags like `--num-nodes` and `--machine-type`.*

Creation takes several minutes. The output below is trimmed; your project ID and region will differ.

```plaintext
Creating cluster shop-cluster in asia-south1... Cluster is being health-checked (Kubernetes Control Plane is healthy)...done.
Created [https://container.googleapis.com/v1/projects/kiranakart-prod/zones/asia-south1/clusters/shop-cluster].
kubeconfig entry generated for shop-cluster.
```

#### Point kubectl at the cluster

```bash
gcloud components install gke-gcloud-auth-plugin
gcloud container clusters get-credentials shop-cluster --region=asia-south1
kubectl config current-context
```

*`get-credentials` writes an entry into `~/.kube/config`. The auth plugin lets kubectl use your Google login. Cloud Shell already has the plugin.*

```plaintext
gke_kiranakart-prod_asia-south1_shop-cluster
```

The context name always follows the pattern `gke_PROJECT_LOCATION_CLUSTER`. When you work with several clusters, read this line before every risky command.

---

## 5. Deploying an App: Deployment, Service and Autoscaling

Here is the manifest Aadhya wrote for the orders service. The image lives in Artifact Registry in the same region, so pulls are fast and stay inside Google's network.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders
  namespace: shop
spec:
  replicas: 3
  selector:
    matchLabels:
      app: orders
  template:
    metadata:
      labels:
        app: orders
    spec:
      serviceAccountName: orders-sa
      containers:
        - name: orders
          image: asia-south1-docker.pkg.dev/kiranakart-prod/apps/orders:1.4.2
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
            limits:
              memory: 1Gi
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
            periodSeconds: 5
---
apiVersion: v1
kind: Service
metadata:
  name: orders
  namespace: shop
spec:
  type: LoadBalancer
  selector:
    app: orders
  ports:
    - port: 80
      targetPort: 8080
---
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: orders
  namespace: shop
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: orders
  minReplicas: 3
  maxReplicas: 12
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
```

*One file, three objects: a Deployment that keeps 3 pods running, a Service that gives them a public IP, and an HPA that scales between 3 and 12 pods.*

- **replicas: 3:** three pods. On a regional cluster GKE spreads them across zones, so one zone failing leaves two running.
- **resources.requests:** half a vCPU and 1 GiB per pod. The scheduler uses this to place pods, and Autopilot bills on it.
- **readinessProbe:** a pod only gets traffic after `/healthz` returns success. This stops users hitting a pod that is still starting.
- **type: LoadBalancer:** GKE creates a Google Cloud passthrough Network Load Balancer with an external IP. For HTTP routing, TLS and paths you would use an Ingress or the Gateway API, which create an Application Load Balancer.
- **HorizontalPodAutoscaler:** adds pods when average CPU across them goes above 70% of the request, up to 12.

```bash
kubectl create namespace shop
kubectl create serviceaccount orders-sa -n shop
kubectl apply -f orders.yaml
kubectl get pods,svc -n shop
```

A minute or two later the output looks like this; names and IPs will differ.

```plaintext
NAME                          READY   STATUS    RESTARTS   AGE
pod/orders-6d8f7c9b54-2xk8p   1/1     Running   0          94s
pod/orders-6d8f7c9b54-9qmtz   1/1     Running   0          94s
pod/orders-6d8f7c9b54-hv4cw   1/1     Running   0          94s

NAME             TYPE           CLUSTER-IP       EXTERNAL-IP     PORT(S)        AGE
service/orders   LoadBalancer   34.118.229.164   34.93.141.27    80:31482/TCP   95s
```

No node was created by hand. When the scheduler found no room for the three pods, Autopilot added nodes sized to fit them.

![What happens after kubectl apply, in two rows. First row: kubectl apply sends orders.yaml. The API server stores it. The scheduler, in yellow, finds no room left. Second row: Autopilot adds a new node sized to the pod requests, in yellow. The image is pulled from Artifact Registry. Finally the pod is Ready, in black, and gets traffic.](../images/gcp-google-kubernetes-engine-gke/1796034359930-575826195.png)

*Every change goes through the API server. In Autopilot, missing capacity becomes a new node automatically.*

---

## 6. Upgrades, Release Channels and Workload Identity

#### Release channels

Kubernetes ships a new minor version roughly every four months, and old versions go out of support. GKE handles this with **release channels**: Rapid, Regular, Stable and Extended. Your cluster follows a channel and GKE upgrades the control plane and nodes automatically. Regular is the default and a sensible choice for production. You control when upgrades happen with maintenance windows and exclusions, for example blocking upgrades during a Diwali sale.

```bash
gcloud container clusters update shop-cluster \
  --region=asia-south1 \
  --maintenance-window-start=2026-12-01T21:30:00Z \
  --maintenance-window-end=2026-12-02T01:30:00Z \
  --maintenance-window-recurrence='FREQ=WEEKLY;BYDAY=SU,MO,TU,WE,TH'
```

*A 4 hour window from 3 AM to 7 AM IST, Monday to Friday mornings, when grocery orders are lowest. The times are in UTC, so Sunday night UTC is Monday morning in India.*

#### Workload Identity Federation for GKE

The orders service needs to talk to Cloud SQL. The old habit is to download a service account JSON key and mount it as a Secret. Keys leak, never expire and are hard to rotate. On GKE you use **Workload Identity Federation** instead, which is turned on by default in Autopilot. You grant an IAM role directly to the Kubernetes service account, and pods using it get short lived Google credentials automatically.

```bash
gcloud projects add-iam-policy-binding kiranakart-prod \
  --role=roles/cloudsql.client \
  --member=principal://iam.googleapis.com/projects/482915736104/locations/global/workloadIdentityPools/kiranakart-prod.svc.id.goog/subject/ns/shop/sa/orders-sa \
  --condition=None
```

*The member names one Kubernetes service account, `orders-sa` in the `shop` namespace. No key file exists anywhere.*

---

## 7. Aadhya's Migration, Step by Step

Aadhya moved one service at a time over three weeks, starting with the least risky one.

1. **Build and push images** for each service to Artifact Registry in `asia-south1` from Cloud Build.
2. **Create one regional Autopilot cluster** on the Regular channel with a night time maintenance window.
3. **Write manifests with real requests**, measured from two weeks of VM metrics instead of guessed.
4. **Replace JSON keys** with Workload Identity Federation bindings, one Kubernetes service account per service.
5. **Shift traffic** by moving DNS one service at a time, keeping the old VMs running for a week as a fallback.
6. **Delete the VMs** once dashboards stayed green for seven days.

A month later a node was replaced during a GKE maintenance event on a busy Saturday. The orders pods on it were recreated on other nodes in about a minute while the remaining pods kept serving, and nobody outside the team noticed. Deploys became a single `kubectl apply` from the CI pipeline in under five minutes, and the compute bill fell to about ₹34,000 a month.

> 💡 **What changed**
> 
> The containers were the same images that ran in Docker Compose. What changed was that a controller now watches the desired state all the time. A dead machine stopped being an incident and became a routine event that Kubernetes repairs on its own.

---

## 8. Common Myths

**✅ Pros**

- Reality: Google runs the control plane, but your manifests, requests, probes and security are still your job.
- Reality: Autopilot runs most stateless and stateful web workloads, and you can choose compute classes for special hardware.
- Reality: with sensible requests, Autopilot often costs less than idle VMs because you stop paying for unused capacity.
- Reality: regional clusters, several replicas and readiness probes together give high availability, not GKE alone.

**❌ Cons**

- Myth: GKE is managed, so there is nothing left to operate.
- Myth: Autopilot is only for toy apps.
- Myth: Kubernetes is always more expensive than plain VMs.
- Myth: putting an app on GKE makes it highly available by default.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Skipping resource requests | Autopilot applies defaults and the bill grows, or Standard nodes get overpacked | Set CPU and memory requests from real metrics |
| Running one replica | A node upgrade or repair takes the service down | Run at least 2 or 3 replicas with readiness probes |
| Mounting service account JSON keys | Keys leak through images or Git and never expire | Use Workload Identity Federation for GKE |
| Using a zonal cluster in production | Control plane upgrades and zone outages block the API | Use a regional cluster for production |
| Ignoring the kubectl context | Commands meant for staging hit production | Check kubectl config current-context first |
| No maintenance window | Automatic upgrades can land during peak hours | Set windows and exclusions for sale periods |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does GKE manage for you? | Control plane availability, patching and upgrades; in Autopilot also nodes |
| Autopilot vs Standard? | Billing on pod requests vs nodes, node management, security limits, when to pick each |
| Zonal vs regional cluster? | Control plane replicated across three zones, survives a zone outage and upgrades |
| How does a pod access Cloud SQL securely? | Workload Identity Federation, IAM role on the Kubernetes service account, no keys |
| How do you avoid upgrades during a big sale? | Release channels with maintenance windows and maintenance exclusions |

#### A weak answer and a strong one

> GKE is Google's Kubernetes. It runs containers and scales them automatically.

> GKE is managed Kubernetes where Google runs the control plane. I prefer regional Autopilot clusters for most APIs because Google manages the nodes and we pay for pod requests. We set requests from real metrics, use Workload Identity Federation instead of JSON keys, and keep upgrades in a night time maintenance window. In my last project that cut an idle VM bill by about 40%.

---

## 11. Try This Today

Deploy a real app on GKE in about 30 minutes. New Google Cloud accounts get free trial credit, and the GKE free tier covers the management fee of one Autopilot cluster. Pods still cost a little, so delete everything at the end.

- **Create:** in Cloud Shell, run `gcloud container clusters create-auto lab --region=asia-south1`.
- **Deploy:** run `kubectl create deployment hello --image=us-docker.pkg.dev/google-samples/containers/gke/hello-app:1.0 --replicas=2`.
- **Expose:** run `kubectl expose deployment hello --type=LoadBalancer --port=80 --target-port=8080` and open the external IP once it appears.
- **Break it:** delete one pod with `kubectl delete pod` and watch a new one appear with `kubectl get pods -w`.
- **Clean up:** run `gcloud container clusters delete lab --region=asia-south1` so the load balancer and nodes stop billing.

---

## 12. Key Takeaways

- GKE is managed Kubernetes: Google runs the control plane, and your pods run on Compute Engine nodes.
- Autopilot manages nodes and bills mostly on pod requests; Standard gives you node pools and bills per VM.
- Regional clusters, several replicas and readiness probes together keep a service up when a node or zone fails.
- Release channels and maintenance windows keep the cluster upgraded without surprises at peak time.
- Workload Identity Federation for GKE replaces service account JSON keys for pods that call Google Cloud APIs.
- Next up is **App Engine**, which shows a much simpler way to run web apps where you only upload code and Google handles everything else.
