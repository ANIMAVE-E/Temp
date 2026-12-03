# Pods

*OpenShift › Pods & Workloads*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pods-2

Kashvi was the only DevOps engineer at a logistics startup in Chennai. The company ran 18 containers on two Docker hosts on AWS, and the delivery tracking page was used by about 4,000 drivers every day. When the company moved to Red Hat OpenShift Service on AWS, the plan looked simple. Take the same images, deploy them on OpenShift, switch DNS on Sunday night.

The first service was the tracking web front end, an nginx image straight from Docker Hub. On the old host it had run for a year without trouble. On OpenShift the pod went into `CrashLoopBackOff` within ten seconds. Kashvi deleted it and tried again, then again. Three hours later the logs still said *Permission denied* and the Sunday cutover was cancelled.

Nothing was wrong with OpenShift and nothing was wrong with nginx. Kashvi simply did not yet know what a pod is, how OpenShift starts one, and why a container that ran as root on a Docker host gets a very different user here. That is what this topic covers.

![Map of this topic. A black header node reads Pods and points to six parts. What a pod is, the smallest unit OpenShift runs. Pods on OpenShift, SCC and random UIDs. Inside a pod, shared IP and volumes. Working with pods, logs, rsh, exec and debug. Your first pod, YAML and oc apply. And interview questions, what they really ask.](../images/openshift-pods-2/1796026814522-888474601.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Pod Is

> 💡 **In one line**
> 
> A pod is the smallest unit OpenShift runs: one or more containers that are always scheduled together on the same node and share one IP address, one network namespace and any volumes the pod defines.

You never run a bare container on OpenShift. You run a pod, and the pod holds the container. Most pods have exactly one container. Some have a second helper container, called a **sidecar**, that ships logs, refreshes certificates or acts as a proxy.

OpenShift is built on Kubernetes, so a pod on OpenShift is the same `v1` Pod object you would see on any Kubernetes cluster. What OpenShift adds is stricter security defaults, its own command line `oc`, and a web console that shows pods under each project.

> A container is a process. A pod is the small, temporary home those processes share.

---

## 2. What Containers in a Pod Share

Containers in the same pod behave like processes on one small machine. They reach each other on `localhost` and can read the same files if they mount the same volume.

![Diagram of one pod. A black header node reads Pod tracking-api with one IP, 10.129.2.37. It contains two containers: the api container running the app on port 8080, highlighted in yellow, and the log-shipper container that reads the shared log. Both containers point to the shared network, where they talk over localhost, and to the shared volume, an emptyDir mounted at /var/log/app.](../images/openshift-pods-2/1796026815658-452615058.png)

*Two containers, one IP, one shared volume, always on the same node.*

| Shared inside a pod | Not shared inside a pod |
|---|---|
| One pod IP and port space | Each container's file system from its image |
| localhost between containers | CPU and memory limits, set per container |
| Volumes declared in the pod spec | Restart count, tracked per container |
| The node and its lifetime | Image, command and environment variables |

Because the port space is shared, two containers in one pod cannot both listen on 8080. And because a pod lives on one node, every container in it moves together. You cannot run the sidecar on one node and the app on another.

---

## 3. Your First Pod on OpenShift

The fastest way to start a pod is `oc run`, but real work uses YAML stored in Git. Here is the pod Kashvi eventually used for the tracking page, built on Red Hat's Universal Base Image nginx, which is designed to run as a non root user.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: tracking-web
  labels:
    app: tracking-web
spec:
  containers:
    - name: web
      image: registry.access.redhat.com/ubi9/nginx-124:latest
      command: ["nginx", "-g", "daemon off;"]
      ports:
        - containerPort: 8080
      resources:
        requests:
          cpu: 100m
          memory: 128Mi
        limits:
          memory: 256Mi
      securityContext:
        allowPrivilegeEscalation: false
        runAsNonRoot: true
        capabilities:
          drop: ["ALL"]
        seccompProfile:
          type: RuntimeDefault
```

*pod.yaml: a single container pod that fits OpenShift's default security rules.*

- **metadata.labels:** the tag that Services and Deployments use to find this pod later.
- **image:** the UBI 9 nginx 1.24 image from Red Hat's registry. It listens on 8080, not 80, because ports below 1024 traditionally need extra privileges.
- **command:** this image is also a Source to Image builder, so its default command prints usage text. We start nginx in the foreground instead.
- **resources:** requests tell the scheduler how much to reserve; the memory limit stops a leak from hurting neighbours.
- **securityContext:** matches what the `restricted-v2` SCC expects, so the pod is admitted without warnings.

```bash
oc apply -f pod.yaml
oc get pods -o wide
```

*Create the pod, then see where it landed and which IP it got.*

On an OpenShift 4.18 cluster the output looks like this; your node names and IPs will differ.

```plaintext
pod/tracking-web created
NAME           READY   STATUS    RESTARTS   AGE   IP            NODE                     NOMINATED NODE   READINESS GATES
tracking-web   1/1     Running   0          38s   10.129.2.37   worker-2.ocp.lab.local   <none>           <none>
```

`READY 1/1` means one of one containers is ready. The IP comes from the cluster network, which OVN-Kubernetes manages on OpenShift 4. It belongs to this pod only, and it changes if the pod is recreated.

---

## 4. How OpenShift Starts a Pod

A lot happens between `oc apply` and *Running*. Knowing the steps tells you where to look when a pod gets stuck.

![Flow in two rows. Top row: oc apply sends the request and the API server gets it. SCC admission, highlighted in yellow, applies restricted-v2 and sets the user ID. The scheduler picks a node. Bottom row: the kubelet and CRI-O on that node pull the image and start it, highlighted in yellow. The result, in black, is a Running pod with an IP from OVN-Kubernetes.](../images/openshift-pods-2/1796026816488-98215644.png)

*SCC admission is the step that makes OpenShift pods different from plain Kubernetes pods.*

1. **API server:** checks your RBAC permission to create pods in the project.
2. **SCC admission:** picks a security context constraint, usually `restricted-v2`, and fills in a user ID from the project's range.
3. **Scheduler:** finds a worker node with enough unreserved CPU and memory for the requests.
4. **Kubelet and CRI-O:** the node agent asks the CRI-O runtime to pull the image and start the container.
5. **Networking:** OVN-Kubernetes gives the pod its IP, and the pod reports Running.

---

## 5. Why Kashvi's nginx Pod Crashed

This is the most common surprise for people coming from Docker. Under `restricted-v2`, OpenShift ignores the user in the image and runs the container as a random high user ID taken from the project. The ID comes from an annotation on the namespace.

```bash
oc get namespace kashvi-tracking -o yaml | grep sa.scc.uid-range
oc get pod tracking-web -o jsonpath='{.metadata.annotations.openshift\.io/scc}{"\n"}'
oc rsh tracking-web id
```

*See the project's UID range, the SCC the pod got, and the user the container runs as.*

```plaintext
    openshift.io/sa.scc.uid-range: 1000710000/10000
restricted-v2
uid=1000710000(1000710000) gid=0(root) groups=0(root),1000710000
```

The user is 1000710000, not root, and its group is 0. The Docker Hub nginx image expects to start as root, create folders under `/var/cache/nginx` and bind to port 80. As a random user it can do none of that. Kashvi's logs showed exactly this.

```bash
oc logs tracking-web-old --previous | tail -2
```

*--previous shows the logs of the container run that just crashed.*

```plaintext
2026/11/16 21:04:11 [emerg] 1#1: mkdir() "/var/cache/nginx/client_temp" failed (13: Permission denied)
nginx: [emerg] mkdir() "/var/cache/nginx/client_temp" failed (13: Permission denied)
```

There are two clean fixes. Use an image built to run as any user, like the UBI nginx image or `nginxinc/nginx-unprivileged`. Or fix your own Dockerfile so writable folders belong to group 0 with group write permission, which is the pattern Red Hat recommends. Granting the `anyuid` SCC also makes the error go away, but it weakens the security of the whole project, so treat it as a last resort.

> **Note**
> 
> Group 0 is the trick that makes arbitrary user IDs work. OpenShift always adds the container user to the root group, so files owned by group 0 with g+rwX permissions are writable whatever the user ID turns out to be.

---

## 6. A Pod With a Sidecar

Here is a two container pod. The api writes logs to a shared `emptyDir` volume and a small sidecar follows the log file. In production the sidecar would be a real log agent; `tail` keeps the example short.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: tracking-api
  labels:
    app: tracking-api
spec:
  volumes:
    - name: app-logs
      emptyDir: {}
  containers:
    - name: api
      image: quay.io/kashvi/tracking-api:1.8.2
      ports:
        - containerPort: 8080
      volumeMounts:
        - name: app-logs
          mountPath: /var/log/app
    - name: log-shipper
      image: registry.access.redhat.com/ubi9/ubi-minimal:latest
      command: ["tail", "-F", "/var/log/app/app.log"]
      volumeMounts:
        - name: app-logs
          mountPath: /var/log/app
          readOnly: true
```

*An emptyDir lives as long as the pod and is deleted with it.*

With more than one container, most commands need `-c` to say which container you mean.

```bash
oc logs tracking-api -c log-shipper --tail=3
oc exec tracking-api -c api -- curl -s localhost:8080/healthz
```

```plaintext
2026-11-23T08:41:02Z INFO GET /v1/track/DL4821 200 12ms
2026-11-23T08:41:03Z INFO GET /v1/track/DL4790 200 9ms
2026-11-23T08:41:05Z INFO GET /healthz 200 1ms
{"status":"ok"}
```

---

## 7. Everyday Pod Commands

| Command | What it does | When you reach for it |
|---|---|---|
| oc get pods -o wide | Lists pods with node and IP | First look at any project |
| oc describe pod NAME | Shows spec, status and recent events | Pod stuck in Pending or ImagePullBackOff |
| oc logs NAME --previous | Logs of the last crashed container | CrashLoopBackOff |
| oc rsh NAME | Opens a shell inside the container | Checking files or env inside |
| oc exec NAME -- CMD | Runs one command inside the container | Quick checks in scripts |
| oc debug pod/NAME | Starts a copy of the pod with a shell | The real container crashes too fast to rsh |
| oc delete pod NAME | Deletes the pod | Bare pods are gone; managed ones are recreated |

`oc debug` deserves a special mention. When a container exits within seconds, there is nothing to rsh into. `oc debug` starts a copy of the pod with the command replaced by a shell, so you can poke around the same image, user and mounts.

---

## 8. Bare Pods Versus Managed Pods

Kashvi's first test used a bare pod, created directly from YAML. That is fine for learning, but nothing watches a bare pod. If its node is drained or fails, the pod is simply gone.

|  | Bare pod | Pod managed by a Deployment |
|---|---|---|
| Recreated if deleted | No | Yes, the ReplicaSet makes a new one |
| Survives a node failure | No | Yes, rescheduled on another node |
| Rolling updates | No | Yes |
| Scaling to many copies | Copy YAML by hand | Change replicas |
| Good for | Learning and one off debugging | Every real application |

> 💡 **What changed for Kashvi**
> 
> The next weekend Kashvi rebuilt the tracking image on UBI nginx, moved the writable folders to group 0, and wrapped every pod spec in a Deployment. The tracking page went live on OpenShift at 11:40 PM on Sunday, and all 18 services were moved in under two weeks with no anyuid grants at all.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a pod is a wrapper, and most pods hold just one container.
- Reality: OpenShift runs containers as a random non root user by default.
- Reality: a pod's IP changes when it is recreated, so use a Service name.
- Reality: real apps use Deployments, which create and replace pods for you.

**❌ Cons**

- Myth: a pod and a container are the same thing.
- Myth: the USER line in the Dockerfile decides who the container runs as.
- Myth: you can hard code a pod IP in another app's config.
- Myth: creating pods directly is how production apps are run.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using images that need root | CrashLoopBackOff with Permission denied | Use UBI or unprivileged images, group 0 writable dirs |
| Granting anyuid to fix it | Every pod in the project can run as root | Fix the image instead |
| Listening on port 80 | Bind can fail for a non root user | Listen on 8080 and let the Service map ports |
| Two containers on the same port | Second container fails to start | Give each container its own port |
| No resource requests | Pods land on full nodes and get evicted | Set CPU and memory requests on every container |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a pod? | Smallest deployable unit; one or more containers sharing IP, network namespace and volumes |
| Why run two containers in one pod? | Tightly coupled helpers such as log shippers or proxies that must share files or localhost |
| Why does my Docker image fail on OpenShift? | restricted-v2 runs a random UID in group 0; image expects root or port 80 |
| How do you debug a pod that crashes instantly? | oc logs --previous, oc describe events, oc debug for a shell copy |
| Bare pod versus Deployment? | Bare pods are not recreated; Deployments manage ReplicaSets that keep pods running |

#### A weak answer and a strong one

> A pod is basically a container that runs in OpenShift. If it fails we give it anyuid so it runs as root.

> A pod is the smallest thing OpenShift schedules: one or more containers on one node sharing an IP and volumes. OpenShift admits it through SCCs, and restricted-v2 runs it as a random UID from the project range with group 0. When a Docker Hub nginx image crashed with Permission denied, I switched to UBI nginx on port 8080 and fixed folder ownership to group 0 instead of granting anyuid.

The strong answer shows the candidate understands the OpenShift specific part, SCCs and random UIDs, and chose the secure fix over the quick one.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox, which gives you OpenShift projects in the browser, or OpenShift Local on your laptop.

- **Create:** save the tracking-web YAML above and run `oc apply -f pod.yaml`.
- **Inspect:** run `oc get pods -o wide`, `oc describe pod tracking-web` and `oc rsh tracking-web id`; note the UID.
- **Break it:** run `oc run plain-nginx --image=docker.io/library/nginx:1.27` and read `oc logs plain-nginx` to see the permission errors.
- **Clean up:** run `oc delete pod tracking-web plain-nginx` and confirm nothing comes back.

---

## 12. Key Takeaways

- A pod is one or more containers that share an IP, localhost and volumes, and always run on the same node.
- OpenShift admits pods through SCCs; restricted-v2 runs containers as a random UID in group 0.
- Images that need root or port 80 fail on OpenShift; use UBI or unprivileged images on 8080.
- oc logs --previous, oc describe, oc rsh and oc debug cover most pod troubleshooting.
- Bare pods are for learning; real applications run pods through Deployments.
- Next up is **Pod lifecycle**, which follows a pod from creation through probes and restarts to a graceful shutdown.
