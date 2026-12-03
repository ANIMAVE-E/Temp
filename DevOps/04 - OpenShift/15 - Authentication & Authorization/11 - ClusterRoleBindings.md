# ClusterRoleBindings

*OpenShift › Authentication & Authorization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-clusterrolebindings

Tvisha had just joined the platform security team at a lending company in Gurugram. The OpenShift 4.16 cluster ran 31 namespaces, including the loan disbursal service that moved about 40 crore rupees a day. An internal access review was due in five days, and the first question on the checklist was simple: who can do anything on this cluster?

The answer took Tvisha an hour to find and was not pretty. Across 6 ClusterRoleBindings, 19 subjects held `cluster-admin`. Seven were people who had left the company. Two were contractors from a migration project that ended in March. A Jenkins service account from a retired namespace still had full power, and so did a dashboard tool that only ever read metrics. Any of these could delete every Secret in the cluster with one command. Tvisha had five days to bring the list down to the few people who truly needed it, without breaking a single deployment.

![Map of this topic. A black header node, ClusterRoleBindings, points to a dashed box with six parts in two rows. Top row: what it is, access across the cluster, in yellow. Anatomy, subjects and a ClusterRole. Shipped bindings, the defaults you inherit. Bottom row: auditing, who holds cluster-admin, in yellow. When to use one, a short decision path. Interview questions, what they really ask, in grey.](../images/openshift-clusterrolebindings/1796024448649-175533195.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a ClusterRoleBinding Is

> 💡 **In one line**
> 
> A ClusterRoleBinding is a cluster scoped RBAC object that gives users, groups or service accounts the rules of one ClusterRole across the entire cluster: in every namespace that exists now or later, on cluster scoped objects, and on non resource URLs.

You met the RoleBinding in the previous topic, which grants access inside one namespace. A ClusterRoleBinding has the same two parts, `subjects` and `roleRef`, but no namespace at all. Whatever the referenced ClusterRole allows, the subjects can do everywhere.

That makes it the most powerful object in OpenShift RBAC and the one that needs the most care. A RoleBinding mistake hurts one project. A ClusterRoleBinding mistake hurts all of them.

> Every ClusterRoleBinding is a promise that this subject should be trusted in every namespace, including the ones nobody has created yet.

---

## 2. ClusterRoleBinding Versus RoleBinding

|  | RoleBinding | ClusterRoleBinding |
|---|---|---|
| Has a namespace | Yes | No |
| roleRef can be | Role or ClusterRole | ClusterRole only |
| Access works in | Its own namespace | All namespaces, present and future |
| Grants nodes, PVs, CRDs | No | Yes, if the ClusterRole allows it |
| Grants non resource URLs | No | Yes |
| Who can usually create it | Project admins | Cluster admins |
| oc command | oc adm policy add-role-to-user | oc adm policy add-cluster-role-to-user |

The second row matters in interviews. A ClusterRoleBinding cannot point at a namespaced Role, because a Role only makes sense inside its own namespace.

---

## 3. Anatomy and Creating One

Here are the two bindings Tvisha planned to keep at the end of the cleanup. The first gives full power to a group, not to individuals. The second gives a dashboard tool read access everywhere, which is all it needs.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: platform-admins-cluster-admin
subjects:
  - kind: Group
    apiGroup: rbac.authorization.k8s.io
    name: platform-admins
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: cluster-admin
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: dashboards-cluster-reader
subjects:
  - kind: ServiceAccount
    name: grafana
    namespace: observability
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: cluster-reader
```

*cluster-bindings.yaml: no namespace in metadata, and roleRef.kind is always ClusterRole.*

![A white subjects node, group platform-admins, points to a black ClusterRoleBinding node with no namespace. That points to a yellow roleRef node, which must be a ClusterRole. The roleRef points to a dashed box with three results side by side: every namespace including future ones, cluster objects such as nodes, PVs and CRDs, and non resource URLs such as /healthz and /metrics.](../images/openshift-clusterrolebindings/1796024449384-166068621.png)

*One binding, three kinds of reach. Exactly what you get depends on the rules inside the ClusterRole.*

The same result from the command line:

```bash
oc adm policy add-cluster-role-to-group cluster-admin platform-admins
oc adm policy add-cluster-role-to-user cluster-reader -z grafana -n observability
oc create clusterrolebinding ci-image-pruner --clusterrole=system:image-pruner --serviceaccount=cicd:pruner
oc adm policy remove-cluster-role-from-user cluster-admin rohit.contractor
```

*Grant to a group, grant to a service account, create a binding with a chosen name, and remove a user.*

```plaintext
clusterrole.rbac.authorization.k8s.io/cluster-admin added: "platform-admins"
clusterrole.rbac.authorization.k8s.io/cluster-reader added: "grafana"
clusterrolebinding.rbac.authorization.k8s.io/ci-image-pruner created
clusterrole.rbac.authorization.k8s.io/cluster-admin removed: "rohit.contractor"
```

> **Note**
> 
> `remove-cluster-role-from-user` removes the subject from every ClusterRoleBinding that grants that role to it. Like RoleBindings, a ClusterRoleBinding's roleRef is immutable, so to change the role you delete and recreate.

---

## 4. The Bindings OpenShift Ships With

A new cluster already has many ClusterRoleBindings, mostly for operators and system components. These four are the ones people ask about.

```bash
oc get clusterrolebinding cluster-admin cluster-admins self-provisioners basic-users -o wide
```

*The wide output adds USERS, GROUPS and SERVICEACCOUNTS columns. Output from a lab cluster; ages will differ.*

```plaintext
NAME                ROLE                           AGE    USERS          GROUPS                       SERVICEACCOUNTS
cluster-admin       ClusterRole/cluster-admin      212d                  system:masters
cluster-admins      ClusterRole/cluster-admin      212d   system:admin   system:cluster-admins
self-provisioners   ClusterRole/self-provisioner   212d                  system:authenticated:oauth
basic-users         ClusterRole/basic-user         212d                  system:authenticated
```

| Binding | What it means | Should you change it? |
|---|---|---|
| cluster-admin | Members of system:masters are full admins | No, it is reconciled and used by the system |
| cluster-admins | system:admin and the system:cluster-admins group are full admins | No; add your own binding for your admin group |
| self-provisioners | Every OAuth user can create projects | Often yes, in regulated or shared clusters |
| basic-users | Every authenticated user can see basic project and user info | No |

There is one more special admin: the temporary `kubeadmin` user that the installer creates. It is handled specially by OpenShift rather than through a binding you created. Once a real admin group from your identity provider has `cluster-admin`, Red Hat recommends removing it with `oc delete secrets kubeadmin -n kube-system`.

---

## 5. Auditing Who Holds cluster-admin

Looking at bindings one by one does not scale. Tvisha wrote a short script that lists every subject of every ClusterRoleBinding for a given role.

```bash
#!/usr/bin/env bash
set -euo pipefail

ROLE="${1:-cluster-admin}"

oc get clusterrolebindings -o json |
  jq -r --arg role "$ROLE" '.items[]
    | select(.roleRef.name == $role)
    | .metadata.name as $b
    | (.subjects // [])[]
    | [$b, .kind, (if .namespace then .namespace + ":" + .name else .name end)]
    | @tsv' |
  column -t
```

*crb-audit.sh: pass a role name, or nothing for cluster-admin. Needs oc and jq. Checked with shellcheck.*

```plaintext
cluster-admin              Group           system:masters
cluster-admins             Group           system:cluster-admins
cluster-admins             User            system:admin
ops-team-admin             User            arjun.s
ops-team-admin             User            neha.p
ops-team-admin             User            rohit.contractor
migration-2025             User            vendor-ops1
jenkins-admin              ServiceAccount  legacy-ci:jenkins
dashboard-full             ServiceAccount  observability:grafana
```

*Part of the output on Tvisha's cluster; the real list ran to 19 subjects.*

Also run `oc adm policy who-can delete secrets -A` style checks for the most sensitive verbs. They reveal access that comes from other powerful ClusterRoles, not just `cluster-admin`, for example custom roles with wildcards.

---

## 6. When a ClusterRoleBinding Is the Right Tool

Most access requests do not need one. Two honest questions decide it.

![Decision path from top to bottom. First yellow question: does the subject need nodes, PVs, CRDs or non resource URLs? If yes, use a ClusterRoleBinding to a small ClusterRole, shown in black. If no, a second yellow question: does it need every namespace, including future ones? If yes, use a ClusterRoleBinding to a group with the least power that works, in black. If no, use a RoleBinding in each namespace, in white.](../images/openshift-clusterrolebindings/1796024450087-103638185.png)

*If both answers are no, a ClusterRoleBinding is the wrong tool.*

Real examples help. A node problem detector needs to read nodes, so it passes the first question and gets a ClusterRoleBinding to a small node reading ClusterRole. A log collector or a security scanner must see pods in every namespace, including ones created next week, so it passes the second question and gets `cluster-reader` or a narrower custom role. A team that owns four projects passes neither question. However often they ask for cluster wide access, four RoleBindings are the right answer, and the platform team can add a fifth in a minute when a new project appears.

> 💡 **Bind groups, not people**
> 
> A ClusterRoleBinding to a group turns access reviews into group membership reviews. When someone leaves, removing them from platform-admins in the identity provider removes their cluster access too. Seven of Tvisha's 19 stale subjects existed only because people had been bound by name.

---

## 7. Tvisha's Cleanup, Step by Step

1. **Inventory:** run the audit script for cluster-admin, admin and any custom wildcard roles, and save the output for the review.
2. **Create the group binding first:** create `platform-admins` with the three on call engineers using `oc adm groups new`, then bind `cluster-admin` to it.
3. **Narrow the service accounts:** give grafana `cluster-reader`; delete jenkins-admin because legacy-ci no longer existed.
4. **Remove people by name:** `oc adm policy remove-cluster-role-from-user cluster-admin` for each leaver and contractor, then delete empty bindings.
5. **Stop self service projects:** remove the subjects of `self-provisioners` and set its autoupdate annotation to false so the change survives restarts.
6. **Remove kubeadmin and recheck:** delete the kubeadmin secret, rerun the audit and attach both reports to the review.

```bash
oc adm groups new platform-admins tvisha.r arjun.s neha.p
oc patch clusterrolebinding.rbac self-provisioners -p '{"subjects": null}'
oc patch clusterrolebinding.rbac self-provisioners -p '{"metadata": {"annotations": {"rbac.authorization.kubernetes.io/autoupdate": "false"}}}'
./crb-audit.sh cluster-admin
```

*Create the group, empty self-provisioners and protect that change, then audit again.*

```plaintext
group.user.openshift.io/platform-admins created
clusterrolebinding.rbac.authorization.k8s.io/self-provisioners patched
clusterrolebinding.rbac.authorization.k8s.io/self-provisioners patched
cluster-admin                  Group  system:masters
cluster-admins                 Group  system:cluster-admins
cluster-admins                 User   system:admin
platform-admins-cluster-admin  Group  platform-admins
```

Nineteen subjects became one group of three people plus the system entries. No deployment broke, because every service account was checked with `oc auth can-i` before its old binding was removed. The review closed on day four, and the audit script now runs weekly in a pipeline that posts its output to the security channel.

---

## 8. Common Myths

**✅ Pros**

- Reality: a ClusterRoleBinding to cluster-reader is read only; the ClusterRole decides the power.
- Reality: a ClusterRoleBinding can only reference a ClusterRole.
- Reality: removing a user from the identity provider does not delete their bindings by name.
- Reality: OpenShift ships useful bindings like self-provisioners that you may want to change.

**❌ Cons**

- Myth: every ClusterRoleBinding makes the subject a cluster admin.
- Myth: a ClusterRoleBinding can point at a Role in some namespace.
- Myth: when someone leaves, their cluster access disappears on its own.
- Myth: the default ClusterRoleBindings are all internal and never worth touching.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Binding cluster-admin to individual users | Leavers keep full access for months | Bind to an identity provider group |
| Giving CI service accounts cluster-admin | One bad pipeline step can wipe the cluster | RoleBindings per namespace, or a narrow ClusterRole |
| Using add-cluster-role-to-user when -n was meant | -n is ignored and access goes cluster wide | Use add-role-to-user for project access |
| Emptying self-provisioners without the annotation | Reconciliation restores the subjects later | Set autoupdate to false on that binding |
| Keeping kubeadmin forever | A shared all powerful password stays valid | Delete the kubeadmin secret once an admin group works |
| Removing a service account binding blindly | Operators or pipelines fail at night | Check with oc auth can-i --as first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| RoleBinding vs ClusterRoleBinding? | Namespace scope, roleRef rules, reach into future namespaces and cluster objects |
| Can a ClusterRoleBinding reference a Role? | No, only a ClusterRole |
| How do you find everyone with cluster-admin? | List ClusterRoleBindings by roleRef with jq, plus who-can on sensitive verbs |
| How do you stop users creating projects? | Remove subjects from self-provisioners and set autoupdate false |
| What do you do with kubeadmin? | Give an IdP group cluster-admin, then delete the kubeadmin secret in kube-system |
| When is a ClusterRoleBinding justified? | Cluster scoped resources, non resource URLs, or genuine all namespace access, bound to groups |

#### A weak answer and a strong one

> A ClusterRoleBinding gives a user cluster-admin so they can manage the cluster.

> A ClusterRoleBinding is cluster scoped and links subjects to one ClusterRole across every namespace, current and future, plus cluster scoped objects and non resource URLs. The power depends on the ClusterRole, so binding cluster-reader is fine for a dashboard. In my last access review I found 19 subjects with cluster-admin, moved admins to one identity provider group, narrowed service accounts to cluster-reader, disabled self provisioning and removed kubeadmin.

The strong answer separates binding from role, names the reach, and shows a real cleanup with numbers.

---

## 11. Try This Today

Use OpenShift Local on a laptop with 16 GB RAM; it is free with a Red Hat developer account. ClusterRoleBindings need cluster admin rights, so the Developer Sandbox will not work here.

- **Log in as admin:** `crc start`, then `oc login -u kubeadmin` with the password from `crc console --credentials`.
- **Audit:** save the script from section 5, install jq, and run it. Note every subject that holds cluster-admin.
- **Grant read only:** `oc adm policy add-cluster-role-to-user cluster-reader developer`, then `oc auth can-i list nodes --as=developer` and `oc auth can-i delete nodes --as=developer`.
- **Undo it:** `oc adm policy remove-cluster-role-from-user cluster-reader developer` and run both checks again.
- **Explore:** `oc get clusterrolebinding self-provisioners -o yaml` and find the autoupdate annotation.

---

## 12. Key Takeaways

- A ClusterRoleBinding grants one ClusterRole across every namespace, cluster scoped objects and non resource URLs.
- Its roleRef must be a ClusterRole and cannot be changed after creation.
- The ClusterRole decides the power; cluster-reader cluster wide is very different from cluster-admin.
- Bind groups, not people, and audit cluster-admin subjects on a schedule.
- Disable self-provisioners with the autoupdate annotation, and delete kubeadmin once an admin group works.
- Next up is **Service accounts**, which explains the identities your pods and pipelines use and how to give them only the access they need.
