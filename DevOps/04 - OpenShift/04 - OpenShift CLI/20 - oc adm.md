# oc adm

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-adm

Aryan was the only SRE on the platform team of a logistics company in Hyderabad. Their OpenShift cluster ran on VMware with 3 control plane nodes and 6 workers, and it powered the tracking app used by about 18,000 delivery partners. On a Friday the infrastructure team sent a short message: the VMware host under two workers needed a firmware update on Saturday at 11 PM.

The last time this happened, before Aryan joined, someone simply powered off the worker VMs. Pods on those nodes died at once, the scheduler took a while to notice, and riders saw errors for about 6 minutes during the late evening rush. On the same Friday a new developer needed edit access to the tracking project, and Red Hat support asked for diagnostic data on a slow etcd ticket. Three different admin jobs, one weekend. All three live under the same command: `oc adm`.

![Map of this topic. A black header node reads oc adm and points to a dashed box with six parts. What it is, the admin toolbox. Diagnostics, must-gather and inspect. Node maintenance, cordon, drain and uncordon. Upgrades and cleanup, upgrade, prune and certificates. Access control, policy, groups and who-can. Interview questions, what they really ask.](../images/openshift-oc-adm/1796027057864-590725363.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What oc adm Is

> 💡 **In one line**
> 
> `oc adm` is the administrator command group of the OpenShift CLI, used to maintain nodes, manage access, gather diagnostics, run upgrades and clean up the cluster, and most of its subcommands need cluster admin level permissions.

Regular `oc` commands like `oc get`, `oc apply` and `oc logs` are for working with applications inside projects. `oc adm` is for looking after the cluster itself. Many things it does are possible with plain YAML and `oc apply`, but `oc adm` wraps them into safe, well tested commands that do the right steps in the right order.

Because the commands are powerful, a normal developer account will get `Forbidden` errors on most of them. That is intended. In real teams only the platform or SRE group holds the `cluster-admin` role.

---

## 2. The Command Families

Run `oc adm --help` to see the full list. These are the ones you will use most.

| Family | Subcommands | What it is for |
|---|---|---|
| Node maintenance | cordon, uncordon, drain, taint | Taking nodes out of service safely |
| Resource usage | top nodes, top pods | CPU and memory from the metrics API |
| Access control | policy, groups | Granting roles, SCCs and group membership |
| Diagnostics | must-gather, inspect, node-logs | Collecting data for debugging and support |
| Cluster lifecycle | upgrade, release info | Checking and starting version updates |
| Housekeeping | prune, certificate approve | Removing old images and builds, approving CSRs |
| Projects | new-project | Creating a project with a chosen admin and node selector |

---

## 3. Node Maintenance: Cordon, Drain, Uncordon

This is the fix for Aryan's Saturday job. Instead of switching off a worker, you first move its workloads away in a controlled way.

![Node maintenance flow from top to bottom. oc adm cordon, no new pods land here. oc adm drain, highlighted in yellow, evicts pods and respects PodDisruptionBudgets. Controllers reschedule, pods start on other workers. Maintenance window, patch, move or reboot. oc adm uncordon, shown in black, the node takes pods again.](../images/openshift-oc-adm/1796027058715-384337572.png)

*Drain moves work away gracefully before the node goes down, so users never notice.*

#### Stop new pods landing on the node

```bash
oc adm cordon worker-1.ocp.example.in
oc get node worker-1.ocp.example.in
```

```plaintext
node/worker-1.ocp.example.in cordoned
NAME                      STATUS                     ROLES    AGE    VERSION
worker-1.ocp.example.in   Ready,SchedulingDisabled   worker   212d   v1.31.6
```

#### Move the running pods away

```bash
oc adm drain worker-1.ocp.example.in --ignore-daemonsets --delete-emptydir-data --timeout=600s
```

*Drain cordons the node if needed, then evicts every pod that is not part of a DaemonSet.*

On an OpenShift 4.18 cluster the output looks like this, trimmed; your pod names will differ.

```plaintext
node/worker-1.ocp.example.in already cordoned
Warning: ignoring DaemonSet-managed Pods: openshift-dns/dns-default-v7rq4, openshift-dns/node-resolver-zt9lm, openshift-machine-config-operator/machine-config-daemon-4mz8d, openshift-monitoring/node-exporter-q2n7s, openshift-ovn-kubernetes/ovnkube-node-jx4tp
evicting pod tracking/tracking-api-7c9d5b6f4-k2xlp
evicting pod tracking/tracking-worker-5f8b9c7d6-9rtzq
pod/tracking-worker-5f8b9c7d6-9rtzq evicted
pod/tracking-api-7c9d5b6f4-k2xlp evicted
node/worker-1.ocp.example.in drained
```

- **--ignore-daemonsets:** DaemonSet pods such as DNS, networking and node exporters belong on every node, so drain leaves them in place. Without this flag drain refuses to continue.
- **--delete-emptydir-data:** allows eviction of pods that use `emptyDir` volumes. That scratch data is lost, which is usually fine.
- **--timeout:** gives up after the set time instead of hanging forever.
- **--force:** also deletes bare pods that no controller manages. Those pods will not come back, so use it only when you understand that.

Drain uses the eviction API, so it honours PodDisruptionBudgets. If evicting a pod would break its budget, you will see `Cannot evict pod as it would violate the pod's disruption budget` and drain keeps retrying. That is a feature, not a bug: it stops you taking down the last healthy replica.

#### Bring it back

```bash
oc adm uncordon worker-1.ocp.example.in
```

```plaintext
node/worker-1.ocp.example.in uncordoned
```

Aryan wrapped the steps into a small script so the order can never be skipped at 11 PM.

```bash
#!/usr/bin/env bash
set -euo pipefail

node="${1:?usage: drain-node.sh NODE_NAME}"

oc adm cordon "$node"
oc adm drain "$node" --ignore-daemonsets --delete-emptydir-data --timeout=600s

echo "Node $node is drained. Finish the maintenance, then press Enter."
read -r _

oc adm uncordon "$node"
oc get node "$node"

```

*drain-node.sh: cordon, drain, pause for the maintenance, then uncordon.*

---

## 4. Watching Resource Use

Before draining, check that the remaining workers have room for the pods that will move.

```bash
oc adm top nodes
```

```plaintext
NAME                      CPU(cores)   CPU%   MEMORY(bytes)   MEMORY%
master-0.ocp.example.in   1123m        14%    12874Mi         83%
master-1.ocp.example.in   986m         12%    11902Mi         77%
master-2.ocp.example.in   1041m        13%    12230Mi         79%
worker-1.ocp.example.in   2310m        14%    21456Mi         68%
worker-2.ocp.example.in   2785m        17%    23018Mi         73%
worker-3.ocp.example.in   1904m        11%    17766Mi         56%
```

These numbers come from the cluster metrics API, which OpenShift monitoring provides. `oc adm top pods -n tracking --sort-by=memory` does the same for pods. If two workers are going down and the other four are already above 80% memory, you need to add capacity first.

---

## 5. Access Control With oc adm policy

The new developer needed edit access to one project only. One command creates the RoleBinding.

```bash
oc adm policy add-role-to-user edit riya -n tracking
```

```plaintext
clusterrole.rbac.authorization.k8s.io/edit added: "riya"
```

| Command | What it does |
|---|---|
| add-role-to-user edit riya -n tracking | Grants a role inside one project |
| add-cluster-role-to-user cluster-reader auditor | Grants a role across the whole cluster |
| remove-role-from-user edit riya -n tracking | Takes a project role away |
| add-role-to-group view qa-team -n tracking | Grants a role to a whole group |
| add-scc-to-user anyuid -z legacy-app -n tracking | Lets a service account use an SCC |
| who-can delete pods -n tracking | Lists every user and group with that permission |

```bash
oc adm groups new sre-team aryan meera
oc adm policy who-can delete pods -n tracking
```

*Create a group with two members, then audit who can delete pods.*

```plaintext
group.user.openshift.io/sre-team created
resourceaccessreviewresponse.authorization.openshift.io/<unknown>

Namespace: tracking
Verb:      delete
Resource:  pods

Users:  riya
        system:admin
        system:serviceaccount:openshift-kube-controller-manager:kube-controller-manager

Groups: sre-team
        system:cluster-admins
        system:masters
```

> **Note**
> 
> Grant the smallest role that does the job. `edit` in one project is right for a developer. `cluster-admin` for a developer is how clusters get broken on a Friday evening. Give the `anyuid` SCC only to the specific service account that truly needs it, never to everyone.

---

## 6. Diagnostics: must-gather, inspect and node-logs

When you open a case with Red Hat support, the first request is almost always a must-gather. It collects cluster resources, operator logs and node data into one folder.

![must-gather flow in two rows. First row: you run oc adm must-gather, a temp namespace is created for the run, and a gather pod collects data and logs, highlighted in yellow. Second row: the data is copied locally into your dest dir, highlighted in yellow, cleanup removes the namespace, and you tar and upload it to the support case, shown in black.](../images/openshift-oc-adm/1796027059517-944339039.png)

*must-gather runs inside the cluster, copies the data out, then tidies up after itself.*

```bash
oc adm must-gather --dest-dir=./mg-etcd-case
tar cvaf mg-etcd-case.tar.gz mg-etcd-case/
```

*Gather everything into a named folder, then compress it for the case upload.*

```plaintext
[must-gather      ] OUT namespace/openshift-must-gather-8xk2p created
[must-gather      ] OUT clusterrolebinding.rbac.authorization.k8s.io/must-gather-q7wzl created
[must-gather      ] OUT pod for plug-in image quay.io/openshift-release-dev/ocp-v4.0-art-dev@sha256:9b1e... created
[must-gather-5hb7m] POD Gathering data for ns/openshift-etcd...
[must-gather-5hb7m] POD Gathering data for ns/openshift-kube-apiserver...
[must-gather      ] OUT namespace/openshift-must-gather-8xk2p deleted
```

That output is trimmed; a real run prints hundreds of lines and takes a few minutes. For a smaller, targeted capture use these two.

```bash
oc adm inspect ns/tracking --dest-dir=./inspect-tracking
oc adm node-logs worker-2.ocp.example.in -u kubelet --tail=50
```

*inspect gathers one namespace or object with its pod logs; node-logs reads a systemd unit's journal from a node without SSH.*

---

## 7. Upgrades and Cleanup

```bash
oc adm upgrade
```

*With no arguments it only shows status and available updates. It does not start anything.*

```plaintext
Cluster version is 4.18.21

Upstream is unset, so the cluster will use an appropriate default.
Channel: stable-4.18 (available channels: candidate-4.18, candidate-4.19, eus-4.18, fast-4.18, fast-4.19, stable-4.18, stable-4.19)

Recommended updates:

  VERSION     IMAGE
  4.18.24     quay.io/openshift-release-dev/ocp-release@sha256:5c1f3a...
```

Versions in that output are an example; yours will differ. `oc adm upgrade --to-latest=true` or `--to=4.18.24` starts an update, and the Cluster Version Operator then rolls it out, draining and rebooting nodes one pool at a time.

```bash
oc adm prune images --keep-tag-revisions=3 --keep-younger-than=60m
oc adm prune images --keep-tag-revisions=3 --keep-younger-than=60m --confirm
```

*Prune is a dry run by default. Read the list first, then add --confirm to actually delete.*

```bash
oc get csr
oc adm certificate approve csr-8x2lm
```

*Approve a pending certificate signing request, for example when adding a new worker node by hand.*

> 💡 **The pattern behind oc adm**
> 
> Most oc adm commands either look before they act or act in a careful order. Upgrade shows before it starts, prune lists before `--confirm`, drain respects disruption budgets. Use that habit yourself: read first, then change.

---

## 8. Aryan's Weekend, Done Properly

1. **Friday, access:** `oc adm policy add-role-to-user edit riya -n tracking`, checked with `who-can`.
2. **Friday, support:** `oc adm must-gather`, compressed and attached to the etcd case in 15 minutes.
3. **Saturday, capacity check:** `oc adm top nodes` showed the four remaining workers under 70% memory.
4. **Saturday, maintenance:** ran `drain-node.sh` for worker-1, waited for the VM move, pressed Enter, then repeated for worker-2.
5. **Verify:** `oc get nodes` showed all six workers *Ready* and the tracking pods spread out again.

The firmware update took 40 minutes. Error rates on the tracking app stayed flat the whole time, and not one delivery partner noticed.

---

## 9. Common Myths and Mistakes

**✅ Pros**

- Reality: drain moves pods gracefully and respects PodDisruptionBudgets.
- Reality: oc adm upgrade with no flags only shows status.
- Reality: prune lists what it would delete until you add --confirm.
- Reality: must-gather cleans up its temporary namespace when done.

**❌ Cons**

- Myth: draining a node is the same as switching it off.
- Myth: typing oc adm upgrade immediately starts an upgrade.
- Myth: oc adm prune deletes images as soon as you run it.
- Myth: must-gather leaves heavy pods running in your cluster.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Powering off a node without draining | Pods die mid request and users see errors | Cordon and drain first, then shut down |
| Forgetting to uncordon | Node sits empty and others run hot | Script uncordon as the last step |
| Using --force by habit | Bare pods are deleted and never return | Find who owns those pods first |
| Giving cluster-admin to developers | Anyone can break the whole cluster | Grant edit or view in one project |
| Granting anyuid to a whole namespace | Every pod can run as root | Grant the SCC to one service account |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you take a node down for maintenance? | cordon, drain with --ignore-daemonsets, maintain, uncordon |
| Why might drain hang? | A PodDisruptionBudget would be violated, or a pod will not terminate |
| How do you give a user access to one project? | oc adm policy add-role-to-user edit user -n project |
| What is must-gather? | Collects cluster data in a temporary namespace for debugging and support cases |
| How do you clean old images safely? | oc adm prune images as a dry run, then --confirm |

#### A weak answer and a strong one

> oc adm is used for admin work. To maintain a node I drain it.

> oc adm is the admin command group. For node maintenance I check capacity with oc adm top nodes, then cordon and drain with --ignore-daemonsets and --delete-emptydir-data, which evicts pods while respecting PodDisruptionBudgets. After the work I uncordon. For access I grant the smallest role per project with oc adm policy, and for support cases I run must-gather. We moved two workers during a busy evening without a single failed request.

The strong answer shows order, flags, the reason drain is safe and a real result.

---

## 11. Try This Today

Install OpenShift Local (free with a Red Hat developer account) on a laptop with at least 16 GB of RAM, and log in as `kubeadmin`.

- **Step 1:** run `oc adm top nodes` and `oc adm top pods -A --sort-by=memory | head`.
- **Step 2:** create a test user group with `oc adm groups new demo-team developer`, grant `view` in a project, then check with `oc adm policy who-can get pods -n <project>`.
- **Step 3:** cordon the single node, look at `oc get nodes`, then uncordon it. Do not drain the only node.
- **Step 4:** run `oc adm inspect ns/default --dest-dir=./inspect-test` and browse the folder.

---

## 12. Key Takeaways

- oc adm is the administrator toolbox, and most of it needs cluster admin rights.
- Cordon, drain, maintain, uncordon is the safe order for any node work.
- Drain respects PodDisruptionBudgets, which protects your last healthy replicas.
- oc adm policy grants roles and SCCs; always choose the smallest scope.
- must-gather, inspect and node-logs collect evidence without SSH into nodes.
- Next up is **oc debug**, which opens a shell on a node or a copy of a broken pod so you can investigate from inside.
