# Container Orchestration

*Kubernetes › Kubernetes Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-container-orchestration

Samar was the only infrastructure engineer at a cloud kitchen startup in Pune. The ordering platform ran as 38 Docker containers spread across 6 EC2 virtual machines. Deployments were a bash script that looped over the servers with SSH, and a Google Sheet recorded which container lived on which machine. It worked well enough for a year, as long as nobody touched anything.

Then came the Diwali weekend sale. At 8:40 PM one VM froze and AWS marked it as failing its status checks. Two of the three copies of the orders API happened to sit on that machine, because Samar had placed them by hand months earlier. The last copy could not take the full load and started timing out. Samar spent 55 minutes finding a VM with spare memory, pulling the image, starting containers and editing the load balancer. The team later counted about 1,900 failed checkouts, roughly ₹6.5 lakh in lost orders. The next Monday the CTO asked one question: why did a human have to do all of that?

The honest answer was that nothing in their setup knew what the system was supposed to look like. That missing piece has a name: container orchestration.

![Map of this topic. At the top is Container Orchestration. Below it are six parts: what it is, a manager for containers. Life without it, SSH scripts and a sheet. Desired state, the reconciliation loop. Hands on, Deployment, scale and heal. Tools compared, Kubernetes, ECS, Swarm and Nomad. And interview questions, what they really ask.](../images/kubernetes-container-orchestration/1796028137568-600513412.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Container Orchestration Actually Is

> 💡 **In one line**
> 
> Container orchestration is software that runs, places, connects, scales and heals containers across a group of machines automatically, based on a description of the state you want.

Docker is great at running a container on *one* machine. It does not decide which of your 6 machines should run it, it does not move it when that machine dies, and it does not tell other services where it went. An **orchestrator** sits above the container runtime on every machine and treats the whole group of servers as one pool of CPU and memory, usually called a **cluster**.

The name comes from music. Each container is like one musician who only knows their own part. The orchestrator is the conductor who knows the whole score, brings people in, and replaces someone who walks off the stage. Kubernetes is the most widely used orchestrator today, but it is one answer to a general problem. Knowing the general problem first makes every Kubernetes object you meet later feel logical.

---

## 2. Life Without an Orchestrator

Here is a cleaned up version of the script Samar used for every release. It is typical of teams that run Docker on plain VMs.

```bash
#!/usr/bin/env bash
set -euo pipefail

IMAGE="registry.internal/orders-api:2.4.1"
HOSTS=("10.0.1.11" "10.0.1.12" "10.0.1.13")

for host in "${HOSTS[@]}"; do
  ssh "ubuntu@${host}" bash -s -- "${IMAGE}" <<'REMOTE'
docker pull "$1"
docker rm -f orders-api || true
docker run -d --name orders-api --restart unless-stopped -p 8080:8080 "$1"
REMOTE
done
```

*deploy.sh: pull the new image on each host, remove the old container and start the new one.*

The script passes shellcheck and does its job, but look at what it cannot do:

- **The host list is fixed:** if 10.0.1.12 dies, nothing starts a replacement anywhere else. `--restart unless-stopped` only restarts the container on the *same* machine, and only if that machine is alive.
- **Placement is a guess:** the script does not know which host has free memory. Samar decided that in a spreadsheet.
- **Deploys cause gaps:** between `docker rm` and `docker run` the container is gone, so requests to that host fail for a few seconds.
- **Nobody watches health:** if the app hangs but the process stays alive, Docker sees a running container and does nothing.
- **Scaling is manual:** adding a fourth copy means editing the script, the sheet and the load balancer.

With 3 containers this is annoying. With 38 containers on 6 machines it is a full time job, and it fails at the worst possible moment.

---

## 3. The Core Jobs of Every Orchestrator

Every orchestrator, whatever its name, does roughly the same set of jobs. This table maps each job to the Kubernetes feature you will learn later in this course.

| Job | Question it answers | How Kubernetes does it |
|---|---|---|
| Scheduling | Which machine should run this container? | kube-scheduler picks a node using CPU and memory requests |
| Self healing | What if a container or a machine dies? | kubelet restarts containers, controllers recreate pods elsewhere |
| Scaling | How many copies do we need right now? | The replicas field and the HorizontalPodAutoscaler |
| Service discovery and load balancing | How do other services find the copies? | Services with a stable name and cluster DNS |
| Rolling updates and rollback | How do we ship v2 with no downtime? | Deployment rollouts and kubectl rollout undo |
| Configuration and secrets | How does each copy get its settings? | ConfigMaps and Secrets |
| Resource management | How do we stop one app starving others? | Requests, limits and ResourceQuotas |

Notice that every job in this table was something Samar did by hand on the night of the sale.

---

## 4. Desired State and the Reconciliation Loop

The big idea behind modern orchestration is **declarative** management. You do not say "start a container on host 2". You say "I want 3 copies of orders-api, each with 100 millicores of CPU and 128 MiB of memory". The orchestrator stores that wish and keeps working until reality matches it.

Kubernetes does this with **controllers**. A controller is a loop that watches the desired state, looks at the actual state, and takes small actions to close the gap. Then it looks again, forever.

![The reconciliation loop from top to bottom: you declare replicas: 3 in a YAML file. The API server stores it in etcd. The controller compares the desired count of 3 with the actual count of 2, highlighted in yellow. The controller acts and creates one new pod. The actual state is now 3 pods running again, shown in black. A dashed arrow labelled watched again goes from the actual state back to the controller compare step.](../images/kubernetes-container-orchestration/1796028138537-249706184.png)

*Controllers never stop comparing what you asked for with what is really running.*

> 💡 **Imperative vs declarative**
> 
> An imperative script is a list of steps: pull, remove, run. If one step fails halfway, the system is left in an unknown state. A declarative spec is a target. If anything drifts away from it, for any reason, the controller pulls it back. That is why the same YAML file can be applied ten times safely.

---

## 5. Hands On: Orchestration in a Few Lines of YAML

Here is the orders API described for Kubernetes. We use the public `nginx:1.27` image as a stand in for Samar's app, so you can run the same file yourself.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders-api
  labels:
    app: orders-api
spec:
  replicas: 3
  selector:
    matchLabels:
      app: orders-api
  template:
    metadata:
      labels:
        app: orders-api
    spec:
      topologySpreadConstraints:
        - maxSkew: 1
          topologyKey: kubernetes.io/hostname
          whenUnsatisfiable: ScheduleAnyway
          labelSelector:
            matchLabels:
              app: orders-api
      containers:
        - name: orders-api
          image: nginx:1.27
          ports:
            - containerPort: 80
          resources:
            requests:
              cpu: 100m
              memory: 128Mi
            limits:
              memory: 256Mi
          readinessProbe:
            httpGet:
              path: /
              port: 80
            periodSeconds: 5
          livenessProbe:
            httpGet:
              path: /
              port: 80
            initialDelaySeconds: 10
            periodSeconds: 10
---
apiVersion: v1
kind: Service
metadata:
  name: orders-api
spec:
  selector:
    app: orders-api
  ports:
    - port: 80
      targetPort: 80
```

*orders.yaml: a Deployment for three copies and a Service that gives them one stable name.*

- **replicas: 3:** the desired count. This replaces the host list in the bash script.
- **topologySpreadConstraints:** asks the scheduler to spread the copies across nodes, so one dead machine cannot take out two of three. This one field would have saved the Diwali sale.
- **resources.requests:** tells the scheduler how much CPU and memory each copy needs, so it only picks nodes with room.
- **readinessProbe and livenessProbe:** health checks. A copy that fails readiness gets no traffic, and one that fails liveness gets restarted.
- **Service:** a stable name, `orders-api`, that load balances across whichever pods are ready right now.

#### Apply it and look

```bash
kubectl apply -f orders.yaml
kubectl get pods -l app=orders-api -o wide
```

On a three worker kind cluster the output looks like this; your pod names, IPs and node names will differ.

```plaintext
deployment.apps/orders-api created
service/orders-api created
NAME                          READY   STATUS    RESTARTS   AGE   IP           NODE           NOMINATED NODE   READINESS GATES
orders-api-6d8f9c7b54-x2kqp   1/1     Running   0          21s   10.244.1.4   lab-worker     <none>           <none>
orders-api-6d8f9c7b54-m7rtz   1/1     Running   0          21s   10.244.2.3   lab-worker2    <none>           <none>
orders-api-6d8f9c7b54-hv9wc   1/1     Running   0          21s   10.244.3.5   lab-worker3    <none>           <none>
```

Three copies, three different nodes, and Samar never chose a machine.

#### Self healing and scaling

```bash
kubectl delete pod orders-api-6d8f9c7b54-x2kqp
kubectl get pods -l app=orders-api
kubectl scale deployment orders-api --replicas=6
kubectl get deployment orders-api
```

```plaintext
pod "orders-api-6d8f9c7b54-x2kqp" deleted
NAME                          READY   STATUS    RESTARTS   AGE
orders-api-6d8f9c7b54-hv9wc   1/1     Running   0          3m12s
orders-api-6d8f9c7b54-m7rtz   1/1     Running   0          3m12s
orders-api-6d8f9c7b54-qz5lb   1/1     Running   0          7s
deployment.apps/orders-api scaled
NAME         READY   UP-TO-DATE   AVAILABLE   AGE
orders-api   6/6     6            6           3m40s
```

The deleted pod was replaced by `qz5lb` within seconds, because the controller saw 2 of 3 and acted. Scaling to 6 was one command, and the Service picked up the new copies on its own.

---

## 6. Orchestrators Compared

Kubernetes is not the only option. Here is how the common choices differ.

|  | Kubernetes | Amazon ECS | Docker Swarm mode | HashiCorp Nomad |
|---|---|---|---|---|
| Where it runs | Anywhere: EKS, AKS, GKE, on premises | AWS only | Anywhere Docker Engine runs | Anywhere, single binary |
| Unit of work | Pod | Task | Service task | Job and task group |
| Learning curve | Steep | Moderate | Gentle | Moderate |
| Ecosystem | Very large, CNCF projects | AWS services | Small | Smaller, HashiCorp tools |
| Runs non container work | Mostly containers | Containers only | Containers only | Containers, VMs, plain binaries |
| Typical fit | Most companies, multi cloud | AWS heavy teams wanting less to run | Small setups | Mixed workloads |

Kubernetes became the default because it is open source, runs on every major cloud as a managed service, and has an enormous ecosystem of tools built around its API. That is why this course spends 23 modules on it.

---

## 7. Samar's Diwali Sale, Replayed Properly

Three months later the team moved the platform to Amazon EKS with 6 worker nodes. During the New Year sale one node failed at 9:15 PM. This time the sequence looked like this.

![What happens when a node fails, in two rows. First row: the node dies and its kubelet stops reporting. After about a minute the node is marked NotReady. After a 300 second toleration the pods on it are evicted, highlighted in yellow. Second row: the ReplicaSet sees 2 of 3 pods and creates a new pod, highlighted in yellow. The scheduler picks a healthy node. The kubelet on that node starts the pod and the count is 3 of 3 again, shown in black.](../images/kubernetes-container-orchestration/1796028139482-606058983.png)

*Recovery from a dead node is automatic. The spread constraint keeps users served while this happens.*

1. **Detect:** the kubelet on the failed node stopped sending heartbeats, and the node became *NotReady* within about a minute.
2. **Keep serving:** the other two orders-api pods sat on different nodes. Once the node went NotReady, Kubernetes marked its pod as not ready and the Service stopped sending traffic there, so checkouts kept working on the healthy copies.
3. **Evict:** after the default 300 second toleration for an unreachable node, Kubernetes evicted the pods on it.
4. **Replace:** the ReplicaSet controller saw 2 of 3 and created a new pod, the scheduler placed it on a node with free memory, and the kubelet started it.
5. **Report:** an alert on *node NotReady* reached Samar's phone. Samar replied from the couch and replaced the node the next morning.

Failed checkouts that night: 14 requests in the first minute, all retried successfully by the app, compared with about 1,900 at Diwali. Time spent by a human during the incident: about two minutes, most of it reading the alert.

---

## 8. Common Myths

**✅ Pros**

- Reality: orchestration is a general idea; Kubernetes is the most popular implementation.
- Reality: an orchestrator heals and scales, but only if you give it health checks and resource requests.
- Reality: Docker still builds and runs images; the orchestrator manages them across machines.
- Reality: a small team can use a managed service like EKS, AKS or GKE and skip running the control plane.

**❌ Cons**

- Myth: container orchestration and Kubernetes are the same word.
- Myth: once you use Kubernetes, nothing ever goes down.
- Myth: Kubernetes replaces Docker completely.
- Myth: only giant companies with huge platform teams need orchestration.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No resource requests | The scheduler packs pods blindly and nodes run out of memory | Set CPU and memory requests on every container |
| No readiness or liveness probes | Hung pods keep receiving traffic and are never restarted | Add both probes with sensible timings |
| Running only one replica | Any restart or node failure means downtime | Run at least 2 or 3 replicas for anything users touch |
| All replicas on one node | One node failure takes the whole service down | Use topology spread constraints or pod anti affinity |
| Fixing things with kubectl edit in production | The cluster drifts away from the YAML in Git | Change the YAML and apply it again |

---

## 10. Interview Questions on This Topic

Expect this early in a Kubernetes interview, often as a warm up that quietly checks whether you understand why Kubernetes exists.

| Question | What a strong answer includes |
|---|---|
| What is container orchestration? | Automated scheduling, healing, scaling, networking and rollouts of containers across a cluster |
| Why is Docker alone not enough? | Docker manages one host; it cannot reschedule containers when a machine dies |
| What does declarative mean here? | You describe desired state and controllers reconcile actual state to it |
| What happens when a node dies? | NotReady, eviction after the toleration, ReplicaSet creates new pods, scheduler places them |
| Name some orchestrators other than Kubernetes | Amazon ECS, Docker Swarm mode, HashiCorp Nomad, with one line on when each fits |

#### A weak answer and a strong one

> Container orchestration is Kubernetes. It is used to manage containers.

> Container orchestration is the automation of running containers across many machines: placing them on nodes with capacity, restarting or rescheduling them when they fail, scaling copies, giving them stable names and rolling out new versions safely. Kubernetes does this declaratively with controllers that reconcile desired and actual state. ECS, Swarm and Nomad solve the same problem differently. In my last project we spread three replicas across nodes, so a node failure during a sale caused no failed requests.

The strong answer lists the jobs, explains the mechanism, shows awareness of alternatives and ends with a real outcome.

---

## 11. Try This Today

You can watch an orchestrator heal itself on your laptop in about 20 minutes, for free, with kind (Kubernetes in Docker).

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: worker
  - role: worker
  - role: worker
```

*kind-lab.yaml: one control plane node and three worker nodes, each running as a Docker container.*

1. Install Docker Desktop (or Docker Engine), `kubectl` and `kind`.
2. Create the cluster with `kind create cluster --name lab --config kind-lab.yaml`.
3. Save the orders.yaml file from section 5 and run `kubectl apply -f orders.yaml`.
4. Run `kubectl get pods -o wide` and check that the three pods landed on different workers.
5. Delete one pod and watch a new one appear with `kubectl get pods -w`.
6. Simulate a dead machine with `docker stop lab-worker2`, then watch `kubectl get nodes` show NotReady and, after about five minutes, a replacement pod on another worker.
7. Clean up with `kind delete cluster --name lab`.

---

## 12. Key Takeaways

- Container orchestration runs, places, heals, scales and connects containers across a cluster of machines.
- Docker alone manages one host; an orchestrator treats many hosts as one pool.
- Kubernetes works declaratively: you set the desired state and controllers keep reconciling reality to it.
- Resource requests, health probes, multiple replicas and spread constraints are what make self healing actually work.
- Kubernetes, ECS, Swarm and Nomad solve the same problem; Kubernetes is the most widely used.
- Next up is **Kubernetes Features**, which walks through the specific features Kubernetes gives you for each of these orchestration jobs.
