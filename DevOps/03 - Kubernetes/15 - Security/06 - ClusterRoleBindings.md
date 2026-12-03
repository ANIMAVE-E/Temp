# ClusterRoleBindings

*Kubernetes › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-clusterrolebindings

Saanvi was a site reliability engineer at a healthtech company in Hyderabad. The company ran one Kubernetes cluster with 22 nodes and 14 namespaces, holding appointment, billing and lab report services for hospitals. A large hospital chain was ready to sign a contract worth ₹40 lakh a year, on one condition: the platform had to pass an external security audit within ten days.

On day one the auditor ran a single query against the cluster and turned the screen towards Saanvi. Nine ClusterRoleBindings handed out `cluster-admin`. One was for the Fluent Bit log shipper, one for the CI deployer, one for an old dashboard, and three were for engineers who had left the company months earlier. Any one of those identities could read every Secret, delete any namespace or drain any node. Nobody had planned it. Each binding had been a five minute fix for a permission error. This lesson is about the object behind all nine: the ClusterRoleBinding.

![Map of this topic. A black header node reads ClusterRoleBindings and points to a dashed box with six parts in two rows. Cluster wide grants, across all namespaces. Auditing, find every admin. The YAML, with no namespace field. Saanvi's audit, nine admins down to two. Built in bindings, such as system:masters. Interview questions, what they really ask.](../images/kubernetes-clusterrolebindings/1796029161460-862618954.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a ClusterRoleBinding Is

> 💡 **In one line**
> 
> A ClusterRoleBinding is a cluster scoped Kubernetes object that grants the permissions of one ClusterRole to users, groups or service accounts across every namespace, including cluster level objects like nodes and namespaces.

In the previous topic, a RoleBinding granted a role inside a single namespace. A **ClusterRoleBinding** has no namespace at all. Whatever its ClusterRole allows, the subjects can do in every namespace that exists now and every namespace created later.

It also covers things that do not live in any namespace: `nodes`, `namespaces`, `persistentvolumes`, `storageclasses`, `customresourcedefinitions` and non resource URLs such as `/healthz` and `/metrics`. A RoleBinding can never grant access to these, so some tools genuinely need a ClusterRoleBinding.

---

## 2. How the Scope Works

![Scope of a ClusterRoleBinding from top to bottom. The subject, ServiceAccount logging/fluent-bit, points to the ClusterRoleBinding in black, which has no namespace of its own. It references the ClusterRole log-reader, highlighted in yellow. From there three boxes show where the rules apply: every namespace, for pods today and tomorrow. Cluster objects such as nodes, namespaces and PVs. And non resource URLs such as /metrics and /healthz.](../images/kubernetes-clusterrolebindings/1796029162403-160788527.png)

*The ClusterRole decides what is allowed. The ClusterRoleBinding makes it apply everywhere.*

The binding itself adds no rules. It only removes the namespace boundary. That is why the danger of a ClusterRoleBinding depends almost entirely on which ClusterRole it points to. A binding to a narrow `log-reader` role is fine. A binding to `cluster-admin` gives full control of everything.

|  | RoleBinding | ClusterRoleBinding |
|---|---|---|
| Has a namespace | Yes, it lives in one | No, it is cluster scoped |
| roleRef can be | Role or ClusterRole | ClusterRole only |
| Grants access in | Its own namespace | All namespaces, present and future |
| Cluster scoped objects | Never | Yes, if the ClusterRole allows them |
| Typical subjects | A team's group, an app's service account | Platform tools, cluster admins, node agents |
| Risk if misused | One namespace exposed | The whole cluster exposed |

The escalation guard from RoleBindings applies here too. To create a ClusterRoleBinding you must already hold every permission in its ClusterRole across the whole cluster, or have the `bind` verb on that ClusterRole. So a namespace admin cannot hand themselves cluster-admin, even if they can write YAML. In practice only the platform team should have rights to create or change ClusterRoleBindings at all.

---

## 3. Writing One in YAML

Fluent Bit runs as a DaemonSet and enriches log lines with pod names and labels. To do that it needs to read pods and namespaces everywhere. Here is the narrow role Saanvi wrote to replace its cluster-admin binding.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: log-reader
rules:
  - apiGroups: [""]
    resources: ["pods", "namespaces"]
    verbs: ["get", "list", "watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: fluent-bit-log-reader
subjects:
  - kind: ServiceAccount
    name: fluent-bit
    namespace: logging
roleRef:
  kind: ClusterRole
  name: log-reader
  apiGroup: rbac.authorization.k8s.io
```

*fluent-bit-rbac.yaml: a read only ClusterRole and the binding that applies it cluster wide.*

Notice there is no `namespace` under `metadata` for either object. The ServiceAccount subject still needs its namespace, because service accounts are namespaced. Like RoleBindings, `roleRef` is immutable, and `kind` here must be `ClusterRole`.

The same binding from the command line:

```bash
kubectl create clusterrolebinding fluent-bit-log-reader \
  --clusterrole=log-reader \
  --serviceaccount=logging:fluent-bit

kubectl auth can-i list pods --all-namespaces --as=system:serviceaccount:logging:fluent-bit
kubectl auth can-i list secrets --all-namespaces --as=system:serviceaccount:logging:fluent-bit
kubectl auth can-i delete nodes --as=system:serviceaccount:logging:fluent-bit
```

```plaintext
clusterrolebinding.rbac.authorization.k8s.io/fluent-bit-log-reader created
yes
no
no
```

Fluent Bit can list pods everywhere and nothing else. Before the change, all three checks had said `yes`.

---

## 4. The Bindings Every Cluster Ships With

A fresh cluster already has dozens of ClusterRoleBindings. Most start with `system:` and let control plane parts like the scheduler, controller manager and kube-proxy do their jobs. Here is the most important one, from a kubeadm cluster:

```bash
kubectl get clusterrolebinding cluster-admin -o yaml
```

```plaintext
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  annotations:
    rbac.authorization.kubernetes.io/autoupdate: "true"
  labels:
    kubernetes.io/bootstrapping: rbac-defaults
  name: cluster-admin
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: cluster-admin
subjects:
- apiGroup: rbac.authorization.k8s.io
  kind: Group
  name: system:masters
```

- **system:masters:** a special group. Members skip authorization entirely, so deleting this binding does not remove their power. A client certificate with this group cannot be revoked until it expires.
- **kubeadm:cluster-admins:** since Kubernetes 1.29, kubeadm puts the `admin.conf` user in this ordinary group, bound to cluster-admin by a normal ClusterRoleBinding that you can remove in an emergency. The `super-admin.conf` file still uses system:masters and should stay locked away.
- **system:discovery and system:basic-user:** let any authenticated user discover APIs and check their own permissions.
- **autoupdate annotation:** the API server restores these defaults when it starts. Do not edit them; create your own bindings instead.

> **Note**
> 
> On managed clusters the names differ. EKS maps IAM principals through access entries and access policies, GKE combines IAM with RBAC, and AKS can use Microsoft Entra ID groups. Underneath, the RBAC rules still come from ClusterRoleBindings and RoleBindings.

---

## 5. Auditing Who Has Cluster Wide Power

The auditor's query is worth learning by heart. It lists every ClusterRoleBinding to cluster-admin and its subjects.

```bash
kubectl get clusterrolebindings -o json \
  | jq -r '.items[] | select(.roleRef.name == "cluster-admin") | .metadata.name + " " + ([.subjects[]? | .kind + ":" + (if .namespace then .namespace + "/" else "" end) + .name] | join(","))' \
  | column -t
```

*Filters bindings whose roleRef is cluster-admin and prints each one with its subjects.*

This is what it printed on Saanvi's cluster on day one; your list will differ:

```plaintext
cluster-admin           Group:system:masters
kubeadm:cluster-admins  Group:kubeadm:cluster-admins
ci-deployer-admin       ServiceAccount:ci/deployer
fluent-bit-admin        ServiceAccount:logging/fluent-bit
dashboard-admin         ServiceAccount:tools/old-dashboard
monitoring-admin        ServiceAccount:monitoring/prometheus
karthik-admin           User:karthik@corp
neha-admin              User:neha@corp
rahul-admin             User:rahul@corp
```

Two more commands help during reviews. `kubectl get clusterrolebindings -o wide` shows the role and every subject in columns, and `kubectl auth can-i --list --as=NAME` prints the full set of rules an identity has after all bindings are combined.

> 💡 **The real question**
> 
> When you review a ClusterRoleBinding, do not ask whether the subject is trusted. Ask whether the subject truly needs this access in every namespace, including ones that will be created next year. If the honest answer is no, it should be a RoleBinding.

---

## 6. Choosing Between the Two Bindings

![Decision flow from top to bottom. A yellow question box asks: does it need every namespace or cluster scoped objects? If yes, use a ClusterRoleBinding to a narrow ClusterRole, shown in black. If no, use a RoleBinding per namespace to a Role or ClusterRole, shown in white. Below the ClusterRoleBinding, a grey box asks whether full control is needed, and says keep cluster-admin for two people.](../images/kubernetes-clusterrolebindings/1796029163452-787333039.png)

*Start from the narrowest binding that works, then widen only with a reason.*

Real examples that need a ClusterRoleBinding: Prometheus reading nodes and the `/metrics` endpoint, Fluent Bit reading pods everywhere, the cluster autoscaler managing nodes, an ingress controller watching Ingress objects in all namespaces, and the two or three people on the platform on call rota. Examples that do not: a CI deployer for one product, a team's developers, an app reading its own ConfigMaps.

Whichever binding you pick, bind groups rather than individual users. When someone joins or leaves the on call rota, the change happens once in the identity provider and the cluster never needs a new binding. User bindings are how Saanvi's cluster ended up with three former engineers still holding cluster-admin.

---

## 7. Saanvi's Clean Up, Step by Step

Saanvi had nine days left. The work took two of them.

1. **Export everything:** save the current bindings to Git with `kubectl get clusterrolebindings -o yaml` so every change is reviewed.
2. **Delete the leavers:** remove the three user bindings and confirm with `kubectl auth can-i '*' '*' --as=karthik@corp`, which now says no.
3. **Shrink the tools:** Fluent Bit got log-reader, Prometheus got a ClusterRole for nodes, pods, services, endpoints and `/metrics`, and the old dashboard was removed.
4. **Move CI to RoleBindings:** the deployer only shipped into four namespaces, so it got the `edit` ClusterRole through four RoleBindings instead of cluster-admin.
5. **Keep two admins:** the on call group bound to cluster-admin, with membership controlled in the identity provider.
6. **Add a guard:** a weekly pipeline job runs the jq audit and fails if a new cluster-admin binding appears that is not on an approved list.

```bash
kubectl delete clusterrolebinding karthik-admin neha-admin rahul-admin dashboard-admin
kubectl delete clusterrolebinding ci-deployer-admin
for ns in billing appointments lab-reports notifications; do
  kubectl create rolebinding ci-deployer-edit --clusterrole=edit --serviceaccount=ci:deployer -n "$ns"
done
```

When the auditor ran the same query on day nine, it returned two lines: the built in `cluster-admin` binding and one for the on call group. The audit passed, and the hospital contract was signed the following week.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: the ClusterRole decides the power; a ClusterRoleBinding to a read only role is fine.
- Reality: members of system:masters bypass RBAC, so removing the binding does not stop them.
- Reality: one ClusterRole plus RoleBindings per namespace is often the safest pattern.
- Reality: new namespaces are covered automatically, which is a risk as well as a feature.

**❌ Cons**

- Myth: every ClusterRoleBinding is dangerous.
- Myth: deleting the cluster-admin binding locks out system:masters users.
- Myth: if a role is a ClusterRole, it must be bound with a ClusterRoleBinding.
- Myth: a ClusterRoleBinding only covers the namespaces that existed when it was made.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Fixing Forbidden errors with cluster-admin | Tools and people quietly gain full control | Read the error and grant only that verb and resource |
| Using a ClusterRoleBinding for one namespace | Access leaks into every other namespace | Use a RoleBinding that points to the ClusterRole |
| Never cleaning up user bindings | Former staff keep access if credentials survive | Bind groups, not users, and audit monthly |
| Editing system: bindings | Changes are reverted when the API server restarts | Create separate bindings with your own names |
| Handing out certificates with system:masters | Access cannot be revoked until expiry | Use a normal group bound to cluster-admin |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| RoleBinding vs ClusterRoleBinding? | Namespace scope vs cluster scope; CRB covers cluster objects and future namespaces |
| Can a ClusterRoleBinding reference a Role? | No, only a ClusterRole |
| When do you need one? | Node agents, monitoring, controllers, platform admins |
| How do you find all cluster admins? | Query bindings with roleRef cluster-admin, plus system:masters members |
| Why is system:masters special? | It bypasses authorization; prefer kubeadm:cluster-admins style groups |

#### A weak answer and a strong one

> A ClusterRoleBinding is like a RoleBinding but for the whole cluster. We use it for admins.

> A ClusterRoleBinding grants one ClusterRole to subjects in every namespace, and it is the only way to grant cluster scoped things like nodes or /metrics. The binding adds no rules itself, so I keep the ClusterRole narrow. In a security audit I used a jq query to find nine cluster-admin bindings, moved CI to per namespace RoleBindings and left two admin bindings, then added a weekly check so new ones fail the pipeline.

The strong answer separates scope from permissions, names real use cases and shows a concrete clean up.

---

## 11. Try This Today

Use a free kind or minikube cluster. It takes about 20 minutes.

- **List the defaults:** `kubectl get clusterrolebindings` and count how many start with `system:`.
- **Run the audit:** paste the jq query from section 5 and see who holds cluster-admin on your cluster.
- **Bind a narrow role:** apply the log-reader YAML after `kubectl create namespace logging` and `kubectl create serviceaccount fluent-bit -n logging`.
- **Prove it:** run the three `kubectl auth can-i` checks, then create a new namespace and confirm pods there are readable too.

---

## 12. Key Takeaways

- A ClusterRoleBinding grants a ClusterRole in every namespace, now and in future.
- It is the only way to grant cluster scoped objects and non resource URLs.
- The binding adds no rules; the ClusterRole decides how dangerous it is.
- system:masters bypasses RBAC, so prefer ordinary groups bound to cluster-admin.
- Audit cluster-admin bindings regularly and replace them with narrow roles or RoleBindings.
- Next up is **Security Context**, which controls what a pod's containers may do on the node, such as which user they run as and which Linux capabilities they keep.
