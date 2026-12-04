# Kubernetes

*AI Engineer › LangGraph › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/langgraph/kubernetes-2

Docker Compose, the previous topic, runs containers well on one machine, but it cannot spread them across many machines or move them when a machine fails. Kubernetes does exactly this. It runs many copies of a container across a group of machines, restarts failed ones and can add more copies under load without anyone stepping in.

This is the usual next step once the graph's API service, built in Module 23 and packaged with Docker two topics ago, has to handle real production traffic instead of one developer's tests.

![Kubernetes, runs many containers across many machines, restarts and scales them automatically](../images/kubernetes-2/1786092623856-960773953.png)

---

## 1. Real-World Story & Problem It Solves

### 1.1 A real-life example

> 💡 **Real-world example**
> 
> A team ran their LangGraph API with Docker Compose on a single server. During a college admissions rush their traffic tripled, the server ran out of memory and the whole service went down for an hour. After moving to Kubernetes the same image ran as several replicas across three machines. A crashed pod was replaced in seconds, and the autoscaler added replicas during the next rush.

### 1.2 The business problem

> 💡 **The business problem**
> 
> A single machine deployment, the limit of Docker Compose, cannot survive that machine failing and cannot grow on its own when traffic spikes.

### 1.3 Why this concept is needed

> 💡 **Why this concept matters**
> 
> Kubernetes lets you declare what should be running, for example three replicas of langgraph-service:1.0, and then keeps reality matching that declaration across many machines.

---

## 2. Core Concepts

### 2.1 Clusters, nodes and the desired state

A Kubernetes cluster is a group of machines called nodes plus a control plane that decides where things run. You never start containers directly. You describe the desired state in YAML manifests, apply them with kubectl, and controllers keep working to make the actual state match. If a pod disappears, a controller notices the difference and creates a new one.

### 2.2 Pods run the container

A pod is the smallest unit Kubernetes manages. It usually runs one container, the image built with Docker two topics ago. Pods are disposable: they get new names and IP addresses whenever they are replaced, so nothing should depend on a particular pod.

### 2.3 Deployments manage replicas and updates

A Deployment says which image to run and how many replicas to keep. It restarts crashed pods and, when you change the image tag, performs a rolling update that replaces old pods a few at a time so the service stays up. kubectl rollout undo returns to the previous version.

### 2.4 Services provide stable networking

A Service gives one stable name and address in front of all pods with a matching label and spreads traffic across the ready ones. Inside the cluster other apps reach it at http://langgraph-api. Type LoadBalancer asks the cloud for a public load balancer, and an Ingress or Gateway routes HTTP traffic for many services through one entry point.

### 2.5 Probes, resources and secrets

A readiness probe tells Kubernetes when a pod may receive traffic, and a failing pod is taken out of the Service. A liveness probe tells Kubernetes when a pod is stuck, and a failing pod is restarted. Resource requests tell the scheduler how much CPU and memory a pod needs, and limits cap it. Secrets hold values such as API keys outside the manifest. They are only base64 encoded by default, so restrict who can read them.

### 2.6 Autoscaling under load

A HorizontalPodAutoscaler (HPA) changes the replica count based on metrics such as average CPU use. It needs the metrics server installed and resource requests set on the pods. LLM agents spend most of their time waiting on model APIs, so CPU may stay low even when the service is busy. Many teams scale agent services on request count or queue length instead, using custom metrics or a tool such as KEDA.

| Object | Role |
|---|---|
| Pod | Runs the container built with Docker two topics ago |
| Deployment | Keeps a target number of pods running and rolls out new versions |
| Service | Stable name and load balancing in front of the pods |
| Secret | Holds API keys and passwords outside the manifests |
| HorizontalPodAutoscaler | Changes the replica count based on load |

---

## 3. How It Works

### 3.1 Step-by-step workflow

> 💡 **Step-by-step workflow, deploying a graph's service on Kubernetes**
> 
> - Push the Docker image, with a version tag, to a container registry the cluster can pull from.
> - Create a Secret with the API keys.
> - Write a Deployment with the image, replica count, resource requests and probes.
> - Write a Service that selects those pods.
> - Apply the manifests with kubectl apply -f.
> - Optionally add a HorizontalPodAutoscaler so the replica count follows load.

![Kubernetes adding more pods as traffic increases, and restarting a pod automatically after it crashes](../images/kubernetes-2/1786092625700-772360987.png)

---

## 4. Architecture & System Design

### 4.1 Many machines, one logical cluster

The scheduler places pods across nodes, so losing one machine only loses the pods on it, and the Deployment recreates them on the remaining nodes. For this to work the API pods must be stateless.

That has a direct effect on LangGraph. With InMemorySaver each replica keeps its own private memory, so the second message of a conversation may land on a pod that has never seen the thread. With several replicas the checkpointer must be external, such as the Postgres checkpointer from the previous topic, usually backed by a managed database outside the cluster.

Long running streams also need care. When Kubernetes replaces a pod during a rolling update it sends a stop signal and waits for terminationGracePeriodSeconds, 30 seconds by default. Raise it if your WebSocket or SSE answers can run longer, so users are not cut off mid answer.

---

## 5. Examples

### 5.1 A simple example

The quickest way to see a Deployment is with kubectl commands on a local cluster.

```bash
kubectl create deployment hello --image=nginx:1.27 --replicas=3
kubectl get pods
kubectl scale deployment hello --replicas=5
kubectl delete deployment hello
```

### 5.2 A slightly bigger example

This HorizontalPodAutoscaler keeps between 2 and 10 replicas of the langgraph-api Deployment and aims for 70 percent average CPU use against the requested CPU.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: langgraph-api
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: langgraph-api
  minReplicas: 2
  maxReplicas: 10
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
```

### 5.3 A real-world production example

> 💡 **Real-world production example**
> 
> OpenAI has written publicly about running Kubernetes clusters with thousands of nodes for its research workloads, including a post on scaling a cluster to 7,500 nodes. For agent backends LangChain publishes Helm charts for self hosting LangSmith on Kubernetes, so the same Deployment, Service and autoscaling ideas apply to the LangGraph tooling itself.

---

## 6. Code Implementation

Here is a Deployment and Service for the graph's API image. It reads every key in the api-secrets Secret as environment variables, sets resource requests, and uses /health for both readiness and liveness. Save it as deployment.yaml.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: langgraph-api
spec:
  replicas: 2
  selector:
    matchLabels:
      app: langgraph-api
  template:
    metadata:
      labels:
        app: langgraph-api
    spec:
      containers:
        - name: langgraph-api
          image: langgraph-service:1.0
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 8000
          envFrom:
            - secretRef:
                name: api-secrets
          resources:
            requests:
              cpu: 250m
              memory: 256Mi
            limits:
              memory: 512Mi
          readinessProbe:
            httpGet:
              path: /health
              port: 8000
            periodSeconds: 5
          livenessProbe:
            httpGet:
              path: /health
              port: 8000
            initialDelaySeconds: 10
            periodSeconds: 10
---
apiVersion: v1
kind: Service
metadata:
  name: langgraph-api
spec:
  selector:
    app: langgraph-api
  ports:
    - port: 80
      targetPort: 8000
```

The image tag is a fixed version, not latest. With latest Kubernetes always tries to pull from a registry, so a locally built image fails with ImagePullBackOff. Fixed tags also make rollbacks clear.

---

## 7. Libraries & Ecosystem

- kubectl, the standard command line tool for applying and inspecting Kubernetes objects.
- kind or minikube for a local cluster that runs inside Docker on your laptop.
- Managed Kubernetes such as Amazon EKS, Azure AKS and Google GKE, covered in the next three topics, for production clusters.
- Helm for packaging and templating sets of manifests.
- metrics-server for CPU based autoscaling, and KEDA for scaling on queues or custom metrics.

---

## 8. Advantages & Limitations

### 8.1 Advantages

- Restarts crashed pods and moves them off failed machines, removing the single server risk of Docker Compose.
- Scales replicas with load and rolls out new versions without downtime.
- Gives a stable Service address in front of a changing set of pods.
- Works the same way on every major cloud and on your laptop with kind.

### 8.2 Limitations

- Much more to learn and operate than Docker Compose, which is a real cost for small teams.
- Pods must be stateless, so graph state needs an external checkpointer and database.
- A managed cluster has a base cost even when traffic is low.
- Overkill for an internal tool or an early project that one server can handle.

### 8.3 Alternatives to consider

Teams not ready for Kubernetes can use simpler platforms covered later in this module, such as Railway, Render or Fly.io, or managed container services such as Google Cloud Run and Amazon ECS on Fargate. They give automatic restarts and scaling from the same Docker image without managing a cluster.

---

## 9. Best Practices

- Keep API keys in Secrets, not in the Deployment YAML, and limit who can read them.
- Set resource requests on every container so scheduling and autoscaling work, and a memory limit to contain leaks.
- Use a readiness probe for traffic and a light liveness probe that does not depend on the database or the LLM provider.
- Use fixed image tags and kubectl rollout status to watch each release.
- Run at least two replicas so one pod restarting never takes the service down.

---

## 10. Real Company Usage

OpenAI's engineering blog describes running large Kubernetes clusters, including one scaled to 7,500 nodes, for research workloads.

All three major clouds offer managed Kubernetes, Amazon EKS, Azure AKS and Google GKE, so teams rarely run the control plane themselves.

LangChain publishes Helm charts for self hosting LangSmith on Kubernetes, which shows how standard Kubernetes is for running LLM tooling in production.

---

## 11. Hands-on Project

Run the langgraph-service:1.0 image from the Docker topic on a local kind cluster. Install kind and kubectl first. These commands create the cluster, copy the image into it, create the secret and apply the manifest from section 6.

```bash
kind create cluster --name agents
kind load docker-image langgraph-service:1.0 --name agents
kubectl create secret generic api-secrets --from-literal=OPENAI_API_KEY=sk-your-key
kubectl apply -f deployment.yaml
kubectl get pods
kubectl port-forward service/langgraph-api 8000:80
```

In a second terminal, call the service and then delete one pod to see self healing.

```bash
curl http://localhost:8000/health
kubectl delete pod <one-of-the-pod-names>
kubectl get pods
```

The health call returns {"status":"ok","service":"langgraph-service"}. After the delete, kubectl get pods shows a new pod with a different name being created, and the count returns to two. That is the Deployment restoring the desired state. Remember that this image uses InMemorySaver, so each pod has its own conversations. Switch to the Postgres version from the Docker Compose topic before running more than one replica for real users.

When you are done, kind delete cluster --name agents removes everything.

---

## 12. Production Tips & Debugging

- kubectl describe pod  shows events such as ImagePullBackOff, failed probes or OOMKilled at the bottom.
- kubectl logs  --previous shows logs from the container before its last crash.
- CrashLoopBackOff usually means the app exits at startup, often from a missing environment variable or Secret.
- Do not make the liveness probe call the database or the LLM API. A slow provider would then restart every pod at once.
- Prefer a managed cluster from the next three topics rather than running the control plane yourself.

> **Common mistake**
> 
> Running several replicas with InMemorySaver. Each pod keeps its own conversations, so users see the agent forget earlier messages whenever the Service sends a request to a different pod. Use an external checkpointer such as Postgres before scaling beyond one replica.

---

## 13. Summary

Kubernetes runs many copies of the graph's container across many machines, restarts failed ones and scales with load, removing the single machine limit of Docker Compose.

- Pods run the image, Deployments keep the replica count and roll out updates, and Services give a stable address.
- Readiness probes control traffic, liveness probes trigger restarts, and Secrets hold keys.
- Pods must be stateless, so LangGraph state belongs in an external checkpointer.
- The next three topics, AWS, Azure and GCP, cover the major clouds where teams run managed Kubernetes and simpler container services.

