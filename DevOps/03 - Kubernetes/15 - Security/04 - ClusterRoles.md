# ClusterRoles

*Kubernetes › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-clusterroles

Charvi was the SRE lead at a payroll software company in Chennai. Each enterprise customer got its own namespace on an Azure Kubernetes Service cluster, and by March there were 31 of them, from `tenant-acme` to `tenant-zenpay`. The on call engineers needed read access to all of them. Charvi had written a Role called `oncall-read` and a shell loop that copied it, plus a RoleBinding, into every tenant namespace.

On the last working day of the month, at 11:40 PM, the payroll job for `tenant-zenpay` started failing. About 4,000 employees were waiting for payslips. The on call engineer ran `kubectl get pods -n tenant-zenpay` and got Forbidden. Zenpay had been onboarded by a newer script that never ran Charvi's loop, so the Role simply did not exist there. It took 25 minutes to find someone with admin access, and the engineer still could not run `kubectl get nodes` to check whether a node was the problem.

Thirty one copies of the same Role, one missing copy, and no way at all to grant node access. That is exactly the problem a **ClusterRole** solves.

![Map of this topic. A black header node reads ClusterRoles and points to six parts. What it is, a Role with no namespace. Cluster objects, nodes and PVs. Two scopes, where the binding sets the reach. Built in roles, view, edit and admin. Aggregation, roles that grow by label. And interview questions, what they ask.](../images/kubernetes-clusterroles/1796029250297-224056529.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a ClusterRole Actually Is

> 💡 **In one line**
> 
> A ClusterRole is a set of RBAC allow rules with no namespace, used to grant access to cluster wide objects like nodes, to non resource URLs like /healthz, or to namespaced objects either in every namespace or as a reusable template bound inside individual namespaces.

The rules inside a ClusterRole look exactly like the rules in a Role: `apiGroups`, `resources`, `verbs` and optional `resourceNames`. The difference is in `metadata`: there is no namespace field, because the object belongs to the whole cluster.

A ClusterRole is used for three jobs:

- **Cluster scoped resources:** nodes, namespaces, PersistentVolumes, StorageClasses and CustomResourceDefinitions do not live in any namespace, so no Role can ever grant them.
- **Non resource URLs:** endpoints such as `/healthz`, `/readyz` and `/metrics` on the API server. Only ClusterRoles can list `nonResourceURLs`.
- **Namespaced resources, written once:** pods, deployments and the rest, granted across all namespaces or reused in chosen namespaces. This is what fixes Charvi's 31 copies.

---

## 2. Role Versus ClusterRole

|  | Role | ClusterRole |
|---|---|---|
| Has a namespace | Yes, exactly one | No |
| Can grant nodes, namespaces, PVs | No | Yes |
| Can grant nonResourceURLs | No | Yes |
| Can be referenced by a RoleBinding | Yes, in the same namespace | Yes, in any namespace |
| Can be referenced by a ClusterRoleBinding | No | Yes |
| Typical use | One app or team in one namespace | Platform roles, monitoring, shared templates |

To see which resources are cluster scoped, ask the API server directly:

```bash
kubectl api-resources --namespaced=false
```

*Lists every resource type that has no namespace.*

On an AKS cluster running Kubernetes 1.31 the output starts like this; the full list is longer and includes add ons.

```plaintext
NAME                              SHORTNAMES   APIVERSION                        NAMESPACED   KIND
componentstatuses                 cs           v1                                false        ComponentStatus
namespaces                        ns           v1                                false        Namespace
nodes                             no           v1                                false        Node
persistentvolumes                 pv           v1                                false        PersistentVolume
customresourcedefinitions         crd,crds     apiextensions.k8s.io/v1           false        CustomResourceDefinition
clusterrolebindings                            rbac.authorization.k8s.io/v1      false        ClusterRoleBinding
clusterroles                                   rbac.authorization.k8s.io/v1      false        ClusterRole
storageclasses                    sc           storage.k8s.io/v1                 false        StorageClass
```

---

## 3. Writing the On Call ClusterRole

Charvi replaced the 31 copies with one object. It gives read access to the workloads on call engineers check during an incident, plus nodes and the API server health endpoints. It deliberately leaves out Secrets.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: oncall-read
rules:
  - apiGroups: [""]
    resources: ["pods", "pods/log", "services", "endpoints"]
    verbs: ["get", "list", "watch"]
  - apiGroups: [""]
    resources: ["events", "configmaps", "persistentvolumeclaims"]
    verbs: ["get", "list", "watch"]
  - apiGroups: ["apps"]
    resources: ["deployments", "statefulsets", "replicasets", "daemonsets"]
    verbs: ["get", "list", "watch"]
  - apiGroups: ["batch"]
    resources: ["jobs", "cronjobs"]
    verbs: ["get", "list", "watch"]
  - apiGroups: [""]
    resources: ["nodes", "namespaces", "persistentvolumes"]
    verbs: ["get", "list", "watch"]
  - nonResourceURLs: ["/healthz", "/readyz", "/livez"]
    verbs: ["get"]
```

*oncall-read.yaml: one object, no namespace, read only.*

- **The first four rules:** namespaced resources. Where they apply depends on the binding, as the next section shows.
- **nodes, namespaces, persistentvolumes:** cluster scoped. Only a ClusterRoleBinding can make these rules take effect.
- **nonResourceURLs:** plain URL paths instead of resources, with `get` as the verb. No apiGroups or resources in that rule.

Before this change, the second half of the incident looked like this. Note the phrase at the end of the error: there is no namespace that a Role could ever fix.

```plaintext
Error from server (Forbidden): nodes is forbidden: User "oncall.engineer@payroll.example.com" cannot list resource "nodes" in API group "" at the cluster scope
```

---

## 4. One ClusterRole, Two Scopes

This is the idea that confuses people most, and the one interviewers like. The **binding** decides where a ClusterRole's namespaced rules apply, not the ClusterRole itself.

![One ClusterRole used two ways. A black node at the top reads ClusterRole tenant-support. It points down to two bindings side by side: a RoleBinding in tenant-zenpay, and a ClusterRoleBinding with no namespace. Below, highlighted, the RoleBinding leads to one namespace, tenant-zenpay only, and the ClusterRoleBinding leads to every namespace, all 31 tenants.](../images/kubernetes-clusterroles/1796029251056-28465238.png)

*Same rules, different reach. The binding sets the scope.*

- **ClusterRoleBinding:** the rules apply in every namespace, including ones created tomorrow, and cluster scoped rules work too. Right for the on call group.
- **RoleBinding that points at a ClusterRole:** the namespaced rules apply only inside that RoleBinding's namespace, and cluster scoped rules are ignored. Right for a customer support group that may only touch its own tenant.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: tenant-support
rules:
  - apiGroups: [""]
    resources: ["pods", "pods/log", "events"]
    verbs: ["get", "list", "watch"]
  - apiGroups: ["apps"]
    resources: ["deployments"]
    verbs: ["get", "list", "watch", "patch"]
```

*tenant-support: written once, reused per tenant.*

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: oncall-read-all
subjects:
  - kind: Group
    name: 6f1c2a9e-4b7d-4e21-9a3c-8d5e0f7b2c41
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: oncall-read
  apiGroup: rbac.authorization.k8s.io
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: support-zenpay
  namespace: tenant-zenpay
subjects:
  - kind: Group
    name: support-zenpay
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: tenant-support
  apiGroup: rbac.authorization.k8s.io
```

*On AKS with Microsoft Entra ID, a group subject is the group's object ID. The second binding is local to one tenant.*

Now onboarding a new tenant needs one RoleBinding, and on call access needs nothing at all, because the ClusterRoleBinding already covers every namespace. Bindings get two full topics of their own right after this one.

---

## 5. The Built In ClusterRoles

Every cluster ships with ClusterRoles you should know before writing your own.

```bash
kubectl get clusterroles | grep -E '^(NAME|admin|cluster-admin|edit|view) '
```

```plaintext
NAME            CREATED AT
admin           2025-03-04T06:12:41Z
cluster-admin   2025-03-04T06:12:40Z
edit            2025-03-04T06:12:41Z
view            2025-03-04T06:12:41Z
```

| ClusterRole | What it allows | Watch out for |
|---|---|---|
| cluster-admin | Every verb on every resource, cluster wide | Bind it to almost nobody |
| admin | Full control in a namespace, including Roles and RoleBindings | Not resource quotas or the namespace itself |
| edit | Read and write most namespaced objects | Can read Secrets and run Pods as any ServiceAccount there |
| view | Read most namespaced objects | No Secrets, no Roles, and no nodes |
| system:* | Roles for control plane parts like the scheduler and kubelet | Do not edit or bind these by hand |

> **Note**
> 
> The API server recreates and repairs the default ClusterRoles every time it starts. If you edit `view` by hand, your change can be reset. Extend them with aggregation instead, which is the next section.

---

## 6. Aggregated ClusterRoles

Charvi's team had a CustomResourceDefinition called `payrollruns.payroll.example.com`. Everyone with `view` should be able to read those objects, but `view` has no idea that a custom resource exists. Aggregation fixes this without touching the built in role.

```bash
kubectl get clusterrole view -o jsonpath='{.aggregationRule}{"\n"}'
```

*The built in view role is itself aggregated.*

```plaintext
{"clusterRoleSelectors":[{"matchLabels":{"rbac.authorization.k8s.io/aggregate-to-view":"true"}}]}
```

Any ClusterRole carrying that label gets its rules merged into `view` by a controller in kube-controller-manager. So Charvi created a small ClusterRole with the right labels:

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: payroll-runs-view
  labels:
    rbac.authorization.k8s.io/aggregate-to-view: "true"
    rbac.authorization.k8s.io/aggregate-to-edit: "true"
    rbac.authorization.k8s.io/aggregate-to-admin: "true"
rules:
  - apiGroups: ["payroll.example.com"]
    resources: ["payrollruns"]
    verbs: ["get", "list", "watch"]
```

*Read access to payrollruns joins view, edit and admin.*

![How aggregation works, in two rows. Top row: a new ClusterRole named payroll-runs-view, which has the highlighted label aggregate-to-view set to true, and the aggregation controller that watches for labels. Bottom row: the view ClusterRole, highlighted, has its rules rewritten, and as the final outcome in black, everyone bound to view can now read payrollruns.](../images/kubernetes-clusterroles/1796029251713-846818793.png)

*Add a labelled ClusterRole and the built in roles grow on their own.*

You can use the same pattern for your own roles. Give a ClusterRole an `aggregationRule` with your own label, leave its `rules` empty, and the controller fills them in. Any rules you type into an aggregated role by hand are overwritten.

> 💡 **When to reach for which**
> 
> Need something in one namespace for one team? Use a Role. Need the same rules in many namespaces, or anything cluster scoped? Write one ClusterRole, then choose the binding. Need to extend view, edit or admin? Use an aggregated ClusterRole.

---

## 7. Charvi's Cluster, Fixed Properly

1. **Write one ClusterRole:** `oncall-read` replaces 31 identical Roles, and adds nodes and health endpoints that Roles could never grant.
2. **Bind it once:** a ClusterRoleBinding to the on call Entra ID group covers every current and future namespace.
3. **Template per tenant:** `tenant-support` is a ClusterRole, and each tenant gets one RoleBinding as part of the onboarding pipeline.
4. **Extend view properly:** the `payroll-runs-view` aggregated role gives readers the custom resource.
5. **Delete the copies:** remove the 31 old Roles and RoleBindings once the new access is tested.
6. **Test from the outside:** check access with impersonation, as below.

```bash
GROUP=6f1c2a9e-4b7d-4e21-9a3c-8d5e0f7b2c41
kubectl auth can-i list nodes --as=test --as-group="$GROUP"
kubectl auth can-i get pods -n tenant-zenpay --as=test --as-group="$GROUP"
kubectl auth can-i get secrets -n tenant-zenpay --as=test --as-group="$GROUP"
kubectl auth can-i list pods -n tenant-acme --as=test --as-group=support-zenpay
```

```plaintext
yes
yes
no
no
```

The next month a node in the cluster ran out of disk during the payroll window. The on call engineer listed nodes, found the one with the `DiskPressure` condition within six minutes and handed the exact node name to the platform team, instead of losing 25 minutes hunting for admin access.

---

## 8. Common Myths

**✅ Pros**

- Reality: a ClusterRole only describes rules; the binding decides the reach.
- Reality: a RoleBinding can point at a ClusterRole and keep it inside one namespace.
- Reality: view cannot read Secrets, and edit can.
- Reality: built in roles should be extended by aggregation, not edited.

**❌ Cons**

- Myth: a ClusterRole always gives cluster wide access.
- Myth: reusing rules across namespaces means copying a Role into each one.
- Myth: view and edit differ only in write access.
- Myth: you can safely edit the view role to add custom resources.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying the same Role into every namespace | New namespaces get missed, as with tenant-zenpay | One ClusterRole plus the right binding |
| Granting nodes through a RoleBinding | Cluster scoped rules are silently ignored | Use a ClusterRoleBinding for nodes and PVs |
| Binding edit for read only users | They can read every Secret in the namespace | Use view, or a custom read role |
| Handing out cluster-admin to on call | One stolen laptop owns the cluster | A read only ClusterRole for incidents |
| Typing rules into an aggregated role | The controller overwrites them | Put rules in a labelled ClusterRole |
| Using wildcards in a shared ClusterRole | Future resources get granted everywhere | List resources and verbs explicitly |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Role versus ClusterRole? | Namespace versus none; only ClusterRoles grant cluster scoped resources and nonResourceURLs |
| What happens if a RoleBinding references a ClusterRole? | Namespaced rules apply in that namespace only; cluster scoped rules are ignored |
| What is the difference between view, edit and admin? | Read, read and write including Secrets, plus Roles and bindings for admin |
| How do you give users access to a custom resource? | Aggregated ClusterRole with aggregate-to-view or edit labels |
| How do you give a monitoring agent node access? | ClusterRole for nodes and metrics, ClusterRoleBinding to its ServiceAccount |

#### A weak answer and a strong one

> A ClusterRole is a Role for the whole cluster, so it gives access to all namespaces.

> A ClusterRole has the same rules as a Role but no namespace. It is required for cluster scoped resources like nodes and for nonResourceURLs. Where namespaced rules apply depends on the binding: a ClusterRoleBinding applies them everywhere, a RoleBinding only in its own namespace. I use that to write a support role once and bind it per tenant, and I extend view with aggregation labels for custom resources.

The weak answer repeats the most common misunderstanding. The strong one shows that the binding sets the scope, which is the point interviewers are checking.

---

## 11. Try This Today

Use a free kind cluster. About 25 minutes.

- **Set up:** `kind create cluster`, then create namespaces `tenant-a` and `tenant-b` with one nginx Deployment each.
- **One role, two scopes:** apply the `tenant-support` ClusterRole, bind it with a RoleBinding in `tenant-a` to group `support-a`, and check `kubectl auth can-i list pods -n tenant-b --as=x --as-group=support-a` says no.
- **Cluster scope:** apply `oncall-read` with a ClusterRoleBinding and confirm `kubectl auth can-i list nodes` says yes for that group.
- **Aggregate:** apply a ClusterRole labelled `aggregate-to-view` for a made up resource such as `widgets` in group `demo.example.com`, then run `kubectl get clusterrole view -o yaml` and find your rule inside.

---

## 12. Key Takeaways

- A ClusterRole has the same rule format as a Role but no namespace.
- Only ClusterRoles can grant cluster scoped resources like nodes and nonResourceURLs like /healthz.
- The binding decides the scope: a ClusterRoleBinding applies everywhere, a RoleBinding only in its namespace.
- view, edit, admin and cluster-admin are built in; edit can read Secrets and view cannot.
- Extend built in roles with aggregation labels instead of editing them.
- Next up is **RoleBindings**, which shows how to attach Roles and ClusterRoles to users, groups and ServiceAccounts inside a namespace, and what roleRef can and cannot change.
