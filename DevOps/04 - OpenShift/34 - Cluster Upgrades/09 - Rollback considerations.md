# Rollback considerations

*OpenShift › Cluster Upgrades*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-rollback-considerations

Advik led the platform team at an edtech company in Noida that streams live classes to about 1.2 lakh students. Their self managed OpenShift cluster on AWS had 3 control plane nodes and 12 workers. The change request for the 4.19 to 4.20 update had a neat line under *Rollback plan*: "Roll back to 4.19 within 30 minutes if anything breaks." Nobody questioned it, because that is how application deployments work.

On Saturday night the control plane updated cleanly. Then, with 5 of 12 workers on the new version, the vendor endpoint security agent, a DaemonSet the security team insisted on, started crash looping on every updated node. Policy said no node could serve traffic without it. Advik went looking for the rollback button and found there was none. The 30 minute plan did not exist. By 2 AM Advik had paused the worker pool, cordoned the 5 updated nodes and squeezed Sunday's classes onto 7 workers. Peak hour had 40,000 students online, and several classes buffered. The vendor shipped a fixed agent three days later.

![Map of this topic. A black header node, Rollback considerations, points to six parts in a dashed box. Forward only, no version downgrade. Canary and paused pools, limit the blast radius. What you can undo, apps, configs and pools. Advik's promise, a 30 minute rollback. Safety nets, etcd and OADP backups. Interview questions, what they really ask.](../images/openshift-rollback-considerations/1796029886003-734964418.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Rollback Means in OpenShift 4

> 💡 **In one line**
> 
> OpenShift 4 cluster updates are forward only: Red Hat supports updating to a newer version but not reverting a cluster to an older one, so rollback planning is really about limiting how far a bad update spreads, protecting data with backups, and fixing forward.

A cluster update changes far more than a container image. It migrates etcd data, updates every operator, changes Custom Resource Definitions and rewrites the operating system on every node. Many of these steps cannot be cleanly reversed. That is why the Cluster Version Operator only moves forward, and why the documentation tells you to contact Red Hat Support if an update fails rather than trying to go back.

This does not mean you are helpless. It means the word *rollback* must be broken into smaller questions: what exactly broke, what can be undone, and how much of the cluster is affected.

---

## 2. What You Can and Cannot Undo

![Decision tree after something breaks following an update. At the top, in black, broke after update, what exactly broke. Three branches. App or config, your own change, leads to roll back the app with a Git revert or rollout undo. Platform regression, a new version issue, highlighted in yellow, leads to contain and fix forward by pausing pools and taking the next z-stream, also yellow. Control plane lost, etcd or the API down, leads to disaster recovery, an etcd restore with support, shown in black.](../images/openshift-rollback-considerations/1796029887338-210512761.png)

*Different failures have different undo paths. Only one of them involves restoring the cluster itself.*

| Change | Can you undo it? | How |
|---|---|---|
| Your app deployment | Yes | oc rollout undo, or revert the commit in GitOps |
| A custom MachineConfig you added | Yes | Delete or revert it; the MCO rolls nodes to the previous rendered config |
| An Operator from OperatorHub | Rarely | OLM does not support downgrades; reinstalling an older version risks CRD and data problems |
| Cluster version, control plane | No | Fix forward; Red Hat Support for anything else |
| Node OS from the release | No | Pause pools before the update reaches more nodes |
| The whole cluster state | Only as disaster recovery | etcd restore from a backup, ideally with Red Hat Support |

---

## 3. The Safety Net: An etcd Backup Before Every Update

The documentation recommends backing up etcd before every update. The backup script ships on every control plane node.

```bash
oc debug --as-root node/master-0
chroot /host
/usr/local/bin/cluster-backup.sh /home/core/assets/backup
```

*Open a debug shell on one control plane node, switch to the host file system, and run the backup script.*

On an OpenShift 4.20 control plane node the end of the output looks like this; paths and numbers will differ.

```plaintext
found latest kube-apiserver: /etc/kubernetes/static-pod-resources/kube-apiserver-pod-28
found latest kube-controller-manager: /etc/kubernetes/static-pod-resources/kube-controller-manager-pod-11
found latest kube-scheduler: /etc/kubernetes/static-pod-resources/kube-scheduler-pod-9
found latest etcd: /etc/kubernetes/static-pod-resources/etcd-pod-7
Snapshot saved at /home/core/assets/backup/snapshot_2026-12-13_172904.db
snapshot db and kube resources are successfully saved to /home/core/assets/backup
```

You get two files: the etcd snapshot and a tar file of static pod resources. Keep them together, and copy them off the cluster straight away, because a backup that lives only on the node you might lose is not a backup.

```bash
mkdir -p etcd-backup-2026-12-13
scp core@master-0:/home/core/assets/backup/* etcd-backup-2026-12-13/
```

*Run from the bastion host, then move the folder to encrypted storage outside the cluster.*

> **Note**
> 
> An etcd restore puts cluster data back to the moment of the snapshot. It does not downgrade the node operating systems or binaries that already moved forward, so restoring a pre update snapshot is disaster recovery, not a version rollback. Use it for a lost control plane, and preferably with Red Hat Support on the call.

---

## 4. Application Safety: OADP and GitOps

etcd holds Kubernetes objects, not the data inside your persistent volumes. For applications, use the OpenShift API for Data Protection (OADP), which is built on Velero, and take a backup of important namespaces before the update.

```yaml
apiVersion: velero.io/v1
kind: Backup
metadata:
  name: pre-update-2026-12-13
  namespace: openshift-adp
spec:
  includedNamespaces:
    - live-classes
    - payments
  ttl: 720h0m0s
```

*A one off OADP backup of two namespaces, kept for 30 days in the default backup location.*

If your manifests live in Git and OpenShift GitOps (Argo CD) applies them, you already have the other half: any app or config change can be reverted with a commit. Teams that need a true version rollback for critical services often run two clusters and move traffic between them, so the old cluster stays untouched until the new one has proved itself.

---

## 5. Limiting the Blast Radius: Canary and Paused Pools

Since you cannot go back, the real control is how far forward you let an update go. The MCO lets you pause a MachineConfigPool so its nodes do not update, and create a small custom pool to act as a canary.

```yaml
apiVersion: machineconfiguration.openshift.io/v1
kind: MachineConfigPool
metadata:
  name: workercanary
spec:
  machineConfigSelector:
    matchExpressions:
      - key: machineconfiguration.openshift.io/role
        operator: In
        values: [worker, workercanary]
  nodeSelector:
    matchLabels:
      node-role.kubernetes.io/workercanary: ""
```

*A custom pool that uses the same MachineConfigs as worker, for nodes carrying the workercanary role label.*

```bash
oc label node worker-0 worker-1 node-role.kubernetes.io/workercanary=
oc patch mcp/worker --type merge --patch '{"spec":{"paused":true}}'
oc get mcp
```

*Move two nodes into the canary pool and pause the main worker pool before starting the update.*

```plaintext
NAME           CONFIG                                                   UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
master         rendered-master-8c1d0f4b7e2a9c55d6f3b1e0a4c7d922         True      False      False      3              3                   3                     0                      530d
worker         rendered-worker-1f7a3c9e5b2d8a0466e1c7f9b3d5a812         True      False      False      10             10                  10                    0                      530d
workercanary   rendered-workercanary-6d2e9b4f1a7c3e8051b6d2f9a4c7e1b3   True      False      False      2              2                   2                     0                      3m
```

![Canary update plan in two rows. Top row: back up etcd and apps. Pause pools, all but the canary, highlighted in yellow. Update the control plane. Arrow down to the second row: canary pool, highlighted in yellow, where 2 nodes update. Real traffic, watched for a day. Finally, in black, unpause the rest of the workers.](../images/openshift-rollback-considerations/1796029888407-828674598.png)

*The control plane always updates. Workers update only when you unpause their pool.*

The control plane pool cannot be paused, so the masters always move with the update. Keep worker pools paused only for the window you need, because a paused pool also stops other machine config changes, including certificate rotation, from reaching its nodes.

---

## 6. Fixing Forward Instead

Red Hat removes update paths that have known problems and publishes them as conditional updates. Check them before choosing a target.

```bash
oc adm upgrade --include-not-recommended
```

*Lists recommended updates and also the supported but not recommended ones, with the known risk for each.*

```plaintext
Cluster version is 4.20.6

Upstream is unset, so the cluster will use an appropriate default.
Channel: stable-4.21

Recommended updates:

  VERSION     IMAGE
  4.21.3      quay.io/openshift-release-dev/ocp-release@sha256:...

Supported but not recommended updates:

  Version: 4.21.1
  Image: quay.io/openshift-release-dev/ocp-release@sha256:...
  Recommended: False
  Reason: ExampleKnownIssue
  Message: Example text; the real message names the affected platforms and links the knowledge article.
```

*Shape of the output, trimmed. The risk name and message here are placeholders.*

When a regression does land, the usual path is: contain it by pausing pools and cordoning affected nodes, apply the workaround from the Red Hat knowledge article or the vendor, and move to the next z-stream that contains the fix.

---

## 7. Advik's Next Update, Planned Properly

For 4.20 to 4.21, Advik rewrote the rollback section of the change request so it said only true things.

1. **Check compatibility:** confirm the security agent, the CSI driver and every OperatorHub Operator support 4.21.
2. **Back up:** run `cluster-backup.sh`, copy the files off the cluster, and take an OADP backup of the class and payment namespaces.
3. **Shrink the blast radius:** label 2 workers into `workercanary` and pause the main worker pool.
4. **Update:** the control plane and the canary nodes move to 4.21; 10 workers stay on 4.20.
5. **Prove it:** real live classes run on the canary nodes for 24 hours while the team watches agent health, latency and errors.
6. **Finish or contain:** if healthy, unpause the worker pool; if not, cordon the canaries and fix forward with only 2 nodes affected.

The canary nodes ran clean for a day and the rest of the pool finished on Monday night. The change request now read: "Control plane is forward only. Workers are protected by a paused pool and a 2 node canary. Apps can be reverted through Git. etcd and OADP backups exist for disaster recovery." The manager approved it in five minutes.

> 💡 **What changed**
> 
> Advik stopped promising a rollback that OpenShift does not offer, and planned around what it does offer: paused pools, a canary, backups and fixing forward. A failure on 2 canary nodes is an inconvenience; on 5 production nodes it was a weekend.

---

## 8. Common Myths

**✅ Pros**

- Reality: cluster updates are forward only; you plan containment, not reversal.
- Reality: an etcd restore brings back data, not older node binaries, so it is disaster recovery.
- Reality: OADP and GitOps protect apps and config; etcd backups protect cluster state.
- Reality: pausing worker pools and using a canary pool keeps most nodes on the old version.

**❌ Cons**

- Myth: you can roll a cluster back to the previous version like a deployment.
- Myth: restoring last week's etcd backup is a clean way to downgrade.
- Myth: one etcd backup protects everything, including volume data.
- Myth: once an update starts, every node will be updated no matter what.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing "roll back in 30 minutes" in the plan | The team discovers mid incident that it is impossible | Write containment and fix forward steps that really exist |
| Keeping the etcd backup only on the node | Losing the node loses the backup too | Copy it off cluster to encrypted storage right away |
| Updating all workers at once | One regression hits every node together | Pause pools and use a small canary pool |
| Leaving pools paused for weeks | Config changes and certificate rotation stop reaching nodes | Unpause as soon as the canary is proven |
| Skipping vendor compatibility checks | Agents, drivers or Operators break on the new version | Check every DaemonSet vendor and Operator before you start |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Can you roll back an OpenShift 4 update? | No supported downgrade; contain, fix forward, involve support |
| What is an etcd backup for, then? | Disaster recovery of cluster state, taken before every update and stored off cluster |
| How do you limit risk on workers? | Pause the worker pool, update a small canary pool first, then unpause |
| What protects application data? | OADP backups of namespaces and volumes, plus manifests in Git |
| How do you pick a safe target version? | Recommended updates only; check conditional risks with include-not-recommended |

#### A weak answer and a strong one

> If the update causes problems we just roll back to the previous version, the same way we roll back a deployment.

> OpenShift 4 updates are forward only, so I plan containment instead. Before starting I take an etcd backup and copy it off the cluster, take OADP backups of critical namespaces, and check vendor and Operator support. Then I pause the main worker pool and let a two node canary pool update with the control plane. If the canary shows a regression, only two nodes are affected and I fix forward with the next z-stream or a workaround. etcd restore is for disaster recovery, with Red Hat Support.

---

## 11. Try This Today

- **Get a cluster:** install Red Hat OpenShift Local with a free Red Hat developer account.
- **Practise the backup:** open a debug shell on the node, run `cluster-backup.sh` into `/home/core/assets/backup` and list the two files it creates.
- **Practise pausing:** run `oc patch mcp/worker --type merge --patch '{"spec":{"paused":true}}'`, check `oc get mcp worker -o jsonpath='{.spec.paused}'`, then set it back to false.
- **Check update risks:** run `oc adm upgrade --include-not-recommended` and read the output, even if nothing is listed.
- **Write a plan:** draft a one page rollback section for an imaginary update, using only steps from this lesson.

---

## 12. Key Takeaways

- OpenShift 4 cluster updates are forward only; Red Hat does not support reverting to an older version.
- Apps, configs and custom MachineConfigs can be undone; the cluster version and node OS cannot.
- Take an etcd backup before every update and copy it off cluster; restore is disaster recovery, not a downgrade.
- OADP and GitOps protect application data and manifests.
- Paused worker pools and a small canary pool are the real rollback plan for workers.
- Next up is **Disconnected upgrades**, which shows how to update clusters that cannot reach the internet by mirroring releases into a local registry.
