# RoleBindings

*Kubernetes › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-rolebindings

Aarav was the only platform engineer at a logistics startup in Pune. One Kubernetes cluster ran six namespaces, one per team, and 35 developers used it every day. For two years everyone shared the same admin kubeconfig file, passed around on Slack. It was quick, and nobody complained, until a Thursday evening when a developer cleaning up staging ran `kubectl delete deployment --all` with the production context still selected. The order tracking service went down for 18 minutes and about 2,400 deliveries were stuck without status updates.

The CTO asked Aarav for one simple rule by Monday: each team can change only its own namespace, and nobody else holds the admin file. The Roles were easy to write. The first set of bindings was not. Aarav applied them on Monday morning, and 12 developers in the payments team got `Forbidden` on every command during a release window. It took 25 minutes to find that the bindings had landed in the `default` namespace. This lesson is about getting that piece right: the RoleBinding.

![Map of this topic. A black header node reads RoleBindings and points to a dashed box with six parts in two rows. Who gets what, subjects meet a role. kubectl commands, create, describe and can-i. The YAML, subjects and roleRef. Aarav's rollout, six teams and six namespaces. ClusterRole reuse, one role for many namespaces. Interview questions, what they really ask.](../images/kubernetes-rolebindings/1796028991664-568110570.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a RoleBinding Is

> 💡 **In one line**
> 
> A RoleBinding is a namespaced Kubernetes object that grants the permissions of one Role or ClusterRole to a list of users, groups or service accounts, and only inside the namespace where the binding lives.

A **Role** on its own does nothing. It is a list of allowed actions, such as "get, list and watch pods". Nobody can use it until something connects it to a person or a program. That connector is the **RoleBinding**. Think of the Role as a job description and the RoleBinding as the appointment letter that gives that job to specific people in one office.

RoleBindings belong to the RBAC API group `rbac.authorization.k8s.io/v1`. RBAC in Kubernetes is purely additive. There is no "deny" rule. If no binding gives a permission, the request is refused, and if any binding gives it, the request is allowed.

---

## 2. The Parts of a RoleBinding

Every RoleBinding has three parts: where it lives, who it is for, and which role it points to.

![Anatomy of a RoleBinding from top to bottom. Subjects, which can be a User, a Group or a ServiceAccount. They point to the RoleBinding, highlighted in yellow, which lives in the namespace payments. The binding has a roleRef that names a Role or a ClusterRole. At the bottom, in black, the permissions granted, which apply only inside payments.](../images/kubernetes-rolebindings/1796028992418-221752751.png)

*The binding's own namespace decides where the permissions apply.*

- **metadata.namespace:** the namespace where the permissions apply. Get this wrong and the binding works perfectly in the wrong place, which is exactly what bit Aarav.
- **subjects:** a list of who gets the permissions. Each entry has a `kind` of `User`, `Group` or `ServiceAccount`.
- **roleRef:** the single Role or ClusterRole being granted. It has `kind`, `name` and `apiGroup`, and it cannot be changed after the binding is created.

Kubernetes has no User objects. A user or group name is just a string that your authentication layer puts on the request, for example from client certificates or an OIDC provider such as Keycloak, Okta or Microsoft Entra ID. The names are case sensitive, so `Riya` and `riya` are different subjects.

---

## 3. Writing One in YAML

Here is the Role and RoleBinding Aarav wrote for the payments team. The Role lets people roll out new versions and read pods and logs. The binding gives it to the team's group, one named user and the CI service account.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: deployer
  namespace: payments
rules:
  - apiGroups: ["apps"]
    resources: ["deployments"]
    verbs: ["get", "list", "watch", "update", "patch"]
  - apiGroups: [""]
    resources: ["pods", "pods/log"]
    verbs: ["get", "list", "watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: payments-devs-deployer
  namespace: payments
subjects:
  - kind: Group
    name: payments-devs
    apiGroup: rbac.authorization.k8s.io
  - kind: User
    name: riya.k
    apiGroup: rbac.authorization.k8s.io
  - kind: ServiceAccount
    name: release-bot
    namespace: ci
roleRef:
  kind: Role
  name: deployer
  apiGroup: rbac.authorization.k8s.io
```

*rbac-payments.yaml: a Role and the RoleBinding that hands it out.*

Three details matter here. `User` and `Group` subjects need `apiGroup: rbac.authorization.k8s.io`. A `ServiceAccount` subject has no apiGroup but needs its own `namespace`, and that namespace can differ from the binding's. Here the `release-bot` account from the `ci` namespace gets deploy rights in `payments`. Finally, a roleRef of kind `Role` must name a Role in the same namespace as the binding.

```bash
kubectl apply -f rbac-payments.yaml
kubectl get rolebindings -n payments -o wide
```

```plaintext
role.rbac.authorization.k8s.io/deployer created
rolebinding.rbac.authorization.k8s.io/payments-devs-deployer created
NAME                     ROLE            AGE   USERS    GROUPS          SERVICEACCOUNTS
payments-devs-deployer   Role/deployer   4s    riya.k   payments-devs   ci/release-bot
```

That output comes from a local kind cluster; the AGE will differ on yours. The `-o wide` flag is worth remembering because it shows every subject in one line.

---

## 4. Creating and Checking Bindings From the Command Line

For quick work you do not need YAML. `kubectl create rolebinding` takes a role and any number of subjects.

```bash
kubectl create rolebinding payments-devs-view \
  --clusterrole=view \
  --group=payments-devs \
  --namespace=payments-prod

kubectl create rolebinding release-bot-deployer \
  --role=deployer \
  --serviceaccount=ci:release-bot \
  --namespace=payments \
  --dry-run=client -o yaml
```

*`--role` or `--clusterrole` picks the roleRef. `--user`, `--group` and `--serviceaccount=NAMESPACE:NAME` add subjects. The dry run prints YAML you can commit to Git.*

The most useful command in this whole topic is `kubectl auth can-i`. With `--as` and `--as-group` an admin can test a request exactly as another identity would make it, without logging in as them.

```bash
kubectl auth can-i patch deployments -n payments --as=riya.k --as-group=payments-devs
kubectl auth can-i delete deployments -n payments --as=riya.k --as-group=payments-devs
kubectl auth can-i list pods -n orders --as=riya.k --as-group=payments-devs
kubectl auth can-i update deployments -n payments --as=system:serviceaccount:ci:release-bot
```

```plaintext
yes
no
no
yes
```

Riya can patch deployments but cannot delete them, and has nothing at all in `orders`. Note the service account form: `system:serviceaccount:NAMESPACE:NAME`. When a real request is refused, the API server says precisely who was refused and where:

```plaintext
Error from server (Forbidden): pods is forbidden: User "riya.k" cannot list resource "pods" in API group "" in the namespace "orders"
```

Read that message slowly. It gives you the user, the verb, the resource, the API group and the namespace, which is everything you need to decide whether a binding is missing or the person is in the wrong place.

---

## 5. Binding a ClusterRole Inside One Namespace

A RoleBinding can point to a **ClusterRole**. This surprises many beginners. The permissions are still limited to the binding's namespace. This is how you reuse one definition everywhere instead of copying the same Role into twenty namespaces.

Kubernetes ships with ready ClusterRoles for this purpose: `view` (read most objects, but not Secrets), `edit` (change most objects, including reading Secrets) and `admin` (everything in the namespace, including Roles and RoleBindings, but not the namespace object itself or its ResourceQuota).

| roleRef kind | Binding kind | Where permissions apply | Typical use |
|---|---|---|---|
| Role | RoleBinding | That one namespace | A custom rule set for one team |
| ClusterRole | RoleBinding | Only the binding's namespace | Reuse view, edit or admin per team |
| ClusterRole | ClusterRoleBinding | Every namespace plus cluster objects | Cluster wide tools and admins |
| Role | ClusterRoleBinding | Not allowed | The API rejects it |

Aarav used this pattern for read access. Every developer got `view` in the namespaces of teams they depend on, through one short RoleBinding per namespace, with no new Roles to maintain.

---

## 6. How the API Server Uses Your Binding

Every kubectl command is an HTTPS request to the API server. RBAC is checked after the server knows who you are.

![Request flow from top to bottom. kubectl get pods in namespace payments goes to authentication, which identifies user riya and group payments-devs, then to the RBAC authorizer, highlighted in yellow, which reads the bindings in payments. It branches into two results side by side: binding matches, request allowed, in black, or no match, 403 Forbidden, in grey.](../images/kubernetes-rolebindings/1796028993143-903676546.png)

*Authentication finds the identity. RBAC looks for any binding in that namespace that allows the action.*

The authorizer collects every RoleBinding in the request's namespace and every ClusterRoleBinding, checks whether any subject matches the user, any of the user's groups or the service account, and whether the referenced role allows the verb on that resource. One match is enough.

> 💡 **Why roleRef cannot change**
> 
> If you could edit roleRef, someone allowed to update bindings could quietly swap a harmless view role for admin while keeping the same subjects. Kubernetes blocks this. To change the role you delete the binding and create a new one, or use kubectl auth reconcile, which does that for you.

```bash
kubectl auth reconcile -f rbac-payments.yaml --remove-extra-subjects
```

There is a second safety net called **escalation prevention**. You can only create a RoleBinding if you already hold every permission in the role you are granting, or you have the special `bind` verb on that role. A team lead with `edit` cannot hand out `admin`.

---

## 7. Aarav's Rollout, Done Properly

After the Monday scare, Aarav rebuilt the rollout as a repeatable process. It took about an hour for all six teams.

1. **Map groups to teams:** ask the identity provider to put each developer in a group like `payments-devs` and send it in the OIDC token.
2. **Write one file per team:** a RoleBinding to `edit` in the team's own namespace and to `view` in the namespaces it reads, each with an explicit `namespace` field.
3. **Dry run first:** `kubectl apply -f rbac/ --dry-run=server` catches wrong role names and invalid subjects.
4. **Apply from Git:** bindings live in the repository and go out through the same pipeline as apps, so every change has a reviewer.
5. **Test with can-i:** a short script runs `kubectl auth can-i` for each team and fails the pipeline on a wrong answer.
6. **Retire the shared file:** rotate the admin credentials so the old kubeconfig stops working.

```bash
#!/usr/bin/env bash
set -euo pipefail

check() {
  local expected="$1" verb="$2" resource="$3" ns="$4" group="$5"
  local got
  got=$(kubectl auth can-i "$verb" "$resource" -n "$ns" --as=rbac-test --as-group="$group" || true)
  if [[ "$got" != "$expected" ]]; then
    echo "FAIL: $group $verb $resource in $ns gave $got, expected $expected"
    exit 1
  fi
  echo "ok: $group $verb $resource in $ns is $got"
}

check yes patch deployments payments payments-devs
check no delete namespaces payments payments-devs
check no patch deployments orders payments-devs
check yes list pods orders payments-devs
```

*rbac-check.sh: the pipeline step that proves each team has what it needs and nothing more.*

```plaintext
ok: payments-devs patch deployments in payments is yes
ok: payments-devs delete namespaces in payments is no
ok: payments-devs patch deployments in orders is no
ok: payments-devs list pods in orders is yes
```

The next Thursday, a developer ran the same careless delete command against production. This time the answer was a clean `Forbidden` and nothing went down. The payments release on Monday went through in 11 minutes with no one asking Aarav for the admin file.

---

## 8. Myth vs Reality

**✅ Pros**

- Reality: a RoleBinding to a ClusterRole still only grants access in the binding's namespace.
- Reality: Kubernetes has no User objects; names come from your authentication setup.
- Reality: to change roleRef you delete and recreate the binding, or use auth reconcile.
- Reality: a ServiceAccount from one namespace can be bound in another namespace.

**❌ Cons**

- Myth: pointing a RoleBinding at a ClusterRole gives cluster wide access.
- Myth: you must create a user in Kubernetes before you can bind it.
- Myth: you can edit a binding to swap view for admin.
- Myth: service accounts only ever work in their own namespace.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving out metadata.namespace | The binding lands in default and the team gets Forbidden | Always set namespace in the file and check with -o wide |
| Wrong case in a user or group name | The subject never matches, silently | Copy names from the token or the Forbidden error |
| Missing namespace on a ServiceAccount subject | The API rejects the binding | Give every ServiceAccount subject its namespace |
| Binding everyone to admin to save time | Teams can edit RBAC and grant themselves more | Use edit for developers, admin for team leads only |
| Trying to edit roleRef | The API refuses with cannot change roleRef | Delete and recreate, or use kubectl auth reconcile |

---

## 10. Interview Questions on This Topic

RBAC questions are common in Kubernetes, CKA and platform engineering interviews.

| Question | What a strong answer includes |
|---|---|
| Role vs RoleBinding? | Role lists permissions; RoleBinding grants them to subjects in one namespace |
| Can a RoleBinding reference a ClusterRole? | Yes, and access stays limited to the binding's namespace |
| What subject kinds exist? | User, Group, ServiceAccount; users and groups come from authentication |
| Why is roleRef immutable? | Prevents silent privilege changes; delete and recreate instead |
| How do you debug a Forbidden error? | Read the message, run auth can-i with --as, check binding namespace and names |

#### A weak answer and a strong one

> A RoleBinding gives a user permissions in Kubernetes. You write the YAML and apply it.

> A RoleBinding connects subjects, meaning users, groups or service accounts, to one Role or ClusterRole, and the permissions apply only in the binding's namespace. I usually bind the built in edit and view ClusterRoles per namespace so I do not copy Roles around. roleRef is immutable, so I change roles with auth reconcile. When we moved off a shared admin kubeconfig, I tested every team with kubectl auth can-i in the pipeline before rollout.

The strong answer explains scope, shows a reuse pattern, knows the immutability rule and ends with real practice.

---

## 11. Try This Today

You need about 20 minutes and a free local cluster with kind or minikube.

- **Create a cluster:** `kind create cluster`, then `kubectl create namespace payments` and `kubectl create namespace orders`.
- **Bind a ClusterRole:** `kubectl create rolebinding dev-view --clusterrole=view --group=devs -n payments`.
- **Test it:** run `kubectl auth can-i list pods -n payments --as=test --as-group=devs`, then the same for `orders`. Explain the two answers.
- **Try to change roleRef:** export the binding with `-o yaml`, change view to edit and apply it. Read the error, then fix it with `kubectl auth reconcile`.

---

## 12. Key Takeaways

- A RoleBinding grants one Role or ClusterRole to users, groups or service accounts.
- Permissions apply only in the binding's namespace, even when the roleRef is a ClusterRole.
- Subjects are plain strings from authentication; names are case sensitive.
- roleRef cannot change, and you can only grant permissions you already hold or may bind.
- `kubectl auth can-i --as` is the fastest way to prove a binding works.
- Next up is **ClusterRoleBindings**, which grant a ClusterRole across every namespace and over cluster level objects like nodes.
