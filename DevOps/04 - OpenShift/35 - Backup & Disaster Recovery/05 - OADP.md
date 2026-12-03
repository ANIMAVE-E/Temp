# OADP

*OpenShift › Backup & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oadp

Vanya was the only platform engineer at an insurance company in Pune. The claims portal ran on a self managed OpenShift 4.18 cluster on AWS in the Mumbai region, and 2,300 field agents used it every day to file motor claims. One Friday at 4:40 PM, a developer ran a cleanup script against the wrong context. The script deleted the project `claims-prod`: 86 Kubernetes objects and a 120 Gi PostgreSQL volume, gone in about nine seconds.

The Deployments were in Git, so they came back quickly. Everything else did not. Eleven Secrets, two route certificates and the database had never been in Git. The only database copy was a `pg_dump` from three days earlier, on a laptop. Rebuilding took seven hours, and the support team spent the next week re entering 2,100 claims by hand. On Monday Vanya's manager asked one question: "Why did OpenShift not have a backup?" The honest answer was that nobody had installed one. This lesson is about the tool Vanya installed that week.

![Map of this topic. At the top is OADP. Below it are six parts: what OADP is, Velero by Red Hat. Install it, the operator and DPA. The pieces, Velero and the node agent. Backup and restore, custom resources and drills. Other options, etcd and GitOps. And interview questions, what they really ask.](../images/openshift-oadp/1796029406122-778465947.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OADP Actually Is

> 💡 **In one line**
> 
> OADP, the OpenShift API for Data Protection, is a Red Hat supported operator that installs and manages Velero on OpenShift so you can back up and restore applications, meaning their Kubernetes objects and their persistent volume data, to object storage outside the cluster.

Velero is the open source backup tool for Kubernetes. On plain Kubernetes you install it with a CLI or a Helm chart and look after it yourself. On OpenShift, Red Hat ships it as the **OADP Operator** from OperatorHub. The operator installs Velero, keeps it configured, adds OpenShift specific plugins and gives you one custom resource to describe everything: the **DataProtectionApplication**, usually shortened to DPA.

OADP protects *applications*, which in practice means namespaces. It is not a full cluster backup. If the control plane itself is lost, you recover from an etcd backup, which is a different procedure covered earlier in this module. OADP answers a different question: "This project was deleted or corrupted. Can I bring it back, data included, on this cluster or on another one?"

> etcd backup saves the cluster. OADP saves the applications living on it.

---

## 2. The Pieces Inside OADP

Everything OADP runs lives in the `openshift-adp` namespace. You change one object, the DPA, and the operator builds the rest from it.

![OADP architecture from top to bottom. The OADP Operator watches the DataProtectionApplication, which is one custom resource holding your settings and is highlighted in yellow. From the DPA the operator creates two things: the Velero deployment, which runs backups and restores, and the node agent DaemonSet, where Kopia moves volume data. Both send their data to the BackupStorageLocation, an S3 bucket in Mumbai, shown at the bottom in black.](../images/openshift-oadp/1796029406842-566757246.png)

*You describe what you want in the DPA. The operator creates and repairs everything below it.*

| Component | What it does | Where you see it |
|---|---|---|
| OADP Operator | Reads the DPA and creates Velero, plugins and storage locations | Pod openshift-adp-controller-manager |
| Velero | Collects Kubernetes objects, takes snapshots, runs restores | Deployment velero |
| Node agent | Runs Kopia on each node to copy volume data to the bucket | DaemonSet node-agent |
| openshift plugin | Handles OpenShift types such as Routes, ImageStreams and SCC links | Listed in defaultPlugins |
| Cloud plugin (aws, azure, gcp) | Talks to the object storage that holds backups | Listed in defaultPlugins |
| BackupStorageLocation | Where backups are written, one bucket and prefix | oc get backupstoragelocations |

Backups, restores and schedules are ordinary Velero custom resources: `Backup`, `Restore` and `Schedule` in the `velero.io/v1` API group. OADP adds the DPA and some data mover types on top, but the daily work is pure Velero, which is why the next topic in this module covers Velero on its own.

---

## 3. Installing the OADP Operator

You can install from the web console under Operators, OperatorHub, by searching for OADP. Vanya used YAML instead, so the setup sits in Git and can be repeated on the disaster recovery cluster. Check which channels exist for your cluster first.

```bash
oc get packagemanifest redhat-oadp-operator -n openshift-marketplace -o jsonpath='{.status.defaultChannel}{"\n"}'
```

*Prints the default channel offered for this OpenShift version. Use that value in the Subscription.*

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: openshift-adp
---
apiVersion: operators.coreos.com/v1
kind: OperatorGroup
metadata:
  name: oadp-operator-group
  namespace: openshift-adp
spec:
  targetNamespaces:
    - openshift-adp
---
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: redhat-oadp-operator
  namespace: openshift-adp
spec:
  channel: stable
  name: redhat-oadp-operator
  source: redhat-operators
  sourceNamespace: openshift-marketplace
  installPlanApproval: Manual
```

*Namespace, OperatorGroup and Subscription. Manual approval means operator upgrades wait for you instead of happening at 3 AM.*

```bash
oc apply -f oadp-subscription.yaml
oc get installplan -n openshift-adp
oc patch installplan install-7xk9p -n openshift-adp --type merge -p '{"spec":{"approved":true}}'
oc get csv -n openshift-adp
```

On Vanya's cluster the last command showed this once the operator was ready. Your version number will differ.

```plaintext
NAME                   DISPLAY         VERSION   REPLACES               PHASE
oadp-operator.v1.5.2   OADP Operator   1.5.2     oadp-operator.v1.5.1   Succeeded
```

> **Note**
> 
> Match the OADP version to your OpenShift version. Red Hat publishes a support matrix, and each OADP release supports a specific range of OpenShift releases. Upgrade OADP when you upgrade the cluster.

---

## 4. Connecting a Bucket: Credentials and the DPA

#### Step one: a credentials secret

Vanya created an S3 bucket `insurekart-ocp-backups` in ap-south-1 with versioning on and an IAM user that can only read and write that bucket. The keys go into a file in the AWS CLI format. The values below are placeholders.

```plaintext
[default]
aws_access_key_id=AKIAEXAMPLEOADP12345
aws_secret_access_key=exampleSecretKeyForTheLessonOnly0000000
```

*credentials-velero, a local file that never goes into Git.*

```bash
oc create secret generic cloud-credentials -n openshift-adp --from-file cloud=credentials-velero
```

*The secret must be named in the DPA and the key must be cloud.*

#### Step two: the DataProtectionApplication

```yaml
apiVersion: oadp.openshift.io/v1alpha1
kind: DataProtectionApplication
metadata:
  name: dpa-prod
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
        objectStorage:
          bucket: insurekart-ocp-backups
          prefix: prod
        config:
          region: ap-south-1
          profile: default
        credential:
          name: cloud-credentials
          key: cloud
```

- **defaultPlugins:** `openshift` for OpenShift resource types, `aws` for S3 storage, `csi` for CSI volume snapshots.
- **nodeAgent:** turns on the node agent DaemonSet. Kopia is the uploader that moves volume data and deduplicates it.
- **backupLocations:** one bucket and a prefix. The operator turns this into a BackupStorageLocation named `dpa-prod-1`.
- **credential:** points at the secret and key created above.

```bash
oc apply -f dpa.yaml
oc get pods -n openshift-adp
oc get backupstoragelocations -n openshift-adp
```

```plaintext
NAME                                                READY   STATUS    RESTARTS   AGE
node-agent-7xk2p                                    1/1     Running   0          3m
node-agent-b9qfd                                    1/1     Running   0          3m
node-agent-tm4hz                                    1/1     Running   0          3m
openshift-adp-controller-manager-6d8f7c9b5d-q2x7l   1/1     Running   0          21m
velero-5c7d9f8b6c-lm4rt                             1/1     Running   0          3m

NAME         PHASE       LAST VALIDATED   AGE   DEFAULT
dpa-prod-1   Available   12s              3m    true
```

`Available` means Velero reached the bucket with those credentials. If it says `Unavailable`, run `oc logs deployment/velero -n openshift-adp` and look for an access denied or wrong region error before doing anything else.

---

## 5. Taking a Backup and Restoring It

A Backup custom resource names what to protect. This one takes the whole `claims-prod` project and asks for the volume snapshot data to be moved into the bucket, so the backup survives even if the storage system dies.

```yaml
apiVersion: velero.io/v1
kind: Backup
metadata:
  name: claims-manual
  namespace: openshift-adp
spec:
  includedNamespaces:
    - claims-prod
  snapshotMoveData: true
  storageLocation: dpa-prod-1
  ttl: 720h0m0s
```

*ttl of 720 hours keeps this backup for 30 days, then Velero deletes it from the bucket.*

![Backup flow in two rows. First row: the Backup custom resource for claims-prod goes to Velero, which saves 86 objects, then a CSI snapshot freezes the PVC in time, highlighted in yellow. Second row: a DataUpload, also yellow, where Kopia copies data, and finally the S3 bucket holding objects and data, shown in black.](../images/openshift-oadp/1796029407690-150801830.png)

*Objects and volume data both end up in the bucket, outside the cluster.*

OADP does not ship a separate `velero` binary on your laptop. The usual trick is an alias that runs the CLI already inside the Velero pod.

```bash
alias velero='oc -n openshift-adp exec deployment/velero -c velero -it -- ./velero'
velero backup get
oc get datauploads -n openshift-adp
```

```plaintext
NAME            STATUS      ERRORS   WARNINGS   CREATED                         EXPIRES   STORAGE LOCATION   SELECTOR
claims-manual   Completed   0        0          2026-11-21 14:02:11 +0000 UTC   29d       dpa-prod-1         <none>

NAME                  STATUS      STARTED   BYTES DONE    TOTAL BYTES   STORAGE LOCATION   AGE   NODE
claims-manual-x8f2k   Completed   6m        41203113984   41203113984   dpa-prod-1         6m    ip-10-0-61-14
```

The volume is 120 Gi but only about 41 GB was used, and Kopia copies only used data. A restore is another custom resource. `namespaceMapping` restores into a new project, which is how you test without touching production.

```yaml
apiVersion: velero.io/v1
kind: Restore
metadata:
  name: claims-drill
  namespace: openshift-adp
spec:
  backupName: claims-manual
  namespaceMapping:
    claims-prod: claims-drill
  restorePVs: true
```

#### Run it every night

Nobody remembers manual backups. A Schedule creates a Backup from its template on a cron timetable. Velero reads the cron in UTC by default, so 20:30 UTC is 2:00 AM IST.

```yaml
apiVersion: velero.io/v1
kind: Schedule
metadata:
  name: claims-nightly
  namespace: openshift-adp
spec:
  schedule: "30 20 * * *"
  template:
    includedNamespaces:
      - claims-prod
    snapshotMoveData: true
    storageLocation: dpa-prod-1
    ttl: 720h0m0s
```

---

## 6. OADP Compared With Other Ways to Protect a Cluster

| Option | What it protects | What it misses | Use it for |
|---|---|---|---|
| etcd backup | The whole cluster state at one moment | Volume data, and you cannot restore one project | Recovering a broken control plane |
| GitOps (Argo CD) | Manifests you chose to keep in Git | Secrets not in Git, runtime state, all data | Rebuilding apps from source |
| CSI snapshots alone | Volume data, fast | Kubernetes objects; often lost with the storage | Quick rollback before a risky change |
| Database dumps | One database, logically consistent | Everything else in the project | Point in time recovery of a database |
| OADP | Project objects plus volume data, off cluster | The control plane itself | Project restore and cluster migration |

These are layers, not rivals. A healthy cluster usually has etcd backups, GitOps for manifests, OADP for projects with data, and native dumps for the most important databases.

---

## 7. Vanya's Incident, Replayed Properly

Three weeks after the bad Friday, Vanya ran a planned drill: pretend `claims-prod` is gone and bring it back into a new project.

1. **Check the safety net:** `velero backup get` shows last night's `claims-nightly` backup as Completed with 0 errors.
2. **Restore to a side project:** apply a Restore with `namespaceMapping` from `claims-prod` to `claims-drill`.
3. **Watch the data come back:** `oc get datadownloads -n openshift-adp` moves from InProgress to Completed.
4. **Verify the app:** all 86 objects exist, the PostgreSQL pod is Running and a row count matches last night's report.
5. **Fix what the restore cannot:** the restored Route has a new host, so the drill uses a test hostname instead of the live one.
6. **Record the time:** 19 minutes from start to a working login page, against seven hours in the real incident.

> 💡 **What changed**
> 
> The cluster was the same and the developers were the same. What changed was that every project with data now had a nightly backup in a bucket outside the cluster, and Vanya had proved a restore works instead of assuming it would.

---

## 8. Common Myths

**✅ Pros**

- Reality: OADP restores single projects; etcd restores are for losing the control plane.
- Reality: a backup you have never restored is only a hope. Test restores into a side project.
- Reality: CSI snapshots alone usually live on the same storage system; move the data out with snapshotMoveData or Kopia.
- Reality: OADP is free to use with an OpenShift subscription and is supported by Red Hat.

**❌ Cons**

- Myth: an etcd backup already covers every application.
- Myth: once the Schedule shows Completed, the job is done.
- Myth: a snapshot is the same as a backup.
- Myth: you need a paid third party product to back up OpenShift projects.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Backup bucket in the same account with broad delete rights | A compromised account deletes backups too | Separate credentials, bucket versioning, object lock where possible |
| No ttl on backups | The bucket grows forever and costs keep rising | Set ttl on every Backup and Schedule template |
| Ignoring a PartiallyFailed status | Some volumes or objects were never saved | Run velero backup logs and fix the cause |
| Mismatched OADP and OpenShift versions | Operator or plugins fail after a cluster upgrade | Follow the support matrix and upgrade OADP with the cluster |
| Restoring over the live namespace for a test | Conflicts with running objects and confused users | Use namespaceMapping to restore into a new project |

---

## 10. Interview Questions on This Topic

OADP comes up in OpenShift administrator interviews, especially at banks and insurers that must prove recovery to auditors.

| Question | What a strong answer includes |
|---|---|
| What is OADP? | Red Hat operator that installs Velero with OpenShift plugins, configured through the DPA |
| OADP or etcd backup? | OADP for projects and data; etcd for control plane loss; you need both |
| Where do backups go? | A BackupStorageLocation in object storage outside the cluster, such as S3 or ODF buckets |
| How is volume data protected? | CSI snapshots, snapshot data movement with Kopia, or file system backup |
| How do you know backups work? | Scheduled restore drills into a mapped namespace and checks on the data |

#### A weak answer and a strong one

> OADP is the backup tool in OpenShift. You install it and it backs up the cluster.

> OADP is the Red Hat supported operator that runs Velero on OpenShift. I install it in openshift-adp, create a cloud credentials secret and a DataProtectionApplication with the openshift, aws and csi plugins and Kopia node agents. Schedules back up each data project nightly with snapshot data moved to S3 and a 30 day ttl. It does not replace etcd backups. Every month I restore one project into a side namespace and time it; our last drill took 19 minutes.

The strong answer separates OADP from etcd, names the actual objects and finishes with a measured restore, which is what interviewers really want to hear.

---

## 11. Try This Today

You can practise the whole flow for free on your own machine in about an hour.

- **Get a cluster:** install OpenShift Local with a free Red Hat developer account and give it at least 16 GB of memory.
- **Get a bucket:** deploy MinIO in a namespace called `minio` and create a bucket named `oadp-lab`.
- **Install OADP:** from OperatorHub, then create the credentials secret with your MinIO keys.
- **Write a DPA:** use the aws plugin with `s3ForcePathStyle: "true"` and `s3Url: http://minio.minio.svc:9000` under config, and confirm the BackupStorageLocation is Available.
- **Back up and restore:** deploy a small app with a PVC, back it up with `defaultVolumesToFsBackup: true`, delete the project and restore it into a new name.

---

## 12. Key Takeaways

- OADP is Red Hat's supported packaging of Velero, configured through one DataProtectionApplication in openshift-adp.
- It protects projects: their Kubernetes objects plus their volume data, stored in object storage outside the cluster.
- A BackupStorageLocation must show Available before any backup can succeed.
- Use Schedules with a ttl, move snapshot data out of the storage system, and never ignore PartiallyFailed.
- OADP complements etcd backups and GitOps; it does not replace them.
- Next up is **Velero**, which opens up the engine inside OADP: how backups, restores, hooks and resource filters really work.
