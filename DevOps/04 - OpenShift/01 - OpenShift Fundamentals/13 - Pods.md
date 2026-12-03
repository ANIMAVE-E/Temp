# Pods

*OpenShift › OpenShift Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pods

Yuvan was a backend developer at an edtech company in Pune that ran online mock tests for engineering entrance exams. The company had just moved to Red Hat OpenShift Service on AWS in the Mumbai region, and Yuvan was asked to put the new results API on the cluster before Sunday, when about 1,20,000 students would check their scores. Yuvan wrote a small YAML file, ran `oc apply`, saw `Running` and went home happy.

At 11 PM on Saturday the platform team drained one worker node to apply a security patch. The results API pod lived on that node. It was evicted, and nothing brought it back. For 25 minutes every request to the results page got a 503 error, the support inbox filled with 3,400 angry emails, and the on call engineer had to recreate the pod by hand from Yuvan's file.

The YAML was fine. The image was fine. What Yuvan had missed was what a pod actually is, how long it lives, and who is responsible for bringing it back. That is what this topic covers.

![Map of this topic. A black header node reads Pods and points to six parts. What a pod is, the smallest unit you deploy. Pod phases, from Pending to Running. Inside a pod, shared IP and volumes. Everyday commands, get, describe, logs and rsh. Pods are mortal, why Deployments exist. And interview questions, what they really ask.](../images/openshift-pods/1796033113423-62484026.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Pod Is

> 💡 **In one line**
> 
> A pod is the smallest thing OpenShift can schedule and run: a wrapper around one or more containers that share one IP address, the same storage volumes and the same lifetime, placed together on a single node.

OpenShift is built on Kubernetes, so a pod on OpenShift is exactly a Kubernetes **Pod** object. You never ask OpenShift to run a container directly. You ask it to run a pod, and the pod runs the containers. Most pods contain a single application container. A few contain a main container plus a helper, such as a log shipper or a proxy.

Think of a pod as a small flat shared by roommates: one address, one kitchen, one lease. Containers in different pods are neighbours in different flats who talk over the network.

> You deploy containers, but OpenShift schedules, restarts and deletes pods.

---

## 2. What Lives Inside a Pod

![A white node for the worker node ip-10-0-58-112 points to a black node for the pod results-api, which has one IP, 10.131.0.24. The pod points to two containers: a yellow web container running httpd on port 8080, and a white log-agent container that ships access logs. Both containers point to a white node saying they share localhost, volumes and the pod's lifetime.](../images/openshift-pods/1796033114189-821405545.png)

*Containers in the same pod share one network address and can share volumes. The whole pod lives on one node.*

- **One IP address:** the pod gets an IP from the cluster network, by default from the 10.128.0.0/14 range on OpenShift with OVN-Kubernetes. Containers inside the pod reach each other on `localhost`, so two containers in one pod cannot both listen on port 8080.
- **Shared volumes:** a volume such as an `emptyDir` or a persistent volume claim can be mounted into several containers of the same pod.
- **One node:** a pod never spans two nodes. All its containers are started on the same worker by the kubelet and the CRI-O container runtime.
- **One lifetime:** when the pod is deleted, all its containers stop. A container can restart inside a pod, but the pod itself is never moved. A replacement pod is a brand new pod with a new name and usually a new IP.

On OpenShift there is one more thing inside every pod: a security context. When the pod is admitted, the `restricted-v2` Security Context Constraint (SCC) gives it a random high user ID from the project's range and drops Linux capabilities. That is why a pod on OpenShift does not run as root by default, which you will see in the next section.

---

## 3. Writing and Running Your First Pod

Here is the pod Yuvan wrote, cleaned up. It uses the Red Hat UBI 9 Apache image, which listens on port 8080 and is built to run as a non root user.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: results-api
  namespace: exams
  labels:
    app: results-api
spec:
  containers:
    - name: web
      image: registry.access.redhat.com/ubi9/httpd-24:latest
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

*`apiVersion` and `kind` say what object this is. `metadata` names it and labels it. `spec.containers` lists the containers, each with an image, ports, resources and a security context that matches what `restricted-v2` expects.*

```bash
oc apply -f results-api-pod.yaml
oc get pods -o wide
```

*Create the pod, then list pods with the extra columns for IP and node.*

On a ROSA cluster in ap-south-1 the output looks like this; your names and IPs will differ.

```plaintext
pod/results-api created
NAME          READY   STATUS    RESTARTS   AGE   IP            NODE                                         NOMINATED NODE   READINESS GATES
results-api   1/1     Running   0          42s   10.131.0.24   ip-10-0-58-112.ap-south-1.compute.internal   <none>           <none>
```

`READY 1/1` means one of one containers is ready. Now check which user the container really runs as.

```bash
oc exec results-api -- id
oc get pod results-api -o jsonpath='{.metadata.annotations.openshift\.io/scc}{"\n"}'
```

```plaintext
uid=1000680000(1000680000) gid=0(root) groups=0(root),1000680000
restricted-v2
```

The user ID 1000680000 comes from the `exams` project's UID range, and the annotation shows the SCC that admitted the pod. The group is always 0, which is why images built for OpenShift make their writable folders group owned by root.

---

## 4. How OpenShift Starts a Pod

1. **API server:** checks your YAML and your permissions, then runs admission. On OpenShift this is where the SCC is chosen and the user ID is set.
2. **etcd:** the pod object is saved. At this point it has no node and its phase is `Pending`.
3. **Scheduler:** picks a worker node that has enough free CPU and memory for the requests and matches any node selectors or taints.
4. **Kubelet:** on that node, notices the new pod and asks CRI-O to create it.
5. **Networking:** OVN-Kubernetes gives the pod its IP. You see this as an `AddedInterface` event from Multus.
6. **CRI-O:** pulls the image if needed and starts each container. Once all containers are up, the phase becomes `Running`.

```bash
oc describe pod results-api
```

*The Events section at the bottom is the story of those steps. Read it first whenever a pod is stuck.*

```plaintext
Events:
  Type    Reason          Age   From               Message
  ----    ------          ----  ----               -------
  Normal  Scheduled       48s   default-scheduler  Successfully assigned exams/results-api to ip-10-0-58-112.ap-south-1.compute.internal
  Normal  AddedInterface  47s   multus             Add eth0 [10.131.0.24/23] from ovn-kubernetes
  Normal  Pulling         47s   kubelet            Pulling image "registry.access.redhat.com/ubi9/httpd-24:latest"
  Normal  Pulled          39s   kubelet            Successfully pulled image "registry.access.redhat.com/ubi9/httpd-24:latest" in 8.1s
  Normal  Created         39s   kubelet            Created container: web
  Normal  Started         39s   kubelet            Started container web
```

---

## 5. Pod Phases and the Statuses You Will See

Every pod has a **phase**, a short summary of where it is in its life. The STATUS column in `oc get pods` often shows a more detailed reason instead.

| Phase or status | What it means | First thing to check |
|---|---|---|
| Pending | Accepted but not yet running on a node | Events: no node with enough CPU or memory, or a missing volume |
| ContainerCreating | Node chosen, image pull or volume mount in progress | Image size, registry access, volume attach events |
| Running | Bound to a node and at least one container is running | READY column, a running pod can still be not ready |
| Succeeded | All containers exited with code 0 and will not restart | Normal for Jobs, shown as Completed |
| Failed | All containers stopped and at least one failed | oc logs with --previous, exit codes |
| Unknown | The control plane cannot reach the node | Node status with oc get nodes |
| CrashLoopBackOff | A container keeps exiting and restarts are being delayed | oc logs --previous and the last exit code |
| ImagePullBackOff | The image cannot be pulled | Image name, tag and pull secret |

CrashLoopBackOff and ImagePullBackOff are not phases. They are container waiting reasons that the STATUS column shows because they are more useful than the word Pending or Running.

---

## 6. Everyday Pod Commands

These are the commands you will type most often. `oc` adds OpenShift extras like `oc rsh` and `oc debug`.

| Command | What it does |
|---|---|
| oc get pods -o wide | Lists pods with IP and node |
| oc get pods -w | Watches pods change state live |
| oc describe pod NAME | Shows spec, status, container states and events |
| oc logs NAME -c CONTAINER | Prints logs of one container in the pod |
| oc logs NAME --previous | Prints logs of the last crashed instance |
| oc rsh NAME | Opens a shell inside the first container |
| oc exec NAME -- COMMAND | Runs one command inside the container |
| oc debug pod/NAME | Starts a copy of the pod with a shell, useful when it crashes on start |
| oc delete pod NAME | Deletes the pod, with a 30 second grace period by default |

> **Note**
> 
> Never edit a running pod to fix it. Most pod fields, such as ports, environment variables and volumes, cannot be changed once the pod exists. You change the template in the Deployment and let OpenShift create new pods.

---

## 7. Pods Are Mortal: Yuvan's Night Replayed

A pod is not meant to be permanent. Nodes get patched, upgraded and replaced, and a pod you created by hand has no owner to recreate it.

![A black node says node drained at 11 PM, pods evicted. It branches two ways. On the left, a white node for a bare pod with no owner at all leads to a grey node, gone for good, the Service has no endpoints. On the right, a white node for a pod from a Deployment, owned by a ReplicaSet, leads to a yellow node where the ReplicaSet sees 1 of 2 pods and creates a new pod, which leads to a black node, back to 2 Running on another node.](../images/openshift-pods/1796033114858-930469775.png)

*A bare pod disappears with its node. A pod owned by a ReplicaSet is replaced within seconds.*

The drain had used `--force`, which is the flag that lets `oc adm drain` remove pods that no controller manages. Without it, the drain would have refused and warned the platform team. Either way, the right answer is to never run production traffic on a bare pod. Yuvan rewrote the file as a Deployment with two replicas.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: results-api
  namespace: exams
spec:
  replicas: 2
  selector:
    matchLabels:
      app: results-api
  template:
    metadata:
      labels:
        app: results-api
    spec:
      containers:
        - name: web
          image: registry.access.redhat.com/ubi9/httpd-24:latest
          ports:
            - containerPort: 8080
          resources:
            requests:
              cpu: 100m
              memory: 128Mi
            limits:
              memory: 256Mi
```

*The `template` is a pod spec. The Deployment creates a ReplicaSet, and the ReplicaSet keeps exactly two pods matching that template alive.*

```bash
oc delete pod results-api
oc apply -f results-api-deploy.yaml
oc delete pod -l app=results-api --wait=false
oc get pods -l app=results-api
```

*Remove the old bare pod, create the Deployment, then delete its pods on purpose to prove they come back.*

```plaintext
NAME                           READY   STATUS    RESTARTS   AGE
results-api-6d9f7c8b5d-4xkqp   1/1     Running   0          5s
results-api-6d9f7c8b5d-v8wz2   1/1     Running   0          5s
```

The new pods have generated names with the ReplicaSet hash in the middle. Their `ownerReferences` point to that ReplicaSet, which is how OpenShift knows to replace them.

> 💡 **What changed**
> 
> The container image and the port stayed the same. What changed was ownership. Yuvan stopped creating pods and started creating a Deployment that creates pods, so a drained node now costs a few seconds instead of 25 minutes and 3,400 emails.

---

## 8. Common Myths

**✅ Pros**

- Reality: a pod is a group of containers; one container per pod is common but not a rule.
- Reality: a restarted container stays in the same pod, but a rescheduled pod is a new pod with a new IP.
- Reality: on OpenShift pods run as a random non root UID unless an SCC allows otherwise.
- Reality: pods are normally created by Deployments, StatefulSets, DaemonSets and Jobs, not by hand.

**❌ Cons**

- Myth: a pod and a container are the same thing.
- Myth: when a pod dies, OpenShift moves the same pod to another node.
- Myth: a pod runs as whatever user the Dockerfile says.
- Myth: writing Pod YAML by hand is how production apps are deployed.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running production on a bare pod | A node drain or crash removes it for good | Use a Deployment with at least 2 replicas |
| Hard coding a pod IP in config | The IP changes every time the pod is replaced | Call the app through a Service name |
| Putting two unrelated apps in one pod | They scale and restart together | One app per pod, helpers only as sidecars |
| Ignoring the READY column | Running but not ready pods get no traffic | Check READY and the readiness probe |
| Reading only oc logs after a crash | You see the new container, not the one that died | Use oc logs --previous |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a pod? | Smallest schedulable unit, one or more containers, shared IP, volumes and lifetime, one node |
| Why not schedule containers directly? | Tightly coupled helpers need shared network and storage, the pod groups them |
| What happens to a pod when its node dies? | It is not moved, a controller creates a new pod elsewhere if one owns it |
| What are the pod phases? | Pending, Running, Succeeded, Failed, Unknown, and that CrashLoopBackOff is a reason |
| What user does a pod run as on OpenShift? | Random UID from the project range via restricted-v2 SCC, group 0 |

#### A weak answer and a strong one

> A pod is a container that runs in Kubernetes or OpenShift.

> A pod is the smallest unit OpenShift schedules. It wraps one or more containers that share an IP, volumes and a lifetime on a single node. Pods are disposable, so in production I let a Deployment own them. I learned that when a node drain removed a bare pod and nothing recreated it. On OpenShift the restricted-v2 SCC also runs the pod as a random non root UID.

The strong answer adds why pods are disposable and one OpenShift detail, then ties it to real experience.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox or OpenShift Local. It takes about 30 minutes.

- **Create:** save the pod YAML from section 3 without the namespace line, run `oc apply -f` and then `oc get pods -o wide`.
- **Inspect:** run `oc describe pod results-api` and read every event. Then run `oc exec results-api -- id` and note your UID.
- **Break it:** delete the pod and confirm with `oc get pods` that nothing comes back.
- **Fix it:** apply the Deployment from section 7, delete one of its pods and watch with `oc get pods -w` as a new one appears with a new name and IP.

---

## 12. Key Takeaways

- A pod is the smallest unit OpenShift schedules: one or more containers with a shared IP, volumes and lifetime on one node.
- On OpenShift the restricted-v2 SCC runs pods as a random non root UID with group 0.
- oc describe events tell you exactly which step of scheduling, pulling or starting went wrong.
- Pods are mortal. A bare pod is gone when its node goes, so production pods should be owned by a Deployment or another controller.
- Next up is **Containers**, which looks inside the pod at how each container is defined, started, limited and restarted by CRI-O.
