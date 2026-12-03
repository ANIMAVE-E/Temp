# Kubernetes RBAC

*Security (DevSecOps) › Container & Kubernetes Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-kubernetes-rbac

Tvisha was the only platform engineer at a grocery delivery startup in Hyderabad. The company ran everything on one Amazon EKS cluster: 6 product teams, 34 namespaces and about 90 engineers. To keep things simple in the early days, every engineer used the same kubeconfig, mapped to the `cluster-admin` role. Nobody complained, because nobody was ever blocked.

Then one Saturday at 7:40 PM, the busiest dinner slot of the week, a backend developer named Arjun was cleaning up old test apps. Arjun ran `kubectl delete deployment --all` believing the current namespace was `staging`. It was `orders`. Eleven deployments disappeared in under two seconds. Orders stopped for 17 minutes, about 4,200 customers saw a spinning screen, and the company gave out ₹2.6 lakh in apology coupons. Arjun had done nothing a normal engineer would not do. The real problem was that the cluster let anyone do anything, and Tvisha was asked to fix that by Monday.

![Map of this topic. A black header node labelled Kubernetes RBAC points to six parts. Roles and bindings, the four objects. Testing access with kubectl auth can-i. Request checks, authentication, authorization and admission. Risky permissions, Tvisha's shared admin. People and pipelines, groups and service accounts. And interview questions, what they really ask.](../images/security-devsecops-kubernetes-rbac/1796024296919-194852469.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Kubernetes RBAC Is

> 💡 **In one line**
> 
> Kubernetes RBAC (role based access control) is the built in authorization system that decides which users, groups and service accounts may perform which actions, called verbs, on which resources, cluster wide or inside a single namespace.

Every action in Kubernetes is an API call. `kubectl get pods` is a `list` on `pods`, and deleting a deployment is a `delete` on `deployments` in the `apps` API group. RBAC checks who is asking, the verb, the resource and the namespace, then answers yes or no.

RBAC lives in the `rbac.authorization.k8s.io/v1` API group and is switched on in practically every cluster today, including EKS, AKS, GKE and OpenShift. Two rules shape everything else. First, RBAC is **additive only**: there are no deny rules, so access is the sum of everything bound to you. Second, the default is **deny**: if no rule allows an action, the API server refuses it.

---

## 2. The Four RBAC Objects

You only need four kinds of objects. Two hold permissions and two hand them out.

| Object | Scope | What it does | Typical use |
|---|---|---|---|
| Role | One namespace | Lists allowed verbs on resources in that namespace | Let developers read pods in orders |
| ClusterRole | Whole cluster | Same as a Role, but can also cover nodes, namespaces and other cluster level resources | Reusable roles like view and edit, node access for monitoring |
| RoleBinding | One namespace | Gives a Role or ClusterRole to subjects inside one namespace | Give the view ClusterRole to a team in its own namespace only |
| ClusterRoleBinding | Whole cluster | Gives a ClusterRole to subjects in every namespace | Platform admins, cluster wide monitoring agents |

A subject is whoever receives the permissions: a **User**, a **Group** or a **ServiceAccount**. Kubernetes has no user database of its own. Users and groups come from your identity source, such as client certificates, OIDC tokens from Okta or Microsoft Entra ID, or IAM roles mapped through EKS access entries. Service accounts are real Kubernetes objects that live in a namespace.

![How RBAC grants access in two rows. Top row: subjects, meaning users, groups and service accounts, connect to a RoleBinding, highlighted in yellow, which acts as the bridge. The RoleBinding points to a Role or ClusterRole. Second row: the rules, verbs on resources, lead to a black node saying access is granted only in that namespace.](../images/security-devsecops-kubernetes-rbac/1796024302446-160673600.png)

*A binding is the bridge. Without a binding, a Role does nothing.*

Kubernetes ships with four user facing ClusterRoles: `view` (read most things, but not Secrets), `edit` (change most namespaced objects), `admin` (edit plus managing Roles and RoleBindings inside a namespace) and `cluster-admin` (everything, everywhere). A neat trick is binding `view` or `edit` through a RoleBinding, which limits it to one namespace.

---

## 3. How a Request Gets Checked

When Arjun pressed enter, the request passed through three gates inside the API server, in this order.

![Path of a Kubernetes API request from top to bottom. A kubectl request to delete a deployment goes to authentication, which asks who is calling, then to authorization with RBAC, highlighted in yellow, which asks whether this verb is allowed. If no rule matches, the request goes to a grey node, 403 Forbidden, and stops. If allowed, it moves to admission control, where policies check the object, and then saved to etcd, where the change goes live.](../images/security-devsecops-kubernetes-rbac/1796024301010-759111932.png)

*RBAC sits in the middle gate. Admission control only runs after RBAC says yes.*

- **Authentication:** the API server works out the caller's user name and groups from a certificate, token or cloud identity. It does not decide anything yet.
- **Authorization:** RBAC checks the user, groups, verb, resource, API group and namespace against every binding. One matching rule is enough.
- **Admission control:** only for create, update and delete requests. Admission controllers such as Pod Security Admission or Kyverno can still reject the object.

In Tvisha's cluster the second gate always said yes, because everyone was bound to `cluster-admin`.

---

## 4. Giving People Access: Role and RoleBinding

Tvisha's plan was simple. Developers can read almost everything in their own team's namespace, can restart and scale deployments, and cannot delete deployments or read Secrets in production. Here is the Role for the orders namespace.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: orders-developer
  namespace: orders
rules:
  - apiGroups: [""]
    resources: ["pods", "pods/log", "services", "configmaps", "events"]
    verbs: ["get", "list", "watch"]
  - apiGroups: ["apps"]
    resources: ["deployments", "replicasets"]
    verbs: ["get", "list", "watch", "patch"]
  - apiGroups: ["apps"]
    resources: ["deployments/scale"]
    verbs: ["get", "update", "patch"]
```

*An empty string in `apiGroups` means the core group, where pods and services live. Deployments are in `apps`. Notice there is no `delete` verb and no `secrets` resource.*

The `patch` verb on deployments is what `kubectl rollout restart` needs, since it patches an annotation on the pod template. Subresources like `pods/log` and `deployments/scale` must be listed separately; access to `pods` does not include them.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: orders-developers
  namespace: orders
subjects:
  - kind: Group
    name: orders-devs
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: orders-developer
  apiGroup: rbac.authorization.k8s.io
```

*Bind to a group, not to individual people. When someone joins or leaves, only the identity provider changes.*

On EKS, Tvisha created an access entry for the `OrdersDevelopers` IAM role and set its Kubernetes group to `orders-devs`. Anyone who assumes that IAM role arrives at the API server as a member of the group, and the RoleBinding does the rest. One detail catches people out: `roleRef` cannot be changed after creation. To point a binding at a different role, delete and recreate it.

---

## 5. Giving Apps and Pipelines Access: Service Accounts

Pods and CI jobs are not people, so they use **service accounts**. Every namespace gets a `default` service account, and every pod uses it unless told otherwise. Tvisha gave the deploy pipeline its own account with only what a deploy needs.

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: ci-deployer
  namespace: orders
automountServiceAccountToken: false
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: deployer
  namespace: orders
rules:
  - apiGroups: ["apps"]
    resources: ["deployments"]
    verbs: ["get", "list", "watch", "create", "update", "patch"]
  - apiGroups: [""]
    resources: ["services", "configmaps"]
    verbs: ["get", "list", "create", "update", "patch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: ci-deployer
  namespace: orders
subjects:
  - kind: ServiceAccount
    name: ci-deployer
    namespace: orders
roleRef:
  kind: Role
  name: deployer
  apiGroup: rbac.authorization.k8s.io
```

*One service account per workload or pipeline, with a Role that matches its job and nothing more.*

Setting `automountServiceAccountToken: false` stops Kubernetes from mounting an API token into pods that never call the API, which is most application pods. Since Kubernetes 1.24, tokens are short lived and bound to the pod, not long lived Secrets. For a pipeline outside the cluster you can mint one with an expiry.

```bash
kubectl create token ci-deployer -n orders --duration=1h
```

*Prints a signed token valid for one hour. Better still, use your cloud's workload identity so no token is stored in CI at all.*

---

## 6. Testing Who Can Do What

Never guess whether a rule works. `kubectl auth can-i` asks the API server the same question RBAC would answer. Admins can add `--as` and `--as-group` to test as someone else. The outputs below are from an EKS 1.33 cluster after Tvisha's changes.

```bash
kubectl auth can-i delete deployments -n orders --as=arjun --as-group=orders-devs
kubectl auth can-i patch deployments -n orders --as=arjun --as-group=orders-devs
kubectl auth can-i get secrets -n orders --as=system:serviceaccount:orders:ci-deployer
```

```plaintext
no
yes
no
```

To see everything a subject can do in a namespace, use `--list`.

```bash
kubectl auth can-i --list -n orders --as=system:serviceaccount:orders:ci-deployer
```

```plaintext
Resources                                       Non-Resource URLs   Resource Names   Verbs
selfsubjectreviews.authentication.k8s.io        []                  []               [create]
selfsubjectaccessreviews.authorization.k8s.io   []                  []               [create]
selfsubjectrulesreviews.authorization.k8s.io    []                  []               [create]
configmaps                                      []                  []               [get list create update patch]
services                                        []                  []               [get list create update patch]
deployments.apps                                []                  []               [get list watch create update patch]
                                                [/api/*]            []               [get]
                                                [/version]          []               [get]
```

The output above is trimmed; the real list has a few more non resource URLs. The first three lines and the non resource URLs come from default roles every authenticated identity gets. The rest is exactly the deployer Role. To find over powered bindings, list who holds `cluster-admin`.

```bash
kubectl get clusterrolebindings -o wide | grep -w cluster-admin
```

```plaintext
cluster-admin            ClusterRole/cluster-admin   412d                    system:masters
platform-admins          ClusterRole/cluster-admin   3d                      platform-admins
```

---

## 7. Permissions That Are Riskier Than They Look

Some permissions quietly hand out far more power than their names suggest. Attackers look for exactly these.

| Permission | Why it is dangerous | Safer approach |
|---|---|---|
| get or list on secrets | Reads every password and token in the namespace; list returns full contents | Give Secrets access only to the workload that needs it |
| create on pods | A new pod can mount any service account in the namespace and act as it | Let controllers create pods; humans change deployments |
| create on pods/exec | Shell inside a running container, with its token and env vars | Allow only for on call, ideally through a break glass group |
| bind, escalate, impersonate | Lets a user grant themselves more access or act as someone else | Keep for platform admins only |
| Wildcards: * on verbs or resources | Silently includes new resources and future CRDs | List verbs and resources explicitly |
| Group system:masters | Bypasses RBAC completely and cannot be revoked by deleting bindings | Never issue credentials in this group |

> **Note**
> 
> RBAC has no deny rule. If a user gets cluster-admin from any one binding, no other Role can take anything away. Audit bindings, not just roles.

---

## 8. Tvisha's Cluster, Fixed Properly

Tvisha used the weekend to move the cluster from one shared admin identity to proper roles.

1. **Inventory:** `kubectl get rolebindings,clusterrolebindings -A -o wide` showed 23 bindings, 9 of them to `cluster-admin`.
2. **Map teams to groups:** one IAM role and one Kubernetes group per team, such as `orders-devs`, through EKS access entries.
3. **Write namespace Roles:** read plus restart in production, the built in `edit` ClusterRole through a RoleBinding in staging.
4. **Split pipelines:** one service account per pipeline with a deployer Role, and `automountServiceAccountToken: false` on the default account.
5. **Test before switching:** run `kubectl auth can-i` for every team against real commands they use daily.
6. **Remove the shared admin:** delete the old bindings and keep `cluster-admin` only for a two person platform group.
7. **Store it in Git:** all RBAC YAML goes through pull requests and Argo CD, so access changes are reviewed like code.

Three weeks later, Arjun ran the same cleanup command in the wrong namespace again. This time the cluster answered back.

```plaintext
Error from server (Forbidden): deployments.apps "orders-api" is forbidden: User "arjun" cannot delete resource "deployments" in API group "apps" in the namespace "orders"
```

> 💡 **What changed**
> 
> Arjun made the same mistake with the same command. The difference was that the cluster now knew who Arjun was and what Arjun's team actually needed. Good RBAC does not slow people down; it turns a 17 minute outage into a one line error message.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: RBAC is additive only, so access is removed by deleting bindings, not by adding rules.
- Reality: the view ClusterRole bound with a RoleBinding is limited to that one namespace.
- Reality: service accounts are identities too and are the most common way attackers move inside a cluster.
- Reality: managed clusters like EKS and GKE still leave RBAC design to you.

**❌ Cons**

- Myth: you can write a deny rule to block one dangerous action.
- Myth: using a ClusterRole always grants access to the whole cluster.
- Myth: RBAC only matters for human users.
- Myth: the cloud provider handles Kubernetes permissions for you.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Everyone shares cluster-admin | One typo can delete production | Namespace Roles per team, admin for a tiny group |
| Binding individual users | Leavers keep access and bindings multiply | Bind groups from your identity provider |
| Forgetting subresources | Logs, exec or scale fail with Forbidden | Add pods/log, pods/exec or deployments/scale explicitly |
| Giving pipelines get on secrets | A leaked CI token exposes every password | Grant only deploy verbs on the resources it ships |
| Editing roleRef on a binding | The API server rejects the update | Delete the binding and create a new one |

---

## 10. Interview Questions on This Topic

RBAC comes up in almost every Kubernetes and DevSecOps interview, often as a scenario.

| Question | What a strong answer includes |
|---|---|
| Role vs ClusterRole? | Namespace scope vs cluster scope, ClusterRoles for cluster resources and reuse |
| RoleBinding to a ClusterRole? | Grants that ClusterRole only inside the binding's namespace |
| How do you deny an action? | You cannot; RBAC is additive, so remove the binding that grants it |
| How do you check a user's access? | kubectl auth can-i with --as and --list, plus reviewing bindings |
| Which permissions are risky? | secrets read, pods create, pods/exec, bind, escalate, impersonate, wildcards |

#### A weak answer and a strong one

> RBAC means we give roles to users so they can only access what they need.

> RBAC is Kubernetes authorization. Roles and ClusterRoles hold rules of verbs on resources, and RoleBindings or ClusterRoleBindings give them to users, groups or service accounts. It is additive with no deny, so I bind groups from our identity provider, scope access per namespace and test with kubectl auth can-i. I also watch for quiet escalation paths like pods create or secrets list, and in my last cluster I cut cluster-admin bindings from 9 to 1.

---

## 11. Try This Today

About 30 minutes on a laptop, at no cost.

- **Create a cluster:** install kind and run `kind create cluster --name rbac-lab`.
- **Add a namespace and service account:** `kubectl create namespace orders` then `kubectl create serviceaccount ci-deployer -n orders`.
- **Apply the deployer Role and RoleBinding:** save the YAML from section 5 and run `kubectl apply -f` on it.
- **Test it:** run `kubectl auth can-i create deployments -n orders --as=system:serviceaccount:orders:ci-deployer`, then try `get secrets` and `delete deployments`, and note each yes or no.
- **Stretch goal:** bind the built in `view` ClusterRole with a RoleBinding and prove with `can-i` that it does not work in the `default` namespace.

---

## 12. Key Takeaways

- RBAC decides which subjects may use which verbs on which resources, per namespace or cluster wide.
- Roles and ClusterRoles hold rules; RoleBindings and ClusterRoleBindings hand them to users, groups and service accounts.
- RBAC is additive and deny by default, so remove access by removing bindings.
- Bind groups, give every workload its own service account, and test everything with kubectl auth can-i.
- Treat secrets read, pods create, pods/exec, bind, escalate, impersonate and wildcards as admin level permissions.
- Next up is **Pod Security**, which controls what a pod is allowed to do on the node once RBAC has let it be created.
