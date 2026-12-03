# Roles

*Kubernetes › Security*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-roles

Kartik ran the platform team at an edtech company in Hyderabad. Three product squads and a QA team of 12 shared one Kubernetes cluster with separate namespaces for `dev`, `qa` and `staging`. To keep things simple in the early days, everyone had been handed the same admin kubeconfig. It worked fine for a year.

Then on a Thursday evening a QA engineer ran a cleanup script to delete old test Deployments. The terminal was pointing at the `staging` context instead of `qa`. In four seconds, 23 Deployments that 60 developers depended on were gone. Rebuilding them from Git and fixing the half applied config took three hours, and the next morning the CTO asked Kartik a direct question: why could a QA script delete anything in staging at all?

The answer Kartik gave was that nobody had written down what the QA team actually needed. That list turned into a Kubernetes **Role**, and writing it correctly took more care than expected.

![Map of this topic. A black header node reads Roles and points to six parts. What a Role is, a namespaced rule set. Rule anatomy, groups, resources and verbs. Verbs and kubectl, what each command needs. How it is checked, additive with no deny. Kartik's QA Role, covering logs, exec and restart. And interview questions, what they really ask.](../images/kubernetes-roles/1796029053645-277814058.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Role Actually Is

> 💡 **In one line**
> 
> A Role is a namespaced RBAC object that lists what actions (verbs) are allowed on which resources in one namespace, and it grants nothing until a RoleBinding connects it to a user, group or ServiceAccount.

A Role belongs to the API group `rbac.authorization.k8s.io/v1` and always has a `metadata.namespace`. Its permissions only apply inside that namespace. A Role called `qa-tester` in `qa` gives nothing in `staging`, even if a Role with the same name and rules exists there.

Three properties shape how you write Roles:

- **Allow only:** Roles contain allow rules. There is no deny rule in Kubernetes RBAC. Anything not allowed is refused.
- **Additive:** if a user is bound to three Roles, the permissions add up. You cannot use one Role to take away what another grants.
- **Inert until bound:** a Role by itself does nothing. The RoleBinding, covered two topics from now, attaches it to subjects.

---

## 2. The Anatomy of a Rule

A Role has a list called `rules`. Each rule says: for these API groups, on these resources, these verbs are allowed. All the fields in one rule must match a request for that rule to apply.

![Structure of a Role. A black node reads Role, qa-tester in namespace qa. It points to one rule where every field must match. That rule has three highlighted fields side by side: apiGroups, core or apps. Resources, pods and pods/log. Verbs, get, list and patch. Below them is an optional grey field, resourceNames, which narrows the rule to specific object names.](../images/kubernetes-roles/1796029054323-262249812.png)

*A rule is a match on group, resource and verb, with an optional list of names.*

- **apiGroups:** the group the resource lives in. The core group, which holds Pods, Services, ConfigMaps and Secrets, is written as an empty string `""`.
- **resources:** plural lowercase names such as `pods` or `deployments`, and subresources such as `pods/log` or `pods/exec`.
- **verbs:** the actions: `get`, `list`, `watch`, `create`, `update`, `patch`, `delete` and `deletecollection`.
- **resourceNames:** optional. Limits the rule to named objects. It cannot limit `create`, because the name is not known yet, and for `list` and `watch` it only matches requests that select that one name.

You do not need to memorise groups. Ask the cluster:

```bash
kubectl api-resources --namespaced=true -o wide | grep -E '^(NAME|pods|deployments|jobs|ingresses|configmaps) '
```

*Lists namespaced resources with their API version and the verbs each one supports.*

On a Kubernetes 1.31 cluster the output looks like this, trimmed to the interesting columns:

```plaintext
NAME          SHORTNAMES   APIVERSION             NAMESPACED   KIND
configmaps    cm           v1                     true         ConfigMap
pods          po           v1                     true         Pod
deployments   deploy       apps/v1                true         Deployment
jobs                       batch/v1               true         Job
ingresses     ing          networking.k8s.io/v1   true         Ingress
```

The part before the slash in `APIVERSION` is the group. Plain `v1` means the core group, so it becomes `""` in a rule.

---

## 3. Verbs and the kubectl Commands Behind Them

Teams usually describe access in kubectl terms: "QA should be able to see logs and restart the app." Your job is to translate that into verbs and resources. This table is the one Kartik kept open while writing the Role.

| kubectl command | API group | Resource | Verbs needed |
|---|---|---|---|
| kubectl get pods | "" (core) | pods | list (get for a single Pod) |
| kubectl get pods -w | "" (core) | pods | list, watch |
| kubectl logs | "" (core) | pods/log | get |
| kubectl exec | "" (core) | pods/exec | create (older WebSocket clients also check get) |
| kubectl port-forward | "" (core) | pods/portforward | create |
| kubectl delete pod | "" (core) | pods | delete |
| kubectl rollout restart deployment | apps | deployments | get, patch |
| kubectl apply -f job.yaml | batch | jobs | get, create, patch |

> **Note**
> 
> Subresources are separate in RBAC. Permission on `pods` does not include `pods/log` or `pods/exec`. This catches almost everyone writing a first Role, including Kartik.

---

## 4. Writing Kartik's QA Role

After talking to the QA lead, the list was short. QA needed to see Pods, read logs, exec into a container to check config, delete stuck Pods, restart Deployments, and flip feature flags in one ConfigMap. Nothing in any other namespace.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: qa-tester
  namespace: qa
rules:
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get", "list", "watch", "delete"]
  - apiGroups: [""]
    resources: ["pods/log"]
    verbs: ["get"]
  - apiGroups: [""]
    resources: ["pods/exec"]
    verbs: ["get", "create"]
  - apiGroups: ["apps"]
    resources: ["deployments"]
    verbs: ["get", "list", "watch", "patch"]
  - apiGroups: [""]
    resources: ["configmaps"]
    resourceNames: ["qa-feature-flags"]
    verbs: ["get", "update", "patch"]
```

*role-qa-tester.yaml: five rules, each one tied to a real task.*

- **Rule 1:** see and delete Pods. No `create`, so QA cannot start random Pods.
- **Rules 2 and 3:** logs and exec, the two subresources that plain `pods` access does not cover.
- **Rule 4:** `patch` on Deployments in the `apps` group is what `kubectl rollout restart` uses. No `delete`, so the cleanup script accident cannot repeat.
- **Rule 5:** update one ConfigMap by name, and no other ConfigMap.

For quick Roles you can also generate YAML with kubectl and save it to Git, instead of typing it:

```bash
kubectl create role qa-tester -n qa --verb=get,list,watch --resource=pods,pods/log --dry-run=client -o yaml
```

*--dry-run=client prints the object without creating it.*

```plaintext
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: qa-tester
  namespace: qa
rules:
- apiGroups:
  - ""
  resources:
  - pods
  - pods/log
  verbs:
  - get
  - list
  - watch
```

---

## 5. How the API Server Evaluates a Role

Every request that reaches the API server is first authenticated, so the server knows the username and groups. Then the RBAC authorizer looks for every RoleBinding and ClusterRoleBinding that names that user or one of their groups, and checks the rules of the Roles they point to.

![How a request is authorized. Top row: a request to patch a deployment in qa, then authentication where the user and groups are known, then a highlighted step that finds all bindings for that user and groups. Below, highlighted, the server checks every rule for group, resource and verb. Two outcomes sit side by side: any rule matches and the request is allowed, shown in black, or nothing matches and the result is 403 Forbidden, shown in grey.](../images/kubernetes-roles/1796029054985-670176945.png)

*One matching rule anywhere is enough. No match anywhere means 403.*

Because the check is a simple search for any match, changes to a Role apply straight away. There is no restart and no activation step. The next request already uses the new rules.

> 💡 **Why there is no deny**
> 
> RBAC is built so you can reason about it by reading allow rules alone. If you need to take something away, you remove the binding or narrow the Role. To block things across the whole cluster regardless of RBAC, teams use admission policies instead.

---

## 6. Testing and Changing a Role

Kartik bound the Role to the `qa-team` group from the company's OIDC login and tested it with impersonation before telling anyone. Bindings get their own topic; this one line is enough for testing.

```bash
kubectl apply -f role-qa-tester.yaml
kubectl create rolebinding qa-team-tester -n qa --role=qa-tester --group=qa-team
kubectl auth can-i get pods/log -n qa --as=ravi.qa --as-group=qa-team
kubectl auth can-i delete deployments -n qa --as=ravi.qa --as-group=qa-team
kubectl auth can-i list pods -n staging --as=ravi.qa --as-group=qa-team
```

```plaintext
role.rbac.authorization.k8s.io/qa-tester created
rolebinding.rbac.authorization.k8s.io/qa-team-tester created
yes
no
no
```

Before Rule 2 existed, the first test run from a QA laptop failed with this message. Read it carefully: it names the exact verb, resource and group to add.

```plaintext
Error from server (Forbidden): pods "checkout-7c9d8f6b5-2xkqp" is forbidden: User "ravi.qa" cannot get resource "pods/log" in API group "" in the namespace "qa"
```

To see everything a subject can do in a namespace, use `--list`:

```bash
kubectl auth can-i --list -n qa --as=ravi.qa --as-group=qa-team
```

```plaintext
Resources                                       Non-Resource URLs   Resource Names       Verbs
pods/exec                                       []                  []                   [get create]
pods                                            []                  []                   [get list watch delete]
pods/log                                        []                  []                   [get]
configmaps                                      []                  [qa-feature-flags]   [get update patch]
deployments.apps                                []                  []                   [get list watch patch]
selfsubjectaccessreviews.authorization.k8s.io   []                  []                   [create]
selfsubjectrulesreviews.authorization.k8s.io    []                  []                   [create]
...
```

*Trimmed. The self review entries come from default roles every logged in user has.*

One safety feature is worth knowing: Kubernetes blocks **privilege escalation**. You can only create or edit a Role that grants permissions you already hold, unless you have the special `escalate` verb on roles. A QA engineer with edit access to Roles still cannot write themselves cluster admin.

---

## 7. Kartik's Cluster, Fixed Properly

Here is the full rollout Kartik did over one week, with no downtime for anyone.

1. **List real tasks:** ask each team what kubectl commands they run, and turn each into a group, resource and verb using the table in section 3.
2. **Write one Role per job:** `qa-tester` in `qa`, a read only Role in `staging`, and a developer Role in `dev`.
3. **Keep Roles in Git:** all RBAC YAML lives in a repository and is applied by the pipeline, so every change is reviewed.
4. **Bind to groups, not people:** bind to OIDC groups like `qa-team`, so joiners and leavers are handled in the identity provider.
5. **Test with impersonation:** run `kubectl auth can-i` for every allowed and every forbidden action before the switch.
6. **Retire the shared admin kubeconfig:** rotate its credentials so the old file stops working.

Two months later the same QA engineer ran another cleanup script against the wrong context. This time the terminal printed a Forbidden error and nothing in staging changed. The incident report was one line long.

---

## 8. Common Myths

**✅ Pros**

- Reality: Roles only allow; anything not allowed is refused by default.
- Reality: access to pods does not include pods/log or pods/exec.
- Reality: a Role grants nothing until a binding connects it to a subject.
- Reality: Role changes apply on the next request with no restart.

**❌ Cons**

- Myth: you can write a deny rule to block one action.
- Myth: get on pods lets you read logs and exec into containers.
- Myth: creating a Role gives the team access straight away.
- Myth: users must log out and back in after a Role changes.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing apiGroups: ["core"] | The rule matches nothing because core is "" | Use an empty string for core resources |
| Putting deployments in the core group | Rule silently never matches | Deployments live in apps; check kubectl api-resources |
| Using "*" for resources or verbs | Grants future resources and verbs too | List each resource and verb on purpose |
| Forgetting subresources | kubectl logs and exec fail with Forbidden | Add pods/log and pods/exec explicitly |
| Using resourceNames with create | The rule never allows creation | Give create without names, or restrict in another way |
| Expecting a Role to work in other namespaces | Same Role is needed in each namespace | Use a ClusterRole with RoleBindings for reuse |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a Role? | Namespaced set of allow rules: apiGroups, resources, verbs, optional resourceNames |
| Role versus ClusterRole? | Role lives in one namespace; ClusterRole is cluster wide and can also be reused per namespace |
| Can RBAC deny? | No, it is additive allow only; remove bindings or use admission policies |
| Why does kubectl logs fail with get on pods? | Logs are the pods/log subresource and need their own rule |
| How do you check a user's access? | kubectl auth can-i with --as and --as-group, and --list |

#### A weak answer and a strong one

> A Role gives permissions to users in Kubernetes. You say which things they can do.

> A Role is a namespaced RBAC object with allow only rules. Each rule names API groups, resources including subresources like pods/log, and verbs, and can be narrowed with resourceNames. It does nothing until a RoleBinding attaches it. I map each kubectl task to verbs, test with kubectl auth can-i --as, and keep Roles in Git. In my last team this stopped a QA script from deleting staging Deployments.

The strong answer shows you know the fields, the subresource trap and how to test, which is what interviewers probe next.

---

## 11. Try This Today

A free kind or minikube cluster is enough. About 25 minutes.

- **Set up:** `kind create cluster`, `kubectl create namespace qa`, and `kubectl create deployment web -n qa --image=nginx:1.27`.
- **Write the Role:** apply the `qa-tester` Role from section 4 and the RoleBinding from section 6.
- **Test as QA:** run `kubectl get pods -n qa --as=test --as-group=qa-team`, then `kubectl logs` and `kubectl rollout restart deployment/web` with the same flags.
- **Break it:** remove the `pods/log` rule, apply again, and read the Forbidden message for logs.
- **Check the edges:** confirm `kubectl auth can-i delete deployments -n qa` says no for the group.

---

## 12. Key Takeaways

- A Role is a namespaced list of allow rules and grants nothing until it is bound.
- Each rule matches on apiGroups, resources and verbs, with optional resourceNames; core is the empty string.
- Subresources like pods/log, pods/exec and pods/portforward need their own rules.
- RBAC is additive with no deny, and Role changes apply on the next request.
- Translate real kubectl tasks into verbs, keep Roles in Git and test with kubectl auth can-i.
- Next up is **ClusterRoles**, which covers rules for cluster wide resources like nodes and namespaces, and how one ClusterRole can be reused across many namespaces.
