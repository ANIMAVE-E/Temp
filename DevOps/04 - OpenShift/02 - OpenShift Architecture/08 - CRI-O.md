# CRI-O

*OpenShift › OpenShift Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cri-o

Yuvan was a DevOps engineer at a fintech company in Hyderabad. The payments platform ran on OpenShift 4.18 in the company's own data centre. Before Diwali, the team added six new worker nodes so the `payments-api` Deployment could grow from 12 to 36 pods during the evening rush.

At 7:30 PM the autoscaler asked for 24 more pods. They were scheduled on the new nodes within seconds and then sat in `ContainerCreating` for 18 minutes. Card payments slowed, and about 2,300 checkouts failed before the pods came up. Yuvan used Docker for years, so the first move was to log into a node and type `docker ps`. The answer was `command not found`. There was no Docker on the node at all. The software actually running every container was something called CRI-O, and Yuvan had never looked at it.

![Map of this topic. A black header node reads CRI-O and points to six parts. What it is, built for Kubernetes. The stack, kubelet, conmon and crun. Why not Docker, runtimes compared. crictl on the node, ps, pods, images and logs. Image pulls, registries, auth and storage. Interview questions, what they really ask.](../images/openshift-cri-o/1796033207995-636035217.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CRI-O Actually Is

> 💡 **In one line**
> 
> CRI-O is a lightweight container runtime made only for Kubernetes: it implements the Container Runtime Interface so the kubelet can ask it to pull images, create pod sandboxes and start or stop containers, and it is the only runtime OpenShift uses on its nodes.

The name says what it does. **CRI** is the Container Runtime Interface, the gRPC API the kubelet uses to talk to any runtime. **O** stands for OCI, the Open Container Initiative standards for image formats and runtimes. CRI-O sits between the two: it speaks CRI on one side and runs OCI containers on the other.

CRI-O does nothing outside Kubernetes. There is no `crio run` for developers and no build command. That narrow scope is the point. Its releases follow Kubernetes releases, so CRI-O 1.31 goes with Kubernetes 1.31, which is what OpenShift 4.18 ships. Red Hat tests the exact pair together on every release.

> Docker is a tool for people. CRI-O is a tool for the kubelet.

---

## 2. The Stack: From Kubelet to Process

When the kubelet needs a container, the request passes through several small programs, each with one job.

![The container runtime stack in two rows. First row: the kubelet wants a pod running. It calls CRI over gRPC on the crio.sock socket. CRI-O, in yellow, handles images, storage and the pod sandbox. Second row: conmon, one per container. crun or runc, the OCI runtime. Final black node: the container process, inside namespaces and cgroups.](../images/openshift-cri-o/1796033213423-848487498.png)

*Each layer is small and replaceable. The container itself is just a Linux process.*

- **CRI-O:** receives CRI calls, pulls images, prepares storage with overlay layers and creates the pod sandbox, the shared network and IPC space for a pod's containers.
- **conmon:** a tiny monitor that CRI-O starts for each container. It holds the container's log file and exit code, so CRI-O itself can restart without killing your containers.
- **crun or runc:** the low level OCI runtime that actually calls the kernel to create namespaces and cgroups, then starts your process. Recent OpenShift releases use crun by default on new clusters, and runc is still supported.

This is why restarting CRI-O on a node does not stop running pods. The containers keep running under their conmon processes, and CRI-O picks them up again when it comes back.

---

## 3. Why OpenShift Uses CRI-O and Not Docker

Kubernetes removed its built in Docker support, called dockershim, in version 1.24. OpenShift had already moved to CRI-O in version 4.0. The table shows how the common runtimes compare.

|  | CRI-O | containerd | Docker Engine | Podman |
|---|---|---|---|---|
| Built for | Kubernetes only | Kubernetes and other platforms | Developers and single hosts | Developers, no daemon |
| Speaks CRI directly | Yes | Yes, through a plugin | No, needs cri-dockerd | No |
| Builds images | No | No, needs BuildKit | Yes | Yes, with Buildah |
| Where you meet it | OpenShift, some Kubernetes distributions | EKS, AKS, GKE, kind | Laptops, older servers | RHEL and Fedora laptops |
| Node CLI | crictl | crictl, ctr | docker | podman |

Images built with Docker or Podman run on CRI-O without any change, because all of them use the same OCI image format. Your Dockerfile does not care which runtime runs the result.

---

## 4. crictl: Your docker ps on the Node

`crictl` is the CLI for any CRI runtime, and RHCOS nodes come with it configured for CRI-O. Get onto a node with `oc debug node/NAME` and `chroot /host`. The outputs below are from an OpenShift 4.18 worker; your IDs and versions will differ.

#### Which runtime and version?

```bash
crictl version
```

```plaintext
Version:  0.1.0
RuntimeName:  cri-o
RuntimeVersion:  1.31.6
RuntimeApiVersion:  v1
```

You can see the same thing from your laptop without entering any node.

```bash
oc get nodes -o custom-columns=NAME:.metadata.name,RUNTIME:.status.nodeInfo.containerRuntimeVersion
```

```plaintext
NAME       RUNTIME
master-0   cri-o://1.31.6-3.rhaos4.18.el9
worker-7   cri-o://1.31.6-3.rhaos4.18.el9
```

#### What is running here?

```bash
crictl pods --name payments-api
crictl ps --name payments-api
```

*`crictl pods` lists pod sandboxes, `crictl ps` lists containers. Add `-a` to include exited ones.*

```plaintext
POD ID          CREATED          STATE   NAME                             NAMESPACE   ATTEMPT   RUNTIME
8c41d0f2a7b3e   12 minutes ago   Ready   payments-api-6d9f7c8b4-tq2wz     payments    0         (default)
CONTAINER       IMAGE           CREATED          STATE     NAME           ATTEMPT   POD ID          POD
2b7e9f1c4d6a8   3f1c9a7e2b4d1   11 minutes ago   Running   payments-api   0         8c41d0f2a7b3e   payments-api-6d9f7c8b4-tq2wz
```

#### Which images are cached, and how big?

```bash
crictl images | grep -E 'IMAGE|payments'
```

```plaintext
IMAGE                        TAG      IMAGE ID        SIZE
quay.io/acme/payments-api    latest   3f1c9a7e2b4d1   2.41GB
```

#### Other commands worth knowing

| Command | What it does | Docker habit it replaces |
|---|---|---|
| crictl logs CONTAINER_ID | Container logs, even if the API server is unreachable | docker logs |
| crictl inspect CONTAINER_ID | Full JSON: mounts, env, cgroup paths, PID | docker inspect |
| crictl exec -it CONTAINER_ID sh | Shell into a running container on this node | docker exec |
| crictl rmi --prune | Remove images no container is using | docker image prune |
| crictl stats | CPU and memory per container | docker stats |

> **Note**
> 
> Use crictl to look, not to manage. If you stop or delete a container with crictl, the kubelet simply recreates it, because the pod spec still asks for it.

---

## 5. How an Image Gets Pulled

Slow or failing pulls are the most common CRI-O problem you will meet, and they were Yuvan's problem. Here is what happens when the kubelet asks CRI-O for an image.

![Image pull flow in two rows. First row: a PullImage call arrives from the kubelet. CRI-O reads registries.conf for mirrors and blocked registries, in yellow. It checks policy.json for signature rules. Second row: auth comes from the global pull secret. CRI-O downloads the layers and skips ones it already has, in yellow. Final black node: the image is stored locally under /var/lib/containers.](../images/openshift-cri-o/1796033215184-275893001.png)

*Layers already on the node are reused, so small and stable images pull fast.*

| File on the node | What it controls | Who writes it on OpenShift |
|---|---|---|
| /etc/crio/crio.conf.d/ | CRI-O settings such as log level and default runtime | Machine Config Operator |
| /etc/containers/registries.conf | Registry mirrors, blocked and insecure registries | MCO, from the cluster image config and mirror sets |
| /etc/containers/policy.json | Which images must be signed | MCO, from the cluster image config |
| /var/lib/kubelet/config.json | Node wide registry credentials, the global pull secret | MCO, from the pull-secret in openshift-config |
| /var/lib/containers/storage | Image layers and container file systems | CRI-O itself |

The pull time is visible in the pod events, which is how Yuvan finally saw the problem.

```bash
oc get events -n payments --field-selector reason=Pulled -o custom-columns=MESSAGE:.message --no-headers | head -1
```

```plaintext
Successfully pulled image "quay.io/acme/payments-api:latest" in 6m12.405s (17m48.912s including waiting). Image size: 2412886016 bytes.
```

A 2.4 GB image took six minutes to download, and the pod waited almost 18 minutes in total because many pods on six fresh nodes were pulling over the same shared link at once.

---

## 6. Configuring CRI-O the OpenShift Way

Like the kubelet, CRI-O on OpenShift is configured through a custom resource, never by editing files on nodes. A `ContainerRuntimeConfig` selects a machine config pool, and the Machine Config Operator rolls the change out node by node.

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: ContainerRuntimeConfig
metadata:
  name: worker-crio-debug
spec:
  machineConfigPoolSelector:
    matchLabels:
      pools.operator.machineconfiguration.openshift.io/worker: ""
  containerRuntimeConfig:
    logLevel: debug
```

*Turn on debug logging for CRI-O on worker nodes while you investigate. Remove it afterwards.*

```bash
oc apply -f worker-crio-debug.yaml
oc get ctrcfg
oc adm node-logs worker-7 -u crio --since=-15m | tail -3
```

*`ctrcfg` is the short name. CRI-O logs live in the journal under the `crio` unit.*

The same resource can set other options, such as the default OCI runtime. Registry mirrors and blocked registries are not set here. They come from the cluster wide `image.config.openshift.io/cluster` resource and from `ImageDigestMirrorSet` objects, which the operator writes into `registries.conf` for you.

---

## 7. Yuvan's Diwali, Replayed Properly

After the incident, Yuvan traced the 18 minutes to image size and pull policy, not to OpenShift being slow.

1. **Read the events:** the Pulled messages showed six minute downloads and long waits on every new node.
2. **Check the node:** `crictl images` showed a 2.41 GB image, mostly build tools and test data that never ran in production.
3. **Shrink the image:** a multi stage build kept only the runtime and the app, bringing it to 380 MB.
4. **Pin by digest:** stop using `:latest` with `Always`, so nodes that already hold the image reuse it.
5. **Warm new nodes:** run a small DaemonSet with the payments image on the new workers before peak, so the layers are already cached.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments-api
  namespace: payments
spec:
  replicas: 12
  selector:
    matchLabels:
      app: payments-api
  template:
    metadata:
      labels:
        app: payments-api
    spec:
      containers:
        - name: payments-api
          image: quay.io/acme/payments-api@sha256:9a3c5e7f1b2d4c6e8f0a1b3c5d7e9f1a2b4c6d8e0f1a3b5c7d9e1f2a4b6c8d0e
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 500m
              memory: 768Mi
```

*A digest names one exact image, so IfNotPresent is safe: a cached copy is always the right one.*

In the rehearsal a week later, the autoscaler again added 24 pods on fresh nodes. The pull took 41 seconds and every pod was ready in under two minutes. On Diwali evening the payments dashboard showed no failed checkouts from capacity, and Yuvan spent the rush watching graphs instead of typing commands into a node.

> 💡 **What changed**
> 
> CRI-O was never the bottleneck. It did exactly what it was asked: download 2.4 GB on every new node. Once Yuvan understood how CRI-O pulls, caches and reuses layers, the fix was to give it less to pull and a reason to reuse what it had.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift nodes run CRI-O, and the docker command is not installed on RHCOS.
- Reality: images built with Docker or Podman are OCI images and run on CRI-O unchanged.
- Reality: restarting CRI-O leaves running containers alive because conmon keeps watching them.
- Reality: on OpenShift, CRI-O settings change through ContainerRuntimeConfig and the MCO.

**❌ Cons**

- Myth: OpenShift runs containers with Docker under the hood.
- Myth: you must rebuild images specially for CRI-O.
- Myth: restarting the runtime kills every pod on the node.
- Myth: you tune CRI-O by editing crio.conf on each node.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Looking for docker on nodes | Time lost during an incident | Use crictl after oc debug node and chroot /host |
| Deleting containers with crictl | The kubelet recreates them and you learn nothing | Change the pod or Deployment through the API |
| Huge images with latest and Always | Slow scale outs and surprise version changes | Small multi stage images pinned by digest |
| Editing registries.conf by hand | MCO marks the node degraded and reverts it | Use the cluster image config and ImageDigestMirrorSet |
| Leaving CRI-O on debug logging | Large journal volume on every node | Remove the ContainerRuntimeConfig after the investigation |

---

## 10. Interview Questions on This Topic

CRI-O questions check whether you know what really runs containers on OpenShift and how to debug below the API.

| Question | What a strong answer includes |
|---|---|
| What is CRI-O? | Kubernetes only runtime implementing CRI, runs OCI images, version matches Kubernetes |
| How does the kubelet talk to it? | CRI over gRPC on /var/run/crio/crio.sock |
| What are conmon and crun? | conmon monitors each container; crun or runc is the OCI runtime that creates the process |
| How do you debug containers on a node? | oc debug node, chroot /host, crictl ps, logs, inspect, journal for crio |
| Why is a pod stuck in ContainerCreating? | Slow or failing pulls, auth, mirrors, volume or network setup, read events then crictl |

#### A weak answer and a strong one

> CRI-O is like Docker but for OpenShift.

> CRI-O is a container runtime built only for Kubernetes. The kubelet calls it over the CRI gRPC socket, CRI-O pulls OCI images into containers storage, and for each container it starts conmon, which calls crun or runc to create the process with namespaces and cgroups. On a node I debug with crictl after oc debug. We once had pods stuck 18 minutes in ContainerCreating because of a 2.4 GB image, and fixed it with a multi stage build and digest pinning.

The strong answer explains the chain from kubelet to process, names the tools used on a real node and ends with a measured problem and fix.

---

## 11. Try This Today

Use Red Hat OpenShift Local, free with a Red Hat account, which runs a single node cluster on your laptop with about 9 GB of RAM for the VM.

- **Find the runtime:** run the custom columns command from section 4 and note the CRI-O version.
- **Get on the node:** run `oc debug node/NODE`, then `chroot /host` and `crictl version`.
- **Match a pod:** create a small nginx Deployment, then find its pod and container with `crictl pods` and `crictl ps`.
- **See conmon:** run `ps -ef | grep conmon | head -3` and spot one conmon per container.
- **Measure a pull:** read the Pulled event for your pod and note the image size and time.

---

## 12. Key Takeaways

- CRI-O is the Kubernetes only container runtime on every OpenShift node, and its version tracks Kubernetes.
- The chain is kubelet, CRI over a socket, CRI-O, conmon, then crun or runc creating the process.
- crictl replaces your docker habits on a node: ps, pods, images, logs and inspect.
- Pull speed depends on image size, pull policy and layer reuse, so small images pinned by digest scale out fastest.
- Change CRI-O and registry settings through ContainerRuntimeConfig and cluster image resources, never by hand.
- Next up is **OVN-Kubernetes**, which explains the network plugin that gives every pod CRI-O creates its IP address and connects it to the rest of the cluster.
