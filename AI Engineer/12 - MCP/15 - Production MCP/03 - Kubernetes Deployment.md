# Kubernetes Deployment for MCP Servers

*AI Engineer › MCP › Production MCP* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/mcp/kubernetes-deployment

The previous lesson covered dockerizing MCP servers, packaging a server into a container. This lesson covers Kubernetes deployment, using Kubernetes to run and manage many containers reliably at scale, automatically restarting and rescheduling them as needed.

![Kubernetes managing three separate containers](../images/kubernetes-deployment/1785838975251-17397946.png)

*This is exactly what Kubernetes deployment does: it takes over the ongoing work of running and managing many containers so they stay healthy without constant manual attention.*

---

## 1. Introduction

### 1.1 What is it?

Kubernetes deployment means using Kubernetes to run, manage, and automatically maintain many containers running an MCP server.

### 1.2 Why does it exist?

Kubernetes deployment exists because manually running and watching many individual containers does not scale as a system grows.

### 1.3 Why should you learn it?

Kubernetes is the dominant way production systems run containers at scale, making it an essential production skill.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A building manager with automated systems keeps the right number of elevators running, replacing one immediately if it breaks down, rather than a person checking each elevator by hand all day. Kubernetes gives containers this same kind of automated, continuous management.

### 2.2 Business problem

> 💡 **Business problem**
> 
> Manually restarting a crashed container and manually tracking how many instances are running becomes impractical past a handful of containers. Kubernetes solves this by letting you declare what should run and then keeping it that way.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Dockerizing MCP servers, covered in the previous lesson, produces a portable image. Kubernetes is what runs many copies of that image across machines, restarts them when they fail and rolls out new versions without downtime.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Pod | The smallest deployable unit in Kubernetes, usually wrapping one container |
| Deployment | An object declaring which image to run, how many pod replicas to keep and how to roll out updates |
| ReplicaSet | The object a Deployment creates to keep the replica count; you rarely touch it directly |
| Service | A stable name and virtual IP that load balances traffic across the matching pods |
| Node | A physical or virtual machine that Kubernetes schedules pods onto |
| Probe | A health check; readiness decides if a pod gets traffic, liveness decides if it is restarted |
| Secret | An object holding sensitive values such as API keys, injected into pods as environment variables or files |

### 3.2 Fundamental principles

Manually running and watching each container does not scale, while Kubernetes automatically manages all containers according to a declared desired state.

![Manually running and watching each container compared with Kubernetes automatically managing all containers](../images/kubernetes-deployment/1785838977298-764885494.png)

*This comparison is exactly why Kubernetes matters: it replaces manual, error-prone container management with an automated, reliable system.*

### 3.3 Important components

- The pod, covered in this lesson as the basic running unit wrapping a container.
- The deployment, covered here as the declared desired state for how many pods should run.
- Nodes, covered here as the machines Kubernetes actually schedules containers onto.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A developer declares the desired state, such as how many container instances should be running.
> - Kubernetes continuously compares the actual running state to that desired state.
> - If they differ, Kubernetes restarts or reschedules containers to correct it.
> - This continues automatically for as long as the system runs.

### 4.2 Internal processing

You send a manifest to the API server with kubectl apply. It is stored in etcd as the desired state. Controllers inside the control plane then run reconcile loops: the Deployment controller makes sure a ReplicaSet exists for the current pod template, and the ReplicaSet controller creates or deletes pods until the count matches. The scheduler picks a node for each new pod based on its resource requests, and the kubelet on that node pulls the image and starts the container.

Health is handled by probes. The kubelet calls the readiness probe and only adds a pod to the Service's endpoints once it passes, so traffic never reaches a server that is still starting. If the liveness probe fails repeatedly, the kubelet restarts the container.

![A developer declaring desired state, Kubernetes matching actual to desired state, and restarting or rescheduling containers automatically](../images/kubernetes-deployment/1785838978823-422257742.png)

*This flow is exactly the standard Kubernetes pattern, continuously reconciling reality against a declared desired state without manual intervention.*

### 4.3 Data flow

When a container crashes, the kubelet restarts it in place, backing off if it keeps crashing (the CrashLoopBackOff status). If a whole node dies, its pods are recreated on other nodes by the ReplicaSet. Client traffic always goes to the Service name, so callers never need to know which pods currently exist.

![A container crashing, Kubernetes detecting and restarting it, and the desired number of containers staying running](../images/kubernetes-deployment/1785838980485-218940806.png)

*This is exactly what makes Kubernetes valuable in production: it turns container failures from an emergency into something handled automatically.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A Kubernetes control plane manages multiple nodes, each running MCP server containers scheduled onto them.

![A Kubernetes control plane managing multiple nodes, each running MCP server containers](../images/kubernetes-deployment/1785838981822-908027021.png)

*This end-to-end view is exactly how Kubernetes deployment fits within the broader production MCP architecture covered throughout this module.*

### 5.2 Component interaction

- The next lesson covers horizontal scaling, examining how to add more instances to handle more load.
- This builds directly on dockerizing-mcp-servers, covered in the previous lesson, since Kubernetes runs the container images that dockerizing produces.
- It also connects to distributed-mcp-architectures, covered in an earlier module, since Kubernetes is a common way to implement that distributed pattern in practice.

### 5.3 Scalability considerations

Kubernetes can add or remove pods based on load with a HorizontalPodAutoscaler and add nodes with a cluster autoscaler, but both must be configured deliberately. Scaling an MCP server also has a protocol detail. If the server keeps session state in memory, which the Python SDK's default stateful Streamable HTTP mode does, a later request routed by the Service to a different pod will not find that session. Either run the server with stateless_http=True or configure session affinity so each client keeps reaching the same pod. The next lesson covers this in depth.

```python
import os

from mcp.server import MCPServer

mcp = MCPServer("pincode-server")

if __name__ == "__main__":
    mcp.run(
        "streamable-http",
        host="0.0.0.0",
        port=int(os.environ.get("PORT", "8000")),
        stateless_http=True,
    )

```

### 5.4 Where it fits in production

Production MCP servers running at meaningful scale commonly use Kubernetes to manage container health, scaling, and rollout automatically.

---

## 6. Examples

### 6.1 Beginner example

A Deployment declaring that three copies of an MCP server container should always be running, and a Service giving them one stable address. The full manifest is in section 7.

### 6.2 Intermediate example

Delete one pod by hand with kubectl delete pod and watch kubectl get pods: within seconds the ReplicaSet notices only two pods match and creates a replacement with a new name. The same thing happens when a pod is evicted or its node fails.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team runs its internal MCP server for HR and payroll tools as a Deployment with three replicas spread across availability zones, a readiness probe on /health and a rolling update strategy with maxUnavailable set to 0. New versions roll out one pod at a time, and kubectl rollout undo returns to the previous image in seconds if errors spike.

---

## 7. Code Implementation

### 7.1 Complete implementation

Below is a real manifest for the pincode MCP server image from the previous lesson. It creates a Deployment with three replicas and a Service in front of them. It passes the client side dry run check with kubectl create --dry-run=client.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: pincode-mcp
  labels:
    app: pincode-mcp
spec:
  replicas: 3
  selector:
    matchLabels:
      app: pincode-mcp
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 0
      maxSurge: 1
  template:
    metadata:
      labels:
        app: pincode-mcp
    spec:
      containers:
        - name: server
          image: ghcr.io/your-org/pincode-mcp:1.0.0
          ports:
            - containerPort: 8000
          env:
            - name: PORT
              value: "8000"
            - name: API_KEY
              valueFrom:
                secretKeyRef:
                  name: pincode-mcp-secrets
                  key: api-key
          resources:
            requests:
              cpu: 100m
              memory: 128Mi
            limits:
              memory: 256Mi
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
            failureThreshold: 3
          securityContext:
            runAsNonRoot: true
            runAsUser: 10001
            allowPrivilegeEscalation: false
---
apiVersion: v1
kind: Service
metadata:
  name: pincode-mcp
spec:
  selector:
    app: pincode-mcp
  ports:
    - port: 80
      targetPort: 8000

```

Commands to deploy, test, scale, update and roll back:

```bash
kubectl create secret generic pincode-mcp-secrets --from-literal=api-key=YOUR_KEY
kubectl apply -f mcp.yaml

kubectl get pods -l app=pincode-mcp
kubectl rollout status deployment/pincode-mcp

kubectl port-forward service/pincode-mcp 8000:80
python smoke_test.py http://localhost:8000/mcp

kubectl scale deployment/pincode-mcp --replicas=5
kubectl set image deployment/pincode-mcp server=ghcr.io/your-org/pincode-mcp:1.0.1
kubectl rollout undo deployment/pincode-mcp

```

To see what the controllers are doing under the hood, here is a small Python model of the reconcile loop. It replaces failed pods and scales up and down to the desired count.

```python
import itertools

_ids = itertools.count(1)


def new_pod():
    return {"name": f"pincode-mcp-{next(_ids)}", "phase": "Running"}


def reconcile(pods, desired):
    actions = []
    healthy = [p for p in pods if p["phase"] == "Running"]
    for p in pods:
        if p["phase"] != "Running":
            actions.append(f"delete {p['name']} ({p['phase']})")
    while len(healthy) < desired:
        p = new_pod()
        healthy.append(p)
        actions.append(f"create {p['name']}")
    while len(healthy) > desired:
        p = healthy.pop()
        actions.append(f"delete {p['name']} (scale down)")
    return healthy, actions


if __name__ == "__main__":
    pods, _ = reconcile([], desired=3)
    print("start:", [p["name"] for p in pods])

    pods[1]["phase"] = "Failed"
    pods, actions = reconcile(pods, desired=3)
    print("after crash:", actions)

    pods, actions = reconcile(pods, desired=5)
    print("scale up:", actions)

    pods, actions = reconcile(pods, desired=2)
    print("scale down:", actions)
    print("final:", [p["name"] for p in pods])

```

Output:

```text
start: ['pincode-mcp-1', 'pincode-mcp-2', 'pincode-mcp-3']
after crash: ['delete pincode-mcp-2 (Failed)', 'create pincode-mcp-4']
scale up: ['create pincode-mcp-5', 'create pincode-mcp-6']
scale down: ['delete pincode-mcp-6 (scale down)', 'delete pincode-mcp-5 (scale down)', 'delete pincode-mcp-4 (scale down)']
final: ['pincode-mcp-1', 'pincode-mcp-3']
```

### 7.2 Code explanation

- replicas: 3 is the desired state; the selector and template labels must match or the Deployment is rejected.
- rollingUpdate with maxUnavailable: 0 and maxSurge: 1 starts one new pod, waits for it to be ready, then removes one old pod, so capacity never drops during a release.
- resources.requests tells the scheduler how much CPU and memory to reserve; the memory limit stops a leaking server from starving other pods on the node.
- readinessProbe and livenessProbe both call the /health route added in the previous lesson.
- runAsUser: 10001 matches the user created in the Dockerfile; without a numeric user Kubernetes cannot verify runAsNonRoot and refuses to start the container.
- The Service exposes port 80 inside the cluster and forwards to port 8000 on whichever pods are ready.
- The Python reconcile model shows the same logic the ReplicaSet controller applies continuously.

### 7.3 Best coding practices

- Keep manifests in Git and apply them from CI rather than editing live objects by hand.
- Always set readiness and liveness probes and resource requests.
- Use immutable image tags such as 1.0.1 or a commit SHA, never latest.
- Put API keys in Secrets, not in the manifest or the image.
- Handle SIGTERM so in flight MCP requests finish before the pod stops; Kubernetes waits 30 seconds by default before killing it.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- kubectl is the standard command line client for any Kubernetes cluster.
- Helm packages manifests as charts with values files, and Kustomize layers per environment changes on top of base manifests.
- Argo CD and Flux implement GitOps, syncing the cluster to whatever is in a Git repository.

### 8.2 Frameworks

Managed services such as Amazon EKS, Google Kubernetes Engine and Azure Kubernetes Service run the control plane for you, so you only manage nodes and workloads. GKE Autopilot and EKS with Fargate go further and manage the nodes too.

### 8.3 Tools

k9s gives a fast terminal view of pods, logs and events. kind and minikube run a small cluster on a laptop, which is enough to practise everything in this lesson.

### 8.4 When to use each

Use a managed Kubernetes service when you already run other services on Kubernetes or need many replicas, autoscaling and zero downtime rollouts. For one or two MCP servers, a simpler container platform such as Cloud Run, ECS or a single VM with Docker is often enough.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Kubernetes automatically restarts failed containers and reschedules them onto healthy nodes.
- It makes scaling the number of running instances straightforward and consistent.

### 9.2 Drawbacks

- Kubernetes has a real learning curve and adds operational complexity of its own.
- Running Kubernetes itself requires infrastructure and expertise, which can be overkill for a small deployment.

### 9.3 Trade-offs

Kubernetes deployment trades some added complexity for significant gains in reliability and scalability at meaningful scale.

### 9.4 Common mistakes

- Adopting Kubernetes for a small, simple deployment that does not actually need its complexity.
- Not setting resource limits on containers, letting one misbehaving container starve others on the same node.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice uses Kubernetes for production systems that genuinely need scale and reliability beyond a single machine.

### 10.2 Optimization techniques

Set appropriate resource requests and limits for each container, helping Kubernetes schedule and manage them efficiently.

### 10.3 Performance recommendations

Keep container startup fast, since Kubernetes may restart or reschedule containers more often than a manually managed server would.

---

## 11. Real Company Usage

### 11.1 Google

Google created Kubernetes based on its experience with its internal Borg system and open sourced it in 2014. It is now maintained under the Cloud Native Computing Foundation.

### 11.2 OpenAI

OpenAI has published engineering posts on running very large Kubernetes clusters for research workloads, including scaling a single cluster to 7,500 nodes.

### 11.3 Managed Kubernetes providers

Amazon EKS, Google Kubernetes Engine and Azure Kubernetes Service are the managed offerings most teams use, and all three can run the manifest in this lesson unchanged.

### 11.4 Production architecture

A typical production setup keeps manifests or Helm charts in Git, has CI build and push the image, and uses a GitOps tool to apply the new tag. Each MCP server runs as a Deployment with probes and resource requests behind a Service, and an Ingress or gateway handles TLS and authentication for remote clients.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Deploy the dockerized MCP server from the previous lesson to a local Kubernetes cluster and watch it heal itself.

### 12.2 Step-by-step implementation

1. Start a local cluster with kind or minikube and load your image into it.
2. Create the Secret and apply the manifest from section 7.
3. Port forward the Service and run the smoke test client.
4. Delete a pod and watch a replacement appear.
5. Scale to five replicas, then push a new image tag and watch the rolling update with kubectl rollout status.
6. Roll back with kubectl rollout undo.

### 12.3 Production-ready approach

A production-ready approach uses a managed Kubernetes service, sets probes and resource requests on every container, stores manifests in Git, keeps secrets out of images and decides up front whether the MCP server runs stateless or needs session affinity.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a readiness probe on the wrong port, so pods never become ready; an ImagePullBackOff from a wrong tag or missing registry credentials; a CrashLoopBackOff from a missing environment variable; and a memory limit set too low, which shows up as OOMKilled in the pod status.

### 13.2 Debugging techniques

Start with kubectl get pods and kubectl describe pod , whose Events section usually says exactly why a pod failed to schedule or start. kubectl logs  --previous shows the logs of the last crashed container.

### 13.3 Monitoring

Track pod restart counts and resource usage, since frequent restarts often reveal an underlying application bug.

### 13.4 Logging

Aggregate logs centrally across all pods, since individual container logs disappear when a pod is replaced.

### 13.5 Security

Run containers as non root with allowPrivilegeEscalation set to false, give each workload its own service account with only the permissions it needs, use NetworkPolicies to limit which pods can reach the MCP server, and store API keys in Secrets or an external secret manager.

### 13.6 Cost optimization

Set resource requests accurately, avoiding both wasteful over-provisioning and unstable under-provisioning.

---

## 14. Summary

### 14.1 Key takeaways

- Kubernetes automatically manages running containers according to a declared desired state.
- It restarts failed containers and reschedules them onto healthy nodes without manual intervention.
- Kubernetes adds real operational complexity, worth adopting once genuine scale and reliability needs justify it.

### 14.2 Important points to remember

- Declare desired state explicitly rather than manually tracking running instances.
- Configure health checks and resource limits so Kubernetes can manage containers effectively.
- The next lesson covers horizontal scaling, adding more instances to handle more load.

### 14.3 Quick revision

Kubernetes automatically manages running containers against a declared desired state, restarting and rescheduling them as needed. The next lesson covers horizontal scaling, adding more instances to handle more load.

