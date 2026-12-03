# containerd

*Docker › Docker Internals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-containerd

Samar was an SRE at a food delivery company in Gurugram, one of three engineers on call for an Amazon EKS cluster of 40 nodes running about 1,200 pods. Over the summer the team had moved its nodes to Amazon Linux 2023 images. Nothing looked different from the outside. Deployments worked, dashboards were green, and nobody touched the runbooks.

Then on a Friday at 8:40 PM, right in the dinner peak, new pods for the orders service sat in `ContainerCreating` on six nodes. Samar connected to one node and typed the first line of the runbook, `docker ps`. The answer was `command not found`. Docker was simply not installed any more. It took 35 minutes of searching to find where the containers actually lived and read the real error, and the business estimated around ₹6 lakh of failed orders in that window. The thing Samar had never needed to know about was **containerd**.

![Map of this topic. At the top, in black, the header containerd. Below it six parts in two rows: what containerd is, the runtime under Docker. ctr, nerdctl and crictl, three ways to talk to it. Where it sits, between dockerd, the shim and runc. Under Kubernetes, CRI and Samar's incident. Shims and restarts, why containers stay up. And interview questions with common mistakes.](../images/docker-containerd/1796028339337-363268599.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What containerd Is

> 💡 **In one line**
> 
> containerd is a container runtime daemon that pulls and stores images, prepares container file systems, and starts and supervises containers through a low level runtime such as runc, for clients like Docker and Kubernetes.

Docker originally did everything inside one big daemon. In 2016 Docker split the core runtime work out into containerd and later donated it to the Cloud Native Computing Foundation, where it became a graduated project in 2019. Today containerd is the runtime underneath Docker Engine, and it is also the default runtime on Amazon EKS, Google GKE and Azure AKS nodes, talking to the kubelet directly with no Docker in between.

The important mental shift: Docker is a developer friendly product built on top of containerd. Kubernetes skips the product and uses the runtime directly. So whether you use Docker on a laptop or Kubernetes in production, the same containerd is usually doing the real work.

> Docker is the friendly front desk. containerd is the kitchen where the containers are actually made.

---

## 2. Where containerd Sits in the Stack

When you type `docker run nginx`, the request passes through several programs, each with a narrow job.

![Diagram of the Docker stack in two rows. Top row from left to right: the docker CLI, running docker run nginx. Then dockerd, which handles the API, networks and builds. Then containerd, in yellow, which manages images, snapshots and tasks. containerd points down to the second row: containerd-shim-runc-v2, in yellow, one per container. Then runc, which creates the container and then exits. Finally, in black, the container process, nginx with PID 2209.](../images/docker-containerd/1796028340388-190155232.png)

*dockerd hands the container work to containerd, which starts a shim, which uses runc once to create the container.*

- **docker CLI:** turns your command into a REST call on `/var/run/docker.sock`.
- **dockerd:** owns the Docker API, networks, volumes, builds through BuildKit, and logging drivers.
- **containerd:** pulls images, stores their content, prepares snapshots and manages the container lifecycle. It listens on `/run/containerd/containerd.sock` with a gRPC API.
- **containerd-shim-runc-v2:** a small process that stays alive next to each container, keeps its stdin and stdout open and collects its exit code.
- **runc:** the OCI runtime that sets up namespaces and cgroups, starts the process and exits. The next topic covers it in detail.

---

## 3. Inside containerd: The Main Parts

containerd is built from plugins, and each one does a single job. You will see their names in logs and error messages, so they are worth knowing.

| Part | What it does | Where you notice it |
|---|---|---|
| Content store | Keeps image blobs, layers and manifests by sha256 digest | /var/lib/containerd/io.containerd.content.v1.content |
| Images | Maps names like nginx:1.27 to manifests in the content store | ctr images ls |
| Snapshotter | Unpacks layers into file systems, overlayfs by default | The same copy on write layers from the last topic |
| Containers | Stored metadata: image, spec, runtime, labels | ctr containers ls |
| Tasks | The running process of a container, with a PID and status | ctr tasks ls |
| Namespaces | Separate clients on one daemon, such as moby and k8s.io | ctr namespaces ls |
| CRI plugin | Speaks the Kubernetes Container Runtime Interface | crictl and kubelet errors |

Two ideas trip up beginners. First, a **container** in containerd is only metadata; the running process is a separate object called a **task**. Second, containerd **namespaces** have nothing to do with Linux kernel namespaces. They are just labels that keep Docker's objects (namespace `moby`) apart from Kubernetes objects (namespace `k8s.io`) on the same daemon.

---

## 4. Shims, and Why Containers Survive Restarts

Each running container has its own shim process. Look at them on a Docker host. The outputs below come from an Ubuntu 24.04 server running Docker Engine with one nginx container; IDs and PIDs will differ on yours.

```bash
pgrep -a containerd-shim
ps -o pid,ppid,comm -p "$(docker inspect -f '{{.State.Pid}}' web)"
```

```plaintext
2187 /usr/bin/containerd-shim-runc-v2 -namespace moby -id 4b1f9c2e7d3a6b8f0c1e5d9a2b7c4f6e8d0a3b5c7e9f1d2a4c6b8e0f2a4c6e8d -address /run/containerd/containerd.sock
    PID    PPID COMMAND
   2209    2187 nginx
```

The nginx process has the shim as its parent, not containerd and not dockerd. That design has a big practical benefit: you can restart or upgrade containerd and the running containers keep going, because the shims hold them. When containerd comes back, it reconnects to the shims.

```bash
sudo systemctl restart containerd
docker ps --format '{{.Names}}\t{{.Status}}'
```

```plaintext
web	Up 3 hours
```

dockerd is different. By default, stopping dockerd also stops your containers. To keep them running during a Docker Engine upgrade, turn on **live restore** in `/etc/docker/daemon.json` and reload the daemon. Live restore does not work with Swarm mode.

```json
{
  "live-restore": true
}
```

*/etc/docker/daemon.json. Apply it with sudo systemctl reload docker.*

---

## 5. Talking to containerd: ctr, nerdctl and crictl

There are three command line tools, and each one is built for a different person.

| Tool | Made for | Feels like | Ships with |
|---|---|---|---|
| ctr | Debugging containerd itself | Low level, few safety nets | containerd |
| nerdctl | People who want Docker style commands on plain containerd | docker run, docker ps, compose | Separate download |
| crictl | Debugging Kubernetes nodes through CRI | Pods and containers as the kubelet sees them | cri-tools, on most managed node images |

#### Looking at Docker's containers with ctr

```bash
sudo ctr namespaces ls
sudo ctr -n moby tasks ls
```

```plaintext
NAME   LABELS
k8s.io
moby
TASK                                                                PID     STATUS
4b1f9c2e7d3a6b8f0c1e5d9a2b7c4f6e8d0a3b5c7e9f1d2a4c6b8e0f2a4c6e8d    2209    RUNNING
```

Without `-n`, ctr looks in the namespace called `default`, which is usually empty. That is the most common reason people think ctr shows nothing.

#### Running a container with ctr alone

```bash
sudo ctr images pull docker.io/library/nginx:1.27
sudo ctr run -d docker.io/library/nginx:1.27 web2
sudo ctr tasks ls
```

*ctr needs the full image reference, including docker.io/library/ for official images.*

This proves the point of the whole topic: containerd can pull and run a container with no Docker daemon involved at all. ctr gives the container only a loopback interface unless you pass `--net-host`, and it publishes no ports, which is why it is a debugging tool and not a daily driver.

---

## 6. containerd Under Kubernetes

Kubernetes removed its built in Docker support, called dockershim, in version 1.24. Since then the kubelet talks to the runtime only through the **Container Runtime Interface**, a gRPC API. containerd implements CRI with a built in plugin, so the kubelet connects straight to `containerd.sock`.

![Diagram of a pod start on a Kubernetes node in two rows. Top row: the kubelet, which wants a pod running. It calls CRI over gRPC, in yellow, on containerd.sock. That reaches the CRI plugin, in yellow, inside containerd. The CRI plugin points down to the second row: the pod sandbox, a pause container that holds the pod IP. Then, in black, the app containers, each started through a shim and then runc.](../images/docker-containerd/1796028341167-431524754.png)

*The kubelet never sees Docker. It asks containerd's CRI plugin for a sandbox, then for each container.*

For each pod, containerd first creates a **sandbox**: a tiny pause container that holds the pod's network namespace, with the CNI plugin giving it an IP address. Then it creates the app containers inside that sandbox. If the network step fails, the pod stays in `ContainerCreating` forever, which is exactly what Samar saw.

On a self managed node the kubelet and containerd must agree on the cgroup driver. With containerd 2.x the setting lives here:

```plaintext
version = 3

[plugins.'io.containerd.cri.v1.runtime'.containerd.runtimes.runc]
  runtime_type = 'io.containerd.runc.v2'

[plugins.'io.containerd.cri.v1.runtime'.containerd.runtimes.runc.options]
  SystemdCgroup = true
```

*/etc/containerd/config.toml on a node using the systemd cgroup driver. containerd 1.7 used a different plugin path, so match the docs to your version.*

crictl is the tool for nodes. Point it at containerd once and it shows what the kubelet sees.

```yaml
runtime-endpoint: unix:///run/containerd/containerd.sock
image-endpoint: unix:///run/containerd/containerd.sock
timeout: 10
```

*/etc/crictl.yaml*

---

## 7. Samar's Incident, Replayed Properly

Two weeks later the same kind of alert fired. This time Samar had a new runbook, and the whole diagnosis took about 4 minutes.

1. **Confirm the runtime:** `kubectl get nodes -o wide` shows `containerd://2.1.5` in the CONTAINER-RUNTIME column, so no Docker commands.
2. **Check the pods on the node:** `sudo crictl pods --state NotReady` lists the stuck sandboxes.
3. **Read the runtime's own logs:** `sudo journalctl -u containerd --since '10 min ago'` shows why the sandbox failed.
4. **Fix the real cause:** the subnet had run out of free IP addresses, so the team added capacity in the VPC CNI configuration.
5. **Verify:** `sudo crictl ps --name orders-api` shows the containers *Running*, and the pods go Ready.

```bash
sudo crictl pods --state NotReady
sudo journalctl -u containerd --since '10 min ago' | grep -m1 'failed to setup network'
```

```plaintext
POD ID              CREATED             STATE               NAME                          NAMESPACE           ATTEMPT             RUNTIME
b81c4e2a9f0d3       3 minutes ago       NotReady            orders-api-7d9f8c6b5-x2k4p    orders              0                   (default)
Nov 28 20:41:07 ip-10-0-14-22 containerd[812]: level=error msg="RunPodSandbox for &PodSandboxMetadata{Name:orders-api-7d9f8c6b5-x2k4p,Namespace:orders,Attempt:0,} failed, error" error="failed to setup network for sandbox: plugin type=\"aws-cni\" name=\"aws-cni\" failed (add): add cmd: failed to assign an IP address to container"
```

> 💡 **What changed for Samar**
> 
> The cluster was the same, and so was the problem. What changed was knowing that on a modern node the containers belong to containerd, that crictl is the window into them, and that journalctl -u containerd holds the error the kubelet only summarises.

---

## 8. Common Myths

**✅ Pros**

- Reality: Kubernetes dropped dockershim, but images built with Docker run fine on containerd because both follow the OCI image spec.
- Reality: containerd ships inside Docker Engine, so every Docker host already runs it.
- Reality: restarting containerd leaves running containers alone because each one is held by a shim.
- Reality: ctr is for debugging; nerdctl or Docker are better for daily use.

**❌ Cons**

- Myth: Kubernetes stopped supporting Docker images.
- Myth: containerd is a Docker competitor you install instead of Docker.
- Myth: restarting the runtime kills every container on the host.
- Myth: ctr is a drop in replacement for the docker command.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running docker ps on a Kubernetes node | Command not found, or an empty list | Use crictl ps and crictl pods |
| Using ctr without -n | It looks in the default namespace and shows nothing | Use -n moby for Docker or -n k8s.io for Kubernetes |
| Mounting docker.sock in a node agent | Breaks once nodes no longer run Docker | Use the CRI socket or read /var/log/pods |
| Upgrading Docker without live restore | Every container restarts during the upgrade | Set live-restore in daemon.json first |
| Mismatched cgroup drivers | Pods restart randomly on self managed nodes | Set SystemdCgroup = true when the kubelet uses systemd |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is containerd? | CNCF graduated runtime daemon; images, snapshots, lifecycle; uses runc |
| How do Docker and containerd relate? | dockerd calls containerd over gRPC; containerd calls a shim and runc |
| What changed in Kubernetes 1.24? | dockershim removed; kubelet talks CRI to containerd or CRI-O |
| Why does a container survive a containerd restart? | The shim is its parent and keeps it running; containerd reconnects |
| How do you debug a pod stuck in ContainerCreating on a node? | crictl pods, crictl inspectp, journalctl -u containerd, check CNI and image pulls |

#### A weak answer and a strong one

> containerd is what Kubernetes uses now instead of Docker.

> containerd is the runtime daemon under Docker Engine and the default runtime on EKS, GKE and AKS. It stores images, prepares overlayfs snapshots and runs containers through a per container shim and runc. Kubernetes reaches it through the CRI plugin. On a node I debug with crictl and journalctl -u containerd, and I once found a stuck pod sandbox caused by the subnet running out of IPs that way.

---

## 11. Try This Today

You need any Linux machine or a free tier EC2 instance with Docker Engine installed. It takes about 20 minutes.

- **Step 1:** run `docker run -d --name web nginx:1.27`, then `pgrep -a containerd-shim` and match the ID to `docker ps --no-trunc`.
- **Step 2:** run `sudo ctr -n moby tasks ls` and find the same container as a task.
- **Step 3:** restart containerd with `sudo systemctl restart containerd` and confirm with `docker ps` that `web` never stopped.
- **Step 4:** pull and run nginx with ctr alone, as in section 5, then remove it with `sudo ctr tasks kill web2`, `sudo ctr tasks rm web2` and `sudo ctr containers rm web2`.
- **Bonus:** on a free kind or minikube cluster, open a shell on the node and run `crictl ps`.

---

## 12. Key Takeaways

- containerd is the runtime daemon that pulls images, prepares snapshots and runs containers, under both Docker and Kubernetes.
- The chain on a Docker host is CLI, dockerd, containerd, one shim per container, then runc.
- Shims keep containers alive through containerd restarts; dockerd needs live restore for the same safety.
- Use ctr with the right namespace for debugging, nerdctl for Docker style work, and crictl on Kubernetes nodes.
- Kubernetes talks to containerd through CRI, and pod sandboxes fail visibly in journalctl -u containerd.
- Next up is **runc**, which explains the small OCI runtime that containerd calls to actually create each container and why it exits right after.
