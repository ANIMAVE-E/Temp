# Roles

*OpenShift › Authentication & Authorization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-roles

Samar led the SRE team at a food delivery startup in Bengaluru. Every evening between 7 and 10, the `orders` project on their OpenShift 4.18 cluster handled about 9,000 orders an hour. A team of 14 L2 support engineers watched it during that rush. They needed to read logs, see events and restart a stuck deployment. The built in `view` role could not restart anything, so a year earlier someone had given the whole support group `edit` instead.

One Friday a support engineer chasing a payment error ran `oc get secret payment-gateway -o yaml`, decoded the API key and pasted it into a ticket to show the developers. The security team spotted it on Monday. Rotating the key took 40 minutes, and about 2,300 orders failed at checkout during the switch. Nobody had done anything they were not allowed to do. `edit` simply allows reading Secrets and running `oc exec` into any pod. Samar needed something between view and edit, written for exactly what L2 support does. That is a Role.

![Map of this topic. A black header node, Roles, points to a dashed box with six parts in two rows. Top row: what a Role is, rules for one project, in yellow. Anatomy of a rule, API groups, resources and verbs. Writing your own, Samar's support role. Bottom row: binding and testing, rolebinding and can-i, in yellow. Escalation guard, no more than you hold. Interview questions, what they really ask, in grey.](../images/openshift-roles/1796024684546-374377457.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Role Is

> 💡 **In one line**
> 
> A Role is a namespaced RBAC object that lists exactly which verbs a subject may use on which resources inside one project, and it grants nothing until a RoleBinding in the same project attaches it to a user, group or service account.

In the previous topic you used the built in ClusterRoles `view`, `edit` and `admin`. They fit most people. When they do not, you write your own. A **Role** is the smallest unit you can write: it lives inside one namespace and can only describe resources in that namespace.

Because a Role belongs to a project, a project admin can create it without asking the platform team. That makes Roles the right tool for team specific needs like "support can restart these three deployments" or "the backup job can read PVCs". When the same rules are needed in many projects, or rules touch cluster wide things like nodes, you reach for a ClusterRole instead.

> Built in roles are ready made clothes. A Role is tailoring for one project.

---

## 2. Anatomy of a Role

Here is the smallest useful Role: read pods and their logs in the orders project.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pod-log-reader
  namespace: orders
rules:
  - apiGroups: [""]
    resources: ["pods", "pods/log"]
    verbs: ["get", "list", "watch"]
```

*pod-log-reader.yaml*

- **apiVersion and kind:** always `rbac.authorization.k8s.io/v1` and `Role`.
- **metadata.namespace:** the one project this Role belongs to and can describe.
- **apiGroups:** which API group the resources belong to. The empty string `""` is the core group with pods, services, configmaps and secrets. Deployments are in `apps`, routes in `route.openshift.io`.
- **resources:** plural resource names, plus subresources like `pods/log`, `pods/exec` and `deployments/scale`.
- **verbs:** what may be done. A rule matches only when group, resource and verb all match.
- **resourceNames:** optional. Limits the rule to named objects, such as three specific deployments.

The same Role can be created in one line, which is handy for quick tests.

```bash
oc create role pod-log-reader --verb=get,list,watch --resource=pods,pods/log -n orders
```

```plaintext
role.rbac.authorization.k8s.io/pod-log-reader created
```

#### The verbs you will use

| Verb | What it allows | oc command that needs it |
|---|---|---|
| get | Read one object | oc get pod orders-api-7d9f8-x2k4p, oc logs |
| list | Read all objects of a type | oc get pods |
| watch | Stream changes | oc get pods -w |
| create | Make new objects | oc create, oc apply for a new object, oc exec on pods/exec |
| update and patch | Change existing objects | oc apply, oc rollout restart, oc scale |
| delete and deletecollection | Remove one or many objects | oc delete pod, oc delete pods --all |

> **Note**
> 
> Subresources are separate. Being allowed to get pods does not let you read their logs, which needs get on pods/log, and it certainly does not let you exec into them, which needs create on pods/exec.

---

## 3. Finding the Right Resource and API Group

The most common Role bug is a wrong API group. Instead of guessing, ask the cluster. On an OpenShift 4.18 cluster the output looks like this; newer versions may list extra types.

```bash
oc api-resources --api-group=apps
```

```plaintext
NAME                  SHORTNAMES   APIVERSION   NAMESPACED   KIND
controllerrevisions                apps/v1      true         ControllerRevision
daemonsets            ds           apps/v1      true         DaemonSet
deployments           deploy       apps/v1      true         Deployment
replicasets           rs           apps/v1      true         ReplicaSet
statefulsets          sts          apps/v1      true         StatefulSet
```

Look at the NAMESPACED column. A Role can only describe resources where it says `true`. Nodes, namespaces and PersistentVolumes say `false`, so no Role can grant access to them. You can also learn from a real forbidden error, because it names the exact verb, resource and group the request needed.

---

## 4. Writing Samar's l2-support Role

Samar sat with two support engineers for an hour and wrote down every command they ran during a rush. The list was short: look at pods, logs, events, services and routes; restart or scale three deployments. Nothing else.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: l2-support
  namespace: orders
rules:
  - apiGroups: [""]
    resources:
      - pods
      - pods/log
      - events
      - services
      - endpoints
      - configmaps
    verbs: ["get", "list", "watch"]
  - apiGroups: ["apps"]
    resources: ["deployments", "replicasets"]
    verbs: ["get", "list", "watch"]
  - apiGroups: ["apps"]
    resources: ["deployments"]
    resourceNames: ["orders-api", "orders-worker", "orders-notifier"]
    verbs: ["patch"]
  - apiGroups: ["apps"]
    resources: ["deployments/scale"]
    resourceNames: ["orders-api", "orders-worker", "orders-notifier"]
    verbs: ["get", "patch", "update"]
  - apiGroups: ["route.openshift.io"]
    resources: ["routes"]
    verbs: ["get", "list", "watch"]
```

*l2-support-role.yaml. Five rules, each as narrow as the job allows.*

- **Rule 1:** read pods, logs, events, services, endpoints and configmaps. Secrets are deliberately missing.
- **Rule 2:** read deployments and replicasets so `oc get deploy` and `oc rollout status` work.
- **Rule 3:** patch only the three named deployments. `oc rollout restart` works by patching an annotation onto the deployment.
- **Rule 4:** change the scale subresource of the same three deployments, which is what `oc scale` uses.
- **Rule 5:** read routes, an OpenShift resource in the `route.openshift.io` group.

![The l2-support Role in namespace orders, shown in black on the left, branches into three groups of rules on the right, from top to bottom. Read access to pods, logs, events and routes. Restart and scale on three named deployments, highlighted in yellow. And in grey, what is left out: secrets, pods/exec and delete.](../images/openshift-roles/1796024685790-634330334.png)

*What the Role allows and, just as important, what it leaves out.*

One limit of `resourceNames` is worth knowing. It cannot restrict `create`, because the object name is not known when the check runs, and a plain list request is not filtered by it. Use names for get, patch, update and delete on things that already exist.

---

## 5. Binding and Testing the Role

A Role does nothing until it is bound. The binding must sit in the same namespace, and its `roleRef.kind` must say `Role`.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: l2-support
  namespace: orders
subjects:
  - apiGroup: rbac.authorization.k8s.io
    kind: Group
    name: l2-support-team
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: l2-support
```

*l2-support-binding.yaml. roleRef cannot be changed after creation; to point at a different role, delete and recreate the binding.*

The quick command version does the same thing. Note the `--role` flag for a namespaced Role, not `--clusterrole`.

```bash
oc apply -f l2-support-role.yaml -f l2-support-binding.yaml
oc auth can-i get secrets -n orders --as=meera --as-group=l2-support-team
oc auth can-i create pods/exec -n orders --as=meera --as-group=l2-support-team
oc auth can-i patch deployments/scale -n orders --as=meera --as-group=l2-support-team
```

*The one line binding is `oc create rolebinding l2-support --role=l2-support --group=l2-support-team -n orders`. With oc adm policy you must add `--role-namespace=orders`, or it looks for a ClusterRole.*

```plaintext
role.rbac.authorization.k8s.io/l2-support created
rolebinding.rbac.authorization.k8s.io/l2-support created
no
no
yes
```

For the full picture, list everything the group can do in the project and filter the lines you care about.

```bash
oc auth can-i --list -n orders --as=meera --as-group=l2-support-team | grep -E 'pods|deployments|secrets'
```

```plaintext
pods/log                  []                  []                                            [get list watch]
pods                      []                  []                                            [get list watch]
deployments.apps/scale    []                  [orders-api orders-worker orders-notifier]   [get patch update]
deployments.apps          []                  [orders-api orders-worker orders-notifier]   [patch]
deployments.apps          []                  []                                            [get list watch]
```

Secrets do not appear, which is the whole point. The exact spacing and order on your cluster will differ.

---

## 6. The Escalation Guard

Roles would be dangerous if anyone who can create one could grant themselves anything. Kubernetes RBAC, and therefore OpenShift, blocks that. You can only create or update a Role with permissions you already hold in that namespace, unless you have the special `escalate` verb on roles. You can only bind a role whose permissions you hold, unless you have the `bind` verb.

![Escalation check in two rows. Top row, left to right: Kiran, a team lead who may manage Roles but not read Secrets, applies a Role that includes get on secrets. The API server checks whether Kiran already holds that permission, highlighted in yellow. It is not held, and Kiran has no escalate verb. Bottom row: the request is refused with 403 Forbidden, in grey. The fix is to ask an admin who holds the rights, shown in black.](../images/openshift-roles/1796024686886-675275244.png)

*Nobody can hand out more access than they have.*

Samar's first draft accidentally copied a rule with secrets in it. Samar was admin in orders, so that would have worked. Kiran, a team lead in payments, held a custom role that may create Roles and RoleBindings there but not read Secrets. When Kiran applied the same file in payments, the API server refused it.

```plaintext
Error from server (Forbidden): error when creating "l2-support-role.yaml": roles.rbac.authorization.k8s.io "l2-support" is forbidden: user "kiran" (groups=["payments-leads" "system:authenticated:oauth" "system:authenticated"]) is attempting to grant RBAC permissions not currently held:
{APIGroups:[""], Resources:["secrets"], Verbs:["get"]}
```

This guard is why project admins can safely write Roles. The `edit` role cannot create Roles or RoleBindings at all; `admin` can, but only within the limits of what admin itself allows.

---

## 7. Samar's Fix, Step by Step

1. **Watch real work:** list every command the support team runs during a rush, from shell history and the audit log.
2. **Map to rules:** turn each command into group, resource and verb, using forbidden errors and `oc api-resources`.
3. **Write the Role:** the five rules above, with resourceNames on anything that changes state.
4. **Bind to a group:** a RoleBinding for `l2-support-team` in orders, kept next to the Role in Git.
5. **Test as a person:** `oc auth can-i` with `--as` and `--as-group` for secrets, exec, logs and scale.
6. **Remove edit:** delete the old edit binding for the support group, then rotate any Secret they could have read.

The next Friday rush had a stuck worker at 8:40 PM. The on call support engineer ran `oc rollout restart deployment/orders-worker`, watched it with `oc rollout status` and was done in three minutes. When the same engineer tried to open the payment secret out of habit, the answer was *forbidden*. No ticket held a key again.

> 💡 **Least privilege in practice**
> 
> Start from the commands people actually run, not from the role that makes errors go away. A Role with five precise rules is easier to review in a pull request than edit, and it says clearly what the team is trusted with.

---

## 8. Common Myths

**✅ Pros**

- Reality: a Role is namespaced and can never grant access outside its own project.
- Reality: get on pods does not include logs or exec, which are separate subresources.
- Reality: you can only put permissions you already hold into a Role.
- Reality: a short custom Role is often safer and clearer than a built in one.

**❌ Cons**

- Myth: a Role can give someone access to nodes or other projects.
- Myth: anyone who can read pods can also read their logs and open a shell.
- Myth: a project admin can write a Role that makes anyone a cluster admin.
- Myth: custom Roles are always harder to maintain than view or edit.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting deployments in the core group "" | The rule never matches and users get forbidden | Use apiGroups apps, check with oc api-resources |
| Using a wildcard "*" in verbs or resources | The Role grants far more than intended, including future types | List exact verbs and resources |
| Binding with --clusterrole to a local Role name | The binding points at a missing ClusterRole and grants nothing | Use --role, or --role-namespace with oc adm policy |
| RoleBinding in a different namespace than the Role | The binding cannot reference the Role | Keep the Role and RoleBinding in the same project |
| Using resourceNames with create | Creation is never limited by name | Use names only on objects that already exist |
| Granting edit for log access | Secrets and exec come along for free | Write a Role with pods/log get |

---

## 10. Interview Questions on This Topic

Interviewers like Role questions because the details show real hands on work.

| Question | What a strong answer includes |
|---|---|
| What is a Role and how is it different from a ClusterRole? | Namespaced rules for one project versus cluster scoped rules; both need a binding |
| Write a Role that lets a user read pod logs | apiGroups "", resources pods and pods/log, verbs get list watch |
| How do you let someone restart only one deployment? | patch on deployments in apps with resourceNames |
| Can a user create a Role with secrets access if they lack it? | No, escalation prevention, unless they hold the escalate verb |
| How do you test a new Role? | oc auth can-i with --as and --as-group, and can-i --list |

#### A weak answer and a strong one

> A Role gives permissions to users in a namespace. I would give the support team the edit role so they can fix things.

> A Role is a namespaced list of rules, each made of API groups, resources and verbs, and it only works through a RoleBinding in the same project. For a support team I wrote a Role with get, list and watch on pods, pods/log and events, plus patch on three named deployments for rollout restart, and no secrets or pods/exec. I tested it with oc auth can-i using --as and --as-group, and then removed their old edit binding.

The strong answer shows the exact rule shape, uses resourceNames correctly and proves the candidate tested before removing old access.

---

## 11. Try This Today

Use OpenShift Local for free, or the Developer Sandbox for Red Hat OpenShift, where you are admin of your own projects and can create Roles.

- **Deploy something:** `oc new-app --name=hello --image=registry.access.redhat.com/ubi9/httpd-24` in your project.
- **Write a Role:** allow get, list and watch on pods and pods/log, plus patch on the deployment named hello only.
- **Bind it:** to a service account with `oc create sa tester` and `oc create rolebinding` using `--serviceaccount=PROJECT:tester`.
- **Test it:** `oc auth can-i patch deployment/hello --as=system:serviceaccount:PROJECT:tester`, then the same for get secrets, and compare the answers.

---

## 12. Key Takeaways

- A Role is a namespaced list of rules and grants nothing without a RoleBinding in the same project.
- Every rule is API groups plus resources plus verbs, with optional resourceNames.
- Subresources such as pods/log, pods/exec and deployments/scale need their own rules.
- Check groups and resource names with oc api-resources and test with oc auth can-i.
- Escalation prevention stops anyone from writing a Role with permissions they do not hold.
- Next up is **ClusterRoles**, which covers rules that live outside any single project and how one set of rules can be reused across many projects.
