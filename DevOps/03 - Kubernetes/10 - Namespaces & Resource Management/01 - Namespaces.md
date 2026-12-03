# Namespaces

*Kubernetes › Namespaces & Resource Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-namespaces

Harsh was the only DevOps engineer at an insurance tech company in Gurugram. Four product teams, payments, claims, policy and data, shared one non production Amazon EKS cluster. About 180 Pods ran there, and every single one of them lived in the `default` namespace, because nobody had ever typed `-n`.

One Friday at 4 PM, a claims developer cleaned up old test apps with `kubectl delete deployment -l tier=backend`. The label matched nine Deployments across all four teams, including the payments API that a partner bank was about to test in a UAT call. Staging was down for 50 minutes, twelve QA engineers lost their afternoon, and the bank call was moved to the next week. A month earlier, two teams had both created a Service called `redis`, and the second apply quietly replaced the first. Harsh knew the cluster needed walls, and the first wall in Kubernetes is the namespace.

![Map of this topic. A black header node reads Namespaces and points to six parts. Many spaces, what a namespace is. Hands on, create, switch and delete. What it isolates, and what it does not. Namespaces at work, Harsh's shared cluster. DNS and access, names, Roles and bindings. Interview questions, what they really ask.](../images/kubernetes-namespaces/1796028847523-991839998.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Namespace Is

> 💡 **In one line**
> 
> A namespace is a named, logical section inside one Kubernetes cluster that groups objects, keeps their names unique only within that section, and becomes the boundary for access rules, quotas and policies.

Two Services called `redis` can live happily in `payments-staging` and `claims-staging`, because a name only has to be unique inside its namespace. The Pods still share the same nodes, the same network and the same control plane. A namespace draws a line in the API, not in the hardware.

Every cluster starts with four namespaces. On an EKS 1.33 cluster the list looks like this; kind and minikube add one or two of their own.

```bash
kubectl get namespaces
```

```plaintext
NAME              STATUS   AGE
default           Active   212d
kube-node-lease   Active   212d
kube-public       Active   212d
kube-system       Active   212d
```

- **default:** where objects go when you do not say otherwise. Fine for learning, a bad home for real apps.
- **kube-system:** cluster components such as CoreDNS, kube-proxy and the VPC CNI. Keep your apps out.
- **kube-public:** readable by everyone, even without login. Mostly holds the cluster-info ConfigMap.
- **kube-node-lease:** one Lease object per node, used as a cheap heartbeat so the control plane knows nodes are alive.

---

## 2. What a Namespace Isolates and What It Does Not

This is the part most beginners get wrong. A namespace is a scope for names and rules. It is not a security sandbox on its own.

| Area | Isolated by a namespace? | What you add to make it real |
|---|---|---|
| Object names | Yes, names are unique per namespace | Nothing |
| Who can change what | Only when you write namespaced RBAC | Role and RoleBinding per namespace |
| CPU, memory and object counts | No, by default one team can use everything | ResourceQuota and LimitRange |
| Network traffic between Pods | No, Pods reach each other across namespaces | NetworkPolicy with a CNI that enforces it |
| Pod security settings | Only with labels | Pod Security Admission labels on the namespace |
| Nodes and the kernel | No, all namespaces share them | Separate node pools, taints, or separate clusters |

Some objects do not belong to any namespace at all. Nodes, PersistentVolumes, StorageClasses, ClusterRoles and Namespaces themselves are **cluster scoped**.

#### How teams usually split a cluster

| Pattern | Example names | Good for |
|---|---|---|
| Per team and environment | payments-staging, claims-staging | Shared non production clusters with several teams |
| Per application | checkout, search, notifications | One team running many services in one cluster |
| Per customer or tenant | tenant-acme, tenant-globex | SaaS platforms that give each customer a space |
| Per tool | monitoring, ingress-nginx, cert-manager | Platform add ons kept apart from apps |

Most companies mix the first and last patterns. Production usually runs in a separate cluster, because a namespace alone is not enough of a wall for real customer traffic.

![Structure of one cluster. A black header node reads One cluster, shared-nonprod on EKS. Below it a dashed group holds three namespaces side by side: payments-staging with api, worker and redis; claims-staging with api, worker and redis; and kube-system with CoreDNS and kube-proxy, highlighted in yellow. Below the group, a grey node shows cluster scoped objects: Nodes, PVs and StorageClasses.](../images/kubernetes-namespaces/1796028848227-761532474.png)

*The same names can repeat in each namespace. Cluster scoped objects sit outside all of them.*

```bash
kubectl api-resources --namespaced=false | head -8
```

```plaintext
NAME                              SHORTNAMES   APIVERSION                        NAMESPACED   KIND
componentstatuses                 cs           v1                                false        ComponentStatus
namespaces                        ns           v1                                false        Namespace
nodes                             no           v1                                false        Node
persistentvolumes                 pv           v1                                false        PersistentVolume
mutatingwebhookconfigurations                  admissionregistration.k8s.io/v1   false        MutatingWebhookConfiguration
validatingadmissionpolicies                    admissionregistration.k8s.io/v1   false        ValidatingAdmissionPolicy
validatingadmissionpolicybindings              admissionregistration.k8s.io/v1   false        ValidatingAdmissionPolicyBinding
```

---

## 3. Creating, Switching and Deleting Namespaces

You can create a namespace with one command, but a manifest in Git is better because you can add labels and review changes.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: claims-staging
  labels:
    team: claims
    env: staging
    pod-security.kubernetes.io/enforce: baseline
```

*A namespace for the claims team. The labels feed cost reports, NetworkPolicy selectors and Pod Security Admission.*

- **name:** must be a valid DNS label: lowercase letters, digits and dashes, at most 63 characters.
- **team and env labels:** your own labels, useful for cost tools and for selecting namespaces in policies.
- **pod-security.kubernetes.io/enforce:** tells the built in Pod Security Admission to reject Pods that break the `baseline` profile in this namespace.

Kubernetes also adds a label `kubernetes.io/metadata.name` to every namespace automatically, set to its name. NetworkPolicies often select namespaces with it.

```bash
kubectl apply -f claims-staging.yaml
kubectl get pods -n claims-staging
kubectl get pods -A | head -4
kubectl config set-context --current --namespace=claims-staging
kubectl config view --minify -o jsonpath='{..namespace}{"\n"}'
```

*Apply, list in one namespace, list across all namespaces with `-A`, then make claims-staging the default for your current context.*

```plaintext
namespace/claims-staging created
No resources found in claims-staging namespace.
NAMESPACE          NAME                           READY   STATUS    RESTARTS   AGE
kube-system        aws-node-7xq2m                 2/2     Running   0          12d
kube-system        coredns-6b9575c64c-8hd2v       1/1     Running   0          12d
payments-staging   payments-api-7c4f9d8b6-tq9wz   1/1     Running   0          2d
Context "shared-nonprod" modified.
claims-staging
```

#### Deleting a namespace deletes everything in it

`kubectl delete namespace claims-staging` removes every Deployment, Service, Secret and PVC inside it. There is no undo and no confirmation prompt. Sometimes a namespace sits in *Terminating* for a long time, because an object inside has a finalizer that a missing controller will never clear. Find what is left instead of forcing it.

```bash
kubectl get namespace claims-staging -o jsonpath='{.status.conditions[*].message}{"\n"}'
kubectl api-resources --verbs=list --namespaced -o name | xargs -n 1 kubectl get --show-kind --ignore-not-found -n claims-staging
```

> **Note**
> 
> Never use `kubectl get pods` without knowing your current namespace. Tools like kubectx and kubens, or a shell prompt that shows the context and namespace, stop most wrong namespace accidents.

---

## 4. Talking Across Namespaces with DNS

Every Service gets a DNS name of the form `<service>.<namespace>.svc.cluster.local`. Inside the same namespace the short name works. From another namespace, add the namespace.

```bash
kubectl exec -n claims-staging deploy/claims-api -- cat /etc/resolv.conf
```

```plaintext
search claims-staging.svc.cluster.local svc.cluster.local cluster.local ap-south-1.compute.internal
nameserver 172.20.0.10
options ndots:5
```

The first search domain is the Pod's own namespace. That is why `redis` from a claims Pod finds the claims Redis, and `redis.payments-staging` finds the payments one. The output above is from an EKS cluster; your nameserver address depends on the Service CIDR.

![Flow in two rows. Top row: the claims-api Pod calls payments-api in the payments-staging namespace, resolv.conf adds svc.cluster.local to complete the name, and CoreDNS in kube-system, highlighted in yellow, answers. Bottom row: the answer is the Service ClusterIP 172.20.41.18, highlighted in yellow, and traffic reaches the payments-api Pod, which answers the request.](../images/kubernetes-namespaces/1796028848991-187197573.png)

*Namespaces separate names, not networks. Without a NetworkPolicy this call simply works.*

---

## 5. Access Control per Namespace

A namespace becomes a real team boundary when RBAC is written per namespace. A Role holds permissions inside one namespace, and a RoleBinding gives that Role to people.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: app-editor
  namespace: claims-staging
rules:
  - apiGroups: ["", "apps"]
    resources: ["pods", "pods/log", "services", "configmaps", "deployments"]
    verbs: ["get", "list", "watch", "create", "update", "patch", "delete"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: claims-devs-edit
  namespace: claims-staging
subjects:
  - kind: Group
    name: claims-devs
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: app-editor
  apiGroup: rbac.authorization.k8s.io
```

*The claims developers group can manage common app objects in claims-staging and nothing outside it.*

- **apiGroups:** the empty string is the core group (Pods, Services, ConfigMaps); `apps` covers Deployments.
- **subjects:** on EKS, a group like `claims-devs` is mapped from IAM through an access entry's Kubernetes groups.
- **Role vs ClusterRole:** a Role only works in its namespace. A ClusterRole can be bound per namespace with a RoleBinding, which is handy for reusing one definition.

```bash
kubectl auth can-i delete deployments -n claims-staging --as=dev@example.com --as-group=claims-devs
kubectl auth can-i delete deployments -n payments-staging --as=dev@example.com --as-group=claims-devs
```

```plaintext
yes
no
```

---

## 6. Harsh's Cluster, Fixed Properly

Harsh did not need a new cluster. It took two evenings of planned moves.

1. **One namespace per team and environment:** `payments-staging`, `claims-staging`, `policy-staging` and `data-staging`, created from manifests in Git with team and env labels.
2. **Move apps team by team:** add `namespace:` to each manifest or Helm release, redeploy, update connection strings to the `service.namespace` form, then delete the old copy from default.
3. **Bind access per namespace:** each team's group gets the app-editor Role in its own namespace and read only access elsewhere.
4. **Set default namespaces:** every developer's context points at their team's namespace, and the shell prompt shows it.
5. **Lock the default namespace:** nobody gets write access there any more.

Three weeks later the same developer ran the same `kubectl delete deployment -l tier=backend`. It removed two old claims Deployments and nothing else. The payments team never noticed.

> 💡 **What changed**
> 
> The command was identical. The scope was not. With namespaces and namespaced RBAC, a mistake in one team's space stays in that space, and every name, label and permission has a clear owner.

---

## 7. Common Myths

**✅ Pros**

- Reality: Pods talk across namespaces freely until you add NetworkPolicies.
- Reality: namespaces share nodes and the kernel; strong isolation needs node pools or separate clusters.
- Reality: one cluster with many namespaces is normal for teams and non production environments.
- Reality: deleting a namespace deletes everything inside it, with no undo.

**❌ Cons**

- Myth: putting apps in different namespaces blocks network traffic.
- Myth: a namespace is a security sandbox like a separate VM.
- Myth: every team or environment needs its own cluster.
- Myth: deleting a namespace only removes the label, not the apps.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running everything in default | Name clashes and one command hits every team | One namespace per team and environment |
| Not checking the current namespace | Commands change the wrong app | Show context and namespace in your prompt |
| Using the short Service name across namespaces | DNS lookup fails or hits the wrong app | Use service.namespace or the full name |
| Giving everyone a ClusterRoleBinding | Namespace walls mean nothing | Use RoleBindings scoped to each namespace |
| Force removing finalizers on a stuck namespace | Cloud resources like load balancers can leak | Find the blocking object and fix its controller |
| Expecting namespaces to limit CPU | One team starves the rest | Add ResourceQuota and LimitRange |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a namespace? | Logical scope inside one cluster for names, RBAC, quotas and policies |
| Which objects are not namespaced? | Nodes, PVs, StorageClasses, ClusterRoles, Namespaces, and how to list them |
| Can Pods in different namespaces talk? | Yes by default, using service.namespace DNS; NetworkPolicy restricts it |
| Namespaces or separate clusters? | Namespaces for teams and non prod; clusters for hard isolation, compliance or blast radius |
| Why is a namespace stuck in Terminating? | Finalizers on objects inside, missing controllers, check status conditions |

#### A weak answer and a strong one

> Namespaces separate applications so they cannot affect each other.

> A namespace is a scope inside one cluster. Names are unique per namespace, and it is the unit for Roles, RoleBindings, ResourceQuotas and Pod Security labels. It does not isolate the network or the nodes by itself, so I add NetworkPolicies and quotas. On a shared EKS cluster I moved four teams out of default into their own namespaces with RoleBindings, and a bad delete command stopped spreading across teams.

The strong answer says what a namespace does, admits what it does not, and gives a real example.

---

## 10. Try This Today

A free kind or minikube cluster is enough. Spend about 30 minutes.

- **Create two namespaces:** `kubectl create namespace team-a` and `kubectl create namespace team-b`.
- **Repeat a name:** run `kubectl create deployment web --image=nginx:1.27 -n team-a`, the same with `-n team-b`, and expose both with `kubectl expose deployment web --port=80 -n team-a` and again for team-b.
- **Test DNS:** `kubectl run t --rm -it --image=busybox:1.36 -n team-a -- wget -qO- web.team-b` and see that it works across namespaces.
- **Test RBAC:** create the Role and RoleBinding above for team-a and check `kubectl auth can-i` in both namespaces.
- **Clean up:** `kubectl delete namespace team-a team-b` and watch everything inside disappear.

---

## 11. Key Takeaways

- A namespace is a logical section of one cluster; names only need to be unique inside it.
- Every cluster starts with default, kube-system, kube-public and kube-node-lease.
- Nodes, PVs, StorageClasses and ClusterRoles are cluster scoped and belong to no namespace.
- Namespaces are the boundary for RBAC, quotas and policies, but not for the network until you add NetworkPolicies.
- Deleting a namespace deletes everything in it, so check your context before every command.
- Next up is **ResourceQuota**, which caps how much CPU, memory and how many objects each namespace can use.
