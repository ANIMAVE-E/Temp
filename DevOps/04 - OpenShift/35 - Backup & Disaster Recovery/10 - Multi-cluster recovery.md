# Multi-cluster recovery

*OpenShift › Backup & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-multi-cluster-recovery

Advik ran the platform team at a freight tracking company in Chennai. About 2,40,000 shipments a day were tracked through an OpenShift cluster in the AWS Mumbai region, and a second, smaller cluster sat in the Hyderabad region "for disaster recovery". Every night OADP backed up the tracking namespaces to an S3 bucket. On paper the company was covered.

Then a networking problem in one Mumbai availability zone took out two of the three control plane nodes and most workers for over five hours. Advik turned to the Hyderabad cluster and found four surprises in a row. The backup bucket was also in Mumbai and slow to reach. The standby cluster had no OADP installed. The backups referenced the `gp3-csi` storage class, which did not exist on Hyderabad's ODF storage. And the application images lived in the Mumbai cluster's internal registry. Tracking was down for 4 hours 50 minutes, and the sales team later counted about ₹18 lakh in penalty credits to customers.

![Map of this topic. A black header node reads Multi-cluster recovery and points to six parts. Three recovery paths, restore, mirror and rebuild, in yellow. ACM and ODF failover, DRPolicy and DRPC, in yellow. Standby preparation, a read only bucket. Advik's failover, from 4 hours 50 minutes down to 38. Cross cluster restore, back up cluster A and restore on cluster B. Interview questions, what they really ask, in grey.](../images/openshift-multi-cluster-recovery/1796029613008-653991283.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Multi-cluster Recovery Means

> 💡 **In one line**
> 
> Multi-cluster recovery is bringing your applications and their data back on a different OpenShift cluster, usually in another region, when the original cluster is lost or unreachable.

Restoring into the same cluster fixes mistakes like a deleted namespace. It does nothing when the cluster itself is gone. A region outage, a broken etcd, a failed upgrade or an account level security incident can all leave you needing a second cluster that is ready to take over.

The hard part is rarely the restore command. It is everything around it: is the backup reachable from the other region, does the second cluster have the same operators, storage classes and secrets, can it pull the images, and how does traffic find the new cluster?

> A standby cluster you have never restored into is a second cluster, not a recovery plan.

---

## 2. Three Ways to Recover on Another Cluster

| Approach | How it works | Typical data loss | Typical recovery time | Cost |
|---|---|---|---|---|
| Backup and restore | OADP backs up on cluster A, OADP restores on cluster B | Hours, since the last backup | 30 minutes to a few hours | Low |
| Regional-DR with ACM and ODF | Ceph RBD volumes mirrored asynchronously, ACM moves the app | Minutes, the mirroring interval | Minutes | Medium to high |
| Metro-DR with ACM and ODF | Synchronous storage across two nearby sites | Zero | Minutes | High, needs very low latency |
| Rebuild from Git | GitOps recreates apps; data comes from database replicas | Depends on the database | Minutes to an hour | Medium |

Most companies mix these. Stateless services come back from Git through Argo CD, databases use their own replication, and OADP backups cover everything else plus the cases nobody planned for. Metro-DR only works when the two sites are close enough for a few milliseconds of round trip latency, so Mumbai to Hyderabad is a Regional-DR distance.

---

## 3. How a Cross-cluster Restore Works

With plain OADP, the trick is that both clusters point at the same backups. Cluster A writes them. Cluster B only reads them.

![Flow from top to bottom. Cluster A in Mumbai, where an OADP schedule backs up apps. An S3 bucket in Mumbai holds backups and volume data. An arrow labelled S3 replication leads to a yellow S3 bucket in Hyderabad holding the same backups in another region. Yellow cluster B backup storage location in ReadOnly mode, where backups sync every minute. A Restore CR on cluster B with the storage class mapped. Finally, in black, apps running in Hyderabad with DNS pointing to cluster B.](../images/openshift-multi-cluster-recovery/1796029614842-812409767.png)

*Cluster B never writes to the bucket. It simply sees the same backups and restores them when asked.*

- **S3 replication:** an S3 replication rule on the Mumbai bucket copies every new object to a bucket in Hyderabad, so a Mumbai outage does not also lock away the backups.
- **ReadOnly access mode:** the backup storage location on cluster B can list and restore backups but never create or delete them, so the standby cannot damage the primary's backups.
- **Backup sync:** Velero on cluster B checks the bucket every minute by default and creates a Backup object for each one it finds.

---

## 4. Preparing the Standby Cluster

Do this on cluster B long before any outage. First install the OADP operator, create the `cloud-credentials` secret, then apply a DataProtectionApplication that reads the Hyderabad copy of the bucket.

```yaml
apiVersion: oadp.openshift.io/v1alpha1
kind: DataProtectionApplication
metadata:
  name: dpa-standby
  namespace: openshift-adp
spec:
  configuration:
    velero:
      defaultPlugins:
        - openshift
        - aws
        - csi
    nodeAgent:
      enable: true
      uploaderType: kopia
  backupLocations:
    - velero:
        provider: aws
        default: true
        accessMode: ReadOnly
        objectStorage:
          bucket: trackfast-ocp-backups-hyd
          prefix: ocp-mumbai
        config:
          region: ap-south-2
          profile: default
        credential:
          name: cloud-credentials
          key: cloud
```

*accessMode ReadOnly is the important line. The prefix must match the one cluster A writes to.*

```bash
oc apply -f dpa-standby.yaml
oc get backupstoragelocations.velero.io -n openshift-adp
oc get backups.velero.io -n openshift-adp -l velero.io/schedule-name=daily-apps \
  -o custom-columns=NAME:.metadata.name,PHASE:.status.phase
```

On the Hyderabad cluster the output looks like this after about a minute; your names will differ.

```plaintext
NAME            PHASE       LAST VALIDATED   AGE   DEFAULT
dpa-standby-1   Available   38s              6d    true

NAME                        PHASE
daily-apps-20261127213000   Completed
daily-apps-20261128213000   Completed
daily-apps-20261129213000   Completed
```

#### Map the storage class

Mumbai used `gp3-csi`, while Hyderabad runs OpenShift Data Foundation. Velero reads a ConfigMap with special labels and swaps storage class names during restore.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: change-storage-class-config
  namespace: openshift-adp
  labels:
    velero.io/plugin-config: ""
    velero.io/change-storage-class: RestoreItemAction
data:
  gp3-csi: ocs-storagecluster-ceph-rbd
```

*Each data key is the old class and each value is the new one. Add one line per class used on cluster A.*

> **Note**
> 
> Other things to match ahead of time: the same operators and versions, custom SCCs, external secrets, and image pulls. Images stored only in cluster A's internal registry are a trap. Push release images to a registry outside both clusters, such as Quay or Amazon ECR.

---

## 5. Running the Restore on Cluster B

```yaml
apiVersion: velero.io/v1
kind: Restore
metadata:
  name: tracking-failover
  namespace: openshift-adp
spec:
  backupName: daily-apps-20261129213000
  includedNamespaces:
    - tracking
  restorePVs: true
```

*restorePVs true brings the volume data back from the bucket through the Data Mover.*

```bash
oc apply -f tracking-failover.yaml
oc get restores.velero.io tracking-failover -n openshift-adp -o jsonpath='{.status.phase}{"\n"}'
oc get pods -n tracking
oc get route -n tracking
```

About eighteen minutes later, on the Hyderabad cluster, the output looked like this.

```plaintext
Completed
NAME                           READY   STATUS    RESTARTS   AGE
tracking-api-6c9f7d8b5-4kq2m   1/1     Running   0          9m
tracking-api-6c9f7d8b5-x7wpl   1/1     Running   0          9m
tracking-ui-5b8d6f9c47-n2rtz   1/1     Running   0          9m

NAME           HOST/PORT                                          PATH   SERVICES       PORT   TERMINATION   WILDCARD
tracking-api   tracking-api-tracking.apps.ocp-hyd.trackfast.in           tracking-api   8080   edge          None
```

Notice the route host now ends in the Hyderabad cluster's apps domain. The OpenShift Velero plugin clears route hosts that OpenShift generated, so the new cluster makes fresh ones. Customers use `api.trackfast.in`, so the last step is moving that DNS record, for example a Route 53 record with a low TTL or a health checked failover record, to cluster B's router.

---

## 6. Regional-DR with ACM and ODF

For apps where losing a night of data is not acceptable, Red Hat Advanced Cluster Management (ACM) and OpenShift Data Foundation offer **Regional-DR**. A hub cluster manages both clusters, ODF mirrors Ceph RBD volumes asynchronously, and the ODF Multicluster Orchestrator with the Ramen DR operators moves the app when you ask.

![Flow in two rows. Top row: a yellow ACM hub with a DRPolicy every 5 minutes, the Mumbai cluster with the app and PVCs as primary, and yellow Ceph RBD mirroring making an asynchronous copy every 5 minutes. Bottom row: the Hyderabad cluster with replica PVCs waiting, and in black, DRPC action Failover, after which the app runs in Hyderabad.](../images/openshift-multi-cluster-recovery/1796029616040-976716586.png)

*Data moves continuously in the background. Failover is a single change on the hub.*

```yaml
apiVersion: ramendr.openshift.io/v1alpha1
kind: DRPolicy
metadata:
  name: mumbai-hyderabad-5m
spec:
  drClusters:
    - ocp-mumbai
    - ocp-hyderabad
  schedulingInterval: 5m
```

*schedulingInterval 5m means volumes are mirrored every five minutes, so up to about five minutes of writes can be lost.*

```yaml
apiVersion: ramendr.openshift.io/v1alpha1
kind: DRPlacementControl
metadata:
  name: tracking-placement-drpc
  namespace: tracking
spec:
  drPolicyRef:
    name: mumbai-hyderabad-5m
  placementRef:
    kind: Placement
    name: tracking-placement
  preferredCluster: ocp-mumbai
  pvcSelector:
    matchLabels:
      appname: tracking
```

*The DRPlacementControl ties an ACM Placement and its PVCs to the policy. It lives on the hub.*

When Mumbai is down, failover is one patch on the hub.

```bash
oc patch drpc tracking-placement-drpc -n tracking --type merge \
  -p '{"spec":{"action":"Failover","failoverCluster":"ocp-hyderabad"}}'
oc get drpc -n tracking
```

```plaintext
NAME                      AGE   PREFERREDCLUSTER   FAILOVERCLUSTER   DESIREDSTATE   CURRENTSTATE
tracking-placement-drpc   41d   ocp-mumbai         ocp-hyderabad     Failover       FailedOver
```

#### Protect the hub too

If the hub is in Mumbai, losing Mumbai also loses the thing that runs your failover. ACM has a cluster backup operator for this. Turn it on in the MultiClusterHub, then schedule hub backups through OADP.

```bash
oc patch multiclusterhub multiclusterhub -n open-cluster-management --type merge \
  -p '{"spec":{"overrides":{"components":[{"name":"cluster-backup","enabled":true}]}}}'
```

```yaml
apiVersion: cluster.open-cluster-management.io/v1beta1
kind: BackupSchedule
metadata:
  name: schedule-acm
  namespace: open-cluster-management-backup
spec:
  veleroSchedule: 0 */2 * * *
  veleroTtl: 120h
```

*Hub data is backed up every two hours and kept for five days.*

A passive hub in Hyderabad, pointing at the same bucket, takes over with a restore that also activates the managed clusters.

```yaml
apiVersion: cluster.open-cluster-management.io/v1beta1
kind: Restore
metadata:
  name: restore-acm
  namespace: open-cluster-management-backup
spec:
  cleanupBeforeRestore: CleanupRestored
  veleroManagedClustersBackupName: latest
  veleroCredentialsBackupName: latest
  veleroResourcesBackupName: latest
```

---

## 7. Advik's Failover, Replayed Properly

After the incident Advik's team fixed each surprise and then ran a planned drill on a Saturday morning.

1. **Declare the disaster:** the on call lead decides to fail over instead of waiting, at minute 0.
2. **Check backups on B:** the latest `daily-apps` backup is listed as Completed in Hyderabad, minute 3.
3. **Restore:** apply the Restore CR for the `tracking` namespace, minutes 4 to 22.
4. **Fail over the database:** the DRPC moves the order database to Hyderabad with about 4 minutes of lost writes.
5. **Smoke test:** call the health endpoint and track five known shipments, minutes 22 to 30.
6. **Switch DNS:** update the `api.trackfast.in` record with a 60 second TTL, minutes 30 to 38.

> 💡 **What changed**
> 
> Neither cluster got bigger and no new product was bought apart from ACM. The team moved the backups out of the failing region, made the standby a real copy of production and practised. The drill finished in 38 minutes instead of 4 hours 50.

---

## 8. Common Myths

**✅ Pros**

- Reality: a standby only helps if its operators, storage classes and secrets match production.
- Reality: backups must live outside the failing region, or they fail with it.
- Reality: Regional-DR is asynchronous, so a few minutes of writes can be lost.
- Reality: restoring objects is half the job; DNS and clients must move too.

**❌ Cons**

- Myth: having a second cluster means you have disaster recovery.
- Myth: a bucket in the same region is fine because S3 is very durable.
- Myth: ODF Regional-DR loses no data at all.
- Myth: once the restore says Completed, users are back online.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Backup bucket in the same region | The outage takes the backups away too | Replicate the bucket to the recovery region |
| Standby BSL in ReadWrite mode | The standby can delete or overwrite primary backups | Set accessMode ReadOnly on cluster B |
| Different storage classes | PVCs stay Pending after restore | Add a change-storage-class-config ConfigMap |
| Images in the internal registry | Pods sit in ImagePullBackOff on cluster B | Push images to an external registry |
| Hub only in the primary region | Nobody can trigger ACM failover | Back up the hub to a passive hub |
| Never running a drill | The first real failover takes hours | Fail over on a calm day every quarter |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you restore OpenShift apps on another cluster? | OADP on both, shared replicated bucket, ReadOnly BSL on the target, Restore CR |
| What breaks when restoring across clusters? | Storage classes, images, operators, secrets, route hosts, DNS |
| Regional-DR versus Metro-DR? | Async mirroring with minutes of loss versus sync with zero loss and low latency |
| How does failover work with ACM and ODF? | DRPolicy, DRPlacementControl, action Failover from the hub |
| What if the ACM hub is lost? | Cluster backup operator, BackupSchedule, Restore on a passive hub |

#### A weak answer and a strong one

> We keep backups with Velero, so we can restore them on another cluster if something happens.

> Our Mumbai cluster backs up to S3 with OADP, and the bucket replicates to Hyderabad. The Hyderabad cluster has OADP with a ReadOnly storage location, a storage class mapping and images from ECR, so a Restore CR brings apps back. Databases use ODF Regional-DR every 5 minutes through ACM, and the hub itself is backed up to a passive hub. Our last quarterly drill took 38 minutes, with DNS last.

The strong answer shows where the backups live, how the target is prepared, how stateful data is handled and that the plan has been tested with a number.

---

## 11. Try This Today

You can practise a cross-cluster restore for free on one laptop in about an hour.

- **Two clusters:** `kind create cluster --name a` and `kind create cluster --name b`.
- **One bucket:** run MinIO in cluster a and expose it so cluster b can reach it, or run MinIO in Docker on the laptop.
- **Install Velero on both:** both pointing at the same bucket, with `--backup-location-config` for the MinIO URL. On cluster b, patch the location to `accessMode: ReadOnly`.
- **Back up on a:** deploy a small app in a namespace called `demo` and run `velero backup create demo-1 --include-namespaces demo`.
- **Restore on b:** switch context, wait for `velero backup get` to show demo-1, then run `velero restore create --from-backup demo-1` and time it.

---

## 12. Key Takeaways

- Multi-cluster recovery brings apps back on a different cluster when the original is lost.
- Keep backups outside the failing region and give the standby a ReadOnly view of them.
- Match operators, storage classes, secrets and image registries before you ever need them.
- ACM with ODF Regional-DR moves stateful apps with minutes of data loss; protect the hub too.
- Practise the whole failover, including DNS, and write down how long it took.
- Next up is **RTO**, which turns that drill time into a target the business agrees to and you can measure.
