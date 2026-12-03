# Ephemeral storage

*OpenShift › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-ephemeral-storage

Aadhya was the SRE on call for a food delivery company in Bengaluru that ran its order platform on OpenShift. One Friday at 8:15 PM, right in the dinner rush, the alerts started. Three worker nodes went into `DiskPressure`, and the kubelet began evicting pods. Within ten minutes 40 pods were evicted, including 11 replicas of the order service. For 18 minutes about one order in five failed, during the busiest hour of the week.

The cause was not the order service at all. A report generation job, added that week, wrote 9 GB of temporary CSV files per pod into `/tmp` inside the container. Nobody had set any storage limit, so the files quietly filled the 120 GB root disk on each node until the kubelet panicked and started throwing out whatever it could. Aadhya's postmortem had a simple title: we never told OpenShift how much scratch disk anything was allowed to use.

![Map of this topic. A black header node says Ephemeral storage and points to a dashed box of six parts. Node scratch space, gone with the pod, in yellow. Requests and limits for disk, like CPU, in yellow. Where it lives, the writable layer, emptyDir and logs. DiskPressure, how the kubelet evicts. emptyDir, sizeLimit and generic volumes. And Aadhya's dinner rush, 40 pods evicted, in grey.](../images/openshift-ephemeral-storage/1796024734221-727890953.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Ephemeral Storage Is

> 💡 **In one line**
> 
> Ephemeral storage is the local disk space a pod uses on its node for scratch data, such as the container's writable layer, emptyDir volumes and logs, which exists only for the life of the pod and is managed with the ephemeral-storage resource.

Persistent volumes survive pod restarts and rescheduling. Ephemeral storage does not. When a pod is deleted or moved to another node, everything it wrote to ephemeral storage is gone. That is exactly what you want for caches, temp files, unpacked archives and build output.

The catch is that this space is shared. Every pod on a node writes into the same root disk that also holds container images and the kubelet's own files. If one pod is greedy and nothing stops it, the whole node suffers. OpenShift treats `ephemeral-storage` as a resource, just like CPU and memory, so you can request it, limit it and put quotas on it.

> CPU and memory get limits on day one. Disk is usually the resource people forget, until a node fills up.

---

## 2. Where Ephemeral Data Actually Lives

![Where ephemeral data goes. A pod on a worker node running the report-gen container writes to three places: the writable layer for files written outside volumes, an emptyDir volume as a scratch directory for the pod in yellow, and container logs from stdout and stderr. All three end up on the node root disk, under /var/lib/containers and /var/lib/kubelet, shown in black.](../images/openshift-ephemeral-storage/1796024735086-686643778.png)

*Three different paths, one shared disk on the node.*

| Type | Where on an OpenShift node | Counts toward ephemeral-storage |
|---|---|---|
| Container writable layer | /var/lib/containers/storage, managed by CRI-O | Yes |
| emptyDir on disk | /var/lib/kubelet/pods/POD_UID/volumes | Yes |
| Container logs | /var/log/pods | Yes |
| emptyDir with medium: Memory | tmpfs in RAM | No, it counts as memory instead |
| Generic ephemeral volume | A real PV from a storage class | No, it uses the storage class capacity |
| ConfigMap, Secret, downward API volumes | Small files the kubelet writes | Tiny, but yes |

On Red Hat Enterprise Linux CoreOS nodes, `/var` sits on the root disk by default, so images, writable layers, emptyDir and logs all compete for the same space. You can check a node's capacity and what pods have requested:

```bash
oc describe node worker-2.prod.example.in | grep -A 8 'Allocated resources'
```

```plaintext
Allocated resources:
  (Total limits may be over 100 percent, i.e., overcommitted.)
  Resource           Requests       Limits
  --------           --------       ------
  cpu                5730m (76%)    9 (120%)
  memory             18122Mi (61%)  24Gi (82%)
  ephemeral-storage  0 (0%)         0 (0%)
  hugepages-1Gi      0 (0%)         0 (0%)
```

That was Aadhya's node during the incident. Zero ephemeral storage requested means the scheduler had no idea how much disk any pod would use, so it happily placed six disk hungry report pods on the same node.

---

## 3. Requests and Limits for Ephemeral Storage

The fix starts in the pod spec. Here is the corrected report generator.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: report-gen
  namespace: reports
spec:
  replicas: 6
  selector:
    matchLabels:
      app: report-gen
  template:
    metadata:
      labels:
        app: report-gen
    spec:
      containers:
        - name: report-gen
          image: image-registry.openshift-image-registry.svc:5000/reports/report-gen:2.4.1
          env:
            - name: TMPDIR
              value: /scratch
          resources:
            requests:
              cpu: 500m
              memory: 1Gi
              ephemeral-storage: 2Gi
            limits:
              memory: 1Gi
              ephemeral-storage: 4Gi
          securityContext:
            readOnlyRootFilesystem: true
            allowPrivilegeEscalation: false
          volumeMounts:
            - name: scratch
              mountPath: /scratch
      volumes:
        - name: scratch
          emptyDir:
            sizeLimit: 3Gi
```

*Report generator with a disk request, a disk limit, a size capped emptyDir for temp files and a read only root filesystem.*

- **requests.ephemeral-storage:** the scheduler only places the pod on a node with at least 2 GiB of unrequested ephemeral storage.
- **limits.ephemeral-storage:** if the container's writable layer, logs and emptyDir use go over 4 GiB, the kubelet evicts the pod.
- **TMPDIR:** most languages and tools respect it, so temp files land in the emptyDir instead of the writable layer.
- **readOnlyRootFilesystem:** any stray write outside a volume fails loudly in testing instead of silently filling the node.
- **sizeLimit:** caps this one emptyDir at 3 GiB. Going over it gets the pod evicted.

Eviction because of a limit is not the same as an out of memory kill. The pod is removed, the Deployment creates a fresh one, and the events tell you why:

```bash
oc -n reports get events --field-selector reason=Evicted
```

```plaintext
LAST SEEN   TYPE      REASON    OBJECT                            MESSAGE
2m11s       Warning   Evicted   pod/report-gen-7d9c6b5f4-x2kqp    Usage of EmptyDir volume "scratch" exceeds the limit "3Gi". 
41s         Warning   Evicted   pod/report-gen-7d9c6b5f4-m8wzn    Container report-gen exceeded its local ephemeral storage limit "4Gi". 
```

---

## 4. Evictions and DiskPressure on the Node

The kubelet on every node checks disk usage regularly. It does two separate things, and confusing them makes incidents harder to read.

![Kubelet decision flow in two rows. First row: the kubelet measures usage every few seconds, checks whether the pod is over its limit, and if yes evicts this pod with reason Evicted, in black. If no, the second row checks whether the node disk is low, with nodefs below 10 percent. If so the node gets a DiskPressure taint so no new pods land, then the kubelet evicts the biggest users, pods over their request first, in black.](../images/openshift-ephemeral-storage/1796024736819-77819111.png)

*Per pod limits protect the node early. Node level eviction is the last resort.*

The default hard eviction thresholds in OpenShift include `nodefs.available<10%`, `nodefs.inodesFree<5%` and `imagefs.available<15%`. Admins can change them with a `KubeletConfig` custom resource applied to a machine config pool. When a node crosses a threshold, it first tries to free space by deleting unused images and dead containers. If that is not enough, it evicts pods, starting with those using more ephemeral storage than they requested. A pod with no request at all is always over its request, which is why the order service was thrown out alongside the real culprit.

```bash
oc get nodes -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.conditions[?(@.type=="DiskPressure")].status}{"\n"}{end}'
```

```plaintext
worker-1.prod.example.in	False
worker-2.prod.example.in	True
worker-3.prod.example.in	True
worker-4.prod.example.in	False
```

To see which pods really use the disk, ask the kubelet's summary API through the API server. This script prints the five biggest users on a node:

```bash
#!/usr/bin/env bash
set -euo pipefail

node="${1:?usage: $0 <node-name>}"

oc get --raw "/api/v1/nodes/${node}/proxy/stats/summary" \
  | jq -r '.pods[]
      | select(.["ephemeral-storage"] != null)
      | [(.["ephemeral-storage"].usedBytes / 1073741824 * 10 | floor / 10),
         .podRef.namespace, .podRef.name]
      | @tsv' \
  | sort -rn \
  | head -5
```

*Top ephemeral storage users on one node, in GiB. Needs permission to read node proxy stats, which cluster admins have.*

```plaintext
8.9	reports	report-gen-6f5d8c7b9-4ttzq
8.7	reports	report-gen-6f5d8c7b9-hk2lr
8.6	reports	report-gen-6f5d8c7b9-p9vxd
0.4	orders	order-api-5b8f7c6d4-wq7jx
0.3	monitoring	node-exporter-k7m2f
```

---

## 5. emptyDir and Generic Ephemeral Volumes

An `emptyDir` is created empty when the pod starts on a node and deleted when the pod leaves that node. All containers in the pod can share it. Restarting a container does not wipe it; deleting the pod does. With `medium: Memory` it becomes a tmpfs in RAM, which is fast but counts against the container's memory limit.

Sometimes a pod needs much more scratch space than the node can spare, say 50 GB for one export. A **generic ephemeral volume** asks a storage class for a real PVC that is created with the pod and deleted with it.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: big-export
  namespace: reports
spec:
  restartPolicy: Never
  containers:
    - name: export
      image: registry.access.redhat.com/ubi9/ubi-minimal:latest
      command: ["sh", "-c", "df -h /work && sleep 3600"]
      volumeMounts:
        - name: work
          mountPath: /work
  volumes:
    - name: work
      ephemeral:
        volumeClaimTemplate:
          metadata:
            labels:
              app: big-export
          spec:
            accessModes:
              - ReadWriteOnce
            storageClassName: gp3-csi
            resources:
              requests:
                storage: 50Gi
```

*A one off export pod that gets a 50 GiB EBS volume from the gp3-csi class. The PVC is named big-export-work and is deleted when the pod is deleted.*

```plaintext
Filesystem      Size  Used Avail Use% Mounted on
/dev/nvme2n1     49G   24K   49G   1% /work
```

That output is from `oc logs big-export` on OpenShift on AWS, where `gp3-csi` is the default storage class. The data lives on a separate EBS volume, so it never touches the node's root disk.

---

## 6. Guard Rails for a Whole Namespace

Fixing one Deployment is not enough. The next team will forget the limits too. A `LimitRange` fills in defaults for containers that set nothing, and a `ResourceQuota` caps the namespace total.

```yaml
apiVersion: v1
kind: LimitRange
metadata:
  name: storage-defaults
  namespace: reports
spec:
  limits:
    - type: Container
      defaultRequest:
        ephemeral-storage: 256Mi
      default:
        ephemeral-storage: 1Gi
      max:
        ephemeral-storage: 8Gi
---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: storage-quota
  namespace: reports
spec:
  hard:
    requests.ephemeral-storage: 30Gi
    limits.ephemeral-storage: 60Gi
```

*Defaults and a ceiling for ephemeral storage in the reports namespace.*

Once a quota covers `requests.ephemeral-storage`, every new pod in that namespace must state a request, either directly or through the LimitRange default, or the API server rejects it. That is a feature: it forces the conversation before the dinner rush, not during it.

> **Note**
> 
> Containers that write gigabytes of logs to stdout use ephemeral storage too. The kubelet rotates container logs by size, but a chatty debug log level can still push a pod over its limit.

---

## 7. Aadhya's Fix, Step by Step

1. **Stop the bleeding:** scale `report-gen` to zero; the nodes clear DiskPressure within minutes as the kubelet removes the evicted pods' data.
2. **Find the writer:** the summary API script shows 8 to 9 GiB per report pod and under 1 GiB for everything else.
3. **Move temp files:** set `TMPDIR=/scratch` on an emptyDir with `sizeLimit: 3Gi` and turn on `readOnlyRootFilesystem`.
4. **Fix the job itself:** stream CSV rows to object storage instead of building the whole file on disk.
5. **Set requests and limits:** 2 GiB requested, 4 GiB limit, so the scheduler spreads the pods.
6. **Protect the namespace:** apply the LimitRange and ResourceQuota above, and add an alert on node `nodefs` usage above 80%.

> 💡 **What changed**
> 
> The next Friday the report job ran at the same time as the dinner rush. Each pod peaked at 1.1 GiB of scratch space, the nodes stayed under 40% disk use, and not a single order pod was evicted. The disk had always been a shared resource; now it was a managed one.

---

## 8. Common Myths

**✅ Pros**

- Reality: writes to the container filesystem land on the node's root disk and count as ephemeral storage.
- Reality: hitting an ephemeral storage limit evicts the whole pod, not just one process.
- Reality: a container restart keeps emptyDir data; only deleting the pod removes it.
- Reality: pods without a request are first in line when the node runs low.

**❌ Cons**

- Myth: files inside a container use no real disk on the node.
- Myth: going over the disk limit just makes writes fail with no other effect.
- Myth: emptyDir is wiped every time a container restarts.
- Myth: leaving ephemeral-storage unset means the pod can never be evicted for disk.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No ephemeral-storage request | Scheduler stacks disk heavy pods on one node | Request a realistic amount |
| Temp files in the writable layer | Hard to see and easy to forget | Use an emptyDir and set TMPDIR |
| emptyDir without sizeLimit | One pod can fill the node disk | Set sizeLimit on every emptyDir |
| Using medium: Memory for big files | Pod gets OOM killed | Use disk emptyDir or a generic ephemeral volume |
| Storing data you need later | Data vanishes on reschedule | Use a PVC or object storage |
| Debug logging left on in production | Logs push the pod over its limit | Lower log level and ship logs off the node |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What counts as ephemeral storage? | Writable layer, disk backed emptyDir and container logs on the node root disk |
| What happens when a pod exceeds its ephemeral-storage limit? | The kubelet evicts the pod; the controller recreates it |
| What is DiskPressure? | Node condition when nodefs or imagefs crosses eviction thresholds; taint and evictions follow |
| emptyDir versus generic ephemeral volume? | emptyDir uses node disk or RAM; generic ephemeral volume is a real PVC tied to the pod lifetime |
| How do you stop one team filling nodes? | LimitRange defaults, ResourceQuota on ephemeral storage, sizeLimit, read only root filesystem |

#### A weak answer and a strong one

> Ephemeral storage is temporary storage that gets deleted when the pod is deleted.

> It is the node local disk a pod uses: the writable layer, disk backed emptyDir volumes and logs. I set ephemeral-storage requests so the scheduler spreads disk heavy pods, limits so the kubelet evicts a runaway pod before the node hits DiskPressure, and sizeLimit on emptyDir. Once a batch job filled 120 GB nodes with temp CSVs, and these settings plus a namespace quota stopped it from happening again.

The strong answer names the parts, connects requests to scheduling and limits to eviction, and ends with a real incident.

---

## 11. Try This Today

Watch an ephemeral storage eviction happen on a free local cluster such as minikube, kind or OpenShift Local. It takes about 15 minutes.

- **Create a pod:** with `limits.ephemeral-storage: 200Mi` and an emptyDir with `sizeLimit: 100Mi` mounted at `/scratch`.
- **Fill it:** run `dd if=/dev/zero of=/scratch/big bs=1M count=150` inside the pod with `kubectl exec` or `oc rsh`.
- **Watch:** within a minute or two `kubectl get events` shows Evicted with the emptyDir message.
- **Compare:** recreate the pod, write 250 MB to `/tmp` instead and read the different eviction message.

---

## 12. Key Takeaways

- Ephemeral storage is node local scratch space that disappears with the pod.
- The writable layer, disk backed emptyDir and container logs all count toward it.
- Requests guide scheduling, limits trigger pod eviction, and sizeLimit caps each emptyDir.
- DiskPressure evicts pods using more than they requested first, so set requests everywhere.
- Use LimitRange and ResourceQuota so every namespace has sensible defaults and a ceiling.
- Next up is **Volume snapshots**, which shows how to take point in time copies of persistent volumes and restore them in minutes.
