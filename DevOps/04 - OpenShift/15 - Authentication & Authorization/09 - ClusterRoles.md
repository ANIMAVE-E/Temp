# ClusterRoles

*OpenShift › Authentication & Authorization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-clusterroles

Ahana ran the platform team at a logistics company in Pune. Their OpenShift 4.16 cluster hosted 42 namespaces and about 160 developers, all bound to the built in `edit` role in their own projects. Things were calm until the traffic team installed a home grown rate limiting controller with a new custom resource called `RateLimit`. Within two days Ahana had 23 tickets, all with the same line: *ratelimits.traffic.example.com is forbidden: User cannot create resource in API group traffic.example.com*.

A teammate offered a quick fix: make the team leads `cluster-admin`. That would have handed 11 people the power to delete every namespace, every secret and every node in a cluster that moved 2 lakh shipments a day. Another idea was to write a Role in each of the 42 namespaces and keep all 42 copies in sync forever. Ahana said no to both. The right tool was a ClusterRole, and specifically the way OpenShift lets small ClusterRoles fold themselves into the big built in ones.

![Map of this topic. A black header node, ClusterRoles, points to a dashed box with six parts in two rows. Top row: what a ClusterRole is, rules with no namespace, in yellow. Built in roles, admin, edit, view and more. Writing your own, YAML and oc create. Bottom row: aggregation, roles that grow by label, in yellow. Checking access, oc auth can-i and who-can. Interview questions, what they really ask, in grey.](../images/openshift-clusterroles/1796024012354-621455230.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a ClusterRole Is

> 💡 **In one line**
> 
> A ClusterRole is an RBAC object with no namespace that lists which verbs are allowed on which resources, so it can describe permissions on cluster wide things like nodes, on non resource URLs like /healthz, or on namespaced things like pods in any namespace where it gets bound.

A ClusterRole on its own grants nothing. It is only a list of rules. Each rule names **API groups**, **resources** and **verbs**, and optionally specific **resource names**. Permission only appears when a binding connects the ClusterRole to a user, a group or a service account. That binding can be a RoleBinding inside one namespace or a ClusterRoleBinding across the whole cluster.

RBAC in OpenShift is purely additive. There are no deny rules. If any binding anywhere gives you a verb on a resource, you have it. That is why a ClusterRole should be small and precise: every rule you add is a door you open.

> A Role answers what you can do in one project. A ClusterRole answers what you can do, and the binding decides where.

---

## 2. Role Versus ClusterRole

Both objects use the same rule format and the same `rbac.authorization.k8s.io/v1` API. The difference is scope and what they are allowed to describe.

|  | Role | ClusterRole |
|---|---|---|
| Lives in | One namespace | No namespace, cluster scoped |
| Can describe namespaced resources | Yes, only in its own namespace | Yes, in whichever namespace it is bound |
| Can describe nodes, namespaces, PVs, CRDs | No | Yes |
| Can describe non resource URLs like /healthz | No | Yes |
| Bound with | RoleBinding in the same namespace | RoleBinding in any namespace, or ClusterRoleBinding |
| Reuse across 42 namespaces | 42 copies to maintain | One object, 42 bindings |
| Who can create it | Project admins | Usually only cluster admins |

Notice the third row. Nodes, PersistentVolumes, StorageClasses, CustomResourceDefinitions and namespaces themselves are not inside any namespace, so only a ClusterRole can talk about them. Nobody can write a Role that says "may list nodes".

---

## 3. The Built In ClusterRoles OpenShift Ships

A fresh OpenShift cluster already has hundreds of ClusterRoles, most of them used by operators and system components. A handful are meant for people, and you will bind these every week.

| ClusterRole | What it allows | Typical use |
|---|---|---|
| cluster-admin | Every verb on every resource, cluster wide when bound cluster wide | Platform team only, a tiny group |
| admin | Manage almost everything in a project, including RoleBindings | Project owner or team lead |
| edit | Create, change and delete most objects; cannot change roles or bindings | Developers in their own project |
| view | Read most objects; cannot read Secrets | Testers, support, managers |
| basic-user | Read basic information about projects and users | Every authenticated user |
| self-provisioner | Create new projects | Bound to system:authenticated:oauth by default |
| cluster-reader | Read most objects across the whole cluster | Auditors and monitoring tools |
| cluster-status | Read basic cluster status information | Status dashboards |

You can list just these on any OpenShift 4 cluster. The output below is from a lab cluster; creation dates will differ on yours.

```bash
oc get clusterrole admin edit view cluster-admin cluster-reader self-provisioner basic-user
```

*Fetch a few ClusterRoles by name. Without names, the list runs to several hundred lines.*

```plaintext
NAME               CREATED AT
admin              2026-03-14T06:12:41Z
edit               2026-03-14T06:12:41Z
view               2026-03-14T06:12:41Z
cluster-admin      2026-03-14T06:12:41Z
cluster-reader     2026-03-14T06:13:02Z
self-provisioner   2026-03-14T06:13:02Z
basic-user         2026-03-14T06:13:02Z
```

> **Note**
> 
> The default ClusterRoles carry the annotation `rbac.authorization.kubernetes.io/autoupdate: "true"`. The API server reconciles them on startup, so if you hand edit `edit` or `view`, your change can quietly disappear after an upgrade or restart. Extend them through aggregation instead.

---

## 4. Writing Your Own ClusterRole

Ahana's monitoring team needed to see node health and node metrics, nothing more. `cluster-reader` was too wide, and nodes cannot go in a Role. So Ahana wrote a small ClusterRole.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: node-viewer
rules:
  - apiGroups: [""]
    resources: ["nodes"]
    verbs: ["get", "list", "watch"]
  - apiGroups: ["metrics.k8s.io"]
    resources: ["nodes", "pods"]
    verbs: ["get", "list"]
  - nonResourceURLs: ["/healthz", "/readyz"]
    verbs: ["get"]
```

*node-viewer.yaml: read nodes, read node and pod metrics, and call the health endpoints. Empty string in apiGroups means the core API group.*

- **apiGroups:** `""` is the core group where pods, nodes and secrets live. `metrics.k8s.io` serves CPU and memory numbers.
- **resources:** always the lowercase plural name, the same word you use in `oc get`.
- **verbs:** `get` reads one object, `list` reads many, `watch` streams changes. Read only roles almost always need all three.
- **nonResourceURLs:** paths that are not API objects. Only a ClusterRole can hold them, and they only take effect through a ClusterRoleBinding.

For a quick role you can skip YAML and use the imperative command. Both produce the same kind of object.

```bash
oc apply -f node-viewer.yaml
oc create clusterrole pv-viewer --verb=get,list,watch --resource=persistentvolumes,storageclasses.storage.k8s.io
oc describe clusterrole pv-viewer
```

*Apply the file, create a second role from the command line, then inspect it.*

```plaintext
clusterrole.rbac.authorization.k8s.io/node-viewer created
clusterrole.rbac.authorization.k8s.io/pv-viewer created
Name:         pv-viewer
Labels:       <none>
Annotations:  <none>
PolicyRule:
  Resources                      Non-Resource URLs  Resource Names  Verbs
  ---------                      -----------------  --------------  -----
  persistentvolumes              []                 []              [get list watch]
  storageclasses.storage.k8s.io  []                 []              [get list watch]
```

OpenShift also blocks privilege escalation here. You cannot create a ClusterRole that grants more than you already hold, unless you have the special `escalate` verb on roles. Cluster admins have it; ordinary project admins do not.

---

## 5. How a ClusterRole Gets Used

This is the part that confuses most beginners. The same ClusterRole can grant very different reach depending on the binding that points at it.

![One ClusterRole called view, in black, at the top. An arrow goes to a RoleBinding in the orders namespace for the group dev-orders, which results in view access only in orders, shown in yellow. A second arrow goes to a ClusterRoleBinding for the group sre-team, which results in view access in every namespace, also in yellow.](../images/openshift-clusterroles/1796024013103-197568602.png)

*Same rules, different reach. The binding decides where the ClusterRole applies.*

```bash
oc adm policy add-role-to-group view dev-orders -n orders
oc adm policy add-cluster-role-to-group view sre-team
oc adm policy add-cluster-role-to-user node-viewer -z prometheus-adapter -n monitoring-tools
```

*First line: a RoleBinding in orders that points at the view ClusterRole. Second: a ClusterRoleBinding. Third: bind node-viewer cluster wide to a service account.*

```plaintext
clusterrole.rbac.authorization.k8s.io/view added: "dev-orders"
clusterrole.rbac.authorization.k8s.io/view added: "sre-team"
clusterrole.rbac.authorization.k8s.io/node-viewer added: "prometheus-adapter"
```

The first command is the one you will use most. Even though it says `add-role-to-group`, it creates a RoleBinding that refers to the ClusterRole `view`. That is how all 160 developers in Ahana's cluster got `edit` in their own projects from one shared ClusterRole. The next two topics, RoleBindings and ClusterRoleBindings, go deep on the binding side.

---

## 6. Aggregated ClusterRoles

Here is the feature that solved Ahana's 23 tickets. The built in `admin`, `edit` and `view` ClusterRoles are **aggregated**. Their rules are not fixed. Each has an `aggregationRule` with a label selector, and a controller in the API server keeps copying in the rules of every ClusterRole whose labels match.

| Label on your ClusterRole | Rules end up in |
|---|---|
| rbac.authorization.k8s.io/aggregate-to-view: "true" | view, and through it edit and admin |
| rbac.authorization.k8s.io/aggregate-to-edit: "true" | edit, and through it admin |
| rbac.authorization.k8s.io/aggregate-to-admin: "true" | admin only |

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: ratelimits-edit
  labels:
    rbac.authorization.k8s.io/aggregate-to-edit: "true"
    rbac.authorization.k8s.io/aggregate-to-admin: "true"
rules:
  - apiGroups: ["traffic.example.com"]
    resources: ["ratelimits"]
    verbs: ["get", "list", "watch", "create", "update", "patch", "delete"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: ratelimits-view
  labels:
    rbac.authorization.k8s.io/aggregate-to-view: "true"
rules:
  - apiGroups: ["traffic.example.com"]
    resources: ["ratelimits"]
    verbs: ["get", "list", "watch"]
```

*ratelimits-rbac.yaml: two small ClusterRoles. The labels fold them into the built in roles.*

![Flow in two rows. First row, left to right: a new CRD is installed for the kind RateLimit. A small ClusterRole is created with the aggregate-to-edit label, in yellow. The aggregation controller matches the labels. Second row: the edit and admin ClusterRoles get their rules updated automatically, in yellow. Finally, in black, developers can create RateLimits.](../images/openshift-clusterroles/1796024013849-547532574.png)

*Nobody edits the built in roles. A labelled ClusterRole flows into them.*

```bash
oc apply -f ratelimits-rbac.yaml
oc get clusterrole edit -o jsonpath='{.aggregationRule}{"\n"}'
oc describe clusterrole edit | grep ratelimits
```

*Apply, confirm that edit is aggregated, then check that the new rule has arrived.*

```plaintext
clusterrole.rbac.authorization.k8s.io/ratelimits-edit created
clusterrole.rbac.authorization.k8s.io/ratelimits-view created
{"clusterRoleSelectors":[{"matchLabels":{"rbac.authorization.k8s.io/aggregate-to-edit":"true"}}]}
  ratelimits.traffic.example.com   []   []   [get list watch create update patch delete]
```

> 💡 **Why this is the clean fix**
> 
> Ahana changed no bindings and gave nobody extra power outside their own projects. Every developer who already had edit in a project could now manage RateLimits in that project and nowhere else. When the CRD is retired, deleting two small ClusterRoles removes the access everywhere at once.

---

## 7. Ahana's Fix, Step by Step

1. **Reproduce as the user:** `oc auth can-i create ratelimits.traffic.example.com -n orders --as=meera.k` prints *no*.
2. **Check the CRD name:** `oc get crd ratelimits.traffic.example.com` confirms the group and plural.
3. **Write two ClusterRoles:** an edit flavour labelled aggregate-to-edit and aggregate-to-admin, and a view flavour labelled aggregate-to-view.
4. **Apply and verify:** `oc describe clusterrole edit` now lists ratelimits.
5. **Test again as the user:** the same `can-i` command prints *yes* in orders and *no* in a project where meera.k has no binding.
6. **Audit the wide access:** `oc adm policy who-can delete namespaces` confirms nobody new became powerful.

```bash
oc auth can-i create ratelimits.traffic.example.com -n orders --as=meera.k
oc auth can-i create ratelimits.traffic.example.com -n billing --as=meera.k
oc auth can-i list nodes --as=system:serviceaccount:monitoring-tools:prometheus-adapter
```

*Impersonation with --as needs the impersonate permission, which cluster admins have.*

```plaintext
yes
no
yes
```

The 23 tickets were closed in one afternoon. The team leads never got `cluster-admin`, and when the traffic team added a second CRD a month later, they copied the same two file pattern without asking the platform team.

---

## 8. Common Myths

**✅ Pros**

- Reality: a ClusterRole bound with a RoleBinding only works inside that one namespace.
- Reality: aggregation lets you extend admin, edit and view safely with labels.
- Reality: OpenShift RBAC has no deny rules; you remove access by removing bindings.
- Reality: view deliberately excludes Secrets, so it is safe for support teams.

**❌ Cons**

- Myth: anything called ClusterRole always gives cluster wide power.
- Myth: to support a new CRD you must hand edit the built in edit role.
- Myth: you can write a rule that denies one verb to one user.
- Myth: view lets people read database passwords stored in Secrets.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting cluster-admin to fix a forbidden error | One person can delete the whole cluster | Find the exact verb and resource, then write a small role |
| Using wildcards like resources: ["*"] | Future CRDs are silently included | List resources and verbs explicitly |
| Editing the default edit or view roles | Changes are reconciled away after a restart | Add a labelled ClusterRole that aggregates in |
| Copying one Role into every namespace | Copies drift and nobody notices | Write one ClusterRole and bind it per namespace |
| Using the singular or Kind name in resources | Rule never matches, user stays forbidden | Use the lowercase plural, such as ratelimits |
| Forgetting list and watch | oc get works by name but listing fails | Give get, list and watch together for read access |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Role vs ClusterRole? | Namespace scope, cluster scoped resources, non resource URLs, reuse across namespaces |
| Can a ClusterRole be bound with a RoleBinding? | Yes, it then applies only in that namespace; common for admin, edit, view |
| What is an aggregated ClusterRole? | aggregationRule with label selectors; controller merges matching rules |
| A new CRD shows forbidden for developers. Fix? | Labelled ClusterRole with aggregate-to-edit and aggregate-to-view |
| How do you check what a user can do? | oc auth can-i with --as, oc adm policy who-can, oc describe clusterrole |
| How does RBAC stop privilege escalation? | You need escalate to create wider roles and bind to bind roles you do not hold |

#### A weak answer and a strong one

> A ClusterRole is like a Role but for the whole cluster, so it is for admins.

> A ClusterRole is a cluster scoped list of rules. It is the only way to describe nodes, PVs or non resource URLs, and it is also how you reuse one set of rules across namespaces, because a RoleBinding can point at a ClusterRole and limit it to one project. In my last cluster a new CRD gave developers forbidden errors, so I added a small ClusterRole labelled aggregate-to-edit, and every developer with edit got the new permission only in their own projects.

The strong answer separates the rules from the binding, mentions the scope trick that trips people up and finishes with a real incident that shows judgement.

---

## 11. Try This Today

You can do all of this for free on OpenShift Local (formerly CodeReady Containers) on a laptop with 16 GB RAM, or on a free Developer Sandbox for project scoped parts.

- **Start:** run `crc start`, then log in as `kubeadmin` with the password `crc console --credentials` prints.
- **Create a CRD:** apply any small CRD, for example one called `ratelimits.traffic.example.com`.
- **Create a user test:** make a project and run `oc adm policy add-role-to-user edit developer -n demo`.
- **Check before:** `oc auth can-i create ratelimits.traffic.example.com -n demo --as=developer` should print *no*.
- **Aggregate:** apply the two ClusterRoles from section 6, run the same check and watch it flip to *yes*.

---

## 12. Key Takeaways

- A ClusterRole is a cluster scoped list of rules; it grants nothing until a binding points at it.
- Only ClusterRoles can describe nodes, PVs, CRDs, namespaces and non resource URLs.
- Bound with a RoleBinding, a ClusterRole works in one namespace; with a ClusterRoleBinding, everywhere.
- admin, edit and view are aggregated, so labelled ClusterRoles extend them without hand edits.
- Use oc auth can-i and oc adm policy who-can to prove access before and after a change.
- Next up is **RoleBindings**, which shows how to attach Roles and ClusterRoles to users, groups and service accounts inside one project.
