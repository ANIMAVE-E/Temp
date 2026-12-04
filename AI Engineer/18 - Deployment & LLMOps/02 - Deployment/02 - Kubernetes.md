# Kubernetes

*AI Engineer › Deployment & LLMOps › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/kubernetes

Docker, covered in the previous lesson, packages a model server into an image. This lesson covers Kubernetes, the system that runs many containers from those images across a group of machines, replaces the ones that fail, rolls out new versions without downtime and, with an autoscaler, adds or removes copies as traffic changes.

![Many Docker containers covered in the previous lesson needing to run reliably, Kubernetes orchestrating them restarting and scaling as needed automatically, a reliable fleet of containers always running the right number of copies](../images/kubernetes/1785947281725-472231931.png)

*This is exactly what Kubernetes provides: a reliable fleet of containers, kept healthy and properly scaled automatically.*

---

## 1. Introduction

### 1.1 What is it?

Kubernetes, often written K8s, is an open source container orchestration platform originally designed at Google and now maintained by the Cloud Native Computing Foundation. You describe what you want running, for example three copies of the review-sentiment:1.0.0 image with 512 MiB of memory each, and Kubernetes keeps the cluster in that state.

### 1.2 Why does it exist?

docker run is fine for one container on one machine. Production needs more: several copies for redundancy, spread over several machines, restarted when they crash, updated one by one when a new image ships, and reachable through one stable address. Doing all of that by hand does not scale, so Kubernetes automates it.

### 1.3 Why should you learn it?

Kubernetes is the most common platform for running model servers and LLM inference in production, either directly or underneath tools such as KServe, Ray and managed services like Amazon EKS and Google GKE. Autoscaling and High Availability, later in this course, build directly on the objects you learn here.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> An air traffic control centre does not fly the planes. It knows how many flights should be in the air and where, watches what is actually happening, and reroutes when something changes. Kubernetes works the same way for containers: you declare the desired state, and its controllers keep comparing it with the real state and fixing any difference.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An edtech startup in Noida ran its doubt solving model API with docker run on two virtual machines. When a container crashed at night, the API stayed down until someone woke up and restarted it, and every release meant stopping containers by hand and hoping the new image worked. Moving to Kubernetes gave them automatic replacement of failed pods, rolling updates with readiness checks, and a one line rollback.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Docker answers how to package and run one container. Kubernetes answers how to keep many containers healthy across machines, how to send traffic only to ready ones and how to change versions safely. Without it, every one of those jobs is manual work or a homemade script.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Cluster | A control plane plus a set of worker machines, called nodes, managed as one system |
| Pod | The smallest deployable unit: one or more containers that share a network address and storage |
| Deployment | An object that keeps a set number of identical pods running and handles rolling updates and rollbacks |
| Service | A stable virtual address and DNS name that load balances traffic across the matching pods |
| Probe | A health check Kubernetes runs on a container; readiness controls traffic, liveness triggers restarts |
| Resource requests and limits | The CPU and memory a container is guaranteed and the most it may use |
| HorizontalPodAutoscaler | An object that changes a Deployment's replica count based on metrics such as CPU usage |
| kubectl | The command line tool used to apply manifests and inspect the cluster |

### 3.2 Fundamental principles

Kubernetes is declarative. You do not tell it to start a container; you submit a manifest saying three replicas should exist, and controllers continuously work to make reality match. If a pod disappears, the Deployment's ReplicaSet creates a new one. If a container process crashes, the kubelet on that node restarts it. Scaling based on load is not automatic by default; it needs a HorizontalPodAutoscaler.

![Running Docker containers manually covered in the previous lesson having no automatic restart or scaling compared with Kubernetes automatically restarting failed containers and scaling capacity up or down](../images/kubernetes/1785947283950-378787896.png)

*This comparison shows exactly why Kubernetes matters once a deployment grows beyond a single, manually managed container.*

### 3.3 Important components

- The control plane, which stores the desired state and runs the scheduler and controllers.
- Worker nodes, each running a kubelet that starts containers and reports their health.
- Pods, which wrap your model server container.
- Deployments, which keep the right number of pods and roll out new image versions.
- Services, which give clients one stable address in front of changing pods.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - You apply a manifest declaring a Deployment with three replicas of your image.
> - The scheduler places each pod on a node with enough free CPU and memory for its requests.
> - Each node's kubelet pulls the image and starts the container, then runs its probes.
> - Pods that pass the readiness probe are added to the Service and start receiving traffic.
> - Controllers keep comparing actual state with desired state and replace or restart anything that fails.

### 4.2 Internal processing

When you run kubectl apply, the manifest is stored in the control plane. The Deployment controller creates a ReplicaSet, which creates pods. The scheduler assigns each pod to a node, and the kubelet there starts the containers. A startup probe gives slow model loading time to finish, the readiness probe decides when the pod joins the Service, and the liveness probe restarts a container that has stopped responding.

![A desired state defined like N copies of a container, Kubernetes scheduling containers across available machines, Kubernetes continuously checking that the actual state matches the desired state, a failed container restarted automatically keeping the fleet healthy](../images/kubernetes/1785947285797-691371996.png)

*This flow is exactly the practical process behind how Kubernetes keeps a fleet of containers healthy without manual intervention.*

### 4.3 Data flow

Requests reach a Service, which forwards each one to a ready pod. During a rolling update new pods start alongside old ones and old ones are removed only after the new ones are ready, so users see no downtime. If a node fails, its pods are recreated on other nodes. Together these give a model API self healing, safe releases and, with an autoscaler, capacity that follows demand.

![Why Kubernetes matters for real production model deployment including automatically restarting a failed container improving overall reliability, scaling the number of running containers up or down based on demand, and managing many containers across many machines from one central system](../images/kubernetes/1785947287663-63894838.png)

*Recognizing these benefits together is exactly why Kubernetes became the standard for running containerized models at real production scale.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The model image built with Docker is run as several pods spread across the cluster's nodes. A Service in front of them gives one stable address, and an Ingress or cloud load balancer exposes that Service to the outside. A HorizontalPodAutoscaler watches CPU or custom metrics and changes the replica count between a minimum and maximum.

![A model packaged as a Docker container covered in the previous lesson, Kubernetes scheduling and running multiple copies across a cluster of machines, Kubernetes continuously monitoring container health across the whole cluster, a reliable scalable deployment serving real production traffic consistently](../images/kubernetes/1785947289598-920734917.png)

*This end-to-end view is exactly how Kubernetes turns a single containerized model into a reliable, scalable production deployment.*

### 5.2 Component interaction

- The next lesson covers Serverless Deployment, where the platform runs your code or container and you manage no servers or cluster.
- This builds directly on Docker from the previous lesson, since every pod runs an image.
- GPU Deployment, later in this module, covers scheduling pods onto GPU nodes.
- Load Balancing, Autoscaling and High Availability, later in the course, build on Services, autoscalers and multi node clusters.

### 5.3 Scalability considerations

Scaling happens at two levels. A HorizontalPodAutoscaler adds pods when CPU or a custom metric such as requests per second passes a target, and a cluster autoscaler or Karpenter adds nodes when pods cannot be scheduled. For LLM servers CPU is a poor signal, so teams often scale on queue length or GPU utilisation instead.

### 5.4 Where it fits in production

Kubernetes is the standard platform for running many containerised services, including model servers. Managed offerings such as Amazon EKS, Google GKE and Azure AKS run the control plane for you, so teams mostly manage their own manifests and node pools.

---

## 6. Examples

### 6.1 Beginner example

The smallest useful manifest is a Deployment with one replica of the image from the Docker lesson. Apply it, then check the pod and its logs.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: review-sentiment
spec:
  replicas: 1
  selector:
    matchLabels:
      app: review-sentiment
  template:
    metadata:
      labels:
        app: review-sentiment
    spec:
      containers:
        - name: api
          image: review-sentiment:1.0.0
          ports:
            - containerPort: 8000

```

```bash
kubectl apply -f simple.yaml
kubectl get deployments
kubectl get pods -l app=review-sentiment
kubectl logs deployment/review-sentiment

```

### 6.2 Intermediate example

Pods get new IP addresses every time they are replaced, so clients need a Service. Add one, scale the Deployment to three replicas, and reach the API through the Service with port forwarding.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: review-sentiment
spec:
  selector:
    app: review-sentiment
  ports:
    - port: 80
      targetPort: 8000

```

```bash
kubectl apply -f service.yaml
kubectl scale deployment/review-sentiment --replicas=3
kubectl get pods -l app=review-sentiment -o wide
kubectl port-forward service/review-sentiment 8080:80

```

The -o wide output shows which node each pod runs on. Requests to localhost:8080 now go to the Service, which is the stable address in front of the three pods.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team runs its embedding model API as a Deployment with a minimum of 4 replicas and an autoscaler that can grow to 20 during the morning traffic peak. Readiness probes keep new pods out of rotation until the model has loaded, rolling updates replace one pod at a time, and a bad release is reverted with kubectl rollout undo in under a minute.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a production style manifest for the review sentiment API. It pins the image tag, sets resource requests and a memory limit, adds startup, readiness and liveness probes on /health, uses a zero downtime rolling update and adds a Service and a HorizontalPodAutoscaler.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: review-sentiment
  labels:
    app: review-sentiment
spec:
  replicas: 3
  selector:
    matchLabels:
      app: review-sentiment
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 0
      maxSurge: 1
  template:
    metadata:
      labels:
        app: review-sentiment
    spec:
      containers:
        - name: api
          image: review-sentiment:1.0.0
          ports:
            - containerPort: 8000
          env:
            - name: MODEL_VERSION
              value: "1.0.0"
          resources:
            requests:
              cpu: "250m"
              memory: "512Mi"
            limits:
              memory: "1Gi"
          startupProbe:
            httpGet:
              path: /health
              port: 8000
            periodSeconds: 5
            failureThreshold: 24
          readinessProbe:
            httpGet:
              path: /health
              port: 8000
            periodSeconds: 10
          livenessProbe:
            httpGet:
              path: /health
              port: 8000
            periodSeconds: 20
            failureThreshold: 3
---
apiVersion: v1
kind: Service
metadata:
  name: review-sentiment
spec:
  selector:
    app: review-sentiment
  ports:
    - port: 80
      targetPort: 8000
---
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: review-sentiment
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: review-sentiment
  minReplicas: 3
  maxReplicas: 10
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70

```

### 7.2 Code explanation

- replicas: 3 and minReplicas: 3 keep at least three pods so one node failure does not take the API down.
- maxUnavailable: 0 and maxSurge: 1 mean a rolling update adds one new pod, waits for it to be ready, then removes one old pod.
- requests tell the scheduler how much CPU and memory to reserve; the memory limit stops a leaking pod from starving others. CPU has no limit here to avoid throttling, a common choice for latency sensitive APIs.
- The startupProbe allows up to 2 minutes (24 checks every 5 seconds) for the model to load before liveness checks begin.
- The readinessProbe removes a pod from the Service while it is not ready; the livenessProbe restarts a container that stops responding.
- The HorizontalPodAutoscaler keeps average CPU near 70 percent of requests by scaling between 3 and 10 pods. It needs metrics-server installed in the cluster.
- All three objects pass kubeconform schema validation.

### 7.3 Best coding practices

- Never deploy the latest tag; pin a version or commit tag so rollbacks are exact.
- Set CPU and memory requests for every container, and a memory limit sized for the model plus traffic.
- Add readiness and liveness probes, and a startup probe when the model takes time to load.
- Run at least two or three replicas for anything users depend on.
- Keep manifests in Git and apply them through CI or a GitOps tool rather than by hand.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- kubectl, the standard command line tool for applying manifests and inspecting the cluster.
- Helm, which packages related manifests into reusable charts with configurable values.
- Kustomize, built into kubectl, for overlays such as staging and production variants of the same manifests.
- kind and minikube, which run a small Kubernetes cluster on your laptop for learning and testing.

### 8.2 Frameworks

Managed services such as Amazon EKS, Google GKE and Azure AKS run the control plane for you. For model serving, KServe adds an InferenceService object with canary rollouts and scale to zero, KubeRay runs Ray clusters for distributed inference, and the NVIDIA GPU Operator installs the drivers and device plugin so pods can request nvidia.com/gpu.

### 8.3 Tools

Prometheus and Grafana collect and chart cluster and pod metrics, Argo CD and Flux apply manifests from Git, and kubeconform validates manifests against the Kubernetes schemas before they reach the cluster.

### 8.4 When to use each

Use Docker Compose for local development, a managed container platform such as Cloud Run for one or two simple services, and Kubernetes when you run many services, need GPUs with fine grained scheduling, or need control over rollouts, networking and autoscaling.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Failed containers are restarted and lost pods are replaced without anyone stepping in.
- Rolling updates and rollbacks make releases safe and repeatable.
- Services give one stable address and spread load across pods.
- With an autoscaler, capacity follows real demand.
- The same manifests work on any conformant cluster, on any cloud or on premises.

### 9.2 Drawbacks

- Kubernetes has a steep learning curve and many moving parts to secure and upgrade.
- A cluster has a fixed baseline cost even when traffic is low.
- Poorly sized requests and limits cause either wasted capacity or out of memory kills.
- For one small model API it is often more machinery than the problem needs.

### 9.3 Trade-offs

Kubernetes trades operational complexity for self healing, safe rollouts and flexible scaling across many services. Teams with one small service often start on a simpler managed platform and move to Kubernetes when the number of services, GPUs or traffic grows.

### 9.4 Common mistakes

- Deploying with the latest tag, so pods on different nodes may run different code and rollbacks are unclear.
- Leaving out resource requests, which leads to poor scheduling and noisy neighbour problems.
- Pointing the liveness probe at an endpoint that depends on a slow external service, so healthy pods get restarted.
- Having no readiness or startup probe, so traffic reaches pods before the model has loaded.
- Expecting automatic scaling without creating a HorizontalPodAutoscaler and installing metrics-server.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice keeps manifests or Helm charts in Git, deploys pinned image tags through CI or GitOps, and runs model servers with requests, limits, probes and at least two replicas.

### 10.2 Optimization techniques

Size requests from real measurements of the model's memory and CPU use rather than guesses, and review them after each model change. Use node pools so GPU pods land only on GPU nodes and CPU services do not waste them.

### 10.3 Performance recommendations

Use a startup probe for slow loading models, keep images small so new pods start quickly, and spread replicas across nodes and zones with topology spread constraints so one failure cannot remove all of them.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI described in a public engineering post how it scaled Kubernetes clusters to 7,500 nodes to run large research and training workloads.

### 11.2 Spotify

Spotify has spoken publicly about migrating its backend services from its in house orchestrator Helios to Kubernetes.

### 11.3 KServe

KServe, an open source project, serves models on Kubernetes with an InferenceService resource that handles autoscaling, canary rollouts and multiple model frameworks.

### 11.4 Kubeflow

Kubeflow is an open source machine learning platform built on Kubernetes, covering pipelines, training jobs and model serving.

### 11.5 NVIDIA

NVIDIA maintains the GPU Operator and device plugin that let Kubernetes schedule pods onto GPUs, which is the basis for running LLM inference servers on clusters.

### 11.6 Managed cloud services

Amazon EKS, Google GKE and Azure AKS are managed Kubernetes services, and each cloud documents reference setups for serving models and LLMs on them.

### 11.7 Production architecture

A typical production architecture has CI build and push an image, update the image tag in a manifest repository, and a GitOps tool apply it to the cluster. The Deployment rolls out the new pods behind a Service and Ingress, and an autoscaler adjusts replicas while Prometheus tracks latency and errors.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Run the review sentiment image from the Docker lesson on a local kind cluster. You will deploy it with probes and resources, call it through a Service, delete a pod and watch Kubernetes replace it, then roll out and roll back a new version.

### 12.2 Step-by-step implementation

1. Create a local cluster with kind and load the image into it.
2. Apply the manifest from section 7.1 and wait for the rollout to finish.
3. Port forward the Service and call /v1/predict.
4. Delete one pod and watch Kubernetes replace it.
5. Roll out a new image tag, then undo it.

```bash
kind create cluster --name ml
kind load docker-image review-sentiment:1.0.0 --name ml

kubectl apply -f deployment.yaml
kubectl rollout status deployment/review-sentiment
kubectl get pods -l app=review-sentiment

kubectl port-forward service/review-sentiment 8080:80
curl -X POST http://localhost:8080/v1/predict \
  -H "Content-Type: application/json" \
  -d '{"texts": ["fast delivery and great taste"]}'

kubectl delete $(kubectl get pods -l app=review-sentiment -o name | head -n 1)
kubectl get pods -l app=review-sentiment --watch

kubectl set image deployment/review-sentiment api=review-sentiment:1.1.0
kubectl rollout status deployment/review-sentiment
kubectl rollout undo deployment/review-sentiment

```

kubectl rollout status waits until all three pods are ready. After you delete a pod, the watch shows a replacement with a new name moving from ContainerCreating to Running and passing readiness, while the other two pods keep serving traffic through the Service. kind load is needed because the image exists only on your machine; with a pinned tag the default pull policy is IfNotPresent, so the loaded image is used. For set image to work, first build and load a review-sentiment:1.1.0 image the same way. kind does not ship metrics-server, so install it if you want to see the autoscaler act.

### 12.3 Production-ready approach

A production ready approach stores these manifests in Git, deploys them through CI or Argo CD, runs at least three replicas spread across zones, sets requests from measured usage, and adds a PodDisruptionBudget so node maintenance never takes down too many pods at once.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include pods stuck in ImagePullBackOff because of a wrong tag or missing registry credentials, CrashLoopBackOff from a missing environment variable, and OOMKilled pods whose memory limit is smaller than the loaded model.

### 13.2 Debugging techniques

Start with kubectl get pods to see the status, then kubectl describe pod for events such as failed probes or scheduling problems, and kubectl logs, adding --previous to see the logs of a container that already crashed.

### 13.3 Monitoring

Monitor pod restarts, readiness, CPU and memory use against requests, and request latency per pod. A rising restart count is often the first sign of memory pressure or a failing liveness probe.

### 13.4 Logging

Write logs to standard output and collect them with a cluster agent such as Fluent Bit into a central store, since pods and their local logs disappear when they are replaced.

### 13.5 Security

Use namespaces and role based access control to limit who can change what, store API keys in Secrets mounted at run time, run containers as non-root, and apply network policies so only the gateway can reach the model pods.

### 13.6 Cost optimization

Set requests from real usage so nodes are not reserved but idle, scale down replicas outside peak hours with the autoscaler, and use spot or preemptible nodes for workloads that can tolerate interruption.

---

## 14. Summary

### 14.1 Key takeaways

- Kubernetes keeps a declared number of container replicas running across a cluster of machines.
- Deployments handle restarts, rolling updates and rollbacks; Services give a stable address.
- Probes, resource requests and an autoscaler turn a container into a reliable production service.

### 14.2 Important points to remember

- Pin image tags, set requests and limits, and add readiness, liveness and startup probes.
- Autoscaling needs a HorizontalPodAutoscaler and a metrics source; it is not on by default.
- The next lesson covers Serverless Deployment, where the platform runs your code or container without you managing servers or a cluster.

### 14.3 Quick revision

Kubernetes runs many containers from your images across a cluster, replacing failures, rolling out versions safely and, with an autoscaler, matching capacity to demand. The next lesson covers Serverless Deployment, where the platform runs your code or container without you managing servers or a cluster.

