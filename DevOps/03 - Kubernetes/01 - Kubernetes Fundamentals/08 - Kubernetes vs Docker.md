# Kubernetes vs Docker

*Kubernetes › Kubernetes Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-kubernetes-vs-docker

Aarav was a backend engineer at a cloud kitchen ordering startup in Hyderabad. The whole platform ran on one large EC2 instance: an API container, a worker container, Redis and PostgreSQL, all started with a single `docker compose up -d`. It was simple, and for two years it was enough.

Then came the Diwali weekend sale. Orders jumped to five times the normal rate, the instance sat at 100% CPU, and the API started timing out. There was no quick way to add a second machine, because Compose only knows about one host. For 40 minutes customers saw failed payments, and the founders later estimated about ₹3.2 lakh in lost orders. On Monday the engineering manager announced, "We are replacing Docker with Kubernetes." Aarav spent that evening worried that every Dockerfile would have to be thrown away. That worry came from a very common confusion, and this topic clears it up.

![Map of this topic. A black header node reads Kubernetes vs Docker and points to six parts. The real difference, one host versus a cluster, in yellow. Same app, two ways, a Compose file versus a manifest, in yellow. What Docker does, build, ship and run. Choosing well, when Docker is enough. How they fit together, images, CRI and containerd. And interview questions, what they really ask, in grey.](../images/kubernetes-kubernetes-vs-docker/1796028304377-947974089.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. The Real Difference

> 💡 **In one line**
> 
> Docker builds container images and runs containers on one machine, while Kubernetes takes those same images and runs, scales, heals and updates them across a whole cluster of machines; they work at different levels, so the real question is not Docker or Kubernetes but Docker alone or Docker plus Kubernetes.

"Kubernetes vs Docker" sounds like two products fighting for the same job. It is closer to comparing an engine with a fleet manager. The engine makes one car move. The fleet manager decides which cars go where, replaces broken ones and adds more during rush hour. You need an engine either way.

The tool that really competes with Kubernetes is **Docker Swarm**, the orchestration mode built into Docker Engine. Swarm is still available, but Kubernetes won the orchestration space, and every major cloud now sells a managed Kubernetes service: Amazon EKS, Azure Kubernetes Service and Google Kubernetes Engine.

---

## 2. What Docker Does

Docker covers the first half of a container's life: packaging and running it on a single host. These are the commands Aarav's team used every day. The outputs are from Docker Engine on an Ubuntu 24.04 VM; your IDs will differ.

```bash
docker build -t ghcr.io/swiftbite/api:2.3.0 .
docker push ghcr.io/swiftbite/api:2.3.0
docker run -d --name api -p 8080:8080 --restart always ghcr.io/swiftbite/api:2.3.0
docker ps
```

*Build an image, push it to a registry, run one container with a restart policy, and list running containers.*

```plaintext
CONTAINER ID   IMAGE                         COMMAND                  CREATED         STATUS         PORTS                    NAMES
8f2c1d9a7b3e   ghcr.io/swiftbite/api:2.3.0   "java -jar /app/api.…"   6 seconds ago   Up 5 seconds   0.0.0.0:8080->8080/tcp   api
```

For several containers together, Docker Compose reads a `compose.yaml` and starts everything in one go.

```yaml
services:
  api:
    image: ghcr.io/swiftbite/api:2.3.0
    ports:
      - "8080:8080"
    environment:
      DB_HOST: db
    depends_on:
      - db
    restart: always
  db:
    image: postgres:17
    environment:
      POSTGRES_PASSWORD: change-me
    volumes:
      - pgdata:/var/lib/postgresql/data
    restart: always
volumes:
  pgdata:
```

*compose.yaml: the API and PostgreSQL on one host, with a named volume for the database files.*

- **Build:** `docker build` turns a Dockerfile into an image with layers.
- **Ship:** `docker push` uploads the image to a registry such as Docker Hub, Amazon ECR or GitHub Container Registry.
- **Run:** `docker run` and `docker compose up` start containers on the machine where you type them.
- **Restart:** `restart: always` brings a crashed container back, but only on that same machine.

Notice the limit. Every command here acts on one Docker host. If that host dies, everything on it dies with it.

---

## 3. What Kubernetes Adds

Kubernetes starts where a single host stops. You give it a cluster of nodes and a description of what should run, and it takes care of the rest.

| Need | Docker on one host | Kubernetes on a cluster |
|---|---|---|
| Run 4 copies of the API | Start 4 containers by hand or with Compose | replicas: 4 in a Deployment |
| A server dies | Every container on it is gone | Pods are recreated on healthy nodes |
| Traffic grows 5x | Buy a bigger machine and migrate | HorizontalPodAutoscaler adds Pods, node autoscaling adds nodes |
| Release a new version | Stop and start containers, often with a gap | Rolling update with readiness probes |
| Find another service | Compose network name on one host | Service name with cluster DNS across all nodes |
| Secrets and config | Environment variables and files | Secret and ConfigMap objects |

Kubernetes does not build images. It has no equivalent of `docker build`. It expects images to already exist in a registry, and that is exactly where Docker comes back in.

---

## 4. How They Fit Together

Here is the path an image takes from Aarav's laptop to a running container on an EKS node.

![Path of an image in two rows. First row: a Dockerfile is built with docker build. The registry, in yellow, holds the OCI image. kubectl apply sends a Deployment that uses the image. Second row: the kubelet on the node receives the Pod. containerd, in yellow, is called via CRI. runc, in black, starts the container.](../images/kubernetes-kubernetes-vs-docker/1796028305574-184556603.png)

*Docker builds the image. On the node, Kubernetes runs it through containerd, not through Docker Engine.*

- **OCI image:** Docker builds images in the Open Container Initiative format. Any OCI compatible runtime can run them, so a Docker built image runs on Kubernetes unchanged.
- **CRI:** the Container Runtime Interface, the plug that lets the kubelet talk to a runtime.
- **containerd:** the runtime most managed clusters use, including EKS, AKS and GKE. Docker Engine itself also uses containerd underneath.
- **runc:** the low level tool that actually creates the container using Linux namespaces and cgroups.

#### The dockershim story

Early Kubernetes talked to Docker Engine through an adapter called **dockershim**. Docker Engine does not speak CRI, so this adapter had to live inside Kubernetes. It was removed in Kubernetes 1.24 in 2022. Headlines called it "Kubernetes drops Docker", which scared many teams. What actually changed was only the runtime on the nodes. Images built with Docker kept working, and developers kept using Docker on their laptops. Teams that truly need Docker Engine on nodes can use the separate `cri-dockerd` adapter.

You can see the runtime on any cluster you have access to. This output is from an EKS cluster with Amazon Linux 2023 nodes; your versions will differ.

```bash
kubectl get nodes -o custom-columns=NAME:.metadata.name,RUNTIME:.status.nodeInfo.containerRuntimeVersion
```

```plaintext
NAME                                         RUNTIME
ip-10-0-1-23.ap-south-1.compute.internal     containerd://1.7.27
ip-10-0-2-118.ap-south-1.compute.internal    containerd://1.7.27
ip-10-0-3-64.ap-south-1.compute.internal     containerd://1.7.27
```

> **Note**
> 
> On a Kubernetes node you debug containers with `crictl`, not `docker`. For example, `sudo crictl ps` lists running containers and `sudo crictl logs CONTAINER_ID` shows their output. In daily work you will mostly use `kubectl logs` instead.

---

## 5. Same App, Two Ways

Here is the API from the Compose file, rewritten as a Kubernetes manifest. The image line is identical. The database moved to Amazon RDS, which is common when a team moves to Kubernetes.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
spec:
  replicas: 4
  selector:
    matchLabels:
      app: api
  template:
    metadata:
      labels:
        app: api
    spec:
      containers:
        - name: api
          image: ghcr.io/swiftbite/api:2.3.0
          ports:
            - containerPort: 8080
          env:
            - name: DB_HOST
              value: swiftbite-db.abc123xyz.ap-south-1.rds.amazonaws.com
          readinessProbe:
            httpGet:
              path: /health
              port: 8080
          resources:
            requests:
              cpu: 500m
              memory: 512Mi
---
apiVersion: v1
kind: Service
metadata:
  name: api
spec:
  type: LoadBalancer
  selector:
    app: api
  ports:
    - port: 80
      targetPort: 8080
```

*api.yaml: four replicas spread across nodes, a health check, resource requests, and a cloud load balancer in front.*

| Compose idea | Kubernetes object | What changes |
|---|---|---|
| A service in compose.yaml | Deployment plus Service | Replicas run on many nodes, not one |
| ports: 8080:8080 | Service with port and targetPort | Traffic is load balanced across Pods |
| restart: always | Controllers and restartPolicy | Failed Pods can move to another node |
| environment | env, ConfigMap, Secret | Config and secrets are separate objects |
| volumes | PersistentVolumeClaim | Storage is requested from the cluster |

Then the commands change from `docker compose up -d` to `kubectl apply`. On the EKS cluster, Aarav could see the Pods land on different nodes.

```bash
kubectl apply -f api.yaml
kubectl get pods -l app=api -o wide
```

```plaintext
deployment.apps/api created
service/api created

NAME                   READY   STATUS    RESTARTS   AGE   IP            NODE                                        NOMINATED NODE   READINESS GATES
api-7c9d5b8f6d-2lkqx   1/1     Running   0          41s   10.0.1.87     ip-10-0-1-23.ap-south-1.compute.internal    <none>           <none>
api-7c9d5b8f6d-8vmtp   1/1     Running   0          41s   10.0.2.140    ip-10-0-2-118.ap-south-1.compute.internal   <none>           <none>
api-7c9d5b8f6d-qz4rn   1/1     Running   0          41s   10.0.3.29     ip-10-0-3-64.ap-south-1.compute.internal    <none>           <none>
api-7c9d5b8f6d-x6hjw   1/1     Running   0          41s   10.0.1.152    ip-10-0-1-23.ap-south-1.compute.internal    <none>           <none>
```

---

## 6. Choosing Well

Kubernetes is powerful, but it is not free. A control plane, node groups, networking and upgrades all need time and money. Plenty of good products run happily on Docker alone.

![Decision flow from top to bottom. A black node says a new app to run. A yellow question asks whether it fits on one server with no need for failover. If yes, use Docker and Compose, which is simple, cheap and fast. If no, a second yellow question asks whether there are many services on many nodes that need scaling and self healing. If yes, use Kubernetes, in black, with EKS, AKS, GKE or a self run cluster. If no, in grey, use simpler managed runners such as Amazon ECS, Google Cloud Run or Azure Container Apps.](../images/kubernetes-kubernetes-vs-docker/1796028306877-439426264.png)

*Start simple. Move to Kubernetes when one host or a simple runner can no longer meet the need.*

> 💡 **A useful rule**
> 
> If losing one server would take the whole product down and that is not acceptable, or if you run many services that release independently, Kubernetes starts to pay for itself. Before that point, Docker with Compose, or a managed container runner, is often the wiser choice.

---

## 7. Aarav's Sale Weekend, Replayed Properly

The move to EKS took six weeks. Not a single Dockerfile was rewritten.

1. **Keep the images:** the same `docker build` and `docker push` steps, now pushing to Amazon ECR with version tags.
2. **Translate the Compose file:** the API and worker became Deployments and Services, and PostgreSQL moved to Amazon RDS.
3. **Add health checks:** readiness probes on `/health`, so Pods get traffic only when ready.
4. **Spread the load:** three nodes across three availability zones in the Mumbai region, with the API at four replicas.
5. **Scale on demand:** a HorizontalPodAutoscaler on CPU, plus node autoscaling for extra capacity.
6. **Keep Docker on laptops:** developers still run `docker compose up` locally for fast feedback.

At the next big sale, traffic hit six times the normal rate. The autoscaler grew the API from 4 Pods to 12, two extra nodes joined, and when one node was replaced in the middle of the evening, its Pods simply came up elsewhere. Zero failed orders. Docker had not been replaced at all. It had been given a fleet manager.

---

## 8. Common Myths

**✅ Pros**

- Reality: Kubernetes runs any OCI image, and Docker builds OCI images, so Dockerfiles keep working.
- Reality: Docker and Kubernetes solve different problems and are usually used together.
- Reality: removing dockershim changed only the node runtime, not how you build images.
- Reality: small apps on one server are often better off with Docker and Compose.

**❌ Cons**

- Myth: moving to Kubernetes means rewriting every Dockerfile.
- Myth: you must choose either Docker or Kubernetes.
- Myth: Kubernetes stopped supporting Docker images in 1.24.
- Myth: every serious app needs Kubernetes from day one.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running docker ps on a Kubernetes node | Command not found, or it shows nothing useful | Use kubectl, or crictl on the node |
| Building images only on the local machine | Nodes cannot pull the image, Pods sit in ImagePullBackOff | Push to a registry the cluster can reach |
| Copying Compose depends_on thinking | Kubernetes has no start order between Deployments | Make apps retry connections and use readiness probes |
| Moving a tiny app to Kubernetes early | More cost and complexity than the app needs | Start with Docker or a managed runner |
| Keeping the database in a plain Deployment | Data is lost when the Pod moves | Use a managed database or a StatefulSet with volumes |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Kubernetes vs Docker, what is the difference? | Different layers: Docker builds and runs on one host, Kubernetes orchestrates a cluster |
| Does Kubernetes still use Docker? | dockershim removed in 1.24, nodes use containerd or CRI-O, Docker built images still run |
| What actually competes with Kubernetes? | Docker Swarm, Nomad, and managed runners like ECS |
| How would you move a Compose app to Kubernetes? | Same images, Deployments and Services, config and secrets, probes, managed database |
| When would you not use Kubernetes? | Small app on one host, small team, simpler managed options fit |

#### A weak answer and a strong one

> Docker is old and Kubernetes is the new version of it, so companies are moving from Docker to Kubernetes.

> They work at different layers. Docker builds OCI images and runs containers on one host. Kubernetes takes those images and schedules them across a cluster, with self healing, scaling and rolling updates. Since 1.24 nodes run containerd or CRI-O instead of Docker Engine, but Docker built images run unchanged. In my last team we kept our Dockerfiles, moved from Compose on one VM to EKS, and the API scaled from 4 to 12 Pods during a sale.

The strong answer explains the layers, gets the dockershim detail right and ends with a real migration the candidate can talk about.

---

## 11. Try This Today

See both worlds on one laptop in about 30 minutes, for free.

- **Docker alone:** run `docker run -d --name web -p 8080:80 nginx:1.27`, then `docker ps`. Stop it with `docker rm -f web` and notice that nothing brings it back.
- **Create a cluster:** install kind and run `kind create cluster --name lab`. Each Kubernetes node is itself a Docker container, which you can see with `docker ps`.
- **Same image in Kubernetes:** run `kubectl create deployment web --image=nginx:1.27 --replicas=3`, then delete one Pod with `kubectl delete pod` and watch a new one appear in `kubectl get pods -w`.
- **Check the runtime:** run `kubectl get nodes -o wide` and read the CONTAINER-RUNTIME column.
- **Clean up:** `kind delete cluster --name lab`.

---

## 12. Key Takeaways

- Docker builds images and runs containers on one host; Kubernetes runs those images across a cluster.
- The real alternative to Kubernetes is an orchestrator like Docker Swarm, not Docker itself.
- Docker builds OCI images, so they run on Kubernetes unchanged, even though nodes now use containerd or CRI-O.
- Compose services map to Deployments and Services, with scaling, self healing and rolling updates added.
- Choose Kubernetes when one host or a simple runner can no longer meet your needs.
- Next up is **Kubernetes Use Cases**, which shows where companies actually run Kubernetes and the kinds of workloads it handles well.
