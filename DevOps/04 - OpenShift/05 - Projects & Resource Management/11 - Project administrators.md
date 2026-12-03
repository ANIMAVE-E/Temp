# Project administrators

*OpenShift › Projects & Resource Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-project-administrators

Vanya was an SRE at a payments company in Hyderabad. The OpenShift cluster had a project for each stage of the payment gateway: `payments-dev`, `payments-staging` and `payments-prod`. Over two years, whenever a developer got stuck on a permission error, someone fixed it the fast way: they made that developer an admin of the project. By November, 14 people were admins of `payments-staging` and 9 were admins of production.

On a Thursday evening a developer cleaning up old test projects ran `oc delete project payments-staging` instead of `payments-staging-old`. As an admin, the developer was allowed to. Thirty one Deployments, their Secrets and ConfigMaps disappeared, and the release planned for Friday slipped by a day while the team rebuilt staging from Git. Rebuilding took 3 hours, and two Secrets that had never been in Git took another 2.

A week later the internal audit team asked a simple question: who can change production? Vanya needed half a day just to answer it. The fix was not to remove project admins. It was to understand exactly what a **project administrator** is, and to hand that power to the right few people.

![Map of this topic. In the centre is Project administrators. Around it are six parts: what a project admin is, the admin role in one project. Granting and removing, with oc adm policy and groups. What admins can do, and what they cannot. Admins at work, Vanya's deleted project. Roles compared, admin, edit and view. And interview questions, what they really ask.](../images/openshift-project-administrators/1796027068119-447175563.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Project Administrator Is

> 💡 **In one line**
> 
> A project administrator is any user, group or service account bound to the admin ClusterRole through a RoleBinding inside one project, which gives full control over that project's resources and its access, but no power outside it.

OpenShift ships with a few default cluster roles, and `admin` is the strongest one meant for a single project. A ClusterRole is just a list of permissions. It becomes real only when a **RoleBinding** in a project connects it to a subject. So "Vanya is an admin of payments-prod" really means there is a RoleBinding in `payments-prod` whose `roleRef` is the admin ClusterRole and whose subjects include Vanya.

When someone runs `oc new-project`, the project request template creates a RoleBinding named `admin` that makes the requester a project admin automatically. That is why every developer who can create projects is already an admin of their own projects.

A project admin is not a cluster admin. The binding lives in one namespace, so the permissions stop at that namespace's edge.

---

## 2. Who Grants What

![Chain of delegation from top to bottom. A cluster admin, who controls the whole cluster, grants the admin role in one project to a project admin. The project admin then grants the edit role to developers and the view role to the support team.](../images/openshift-project-administrators/1796027069785-210082630.png)

*Power flows down. Each level can hand out only what it already has, and only inside its own scope.*

This chain is the whole point of the admin role. A cluster admin should not have to handle every request to add a developer to a project. The project admin can do that inside the project, and the cluster admin keeps control of the things that affect everyone.

---

## 3. Admin, Edit and View Compared

Most permission mistakes come from not knowing the difference between these three roles. This table covers what matters in daily work.

| Action in the project | view | edit | admin | cluster-admin |
|---|---|---|---|---|
| See pods, Deployments, Routes | Yes | Yes | Yes | Yes |
| Read Secrets | No | Yes | Yes | Yes |
| Create, scale and delete workloads | No | Yes | Yes | Yes |
| See and manage RoleBindings | No | No | Yes | Yes |
| Delete the project itself | No | No | Yes | Yes |
| Change ResourceQuotas and LimitRanges | No | No | No, read only | Yes |
| Grant SCCs, touch nodes or other projects | No | No | No | Yes |

Two rows surprise people. An **edit** user can read Secrets, so it is not a "safe" role for outsiders. And an **admin** can delete the whole project, which is exactly what happened in Vanya's staging incident.

---

## 4. What a Project Admin Can and Cannot Do

![Diagram of a project admin in payments-prod. On the left, what they can do: deploy, scale and manage secrets, and below that, grant admin, edit and view to others. On the right, what they cannot do: change quotas or limits, and below that, anything with SCCs, nodes or other projects.](../images/openshift-project-administrators/1796027070523-796792930.png)

*The admin role is broad inside the project and stops completely at its edge.*

- **Can:** create, change and delete almost every namespaced resource: Deployments, Services, Routes, BuildConfigs, ImageStreams, ConfigMaps, Secrets, PVCs.
- **Can:** add and remove RoleBindings, so they decide who else works in the project, and create local Roles with custom permissions.
- **Can:** delete the project, and with it everything inside.
- **Cannot:** change ResourceQuotas or LimitRanges. These are set by cluster admins, often through the project template, so a team cannot simply raise its own limits.
- **Cannot:** grant permissions they do not hold. Kubernetes RBAC blocks this escalation, so a project admin cannot make anyone a cluster admin.
- **Cannot:** assign SecurityContextConstraints, read nodes, or see other projects unless they have separate bindings there.

> **Note**
> 
> Managed offerings add their own layer. On OpenShift Dedicated and Red Hat OpenShift Service on AWS (ROSA), customers often get a dedicated-admin group that sits between project admin and full cluster admin. The project admin role itself works the same way.

---

## 5. Granting and Removing Project Admins

The everyday tool is `oc adm policy`. You need to be an admin of the project or a cluster admin to run these. The outputs below are from an OpenShift 4 cluster; your names will differ.

#### Make a user a project admin

```bash
oc adm policy add-role-to-user admin kabir.s -n payments-prod
```

```plaintext
clusterrole.rbac.authorization.k8s.io/admin added: "kabir.s"
```

#### Use a group instead of individual users

Groups make access reviews and staff changes much easier. A cluster admin creates the group once, and the project admin binds the group.

```bash
oc adm groups new payments-leads vanya.r kabir.s
oc adm policy add-role-to-group admin payments-leads -n payments-prod
```

```plaintext
group.user.openshift.io/payments-leads created
clusterrole.rbac.authorization.k8s.io/admin added: "payments-leads"
```

In Git, the same binding is plain RBAC YAML.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: payments-leads-admin
  namespace: payments-prod
subjects:
  - apiGroup: rbac.authorization.k8s.io
    kind: Group
    name: payments-leads
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: admin
```

*roleRef points to the built in admin ClusterRole. The RoleBinding's namespace limits it to payments-prod.*

#### Remove an admin

```bash
oc adm policy remove-role-from-user admin rahul.t -n payments-prod
```

```plaintext
clusterrole.rbac.authorization.k8s.io/admin removed: "rahul.t"
```

#### Check who has access

```bash
oc get rolebindings -n payments-prod -o wide
oc adm policy who-can delete deployments.apps -n payments-prod
```

*The first lists every binding with its role and subjects. The second answers the audit question directly for one action.*

```plaintext
NAME                   ROLE                      AGE    USERS     GROUPS           SERVICEACCOUNTS
admin                  ClusterRole/admin         412d   ritu.p
payments-leads-admin   ClusterRole/admin         2d                payments-leads
payments-devs-edit     ClusterRole/edit          2d                payments-devs
support-view           ClusterRole/view          2d                l2-support
```

Any user can also ask what they themselves are allowed to do with `oc auth can-i`. A project admin trying to raise their own quota sees this.

```bash
oc auth can-i delete project/payments-prod
oc auth can-i update resourcequotas -n payments-prod
```

```plaintext
yes
no
```

---

## 6. Vanya's Clean Up, Step by Step

Here is how Vanya fixed access across the payment projects in one afternoon, with no outage.

1. **List every admin:** run the audit script below and export the result for the audit team.
2. **Create groups:** `payments-leads` for the two tech leads, `payments-devs` for developers, `l2-support` for support.
3. **Bind by group:** admin for leads, edit for developers in dev and staging, view for developers and support in production.
4. **Remove individual admin bindings:** one `remove-role-from-user` per extra admin, after telling each person what changes.
5. **Keep it in Git:** RoleBindings live in the platform repo, so any change goes through a pull request with a reviewer.
6. **Plan for the bad day:** deploys to production go through the pipeline's service account, not a person's admin rights.

```bash
#!/usr/bin/env bash
set -euo pipefail

oc get rolebindings -A -o json \
  | jq -r '.items[]
      | select(.roleRef.kind == "ClusterRole" and .roleRef.name == "admin")
      | .metadata.namespace as $ns
      | .subjects[]?
      | [$ns, .kind, .name] | @tsv' \
  | sort | column -t
```

*Lists every subject bound to the admin ClusterRole in every project, one line each. It needs cluster wide read access to RoleBindings and jq on your machine.*

```plaintext
payments-dev      Group  payments-leads
payments-dev      User   ritu.p
payments-prod     Group  payments-leads
payments-staging  Group  payments-leads
```

After the clean up, production had one admin group with two people, developers had edit where they built and tested, and support could look but not touch. The next audit question took one command. Two months later a developer again tried to delete a staging project by mistake and got `Forbidden`, because edit cannot delete projects.

> 💡 **What changed**
> 
> Nobody lost the ability to do their real job. Vanya matched each role to what people actually did: leads manage access, developers change workloads, support reads. Fewer admins meant fewer ways for one typo to wipe out a project.

---

## 7. Common Myths

**✅ Pros**

- Reality: a project admin has no rights outside the project and cannot touch nodes or SCCs.
- Reality: admins can only read quotas and limits; cluster admins set them.
- Reality: edit is enough for almost all development work, including Secrets.
- Reality: RBAC prevents admins from granting permissions they do not have.

**❌ Cons**

- Myth: a project admin is basically a cluster admin for their team.
- Myth: a project admin can raise their own quota when they run out.
- Myth: developers need admin to deploy and debug apps.
- Myth: a project admin can make a teammate cluster admin.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Giving admin to fix any permission error | Too many people can delete the project | Find the missing permission and use edit or a small Role |
| Binding individual users everywhere | Leavers keep access, reviews take days | Bind groups and manage membership |
| Treating edit as harmless | Contractors can read production Secrets | Use view for people who only need to look |
| Changing bindings by hand only | Nobody knows who granted what or why | Keep RoleBindings in Git and review changes |
| Using personal admin rights for deploys | Deploys depend on one person's account | Deploy through a pipeline service account |
| Expecting admin to change quotas | Forbidden errors during a busy release | Ask a cluster admin, or adjust the project template |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a project admin in OpenShift? | admin ClusterRole bound by a RoleBinding in one project |
| Admin vs edit vs view? | RoleBindings and project delete only for admin; Secrets for edit and admin; view is read only without Secrets |
| Can a project admin raise their quota? | No, quotas and LimitRanges are read only for admin |
| How do you answer who can change prod? | oc get rolebindings, oc adm policy who-can, groups in Git |
| Why not make every developer admin? | Least privilege, accidental project deletion, audit |

#### A weak answer and a strong one

> A project admin is the person who owns the project and can do everything in it.

> A project admin is any subject bound to the admin ClusterRole by a RoleBinding in that project. They manage workloads, Secrets and RoleBindings and can delete the project, but they cannot change quotas, assign SCCs or act outside the namespace. I keep admin to a small group per project, give developers edit and support view, and keep bindings in Git. We moved to that after a staging project with 31 Deployments was deleted by one of 14 admins.

The strong answer explains how the role is attached, lists real limits, gives a sensible access model and backs it with an incident.

---

## 10. Try This Today

Use the free Red Hat Developer Sandbox for OpenShift, or OpenShift Local on your laptop. This takes about 15 minutes.

- **See your own role:** run `oc get rolebindings` in your project and find the admin binding the template created for you.
- **Ask the API:** try `oc auth can-i delete project/$(oc project -q)` and `oc auth can-i update resourcequotas`, and explain both answers.
- **List your powers:** run `oc auth can-i --list` and spot rolebindings in the output.
- **On OpenShift Local:** log in as kubeadmin, create a second user or group, grant view, then switch user and confirm Secrets are hidden.

---

## 11. Key Takeaways

- A project admin is a subject bound to the admin ClusterRole by a RoleBinding in one project.
- Admins manage workloads, Secrets and access, and can delete the project; they cannot change quotas, SCCs or anything outside it.
- Use oc adm policy add-role-to-user, add-role-to-group and remove-role-from-user to manage them.
- Bind groups, keep bindings in Git, and give most people edit or view instead of admin.
- oc get rolebindings and oc adm policy who-can answer the audit question quickly.
- Next up is **Project policies**, which shows how rules like self provisioning, network isolation and pod security are applied across projects.
