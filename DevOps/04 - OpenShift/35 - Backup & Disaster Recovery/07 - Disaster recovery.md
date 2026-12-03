# Disaster recovery

*OpenShift › Backup & Disaster Recovery*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-disaster-recovery

Charvi was an SRE at a logistics company in Gurugram. Its dispatch platform ran on an OpenShift cluster in the company's own data centre: three control plane nodes and twelve workers on VMware, serving about 2,300 delivery riders through the evening rush. One Thursday afternoon a storage maintenance window went badly. When the datastore came back, the etcd data on two of the three control plane VMs was corrupted, and etcd on those nodes kept crashing.

The riders noticed nothing at first. Pods that were already running kept running, and routes kept serving traffic. But the API server could not reach a majority of etcd, so nothing could change. The 6 PM autoscaling for the dinner peak could not add pods, and a hotfix for the rider app sat undeployed. The team spent 90 minutes rebooting nodes and hoping. The only etcd backup was four days old and sat on the disk of master-0, the one node that happened to survive. This lesson follows how Charvi got the cluster back, and what the team changed afterwards.

![Map of this topic. A black header node reads Disaster recovery and points to six parts. DR in one line and how it differs from HA. Restore cluster state, the documented procedure. Known disaster types and the fix for each. After the restore, CSRs, operators and GitOps. etcd and quorum, backups that count. And interview questions, what they really ask.](../images/openshift-disaster-recovery/1796029572830-705052684.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Disaster Recovery Means on OpenShift

> 💡 **In one line**
> 
> Disaster recovery on OpenShift is the set of documented procedures, backups and practised runbooks that bring a cluster and its workloads back after a failure too big for high availability to absorb, such as losing etcd quorum, losing control plane nodes or losing the whole site.

High availability and disaster recovery solve different problems. Three control plane nodes, multiple router replicas and pods spread across zones are **high availability**: they keep the cluster running when one thing breaks. **Disaster recovery** starts when HA has already lost, and a person has to decide on a recovery procedure.

Two numbers frame every decision. **RTO** is how long you may be down. **RPO** is how much recent change you may lose. An etcd backup taken at 1 AM gives you an RPO of everything that changed in the cluster since 1 AM.

> High availability is designed in. Disaster recovery is practised.

---

## 2. The Disasters OpenShift Documents

Red Hat's OpenShift documentation describes specific recovery procedures for specific failures. Matching the symptom to the right one is half the job.

| Situation | Symptoms | Recovery path |
|---|---|---|
| One control plane node or etcd member lost | API works, etcd reports 2 of 3 members | Replace the unhealthy etcd member |
| Majority of etcd members lost | API errors or times out, etcd crashlooping on two nodes | Restore to a previous cluster state from an etcd backup |
| Cluster was shut down for a long time | Nodes NotReady, many pending CSRs | Approve kubelet certificate requests |
| Bad change to cluster objects | Operators degraded after an admin change | Revert from Git; etcd restore only as a last resort |
| Whole cluster or site gone | Nothing to log in to | Build a new cluster, then restore apps with OADP or fail over |

Restoring etcd is the heaviest tool here. The docs call it a destructive action and a last resort, because it rewinds every object in the cluster, not just the broken one.

---

## 3. etcd, Quorum and Backups That Count

etcd stores every Kubernetes and OpenShift object. It needs a **quorum**, a majority of members, to accept any write. With three members you can lose one and keep going. Lose two and the cluster is frozen.

| etcd members | Majority needed | Failures it survives |
|---|---|---|
| 1 | 1 | 0 |
| 3 | 2 | 1 |
| 5 | 3 | 2 |

When the API is still answering, this is the first check, straight from the docs:

```bash
oc get etcd -o=jsonpath='{range .items[0].status.conditions[?(@.type=="EtcdMembersAvailable")]}{.message}{"\n"}{end}'
oc rsh -n openshift-etcd -c etcdctl etcd-master-0 etcdctl endpoint health --cluster
```

```plaintext
2 of 3 members are available, master-2 is unhealthy
```

#### Taking a backup that will actually help

OpenShift ships a script on every control plane node. Run it through a debug pod:

```bash
oc debug --as-root node/master-0
chroot /host
/usr/local/bin/cluster-backup.sh /home/core/assets/backup
```

*The script saves an etcd snapshot and the static pod resources for the control plane.*

```plaintext
found latest kube-apiserver: /etc/kubernetes/static-pod-resources/kube-apiserver-pod-14
found latest kube-controller-manager: /etc/kubernetes/static-pod-resources/kube-controller-manager-pod-9
found latest kube-scheduler: /etc/kubernetes/static-pod-resources/kube-scheduler-pod-8
found latest etcd: /etc/kubernetes/static-pod-resources/etcd-pod-11
Snapshot saved at /home/core/assets/backup/snapshot_2026-11-27_010004.db
snapshot db and kube resources are successfully saved to /home/core/assets/backup
```

That folder now holds two files: `snapshot_<timestamp>.db` and `static_kuberesources_<timestamp>.tar.gz`. You need both. Three rules make them useful:

- **Copy them off the cluster:** a backup on a control plane disk dies with that disk. Charvi was lucky that master-0 survived.
- **Match the version:** you must restore from a backup taken on the same z-stream release, so take a fresh one after every upgrade.
- **Protect them:** the snapshot holds every Secret in the cluster, so store it encrypted with tight access.

---

## 4. Charvi's Afternoon: Reading the Symptoms

With etcd down on two nodes, `oc` was nearly useless. Every request came back with an error like this:

```plaintext
Error from server: etcdserver: request timed out
```

When the API cannot help, you go to the nodes over SSH as the `core` user and look at containers directly.

```bash
ssh core@master-1.ocp.internal
sudo crictl ps -a --name etcd
```

```plaintext
CONTAINER       IMAGE                                                         CREATED         STATE     NAME   ATTEMPT   POD ID          POD
9c2e41b7d0f3a   quay.io/openshift-release-dev/ocp-v4.0-art-dev@sha256:4e1a   2 minutes ago   Exited    etcd   41        b83d6e0c2a91f   etcd-master-1
```

Attempt 41, exited. master-2 looked the same. Two of three members down meant no quorum, and the decision tree pointed one way.

![Decision tree for control plane trouble. A black node reads control plane in trouble, API slow or failing. A yellow question asks how many etcd members out of three are healthy. If 3 of 3, the problem is not etcd, check other operators, shown in grey. If 2 of 3, replace one member because quorum is still held. If 1 or 0, restore cluster state from an etcd backup, highlighted in yellow. That path leads to a black node, resync apps from Git to close the RPO gap.](../images/openshift-disaster-recovery/1796029574125-380855114.png)

*Count healthy etcd members first. The count decides the recovery path.*

---

## 5. Restoring to a Previous Cluster State

This is the documented procedure in outline. The exact steps have changed between OpenShift 4 releases, so always follow the restore page in the docs for your version. Read it fully before touching anything.

![Restore flow in two rows. First row, left to right: pick a recovery host and SSH to all three control plane nodes. Stop static pods on the other two nodes. Run cluster-restore.sh on the recovery host, highlighted in yellow. Second row: restart the kubelet and approve pending CSRs. Force a redeploy of etcd and the API servers, highlighted in yellow. Finally all members are healthy and operators are Available, shown in black.](../images/openshift-disaster-recovery/1796029575461-787579788.png)

*One healthy node becomes the seed. The other control plane nodes rejoin from it.*

1. **Pick a recovery host** that is healthy and holds, or can receive, the backup. Charvi chose master-0.
2. **Open SSH sessions** to every control plane node, because the API will be gone during the restore.
3. **On the other two nodes**, move the etcd, kube-apiserver, kube-controller-manager and kube-scheduler manifests out of `/etc/kubernetes/manifests`, and move the old etcd data directory aside.
4. **On the recovery host**, run the restore script against the backup folder.
5. **Restart the kubelet** on all control plane nodes and approve any pending certificate requests.
6. **Force a redeployment** of etcd and the control plane so the other nodes rejoin with fresh members.

```bash
sudo mv -v /etc/kubernetes/manifests/etcd-pod.yaml /tmp
sudo crictl ps | grep etcd | grep -Ev "operator|etcd-guard"
sudo mv -v /etc/kubernetes/manifests/kube-apiserver-pod.yaml /tmp
sudo mv -v /etc/kubernetes/manifests/kube-controller-manager-pod.yaml /tmp
sudo mv -v /etc/kubernetes/manifests/kube-scheduler-pod.yaml /tmp
sudo mv -v /var/lib/etcd/ /tmp
```

*Run on each non recovery node. The crictl line should print nothing before you move on.*

```bash
sudo -E /usr/local/bin/cluster-restore.sh /home/core/assets/backup
```

*Run on the recovery host only.*

```bash
sudo systemctl restart kubelet.service
oc get csr -o go-template='{{range .items}}{{if not .status}}{{.metadata.name}}{{"\n"}}{{end}}{{end}}' | xargs --no-run-if-empty oc adm certificate approve
oc patch etcd cluster -p='{"spec": {"forceRedeploymentReason": "recovery-'"$( date --rfc-3339=ns )"'"}}' --type=merge
oc patch kubeapiserver cluster -p='{"spec": {"forceRedeploymentReason": "recovery-'"$( date --rfc-3339=ns )"'"}}' --type=merge
```

*Restart the kubelet on every control plane node, approve CSRs, then force new revisions. The docs do the same for kubecontrollermanager and kubescheduler.*

> **Note**
> 
> Pods on worker nodes keep running through all of this. The restore rewinds the cluster's records, not the containers, which is why the next section matters.

---

## 6. After the Restore

The API came back on master-0 after about 25 minutes, and the full restore took Charvi 70 minutes. Then came the part people forget. The backup was four days old, so the cluster now believed it was four days in the past.

- **Operators:** watch `oc get co` until every cluster operator is Available and not Degraded. etcd and kube-apiserver take the longest.
- **Nodes:** check `oc get nodes`. Nodes added after the backup are unknown to the restored cluster and may need to rejoin.
- **Applications:** four days of Deployments, ConfigMaps and image changes were gone from etcd. Argo CD resynced them from Git within minutes.
- **Anything not in Git:** two hand made Secrets had to be recreated. That list became a ticket to move them into Git with sealed secrets.

> 💡 **What changed**
> 
> Charvi's team stopped treating the etcd backup as a file and started treating recovery as a practised skill. Backups now run every 6 hours after a health check, copy straight to object storage outside the data centre, and the team runs a full restore drill on a lab cluster every quarter. The last drill finished in 40 minutes.

---

## 7. Common Myths

**✅ Pros**

- Reality: three control plane nodes survive one failure; two failures still freeze the cluster.
- Reality: an etcd restore rewinds everything; GitOps and OADP cover what changed after the backup.
- Reality: running pods often keep serving during an etcd outage, which buys time to recover calmly.
- Reality: an untested runbook fails exactly when it is needed.

**❌ Cons**

- Myth: three control plane nodes mean we never need disaster recovery.
- Myth: an etcd backup alone is a complete backup of the applications.
- Myth: if the API is down, every workload is down too.
- Myth: having the procedure on the wiki is the same as being ready.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping etcd backups on the node | The disaster takes the backup too | Copy to encrypted storage off the cluster |
| Restoring for a single bad change | Rewinds every object in the cluster | Revert from Git or restore that namespace |
| Using an old backup after an upgrade | Restore is unsupported across z-streams | Take a fresh backup after each upgrade |
| Rebooting nodes in a loop | Hours lost, problem unchanged | Count etcd members and follow the tree |
| Skipping CSR approval | Nodes stay NotReady after recovery | Check oc get csr and approve pending ones |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| HA vs DR on OpenShift? | HA absorbs single failures by design; DR is a procedure for larger ones, judged by RTO and RPO |
| How many etcd failures can three members survive? | One, because quorum needs two of three |
| How do you back up etcd? | cluster-backup.sh via oc debug, snapshot plus static resources, copied off cluster, same z-stream |
| Two of three etcd members are lost. What now? | SSH in, confirm with crictl, restore to previous cluster state, then resync apps |
| What do you check after a restore? | Cluster operators, nodes, CSRs, and app objects changed since the backup |

#### A weak answer and a strong one

> If the cluster goes down we restore the etcd backup and everything comes back.

> First I count healthy etcd members. With one member lost I replace it; with quorum gone I follow the restore to previous cluster state procedure using a backup from the same z-stream, kept off cluster. That rewinds the whole cluster, so afterwards I let Argo CD resync apps and check operators, nodes and pending CSRs. We drill it every quarter; the last run took 40 minutes.

The strong answer picks the path from the symptom, knows the limits of an etcd restore and shows the candidate has practised it.

---

## 10. Try This Today

You can practise most of this for free.

- **Get a cluster:** install OpenShift Local with a free Red Hat Developer account, or use any lab cluster you are allowed to break.
- **Back up:** run `oc debug --as-root node/<node>`, then `chroot /host` and `/usr/local/bin/cluster-backup.sh /home/core/assets/backup`, and list the two files it creates.
- **Check health:** run the EtcdMembersAvailable jsonpath query and `etcdctl endpoint health --cluster` from an etcd pod.
- **Write the runbook:** on one page, write your decision tree, who declares a disaster, where backups live and your RTO and RPO.

---

## 11. Key Takeaways

- HA keeps you running through single failures; DR is a practised procedure for the bigger ones.
- Three etcd members survive one failure; losing two freezes the API while running pods keep serving.
- cluster-backup.sh saves a snapshot and static resources; copy both off the cluster and match the z-stream.
- Restoring to a previous cluster state rewinds everything, so it is the last resort.
- After a restore, check operators, nodes and CSRs, and resync apps from Git.
- Next up is **Restore**, which zooms in on bringing back namespaces, volumes and objects with OADP without rewinding the whole cluster.
