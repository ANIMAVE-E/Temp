# Static Pods

*Kubernetes › Pods*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-static-pods

Aarav ran the Kubernetes platform at a payments company in Chennai. Because of data residency rules, the main cluster lived on 40 bare metal servers in a local data centre, built with kubeadm, with three control plane nodes. About 140 developers deployed to it through CI pipelines all day.

An auditor asked for API audit logs, so on a Thursday at 4 PM Aarav added two audit flags to `/etc/kubernetes/manifests/kube-apiserver.yaml`. To save time, a small loop copied the edited file to all three control plane nodes at once. Within a minute every `kubectl` command said *connection refused*. Aarav tried `kubectl delete pod` on the API server, but there was no API server to talk to. Pipelines failed, deployments froze, and it took 38 minutes to realise the file pointed at an audit policy that was never mounted into the container. The API server was a **static pod**, and Aarav had never really understood how those work.

![Map of this topic. A black header node, Static Pods, points to a dashed box with six parts. What they are, pods from files on a node. Mirror pods, visible but read only. The control plane, how kubeadm boots it. Hands on, find the path and add a pod. Aarav's outage, 38 minutes without kubectl. And interview questions, what they really ask.](../images/kubernetes-static-pods/1796028427515-289432123.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Static Pod Is

> 💡 **In one line**
> 
> A static pod is a pod that the kubelet on one node runs directly from a manifest file in a local folder, without the API server or scheduler deciding anything.

Normal pods start life in the API server. The scheduler picks a node, and the kubelet on that node runs the pod. A static pod skips all of that. The kubelet reads YAML files from a directory on its own disk, usually `/etc/kubernetes/manifests`, and keeps those pods running for as long as the files exist.

That is why static pods can run even when the control plane is down, and why kubeadm uses them to run the control plane itself. It also explains Aarav's outage: the only way to fix a broken static pod is on the node, through the file.

---

## 2. How the kubelet Runs a Static Pod

![How a static pod works, from top to bottom. A manifest file in /etc/kubernetes/manifests goes to the kubelet on the node, which watches the folder, shown in yellow. The kubelet sends the pod to containerd, which runs the containers, and also creates a mirror pod, a read only copy in the API server, shown in yellow. From the mirror pod, a grey node says kubectl delete makes the mirror come right back. From containerd, a black node says the pod keeps running until the file is removed.](../images/kubernetes-static-pods/1796028428492-763988015.png)

*The file on the node is the source of truth. The API server only sees a reflection.*

- **The folder:** the kubelet checks the folder named by `staticPodPath` every 20 seconds by default and also reacts to file changes. Files whose names start with a dot are ignored.
- **Create:** drop a valid Pod manifest in the folder and the kubelet starts it.
- **Update:** edit the file and the kubelet stops the old pod and starts a new one.
- **Delete:** remove or move the file out of the folder and the kubelet stops the pod.
- **Restart policy:** the kubelet restarts crashed containers just like any pod with `restartPolicy: Always`.

---

## 3. Finding the Static Pod Path on a Node

The folder is set in the kubelet configuration file. On a kubeadm node you find that file from the kubelet process itself. These outputs are from an Ubuntu 24.04 control plane node built with kubeadm 1.31; your paths may differ on other installers.

```bash
ps -ef | grep -o -- '--config=[^ ]*'
sudo grep staticPodPath /var/lib/kubelet/config.yaml
ls /etc/kubernetes/manifests
```

*First find which config file the kubelet uses, then read `staticPodPath` from it.*

```plaintext
--config=/var/lib/kubelet/config.yaml
staticPodPath: /etc/kubernetes/manifests
etcd.yaml  kube-apiserver.yaml  kube-controller-manager.yaml  kube-scheduler.yaml
```

The relevant part of the kubelet configuration looks like this. The field names are from the `KubeletConfiguration` type.

```yaml
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
staticPodPath: /etc/kubernetes/manifests
fileCheckFrequency: 20s
authentication:
  anonymous:
    enabled: false
cgroupDriver: systemd

```

*/var/lib/kubelet/config.yaml, trimmed to the fields that matter here.*

> **Note**
> 
> On managed services such as Amazon EKS, Azure AKS and Google GKE you cannot log in to control plane nodes, so you never see these four files. Static pods are mainly something you meet on kubeadm clusters, bare metal setups, and in the CKA exam.

---

## 4. Creating Your Own Static Pod

Static pods are not only for the control plane. You can run a small node level helper this way. Write a normal Pod manifest into the folder on a worker node.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: node-health
  namespace: default
  labels:
    app: node-health
spec:
  containers:
    - name: web
      image: nginx:1.27
      ports:
        - name: http
          containerPort: 80
      resources:
        requests:
          cpu: 50m
          memory: 32Mi
        limits:
          memory: 64Mi

```

*node-health.yaml, placed in /etc/kubernetes/manifests on worker node wk-2.*

```bash
sudo cp node-health.yaml /etc/kubernetes/manifests/
kubectl get pods -o wide | grep node-health
```

*Run the first line on the node and the second from your laptop.*

```plaintext
node-health-wk-2   1/1     Running   0          34s   10.244.2.17   wk-2   <none>           <none>
```

Look at the name. The kubelet appended the node name, so `node-health` became `node-health-wk-2`. That suffix is the easiest way to spot a static pod in a list.

#### Rules a static pod spec must follow

- The spec cannot refer to other API objects such as ServiceAccounts, ConfigMaps or Secrets, because the kubelet does not need the API server to run it.
- Ephemeral containers, the ones added by `kubectl debug`, are not supported.
- It always runs on the node whose folder holds the file. There is no scheduling and no nodeSelector.

---

## 5. Mirror Pods: Visible but Not Controllable

When the API server is reachable, the kubelet creates a **mirror pod** for every static pod. It exists so you can see the pod with kubectl and so tools like monitoring can find it. You cannot manage the static pod through it.

```bash
kubectl get pod kube-apiserver-cp-1 -n kube-system -o jsonpath='{.metadata.ownerReferences[0].kind}/{.metadata.ownerReferences[0].name}{"\n"}'
kubectl delete pod kube-scheduler-cp-1 -n kube-system
kubectl get pod kube-scheduler-cp-1 -n kube-system
ssh cp-1 sudo crictl ps --name kube-scheduler
```

```plaintext
Node/cp-1
pod "kube-scheduler-cp-1" deleted
NAME                  READY   STATUS    RESTARTS   AGE
kube-scheduler-cp-1   1/1     Running   0          6s
CONTAINER       IMAGE           CREATED       STATE     NAME             ATTEMPT   POD ID          POD
3f9b2c7d1e6a4   9c4d7e2a1b3f8   3 days ago    Running   kube-scheduler   0         e8a1c5d2f7b94   kube-scheduler-cp-1
```

The owner of the mirror pod is the Node object. Deleting the mirror pod does nothing to the real pod. The kubelet simply recreates the mirror, so kubectl shows a fresh AGE of a few seconds, while crictl on the node shows the same scheduler container still running since three days ago. Mirror pods also carry the annotation `kubernetes.io/config.mirror`, which is how kubectl and controllers know to treat them as read only.

> 💡 **Change the file, not the object**
> 
> For a static pod, the file on the node is the only control you have. kubectl edit, kubectl delete and kubectl scale talk to the mirror, and the kubelet ignores the mirror when deciding what to run.

---

## 6. How kubeadm Boots the Control Plane With Static Pods

Static pods solve a chicken and egg problem. The API server is needed to schedule pods, so who starts the API server? The answer is the kubelet, reading files.

![Control plane boot order in two rows. Top row from left to right: a black node, systemd starts the kubelet while no API server exists yet. Then the etcd static pod, the cluster data store. Then the kube-apiserver static pod, which uses etcd, shown in yellow. Second row: the scheduler and controller manager, also static pods. Then normal pods such as Deployments and CoreDNS.](../images/kubernetes-static-pods/1796028435316-943233903.png)

*On a kubeadm control plane node, everything below the kubelet starts from files in the manifests folder.*

|  | Static pod | DaemonSet pod | Normal Deployment pod |
|---|---|---|---|
| Created by | kubelet from a local file | DaemonSet controller via API | ReplicaSet controller via API |
| Scheduled by | Nobody, fixed to the node | Default scheduler, one per node | Default scheduler |
| Works without API server | Yes | No | No |
| Managed with kubectl | No, only the mirror is visible | Yes | Yes |
| Can use ConfigMaps and Secrets | No | Yes | Yes |
| Typical use | Control plane components | Log agents, CNI, node exporters | Applications |

---

## 7. Debugging a Static Pod When kubectl Is Dead

When the broken static pod is the API server, kubectl cannot help. You work on the node with `crictl`, which talks to containerd directly.

```bash
sudo crictl ps -a --name kube-apiserver
sudo crictl logs --tail 3 7c1e9a2f4b8d0
sudo journalctl -u kubelet --since '10 min ago' --no-pager | tail -n 3
```

*List containers including exited ones, read the last lines of the failed one, then check the kubelet log.*

```plaintext
CONTAINER       IMAGE           CREATED          STATE    NAME             ATTEMPT   POD ID          POD
7c1e9a2f4b8d0   6a3f1c9e2d4b7   18 seconds ago   Exited   kube-apiserver   9         b41d2e7a9c3f1   kube-apiserver-cp-1
I1130 16:02:11.418277       1 options.go:228] external host was not specified, using 10.20.0.11
I1130 16:02:11.420513       1 server.go:144] Version: v1.31.4
E1130 16:02:11.421006       1 run.go:72] "command failed" err="loading audit policy file: failed to read file path \"/etc/kubernetes/audit-policy.yaml\": open /etc/kubernetes/audit-policy.yaml: no such file or directory"
Nov 30 16:02:29 cp-1 kubelet[812]: E1130 16:02:29.031557     812 pod_workers.go:1301] "Error syncing pod, skipping" err="failed to \"StartContainer\" for \"kube-apiserver\" with CrashLoopBackOff" pod="kube-system/kube-apiserver-cp-1"
Nov 30 16:02:31 cp-1 kubelet[812]: E1130 16:02:31.202190     812 kubelet_node_status.go:95] "Unable to register node with API server" err="connection refused" node="cp-1"
Nov 30 16:02:33 cp-1 kubelet[812]: E1130 16:02:33.884410     812 controller.go:145] "Failed to ensure lease exists, will retry" err="connection refused"
```

The log says it plainly: the file exists on the node, but the container cannot see it because nothing mounted it. Inside a container, the node's filesystem is invisible unless a `hostPath` volume brings it in.

---

## 8. Aarav's Change, Done Properly

The fix itself was small: mount the policy file and the log folder into the API server container. This is the part of the manifest that changed.

```yaml
spec:
  containers:
    - name: kube-apiserver
      command:
        - kube-apiserver
        - --audit-policy-file=/etc/kubernetes/audit-policy.yaml
        - --audit-log-path=/var/log/kubernetes/audit/audit.log
        - --audit-log-maxage=7
      volumeMounts:
        - name: audit-policy
          mountPath: /etc/kubernetes/audit-policy.yaml
          readOnly: true
        - name: audit-log
          mountPath: /var/log/kubernetes/audit/
  volumes:
    - name: audit-policy
      hostPath:
        path: /etc/kubernetes/audit-policy.yaml
        type: File
    - name: audit-log
      hostPath:
        path: /var/log/kubernetes/audit/
        type: DirectoryOrCreate

```

*The added flags, volumeMounts and hostPath volumes in kube-apiserver.yaml. The rest of the kubeadm generated file stays as it is.*

The bigger change was the process. Aarav wrote it down as a runbook for every static pod edit.

1. **Back up outside the folder:** `sudo cp /etc/kubernetes/manifests/kube-apiserver.yaml /root/kube-apiserver.yaml.orig`. A backup inside the folder would be read as another pod.
2. **Edit one node only:** start with cp-1 and leave cp-2 and cp-3 serving traffic behind the load balancer.
3. **Watch the restart:** `sudo crictl ps --name kube-apiserver` until a new container is Running, usually within a minute.
4. **Check health:** `curl -k https://10.20.0.11:6443/readyz` against that node should print *ok*.
5. **Roll back fast if needed:** copy the .orig file back over the manifest and the kubelet restores the old pod.
6. **Then repeat** on cp-2 and cp-3, one at a time.

Two months later the auditor asked for a longer retention period. Aarav changed `--audit-log-maxage` node by node with the runbook. The API stayed up the whole time, and not a single pipeline failed.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: the file on the node controls the pod; the API only shows a mirror.
- Reality: static pods keep running even when the API server is down.
- Reality: any node's kubelet can run static pods if staticPodPath is set.
- Reality: DaemonSets are the right tool for one pod per node on workers.

**❌ Cons**

- Myth: kubectl delete pod restarts a control plane component.
- Myth: if the API server is down, every pod on the node stops.
- Myth: static pods only exist on control plane nodes.
- Myth: static pods are a good way to run agents on every node.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping a backup file inside the manifests folder | The kubelet tries to run it as another pod | Store backups outside the folder |
| Editing all control plane nodes at once | One bad edit takes the whole API down | Change one node, verify, then the next |
| Referencing a ConfigMap or Secret | The static pod is rejected | Use hostPath files on the node |
| Adding a file path flag without a mount | The container cannot find the file and crashes | Add a matching volumeMount and hostPath volume |
| Trying to fix it with kubectl | Changes hit only the mirror pod | SSH to the node and use crictl and the file |

---

## 10. Interview Questions on This Topic

Static pods are a favourite in CKA tasks and in senior platform interviews about cluster internals.

| Question | What a strong answer includes |
|---|---|
| What is a static pod? | A pod run by the kubelet from a local manifest, with no scheduler or API involvement |
| How do you find the static pod path? | kubelet --config file, staticPodPath field, usually /etc/kubernetes/manifests |
| What is a mirror pod? | Read only API copy, owned by the Node, name suffixed with the node name |
| How do you restart the scheduler on kubeadm? | Move its manifest out of the folder and back, or edit the file |
| Static pod or DaemonSet for a log agent? | DaemonSet, because it is managed through the API and can use ConfigMaps |

#### A weak answer and a strong one

> Static pods are pods that do not change. You create them with kubectl and they always stay on the same node.

> A static pod is run by the kubelet straight from a file in staticPodPath, usually /etc/kubernetes/manifests, so it works without the API server. kubeadm runs etcd, the API server, scheduler and controller manager this way. The API shows a read only mirror pod with the node name suffix, so changes go through the file. After an audit flag change once took our API down, we started editing one control plane node at a time and debugging with crictl.

The strong answer explains where the pod comes from, why kubeadm needs it, what the mirror is, and shows practical operating experience.

---

## 11. Try This Today

Use a free local kind cluster or the free Killercoda CKA playground. It takes about 20 minutes.

- **Get a node shell:** with kind, run `docker exec -it kind-control-plane bash`; on Killercoda, SSH to the control plane node.
- **Find the folder:** read `staticPodPath` from `/var/lib/kubelet/config.yaml` and list the four control plane manifests.
- **Add a static pod:** write the node-health manifest into the folder and find `node-health-<node>` in `kubectl get pods`.
- **Try to delete it:** run `kubectl delete pod` on the mirror and watch it come back, then check with `crictl ps` that the container was never restarted.
- **Stop it properly:** move the file to `/root/` and confirm the pod disappears within about 20 seconds.

---

## 12. Key Takeaways

- Static pods are run by the kubelet from files in staticPodPath, with no scheduler and no API server needed.
- kubeadm runs etcd, kube-apiserver, kube-controller-manager and kube-scheduler as static pods.
- Mirror pods let you see static pods with kubectl, but deleting or editing them changes nothing.
- When the API server is down, debug on the node with crictl, journalctl and the manifest file.
- Edit control plane manifests one node at a time, with backups kept outside the folder.
- Next up is **Pod Scheduling Basics**, which shows how the scheduler picks a node for normal pods using resources, labels and filters.
