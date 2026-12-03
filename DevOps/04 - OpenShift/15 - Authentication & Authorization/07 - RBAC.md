# RBAC

*OpenShift › Authentication & Authorization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-rbac

Rishi joined the platform team of a lending NBFC in Chennai in the middle of an audit. The company ran its loan origination app on OpenShift 4.17, with 64 developers across four teams. The auditors had one finding in red: 41 of those 64 people had `cluster-admin`. Nobody had planned it that way. Each time someone hit a *forbidden* error, a senior engineer had "just fixed it" with the biggest role available.

The finding became urgent two weeks later. A developer named Priya meant to scale a staging deployment down to zero and ran the command against `lending-prod` instead. The loan app was down for 22 minutes on a Monday morning, and around 1,800 loan applications failed halfway. Priya's command was legal, because `cluster-admin` allows everything everywhere. Rishi had 30 days to give every person exactly the access their job needed and nothing more. That is what RBAC is for.

![Map of this topic. A black header node, RBAC, points to a dashed box with six parts in two rows. Top row: what RBAC is, who can do what and where, in yellow. Four building blocks, subjects to bindings. Request checks, the API server decides. Bottom row: granting access, oc adm policy and groups, in yellow. Checking access, can-i and who-can. Interview questions, what they really ask, in grey.](../images/openshift-rbac/1796024483413-73564758.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What RBAC Is in OpenShift

> 💡 **In one line**
> 
> Role based access control (RBAC) is how OpenShift decides whether an authenticated user, group or service account may perform a verb such as get, create or delete on a resource such as pods, in a given project or across the whole cluster.

Logging in and being allowed to act are two separate steps. **Authentication** answers *who are you*, using an identity provider like HTPasswd, LDAP or OIDC. **Authorization** answers *what may you do*, and in OpenShift that is RBAC. OpenShift uses the standard Kubernetes RBAC API, `rbac.authorization.k8s.io/v1`, and adds friendly commands under `oc adm policy` plus a set of default roles.

Two rules shape everything else. RBAC is **deny by default**: if no rule grants an action, it is refused. RBAC is also **purely additive**: there are no deny rules, so you cannot take away a permission that another binding gives. If Priya has `view` from one binding and `cluster-admin` from another, Priya effectively has `cluster-admin`.

> Authentication gets you through the gate. RBAC decides which rooms you can walk into.

---

## 2. The Four Building Blocks

Every RBAC setup, from a lab to a bank, is built from the same four pieces.

| Building block | What it is | Example |
|---|---|---|
| Subject | Who is acting: a User, a Group or a ServiceAccount | User priya, Group lending-devs, ServiceAccount lending-prod/deployer |
| Rule | API groups plus resources plus verbs | apps, deployments, get list watch |
| Role or ClusterRole | A named list of rules; a Role lives in one project, a ClusterRole is cluster wide | ClusterRole edit, Role log-reader in lending-prod |
| RoleBinding or ClusterRoleBinding | Connects subjects to a role; a RoleBinding grants inside one project, a ClusterRoleBinding grants everywhere | RoleBinding giving lending-leads edit in lending-prod |

The verbs come straight from HTTP. A GET becomes `get`, `list` or `watch`. A POST is `create`, PUT is `update`, PATCH is `patch`, and DELETE is `delete` or `deletecollection`. Some actions live on subresources, so reading logs is `get` on `pods/log` and scaling is a change to `deployments/scale`.

Service accounts are subjects too. Inside RBAC their full name is `system:serviceaccount:<namespace>:<name>`, and every pod runs as one. A CI pipeline that deploys into a project needs a binding just like a person does.

---

## 3. How a Request Is Checked

Every `oc` command, console click and pipeline step is an HTTPS call to the API server. The API server runs the same steps for all of them.

![Authorization flow from top to bottom: a request, oc scale deploy loan-api. Authentication identifies user priya plus groups. The request becomes attributes, verb patch on deployments/scale, highlighted in yellow. Then the RBAC check looks at all matching bindings, highlighted in yellow. If any rule matches the request is allowed, shown in black. If nothing matches the result is 403 Forbidden, shown in grey.](../images/openshift-rbac/1796024484447-254044163.png)

*RBAC never asks whether an action is wise. It only asks whether some binding allows it.*

1. **Authenticate:** the token maps to a user and that user's groups, for example `priya` plus `lending-devs` and `system:authenticated`.
2. **Build attributes:** verb, API group, resource, subresource, namespace and object name.
3. **Collect bindings:** every RoleBinding in the target namespace and every ClusterRoleBinding in the cluster that names this user or one of the groups.
4. **Match rules:** if any rule in any bound role covers the attributes, the request is allowed. Otherwise it is refused.

When nothing matches, the error tells you exactly which attributes were checked. Here is what Priya would see after Rishi's cleanup; the names come from this story.

```plaintext
Error from server (Forbidden): deployments.apps "loan-api" is forbidden: User "priya" cannot patch resource "deployments/scale" in API group "apps" in the namespace "lending-prod"
```

Read it like a sentence: user, verb, resource, API group, namespace. Those five words are what a fix must grant, or deliberately refuse.

---

## 4. The Default Roles You Will Use Most

OpenShift ships many ClusterRoles. These are the ones meant for people, and they cover most needs without writing any YAML.

| ClusterRole | What it allows | Typical subject |
|---|---|---|
| cluster-admin | Everything, everywhere when bound cluster wide | A tiny platform group |
| cluster-reader | Read most objects across the cluster, but not Secrets | SREs, auditors, monitoring tools |
| admin | Manage a project, including its RoleBindings | Project owner or team lead |
| edit | Create and change most objects in a project, but not roles or bindings | Developers who deploy |
| view | Read most objects in a project, but not Secrets | QA, support, new joiners |
| basic-user | Read basic information about projects and users | Every authenticated user |
| self-provisioner | Create new projects | Bound to system:authenticated:oauth by default |

> **Note**
> 
> The default self-provisioner binding lets any logged in user create projects. Many companies turn that off and create projects through a request process. Red Hat documents removing the subjects of the self-provisioners ClusterRoleBinding and setting its rbac.authorization.kubernetes.io/autoupdate annotation to false so it is not restored.

---

## 5. Granting Access the OpenShift Way

Always grant to **groups**, not individuals. When someone joins or leaves, you change group membership once instead of hunting through dozens of bindings. With LDAP or OIDC, groups can come from the directory. With HTPasswd you create them yourself.

```bash
oc adm groups new lending-devs priya arjun kavya
oc adm groups add-users lending-devs neha
oc adm policy add-role-to-group view lending-devs -n lending-prod
oc adm policy add-role-to-group edit lending-leads -n lending-prod
oc adm policy add-cluster-role-to-group cluster-admin platform
```

```plaintext
group.user.openshift.io/lending-devs created
group.user.openshift.io/lending-devs added: "neha"
clusterrole.rbac.authorization.k8s.io/view added: "lending-devs"
clusterrole.rbac.authorization.k8s.io/edit added: "lending-leads"
clusterrole.rbac.authorization.k8s.io/cluster-admin added: "platform"
```

- **add-role-to-group ROLE GROUP -n NS:** creates or updates a RoleBinding in that project. The role is a ClusterRole unless you pass `--role-namespace`.
- **add-cluster-role-to-group ROLE GROUP:** creates a ClusterRoleBinding, so the grant applies in every project. Use it rarely.
- **remove-role-from-user and remove-cluster-role-from-user:** undo a grant. The group versions work the same way.

The same grant as YAML is what you keep in Git when a GitOps tool such as Argo CD manages your projects.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: lending-leads-edit
  namespace: lending-prod
subjects:
  - apiGroup: rbac.authorization.k8s.io
    kind: Group
    name: lending-leads
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: edit
```

*lending-leads-edit.yaml. A RoleBinding can point at a ClusterRole; the grant still only applies inside lending-prod.*

---

## 6. Checking Who Can Do What

Before and after every change, check the result instead of trusting it. OpenShift gives you questions from both directions.

```bash
oc auth can-i patch deployments/scale -n lending-prod --as=priya
oc auth can-i patch deployments/scale -n lending-prod --as=arjun --as-group=lending-leads
oc adm policy who-can delete deployments -n lending-prod
```

*`--as` impersonates a user, which needs the impersonate permission that cluster admins have. Impersonating a user does not add their groups automatically, so pass `--as-group` when a grant comes from a group.*

```plaintext
no
yes
resourceaccessreviewresponse.authorization.openshift.io/<unknown>

Namespace: lending-prod
Verb:      delete
Resource:  deployments.apps

Users:  rishi
        system:admin
        system:serviceaccount:openshift-gitops:openshift-gitops-argocd-application-controller

Groups: lending-leads
        platform
        system:cluster-admins
        system:masters
```

To see every binding in a project with its subjects, use the wide output. This is from the lending-prod project after the cleanup; a new project on your cluster will show only the system bindings and the admin of the project.

```bash
oc get rolebindings -n lending-prod -o wide
```

```plaintext
NAME                    ROLE                               AGE    USERS   GROUPS                                SERVICEACCOUNTS
admin                   ClusterRole/admin                  212d   rishi
edit                    ClusterRole/edit                   3m             lending-leads
system:deployers        ClusterRole/system:deployer        212d                                         lending-prod/deployer
system:image-builders   ClusterRole/system:image-builder   212d                                         lending-prod/builder
system:image-pullers    ClusterRole/system:image-puller    212d           system:serviceaccounts:lending-prod
view                    ClusterRole/view                   3m             lending-devs
```

For cluster wide grants, Rishi used a short script to list every subject bound to cluster-admin. It needs `jq`.

```bash
#!/usr/bin/env bash
set -euo pipefail

oc get clusterrolebindings -o json | jq -r '
  .items[]
  | select(.roleRef.name == "cluster-admin")
  | .metadata.name + ": " + ([.subjects[]? | .kind + "/" + .name] | join(", "))'
```

*who-is-cluster-admin.sh*

```plaintext
cluster-admin: Group/system:masters
cluster-admins: Group/system:cluster-admins, User/system:admin
cluster-admin-0: User/priya
cluster-admin-1: User/arjun
cluster-admin-2: User/kavya
```

The real list ran to 41 user lines. Bindings named `cluster-admin-0`, `cluster-admin-1` and so on are what `oc adm policy add-cluster-role-to-user` creates, one per grant.

---

## 7. Rishi's Cleanup, Step by Step

![Target access model, three columns from left to right, each a group pointing down to its binding. Group lending-devs with 38 developers gets a RoleBinding for view in lending-prod. Group lending-leads with 6 team leads gets a RoleBinding for edit in lending-prod, highlighted in yellow. Group platform with 3 SREs gets a ClusterRoleBinding for cluster-admin, shown in black.](../images/openshift-rbac/1796024485210-273909340.png)

*Production access after the cleanup. Staging projects gave developers edit, so day to day work did not slow down.*

1. **Inventory:** run the audit script and `oc get rolebindings -A -o wide`, and save both outputs for the auditors.
2. **Design groups:** lending-devs, lending-leads and platform, mapped to view, edit and cluster-admin in production.
3. **Grant new access first:** create the groups and RoleBindings, and give developers edit in their staging projects.
4. **Test as real people:** `oc auth can-i` with `--as` and `--as-group` for one person from each group.
5. **Remove the old grants:** `oc delete clusterrolebinding cluster-admin-0` and the other personal bindings, in batches of ten, watching for tickets.
6. **Keep it in Git:** all RoleBindings as YAML in the platform repo, applied by Argo CD, so changes need a pull request.

The audit was closed in 19 days. A month later Priya ran the same scale command against production by mistake. This time the API server refused it with the forbidden message from section 3, and nothing broke.

> 💡 **The habit that matters**
> 
> Grant new access, test it, then remove old access. Doing it the other way round turns a security project into an outage, and teams quietly go back to cluster-admin.

---

## 8. Common Myths

**✅ Pros**

- Reality: RBAC is additive, so you remove access by deleting bindings, never by adding a deny.
- Reality: view and cluster-reader deliberately skip Secrets, so read only roles do not leak passwords.
- Reality: a RoleBinding to a ClusterRole only grants inside that one project.
- Reality: groups make RBAC easier to run, even for a team of ten.

**❌ Cons**

- Myth: you can write a rule that denies one user a single action.
- Myth: giving someone view lets them read every Secret in the project.
- Myth: binding a ClusterRole always grants access across the cluster.
- Myth: groups are only worth it in very large companies.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Fixing every forbidden error with cluster-admin | Everyone can delete anything, as Priya proved | Read the error and grant that verb in that project |
| Binding roles to individual users | Leavers keep access and bindings pile up | Bind to groups and manage membership |
| Using add-cluster-role-to-user for a project need | The grant applies to every project | Use add-role-to-user with -n |
| Testing with --as but forgetting --as-group | can-i says no even though the group grant works | Pass the groups the user really has |
| Removing old access before testing new access | Teams are blocked and roll the change back | Grant, test, then remove |
| Forgetting service accounts | Pipelines fail after the cleanup | Bind CI service accounts explicitly |

---

## 10. Interview Questions on This Topic

RBAC comes up in nearly every OpenShift and Kubernetes interview, often as a scenario.

| Question | What a strong answer includes |
|---|---|
| Authentication vs authorization? | Identity provider proves who; RBAC decides what, deny by default |
| Role vs ClusterRole, RoleBinding vs ClusterRoleBinding? | Scope of the rules versus scope of the grant; RoleBinding to a ClusterRole |
| Can RBAC deny an action? | No, it is additive; remove the binding that grants it |
| How do you check a user's access? | oc auth can-i with --as and --as-group, oc adm policy who-can |
| Difference between view and edit? | view reads most objects without Secrets; edit changes objects but not roles or bindings |

#### A weak answer and a strong one

> RBAC gives roles to users so they can access the cluster. Admins get cluster-admin and developers get edit.

> RBAC is deny by default and additive. A rule is verbs on resources in API groups, roles group rules, and bindings attach roles to users, groups or service accounts, either in one project or cluster wide. I bind roles to groups, use RoleBindings to ClusterRoles like edit and view, and verify with oc auth can-i and who-can. At my last job I cut cluster-admin from 41 people to 3 by granting new access first, testing, and only then deleting the old bindings.

The strong answer explains the model, shows the commands used to verify it and ends with a real cleanup and its numbers.

---

## 11. Try This Today

Practise on OpenShift Local, which is free and gives you cluster-admin on your laptop.

- **Create users:** add three HTPasswd users as in the previous topic, then a group with `oc adm groups new`.
- **Make two projects:** `oc new-project demo-prod` and `oc new-project demo-stage`.
- **Grant:** view on demo-prod and edit on demo-stage to the group.
- **Verify:** run `oc auth can-i create deployments -n demo-prod --as=USER --as-group=GROUP` and the same for demo-stage, then `oc adm policy who-can delete pods -n demo-prod`.

---

## 12. Key Takeaways

- Authentication proves who you are; RBAC decides what you can do, and it is deny by default.
- Subjects, rules, roles and bindings are the four pieces of every RBAC setup.
- RBAC is additive, so you remove access by deleting the binding that grants it.
- Grant to groups with oc adm policy, and verify with oc auth can-i and oc adm policy who-can.
- Grant and test new access before removing old access.
- Next up is **Roles**, which shows how to write your own namespaced Role when edit is too much and view is too little.
