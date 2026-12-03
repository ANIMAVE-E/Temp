# RBAC

*Kubernetes › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-rbac

Samar was the only platform engineer at a logistics SaaS company in Gurugram. One Kubernetes cluster ran staging and production in separate namespaces, and all 35 engineers used the same kubeconfig file. That file had `cluster-admin`. Everyone knew it was a bad idea, and nobody had time to fix it.

On a Tuesday at 4:40 PM, a developer cleaning up old test apps ran `kubectl delete deployment tracking-api`. The terminal was pointed at the production context, not staging. The live tracking API vanished. It took 22 minutes to redeploy, and in that time about 1,800 shipment status updates from delivery partners failed and had to be replayed by hand. The developer did nothing the cluster considered wrong. The cluster had been told everyone could do everything. That evening, Samar's manager asked one question: why could a developer delete production at all? This lesson is the answer Samar built.

![Map of this topic. At the top is RBAC. Below it are six parts: four objects, Roles and bindings. Writing rules with API groups, resources and verbs. Built in roles, admin, edit and view. Checking access with kubectl auth can-i. Risky permissions such as secrets, exec and escalate. And interview questions, what they really ask.](../images/kubernetes-rbac/1796029240801-959658004.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What RBAC Is

> 💡 **In one line**
> 
> RBAC, role based access control, is the Kubernetes authorization system that decides whether an authenticated user, group or ServiceAccount may perform a verb like get, create or delete on a resource like pods or deployments, in a namespace or across the cluster.

Every request to the API server goes through three gates. **Authentication** works out who you are, from a certificate, a token or a single sign on provider. **Authorization** decides whether you may do this specific thing. **Admission** can still change or reject the object. RBAC is the authorization gate, enabled on almost every cluster with the API server flag `--authorization-mode=Node,RBAC`.

Two rules shape everything. First, RBAC is **deny by default**: with no matching rule, the answer is no. Second, it is **additive only**: there are no deny rules. You grant permissions, and the final access is the sum of everything granted.

---

## 2. The Four Objects

| Object | Scope | What it holds |
|---|---|---|
| Role | One namespace | Rules for resources inside that namespace |
| ClusterRole | Cluster wide | Rules that can be reused anywhere, or for cluster level resources like nodes |
| RoleBinding | One namespace | Gives a Role or ClusterRole to subjects, only inside that namespace |
| ClusterRoleBinding | Cluster wide | Gives a ClusterRole to subjects in every namespace |

A role says what can be done. A binding says who gets it. Keeping them separate means you write a role once and bind it to many teams.

![How RBAC grants access, top to bottom. A subject, which is a user, group or ServiceAccount, is named in a RoleBinding, highlighted in yellow, which joins the subject to a role. The binding points to a Role or ClusterRole, which is a list of rules. The rules list API groups, resources and verbs. The result is the allowed actions, shown as the final outcome, which apply only in the binding's namespace.](../images/kubernetes-rbac/1796029241566-803695513.png)

*Subjects never hold permissions directly. A binding connects them to a role.*

> **Note**
> 
> A RoleBinding can point at a ClusterRole. The permissions then apply only inside the RoleBinding's namespace. This is the most common pattern in real clusters, because you define a role once as a ClusterRole and grant it per namespace.

---

## 3. Writing Rules: API Groups, Resources and Verbs

Each rule has three main lists. `apiGroups` is the group from the object's apiVersion: an empty string for the core group (pods, services, secrets, configmaps), `apps` for deployments, `batch` for jobs. `resources` is the plural name. `verbs` is what you may do.

| Verb | HTTP method | kubectl example |
|---|---|---|
| get, list, watch | GET | kubectl get pods, kubectl get pods -w |
| create | POST | kubectl create, kubectl apply on a new object |
| update | PUT | kubectl replace |
| patch | PATCH | kubectl set image, kubectl scale, kubectl apply on an existing object |
| delete, deletecollection | DELETE | kubectl delete pod x, kubectl delete pods --all |

Here is the Role Samar wrote for developers who need to read production and look at logs, without changing anything:

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: prod-reader
  namespace: tracking-prod
rules:
  - apiGroups: [""]
    resources: ["pods", "services", "configmaps", "events"]
    verbs: ["get", "list", "watch"]
  - apiGroups: [""]
    resources: ["pods/log"]
    verbs: ["get"]
  - apiGroups: ["apps"]
    resources: ["deployments", "replicasets"]
    verbs: ["get", "list", "watch"]
```

*Notice `pods/log`. Logs and exec are subresources and need their own rules. Secrets are left out on purpose.*

You can also narrow a rule to named objects with `resourceNames`, for example letting a team restart only the `tracking-api` deployment. Keep in mind that `resourceNames` cannot limit `create` or `deletecollection`, because the API server cannot know the object name when it authorizes those requests.

---

## 4. Binding Roles to Users, Groups and ServiceAccounts

Kubernetes has no user objects. Users and groups come from your authentication setup; at Samar's company the API server trusted the company single sign on through OIDC, which passed a `groups` claim. Binding to groups is far easier than binding to 35 names.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: tracking-devs-read
  namespace: tracking-prod
subjects:
  - kind: Group
    name: dev-tracking
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: Role
  name: prod-reader
  apiGroup: rbac.authorization.k8s.io
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: tracking-devs-edit
  namespace: tracking-staging
subjects:
  - kind: Group
    name: dev-tracking
    apiGroup: rbac.authorization.k8s.io
roleRef:
  kind: ClusterRole
  name: edit
  apiGroup: rbac.authorization.k8s.io
```

*The same group reads production and edits staging. The second binding reuses the built in edit ClusterRole inside one namespace.*

Pipelines should not use human credentials. Samar created a ServiceAccount for CI with only what a deploy needs:

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: deployer
  namespace: tracking-prod
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: deployer
  namespace: tracking-prod
rules:
  - apiGroups: ["apps"]
    resources: ["deployments"]
    verbs: ["get", "list", "watch", "patch"]
  - apiGroups: ["apps"]
    resources: ["replicasets"]
    verbs: ["get", "list", "watch"]
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get", "list", "watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: deployer
  namespace: tracking-prod
subjects:
  - kind: ServiceAccount
    name: deployer
    namespace: tracking-prod
roleRef:
  kind: Role
  name: deployer
  apiGroup: rbac.authorization.k8s.io
```

*Enough for `kubectl set image` and `kubectl rollout status`. No delete, no secrets, no other namespaces.*

The `roleRef` of a binding cannot be changed after it is created. To point a binding at a different role, delete it and create a new one.

---

## 5. Built in ClusterRoles

| ClusterRole | What it allows | Typical use |
|---|---|---|
| cluster-admin | Everything, everywhere | Break glass access for very few people |
| admin | Almost everything in a namespace, including Roles and RoleBindings | Namespace owners and team leads |
| edit | Read and write most objects, but not Roles or RoleBindings | Developers in their own namespaces |
| view | Read most objects, but not Secrets | Read only access, dashboards |

`admin`, `edit` and `view` are aggregated ClusterRoles. When you install a CRD and label a ClusterRole with, for example, `rbac.authorization.k8s.io/aggregate-to-view: "true"`, its rules are added to view automatically. You will also see many `system:` roles; those are for cluster components, so leave them alone.

---

## 6. Checking Access Before Users Hit It

Never guess whether a binding works. Ask the API server. These commands need impersonation rights, which an admin has.

```bash
kubectl auth whoami
kubectl auth can-i delete deployments -n tracking-prod --as riya@example.com --as-group dev-tracking
kubectl auth can-i get pods --subresource=log -n tracking-prod --as riya@example.com --as-group dev-tracking
kubectl auth can-i patch deployments -n tracking-prod --as system:serviceaccount:tracking-prod:deployer
```

*`whoami` shows how the API server sees you. `can-i` with `--as` tests someone else's access.*

```plaintext
ATTRIBUTE   VALUE
Username    samar@example.com
Groups      [platform-admins system:authenticated]
no
yes
yes
```

*Run by Samar on the company cluster. The developer cannot delete in production but can read logs, and the CI ServiceAccount can patch.*

When access is missing, the error tells you exactly what rule is needed: the user, the verb, the resource, the API group and the namespace.

```plaintext
Error from server (Forbidden): deployments.apps "tracking-api" is forbidden: User "riya@example.com" cannot delete resource "deployments" in API group "apps" in the namespace "tracking-prod"
```

![How a request is authorized, top to bottom. A kubectl request to delete a deployment in prod goes to authentication, which works out who the user is, then to the RBAC check, highlighted in yellow, which asks whether any rule allows it. It branches two ways: if no rule matches, the answer is 403 Forbidden, shown in grey. If a rule matches, the request moves on to admission and then etcd, shown as the final outcome.](../images/kubernetes-rbac/1796029242221-523186295.png)

*RBAC sits between knowing who you are and saving anything. No matching rule means no.*

```bash
kubectl auth can-i --list -n tracking-prod --as riya@example.com --as-group dev-tracking | head -6
```

```plaintext
Resources                                       Non-Resource URLs   Resource Names   Verbs
selfsubjectreviews.authentication.k8s.io        []                  []               [create]
selfsubjectaccessreviews.authorization.k8s.io   []                  []               [create]
selfsubjectrulesreviews.authorization.k8s.io    []                  []               [create]
configmaps                                      []                  []               [get list watch]
deployments.apps                                []                  []               [get list watch]
```

---

## 7. Permissions That Are Riskier Than They Look

| Permission | Why it is risky |
|---|---|
| get or list on secrets | Reads every password, token and key in the namespace |
| create on pods | Can run a Pod as any ServiceAccount in the namespace and use its token |
| create on pods/exec | A shell inside running containers and everything they can reach |
| escalate or bind on roles | Lets a user grant permissions they do not hold |
| impersonate on users or groups | Act as anyone, including admins |
| Wildcards like resources: ["*"] | Silently includes resources added in future versions and CRDs |

Kubernetes does protect against the obvious trick. You cannot create or update a Role with permissions you do not already hold, and you cannot bind a role you could not use yourself, unless you have the `escalate` or `bind` verbs. That is why those two verbs belong only to admins.

---

## 8. Samar's Fix, Replayed Properly

Samar rolled RBAC out over two weeks without blocking anyone's work.

1. **Turn on single sign on:** configure the API server with the company OIDC provider so every engineer has a personal identity and groups.
2. **Map teams to groups:** dev-tracking, dev-billing, sre-oncall and platform-admins.
3. **Write roles:** edit in each team's staging namespace, prod-reader in production, and a small on call role that can restart and scale deployments.
4. **Bind and test:** apply the bindings and run `kubectl auth can-i` with `--as` for every group against the access table.
5. **Move CI:** switch the pipeline to the deployer ServiceAccount with a short lived token.
6. **Retire the shared file:** delete the old cluster-admin credentials and keep a break glass account in the password vault, used only during declared incidents.

Three weeks later, a developer again ran a delete against the production context by mistake. This time the terminal printed *Forbidden*, and nothing happened. Cluster-admin went from 35 people to 2, all in Git as YAML that anyone could review.

> 💡 **What changed**
> 
> The cluster did not get more secure because people became more careful. It became secure because each identity can now do only what its job needs, so a tired mistake at 4:40 PM hits a 403 instead of production.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: RBAC has no deny rules; access is the sum of everything you were granted.
- Reality: a RoleBinding to a ClusterRole only grants access inside that namespace.
- Reality: the view role cannot read Secrets, but edit and admin can.
- Reality: create pods can be as powerful as the strongest ServiceAccount in the namespace.

**❌ Cons**

- Myth: you can write a rule that blocks one user from deleting pods.
- Myth: binding a ClusterRole always gives cluster wide access.
- Myth: every built in role can read Secrets.
- Myth: allowing pod creation is harmless because it is just running containers.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One shared cluster-admin kubeconfig | No audit trail and anyone can delete anything | Personal identities through SSO, bound by group |
| Forgetting the API group | deployments in group "" never matches | Use apps for deployments and statefulsets |
| Forgetting subresources | Users can see pods but not logs or exec | Add pods/log or pods/exec explicitly |
| Wildcards in production roles | New resources become reachable without review | List resources and verbs explicitly |
| Binding users one by one | Hundreds of bindings nobody can audit | Bind groups from the identity provider |

---

## 10. Interview Questions on This Topic

RBAC is one of the most asked Kubernetes security topics, from junior DevOps to CKA level interviews.

| Question | What a strong answer includes |
|---|---|
| Role versus ClusterRole? | Namespace scoped versus cluster wide and reusable; cluster resources need ClusterRole |
| RoleBinding to a ClusterRole, what scope? | Only the RoleBinding's namespace |
| Can RBAC deny something? | No, additive only and deny by default |
| How do you check a user's access? | kubectl auth can-i with --as and --as-group, and --list |
| How do you give CI least privilege? | A ServiceAccount, a Role with only needed verbs, a RoleBinding in one namespace |

#### A weak answer and a strong one

> RBAC is used to give permissions in Kubernetes. We give admin to the team that needs it.

> RBAC is the authorization step after authentication. Roles and ClusterRoles hold rules of API groups, resources and verbs, and bindings attach them to users, groups or ServiceAccounts. It is deny by default with no deny rules. On my last team everyone shared a cluster-admin kubeconfig until a delete hit production, so we moved to SSO groups, gave developers edit in staging and read in production, gave CI a scoped ServiceAccount, and verified every binding with kubectl auth can-i.

The strong answer covers the model, the rules of evaluation, the real tooling, and a change the candidate actually made.

---

## 11. Try This Today

Use a free kind or minikube cluster. About 20 minutes.

- **Create a namespace and ServiceAccount:** `kubectl create namespace lab` then `kubectl create serviceaccount reader -n lab`.
- **Grant view:** `kubectl create rolebinding reader-view --clusterrole=view --serviceaccount=lab:reader -n lab`.
- **Test it:** `kubectl auth can-i list pods -n lab --as system:serviceaccount:lab:reader` says yes; the same for `delete pods` and `get secrets` says no.
- **Check another namespace:** run the list pods check with `-n default` and see the binding does not reach it.
- **Write your own Role:** allow only `pods/log` get, bind it, and test again with can-i.

---

## 12. Key Takeaways

- RBAC is the authorization step: who may do which verb on which resource, and where.
- It is deny by default and additive only; there are no deny rules.
- Roles and ClusterRoles hold rules, RoleBindings and ClusterRoleBindings give them to subjects.
- A RoleBinding to a ClusterRole grants access only inside its namespace, the most reusable pattern.
- Bind groups from your identity provider, give CI its own ServiceAccount, and test with kubectl auth can-i.
- Secrets, pod creation, exec, escalate, bind and impersonate deserve extra care.
- Next up is **Service Accounts**, which explains the identities Pods and pipelines use, how their tokens work and how to keep them scoped.
