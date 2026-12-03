# Dynamic provisioning

*OpenShift › Storage*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-dynamic-provisioning

Navya joined an edtech company in Bengaluru as its second platform engineer. The company ran about 70 microservices on OpenShift on AWS, serving quizzes and live classes to around 3 lakh students. The previous team had turned off the default StorageClass after a cost scare. Since then, every team that needed storage raised a ticket. A platform engineer created an EBS volume in the AWS console, copied the volume ID into a hand written PersistentVolume, and replied on the ticket.

Navya counted the damage in the first week: about 60 storage tickets a month, an average wait of two working days, and a launch of the new quiz leaderboard delayed because its Redis claims sat Pending all weekend. Worse, the AWS bill showed 37 unattached EBS volumes, about 4.1 TB in total, left behind by deleted projects and costing roughly ₹31,000 a month. Nobody knew which ones were safe to delete. The fix was a feature OpenShift had shipped with all along: dynamic provisioning.

![Map of this topic. A black header node says Dynamic provisioning and points to a dashed box of six parts. Disks on demand, no tickets and no YAML by hand, in yellow. StatefulSets, one claim per replica, in yellow. The moving parts, class, driver and sidecars. Cleaning up, reclaim and orphans. Step by step, from claim to mounted disk. And Navya's ticket queue, 2 days per volume, in grey.](../images/openshift-dynamic-provisioning/1796025361911-357486080.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Dynamic Provisioning Is

> 💡 **In one line**
> 
> Dynamic provisioning means OpenShift creates a brand new volume automatically when a PersistentVolumeClaim names a StorageClass, by asking that class's CSI driver to build the disk, so nobody has to create disks or PersistentVolumes by hand.

In the last two topics you wrote claims and StorageClasses. Dynamic provisioning is what connects them. A claim arrives, the driver named in its class creates a matching volume on the storage backend, a PV is created to represent it, and the two are bound. The whole thing usually takes a few seconds.

The opposite approach, where an admin creates PVs in advance and claims pick from them, is called static provisioning. It still has uses, and it is the next topic, but for most workloads on a cloud or on OpenShift Data Foundation, dynamic provisioning is the normal way to work.

---

## 2. Static and Dynamic Side by Side

|  | Static provisioning | Dynamic provisioning |
|---|---|---|
| Who creates the disk | An admin, by hand or script | The CSI driver, on demand |
| Who writes the PV | An admin | The external provisioner |
| Waiting time | Hours or days, often a ticket | Seconds |
| Size match | Claim gets a PV at least as big, often wasteful | Disk is created at the size asked |
| Zone placement | Admin must guess the right zone | Follows the pod with WaitForFirstConsumer |
| Clean up | Manual, easy to forget | Automatic with reclaim policy Delete |
| Good for | Existing data, special hardware, NFS exports | Almost every new workload |

---

## 3. The Moving Parts

- **StorageClass:** names the provisioner and its parameters. A claim must name it, or rely on the default class.
- **CSI controller plugin:** a Deployment that talks to the storage API. On AWS it is `aws-ebs-csi-driver-controller` in the `openshift-cluster-csi-drivers` namespace.
- **Sidecars:** small helper containers next to the driver: `csi-provisioner` creates and deletes volumes, `csi-attacher` attaches them to nodes, `csi-resizer` grows them and `csi-snapshotter` takes snapshots.
- **CSI node plugin:** a DaemonSet on every worker that formats and mounts the volume for the kubelet.
- **PV controller:** part of the control plane that binds the new PV to the claim.

```bash
oc get deploy,ds -n openshift-cluster-csi-drivers -o name
oc get deploy aws-ebs-csi-driver-controller -n openshift-cluster-csi-drivers \
  -o jsonpath='{.spec.template.spec.containers[*].name}' | tr ' ' '\n' | grep '^csi-'
```

On an OpenShift 4.18 cluster on AWS the output looks like this; the exact container list can vary a little between versions.

```plaintext
deployment.apps/aws-ebs-csi-driver-controller
deployment.apps/aws-ebs-csi-driver-operator
daemonset.apps/aws-ebs-csi-driver-node
csi-driver
csi-provisioner
csi-attacher
csi-resizer
csi-snapshotter
csi-liveness-probe
```

The whole driver is installed and upgraded by the AWS EBS CSI Driver Operator, which is part of the cluster. You do not deploy these pods yourself.

---

## 4. Step by Step: From Claim to Mounted Disk

![Six steps in two rows, read left to right. Top row: 1, PVC applied with class gp3-csi and 10Gi. 2, Pod scheduled, and the selected-node annotation is set on the claim. 3, csi-provisioner calls CreateVolume, in yellow. Bottom row: 4, PV created and bound to the claim. 5, Attach and mount, first the attacher, then the kubelet, in yellow. 6, Pod running with the disk at /data, in black.](../images/openshift-dynamic-provisioning/1796025362641-135358431.png)

*With WaitForFirstConsumer, the scheduler goes first, so the disk is created in the zone of the chosen node.*

1. **Claim applied:** the claim names `gp3-csi`, whose provisioner is `ebs.csi.aws.com`. The claim waits because the class uses WaitForFirstConsumer.
2. **Pod scheduled:** the scheduler picks a node and writes the annotation `volume.kubernetes.io/selected-node` on the claim.
3. **Volume created:** the `csi-provisioner` sidecar sees the claim, calls the driver's CreateVolume with the class parameters, and AWS creates a gp3 volume in that node's zone.
4. **PV created and bound:** the sidecar creates a PV named `pvc-<claim UID>` with the volume ID, and the PV controller binds it to the claim.
5. **Attached and mounted:** `csi-attacher` attaches the EBS volume to the node through a VolumeAttachment object, then the node plugin formats it on first use and mounts it for the kubelet.
6. **Pod runs:** the container starts with the disk at its mount path.

---

## 5. Watching It Happen

This manifest creates a claim and a tiny pod that writes the date into it.

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: demo-data
  namespace: navya-lab
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 10Gi
  storageClassName: gp3-csi
---
apiVersion: v1
kind: Pod
metadata:
  name: demo-writer
  namespace: navya-lab
spec:
  containers:
    - name: writer
      image: registry.access.redhat.com/ubi9/ubi-minimal:latest
      command: ["sh", "-c", "date >> /data/log.txt && sleep 3600"]
      volumeMounts:
        - name: data
          mountPath: /data
  volumes:
    - name: data
      persistentVolumeClaim:
        claimName: demo-data
```

*A 10Gi claim and a pod that mounts it at /data.*

```bash
oc apply -f demo.yaml
oc get pvc demo-data -n navya-lab -w
```

On an OpenShift 4.18 cluster on AWS you see the claim flip from Pending to Bound in a few seconds; names and ages will differ.

```plaintext
persistentvolumeclaim/demo-data created
pod/demo-writer created
NAME        STATUS    VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
demo-data   Pending                                                                        gp3-csi        <unset>                 1s
demo-data   Pending   pvc-3f9a6d21-8b7e-4c55-a0d2-91e4b7c6f103   0                         gp3-csi        <unset>                 4s
demo-data   Bound     pvc-3f9a6d21-8b7e-4c55-a0d2-91e4b7c6f103   10Gi       RWO            gp3-csi        <unset>                 4s
```

Now look at the PV that nobody wrote by hand.

```bash
oc get pv pvc-3f9a6d21-8b7e-4c55-a0d2-91e4b7c6f103 -o yaml
```

```plaintext
apiVersion: v1
kind: PersistentVolume
metadata:
  name: pvc-3f9a6d21-8b7e-4c55-a0d2-91e4b7c6f103
  annotations:
    pv.kubernetes.io/provisioned-by: ebs.csi.aws.com
spec:
  accessModes:
  - ReadWriteOnce
  capacity:
    storage: 10Gi
  claimRef:
    kind: PersistentVolumeClaim
    name: demo-data
    namespace: navya-lab
  csi:
    driver: ebs.csi.aws.com
    fsType: ext4
    volumeHandle: vol-0c4d7e91a2b35f608
  nodeAffinity:
    required:
      nodeSelectorTerms:
      - matchExpressions:
        - key: topology.ebs.csi.aws.com/zone
          operator: In
          values:
          - ap-south-1a
  persistentVolumeReclaimPolicy: Delete
  storageClassName: gp3-csi
  volumeMode: Filesystem
```

- **provisioned-by:** records which driver created it, so the right driver deletes it later.
- **volumeHandle:** the real EBS volume ID, the same one you would see in the AWS console.
- **nodeAffinity:** pins the PV to its zone, so any future pod using it is scheduled in ap-south-1a.
- **persistentVolumeReclaimPolicy:** copied from the class at creation time.

---

## 6. StatefulSets: One Claim per Replica

Dynamic provisioning is what makes StatefulSets practical. Instead of one shared claim, a StatefulSet has `volumeClaimTemplates`, and OpenShift creates a separate claim for each replica, each provisioned on demand.

```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: quiz-redis
  namespace: quiz-prod
spec:
  serviceName: quiz-redis
  replicas: 3
  selector:
    matchLabels:
      app: quiz-redis
  template:
    metadata:
      labels:
        app: quiz-redis
    spec:
      containers:
        - name: redis
          image: registry.redhat.io/rhel9/redis-7:latest
          ports:
            - containerPort: 6379
          volumeMounts:
            - name: data
              mountPath: /var/lib/redis/data
  volumeClaimTemplates:
    - metadata:
        name: data
      spec:
        accessModes:
          - ReadWriteOnce
        storageClassName: gp3-csi
        resources:
          requests:
            storage: 5Gi
```

*Three Redis replicas, each with its own 5Gi disk. Claims are named template name, StatefulSet name and ordinal.*

```bash
oc get pvc -n quiz-prod -l app=quiz-redis
```

```plaintext
NAME                STATUS   VOLUME                                     CAPACITY   ACCESS MODES   STORAGECLASS   VOLUMEATTRIBUTESCLASS   AGE
data-quiz-redis-0   Bound    pvc-0b7d4e2c-15a9-4f63-b8e1-6c2f9a4d7e30   5Gi        RWO            gp3-csi        <unset>                 2m
data-quiz-redis-1   Bound    pvc-9e1c3a77-4d2b-48f0-a6c5-2b8e7f1d0c94   5Gi        RWO            gp3-csi        <unset>                 90s
data-quiz-redis-2   Bound    pvc-5a2f8c10-7e6d-4b39-9c47-d1e0b3a6f852   5Gi        RWO            gp3-csi        <unset>                 60s
```

> **Note**
> 
> Scaling a StatefulSet down does not delete these claims by default. That protects data, but it also leaves disks behind. Kubernetes has a `persistentVolumeClaimRetentionPolicy` field on StatefulSets if you want claims removed on scale down or delete; use it only for data you can lose.

---

## 7. Cleaning Up: The Other Half of Dynamic

Provisioning on demand also means deprovisioning on demand. When a claim is deleted and no pod uses it, the PV's reclaim policy decides what happens.

![Flow for deleting a claim. A black node says PVC deleted, no pod uses it. Next a question: what is the PV reclaim policy? On Delete, the csi-provisioner calls DeleteVolume, in yellow, then the disk and PV are removed and billing stops. On Retain, the PV becomes Released with the disk and data kept, and then an admin decides to recover it or delete it by hand, in grey.](../images/openshift-dynamic-provisioning/1796025363364-201549207.png)

*Delete cleans up for you. Retain keeps the data and gives you a manual job.*

Orphaned disks like Navya's 37 volumes usually come from two places: Retain PVs that nobody revisits, and disks created by hand outside OpenShift. This read only script lists PVs stuck in Released or Failed so you can review them.

```bash
#!/usr/bin/env bash
set -euo pipefail

echo "PVs that are Released or Failed:"
oc get pv --no-headers \
  -o custom-columns=NAME:.metadata.name,STATUS:.status.phase,POLICY:.spec.persistentVolumeReclaimPolicy,SIZE:.spec.capacity.storage,CLAIM:.spec.claimRef.name \
  | awk '$2 == "Released" || $2 == "Failed"'
```

*Run with cluster reader access. It never deletes anything.*

```plaintext
pvc-71d0a3e5-2c8b-4f19-9e64-b3a5c7d2e018   Released   Retain   50Gi   old-reports-db
pvc-c2e94b6f-0a17-4d83-85bf-7f6e1d9a3c25   Released   Retain   20Gi   legacy-uploads
```

Because dynamic provisioning lets anyone who can create a claim spend money, pair it with a ResourceQuota per project on `requests.storage`, as shown in the Persistent Volume Claims topic.

---

## 8. Navya's Rollout

1. **Restore the default:** set `gp3-csi` back as the only default class, with Delete for normal apps.
2. **Add guard rails:** a ResourceQuota of 100Gi per project, and a separate Retain class for databases.
3. **Unblock the leaderboard:** apply the Redis StatefulSet; three claims bound in under a minute.
4. **Audit the orphans:** match the 37 unattached EBS volumes against Released PVs and old tickets, snapshot the 6 that teams still wanted, and delete the rest.
5. **Close the ticket queue:** publish a one page guide: write a claim, name a class, done.

> 💡 **What changed**
> 
> Storage requests went from two working days to about ten seconds, and the storage ticket queue dropped from 60 a month to 2, both for special cases. The orphan clean up cut about ₹26,000 from the monthly AWS bill, and with Delete as the default for stateless apps, new orphans stopped appearing.

---

## 9. Common Myths and Mistakes

**✅ Pros**

- Reality: the cluster ships the CSI driver and operator; you only write a claim.
- Reality: a claim with no pod waiting under WaitForFirstConsumer is normal.
- Reality: quotas and class choice keep cost under control.
- Reality: Delete removes the disk, so critical data needs Retain and snapshots.

**❌ Cons**

- Myth: dynamic provisioning needs a separate tool to be installed.
- Myth: a claim that is Pending before any pod exists is broken.
- Myth: dynamic provisioning means an uncontrolled cloud bill.
- Myth: a dynamically provisioned disk is always kept after the claim goes.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Removing the default class | Every claim without a class stays Pending | Keep exactly one default class |
| Creating cloud disks by hand next to CSI | Disks OpenShift does not know about become orphans | Let the driver create and delete them |
| Delete policy on a production database | One wrong delete wipes the data | Use a Retain class and regular snapshots |
| No storage quota per project | A typo like 5000Gi creates a huge disk | Set requests.storage in a ResourceQuota |
| Scaling StatefulSets down and forgetting | Unused claims keep costing money | Review claims after scale down |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is dynamic provisioning? | Claim names a class, CSI driver creates the volume and the PV automatically |
| Which components are involved? | StorageClass, CSI controller with csi-provisioner and csi-attacher, node plugin, PV controller |
| How does the disk end up in the right zone? | WaitForFirstConsumer, selected-node annotation, PV nodeAffinity |
| How do StatefulSets get storage? | volumeClaimTemplates create one claim per replica |
| How do you avoid orphaned disks? | Delete policy for stateless data, audit Released PVs, no hand made disks |

#### A weak answer and a strong one

> Dynamic provisioning means Kubernetes creates storage automatically.

> When a claim names a StorageClass, the csi-provisioner sidecar of that class's driver calls CreateVolume, then creates a PV with the volume handle, and the PV controller binds it. With WaitForFirstConsumer the scheduler picks the node first, so the EBS disk lands in the right zone and the PV gets nodeAffinity for it. In my last role we replaced a ticket process with this, which took storage requests from two days to seconds, and we audited Released PVs to clean up orphaned disks.

The strong answer walks through the real components in order and ties the feature to a measurable result.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. About 20 minutes:

- **Provision:** apply the demo claim and pod from this lesson, using your cluster's default class name, and watch the claim with `oc get pvc -w`.
- **Inspect:** read the claim's annotations with `oc get pvc demo-data -o yaml` and find `selected-node`, then read the PV and find its volume handle.
- **Scale:** create a 2 replica StatefulSet with a volumeClaimTemplate and count the claims it makes.
- **Clean up:** delete the pod and claim, then confirm with `oc get pv` that the PV disappears when the policy is Delete.

---

## 12. Key Takeaways

- Dynamic provisioning creates a new volume and PV automatically when a claim names a StorageClass.
- The csi-provisioner sidecar creates and deletes volumes; csi-attacher and the node plugin attach and mount them.
- With WaitForFirstConsumer the scheduler goes first, so zonal disks land next to the pod.
- StatefulSets use volumeClaimTemplates to get one dynamically provisioned claim per replica.
- Reclaim policy Delete cleans up for you; Retain needs a human, so audit Released PVs and add quotas.
- Next up is **Static provisioning**, which covers the cases where an admin creates PVs in advance and binds claims to existing disks and data.
