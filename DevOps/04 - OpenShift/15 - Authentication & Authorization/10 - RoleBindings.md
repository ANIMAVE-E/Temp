# RoleBindings

*OpenShift › Authentication & Authorization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-rolebindings

Kian was the only DevOps engineer at an edtech company in Hyderabad. Results day for a state level mock exam was the next morning, and about 3 lakh students would log in at 10 AM. At 9:15 PM the OpenShift Pipelines run that deployed the new `exam-results` service failed with one line: *deployments.apps is forbidden: User "system:serviceaccount:cicd:pipeline" cannot create resource "deployments" in API group "apps" in the namespace "exam-results"*.

The namespace was new, created that afternoon. A senior developer suggested the fix that had worked before: a ClusterRoleBinding that made the pipeline service account `cluster-admin`. Kian then found that such a binding already existed from an old incident, named `pipeline-cluster-admin`, but it still pointed at the service account name used before the pipeline moved to the `cicd` namespace. Fixing that name would make the deploy pass, and would also let one wrong pipeline step delete all 14 namespaces. Kian wanted the deploy to work in 20 minutes and the pipeline to hold only the access it needed. The answer was a RoleBinding in each namespace the pipeline deploys to.

![Map of this topic. A black header node, RoleBindings, points to a dashed box with six parts in two rows. Top row: what a RoleBinding is, who gets which role and where, in yellow. Anatomy, subjects and roleRef. Creating them, oc adm policy and YAML. Bottom row: across projects, CI and image pulls, in yellow. How a request is checked, allowed or 403. Interview questions, what they really ask, in grey.](../images/openshift-rolebindings/1796024237632-791785131.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a RoleBinding Is

> 💡 **In one line**
> 
> A RoleBinding is a namespaced RBAC object that gives one or more subjects, meaning users, groups or service accounts, the permissions of a single Role or ClusterRole, but only inside the namespace where the RoleBinding lives.

Roles and ClusterRoles only describe permissions. A RoleBinding is what actually hands them to someone. Think of the role as a job description and the binding as the appointment letter that says who holds that job and in which office.

The namespace of the RoleBinding is the boundary. Even when it points at a big ClusterRole like `admin`, the subject gets that power in this one project and nowhere else. That property makes RoleBindings the everyday tool for project access in OpenShift.

> Role says what. RoleBinding says who, and its namespace says where.

---

## 2. Anatomy of a RoleBinding

Every RoleBinding has two important parts: `subjects`, a list of who receives access, and `roleRef`, the one role being granted.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: deploy-from-cicd
  namespace: exam-results
subjects:
  - kind: ServiceAccount
    name: pipeline
    namespace: cicd
  - kind: Group
    apiGroup: rbac.authorization.k8s.io
    name: exam-devs
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: edit
```

*deploy-from-cicd.yaml: the pipeline service account from the cicd namespace and the exam-devs group both get edit inside exam-results.*

![A dashed box holds three possible subjects side by side: a User named kian.m, a Group named exam-devs, and a ServiceAccount cicd:pipeline. The box points to a black RoleBinding node in the namespace exam-results. That points to the roleRef, a Role or a ClusterRole, in yellow. That points to the final yellow node: permissions only inside exam-results.](../images/openshift-rolebindings/1796024238321-781734032.png)

*Many subjects, one role, one namespace.*

- **subjects:** can mix kinds. `User` and `Group` need `apiGroup: rbac.authorization.k8s.io`. A `ServiceAccount` needs its own namespace, which can differ from the binding's namespace.
- **roleRef.kind:** either `Role`, which must exist in the same namespace, or `ClusterRole`, which is reused across projects.
- **roleRef is immutable:** once created you cannot change which role a binding points at. You delete it and create a new one.
- **Names:** user and group names are case sensitive and must match exactly what the identity provider sends.

Binding a namespace local Role looks the same, only the `kind` changes. Here a support engineer gets a custom Role that can only delete pods, so they can restart a stuck pod without touching Deployments.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: support-restart-pods
  namespace: exam-results
subjects:
  - kind: User
    apiGroup: rbac.authorization.k8s.io
    name: priya.support
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: pod-restarter
```

*support-restart-pods.yaml: binds a Role named pod-restarter that must already exist in exam-results.*

---

## 3. Creating RoleBindings With oc

Most engineers rarely write RoleBinding YAML by hand. OpenShift's `oc adm policy` and `oc policy` commands create or update bindings for you.

| Goal | Command |
|---|---|
| Give a user edit in a project | oc adm policy add-role-to-user edit kian.m -n exam-results |
| Give a group view in a project | oc adm policy add-role-to-group view exam-qa -n exam-results |
| Give a service account in the same project edit | oc adm policy add-role-to-user edit -z builder-bot -n exam-results |
| Bind a namespace local Role | oc adm policy add-role-to-user pod-restarter priya.support --role-namespace=exam-results -n exam-results |
| Pick the binding name yourself | oc create rolebinding deploy-from-cicd --clusterrole=edit --serviceaccount=cicd:pipeline -n exam-results |
| Remove access | oc adm policy remove-role-from-user edit kian.m -n exam-results |

```bash
oc adm policy add-role-to-user edit kian.m -n exam-results
oc get rolebindings -n exam-results
oc describe rolebinding deploy-from-cicd -n exam-results
```

*Grant, list and inspect. The outputs below come from an OpenShift 4.16 cluster; ages and names will differ.*

```plaintext
clusterrole.rbac.authorization.k8s.io/edit added: "kian.m"
NAME                    ROLE                                AGE
admin                   ClusterRole/admin                   6h
deploy-from-cicd        ClusterRole/edit                    2m
edit                    ClusterRole/edit                    4s
system:deployers        ClusterRole/system:deployer         6h
system:image-builders   ClusterRole/system:image-builder    6h
system:image-pullers    ClusterRole/system:image-puller     6h
Name:         deploy-from-cicd
Labels:       <none>
Annotations:  <none>
Role:
  Kind:  ClusterRole
  Name:  edit
Subjects:
  Kind            Name       Namespace
  ----            ----       ---------
  ServiceAccount  pipeline   cicd
  Group           exam-devs
```

> **Note**
> 
> When `oc adm policy add-role-to-user` finds an existing binding to the same role, it adds the subject to that binding instead of creating a new one. That is why the list above has a binding simply called `edit`.

---

## 4. The RoleBindings Every New Project Gets

Look again at the list above. Four bindings were there before Kian added anything. OpenShift creates them whenever a project is created through `oc new-project` or the console.

| Binding | Role | Why it exists |
|---|---|---|
| admin | ClusterRole/admin | The person who requested the project owns it |
| system:deployers | ClusterRole/system:deployer | The deployer service account can roll out DeploymentConfigs |
| system:image-builders | ClusterRole/system:image-builder | The builder service account can push built images to the internal registry |
| system:image-pullers | ClusterRole/system:image-puller | Service accounts in the project can pull its images |

Do not delete these to tidy up. Builds stop pushing and pods fail with image pull errors in ways that are hard to trace back.

---

## 5. Granting Access Across Projects

A RoleBinding in project A can name a service account from project B. This is the standard pattern for a central CI namespace and for shared image projects.

```bash
oc adm policy add-role-to-user edit system:serviceaccount:cicd:pipeline -n exam-results
oc adm policy add-role-to-user system:image-puller system:serviceaccount:exam-results:default -n shared-images
```

*First: the pipeline in cicd can deploy into exam-results. Second: pods in exam-results can pull images stored in the shared-images project.*

```plaintext
clusterrole.rbac.authorization.k8s.io/edit added: "system:serviceaccount:cicd:pipeline"
clusterrole.rbac.authorization.k8s.io/system:image-puller added: "system:serviceaccount:exam-results:default"
```

Read the second command carefully. The binding lives in `shared-images`, because that is where the images are. The subject comes from `exam-results`, because that is who pulls. Beginners often put it the other way round and then wonder why `ImagePullBackOff` does not go away.

---

## 6. How OpenShift Checks a Request

Every API call goes through authentication first and authorization second. RBAC is the authorizer, and it looks at all RoleBindings in the target namespace plus all ClusterRoleBindings.

![Flow from top to bottom: a request to create a Deployment. Authenticate, the token belongs to cicd:pipeline. RBAC check, looking at bindings in exam-results, in yellow. From the RBAC check two arrows branch out: rule matches, request allowed, in black, and no rule matches, 403 Forbidden, in grey.](../images/openshift-rolebindings/1796024239237-836992243.png)

*Authentication says who you are. RoleBindings decide what you may do in this namespace.*

> 💡 **Why the error message helps**
> 
> A forbidden message names the user, the verb, the resource, the API group and the namespace. Those five things are exactly what a matching rule needs. Kian read the message once and knew the fix: edit in exam-results for system:serviceaccount:cicd:pipeline, nothing wider.

---

## 7. Kian's Fix, Step by Step

1. **Read the error:** subject `system:serviceaccount:cicd:pipeline`, verb create, resource deployments, namespace exam-results.
2. **Confirm it:** `oc auth can-i create deployments -n exam-results --as=system:serviceaccount:cicd:pipeline` prints *no*.
3. **Bind per namespace:** one RoleBinding to `edit` in each of the 6 namespaces the pipeline deploys to.
4. **Make it repeatable:** generate with `--dry-run=client -o yaml` and pipe to `oc apply`, so running twice is safe.
5. **Remove the old shortcut:** delete the stale `pipeline-cluster-admin` ClusterRoleBinding.
6. **Prove it:** can-i returns *yes* for deployments in each namespace and *no* for deleting namespaces.

```bash
#!/usr/bin/env bash
set -euo pipefail

SA="system:serviceaccount:cicd:pipeline"
NAMESPACES=(exam-api exam-web exam-results question-bank notify payments-gw)

for ns in "${NAMESPACES[@]}"; do
  oc create rolebinding pipeline-edit \
    --clusterrole=edit \
    --serviceaccount=cicd:pipeline \
    -n "$ns" --dry-run=client -o yaml | oc apply -f -
  echo "$ns can deploy: $(oc auth can-i create deployments -n "$ns" --as="$SA")"
done

oc delete clusterrolebinding pipeline-cluster-admin
echo "can delete namespaces: $(oc auth can-i delete namespaces --as="$SA" || true)"
```

*bind-pipeline.sh: idempotent bindings for the pipeline, then remove the cluster wide shortcut. Checked with shellcheck.*

```plaintext
rolebinding.rbac.authorization.k8s.io/pipeline-edit created
exam-api can deploy: yes
rolebinding.rbac.authorization.k8s.io/pipeline-edit created
exam-web can deploy: yes
rolebinding.rbac.authorization.k8s.io/pipeline-edit created
exam-results can deploy: yes
rolebinding.rbac.authorization.k8s.io/pipeline-edit created
question-bank can deploy: yes
rolebinding.rbac.authorization.k8s.io/pipeline-edit created
notify can deploy: yes
rolebinding.rbac.authorization.k8s.io/pipeline-edit created
payments-gw can deploy: yes
clusterrolebinding.rbac.authorization.k8s.io "pipeline-cluster-admin" deleted
can delete namespaces: no
```

The pipeline went green at 9:41 PM. Results went live at 10 AM for all 3 lakh students, and the pipeline could no longer touch any namespace it had no business in. When a seventh namespace arrived the next month, Kian added one word to the list and ran the script again.

---

## 8. Common Myths

**✅ Pros**

- Reality: a RoleBinding to cluster-admin still only works inside its own namespace.
- Reality: a RoleBinding can name a service account from any other namespace.
- Reality: to change the role you delete and recreate the binding, because roleRef is immutable.
- Reality: one binding can hold many subjects of different kinds.

**❌ Cons**

- Myth: pointing a RoleBinding at a ClusterRole gives cluster wide access.
- Myth: subjects must belong to the same namespace as the binding.
- Myth: you can oc edit a binding to switch it from view to admin.
- Myth: you need a separate RoleBinding for every single user.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using a ClusterRoleBinding to fix one forbidden error | The subject gains access in every namespace | Create a RoleBinding in the namespace in the error |
| Putting the image puller binding in the consumer project | ImagePullBackOff continues | Bind in the project that holds the images |
| Using -z for a service account in another project | -z assumes the current project, so the wrong account is bound | Use the full system:serviceaccount:ns:name form |
| Trying to change roleRef with oc edit | The API rejects it with cannot change roleRef | Delete the binding and create a new one |
| Wrong case in user names | Binding exists but access never works | Copy the name from oc get users or the error |
| Deleting the default system bindings | Builds and image pulls break | Leave system:deployers, image-builders, image-pullers alone |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a RoleBinding? | Namespaced, subjects plus one roleRef, grants only in its namespace |
| Can a RoleBinding reference a ClusterRole? | Yes, the rules then apply only in that namespace; that is how admin, edit and view are used |
| How do you let a CI service account deploy to another project? | RoleBinding in the target project with subject system:serviceaccount:ci:name |
| Can you change the role of an existing binding? | No, roleRef is immutable; delete and recreate |
| How do you debug a forbidden error? | Read subject, verb, resource, namespace; oc auth can-i with --as; check bindings |
| Which bindings does a new project get? | admin, system:deployers, system:image-builders, system:image-pullers |

#### A weak answer and a strong one

> A RoleBinding connects a user to a role so they have permissions.

> A RoleBinding is a namespaced object with a list of subjects and one immutable roleRef. It can point at a local Role or a shared ClusterRole, and either way the access stays inside its namespace. In a recent incident our CI service account got forbidden in a new namespace, and instead of a ClusterRoleBinding I created RoleBindings to edit in the six namespaces it deploys to, then removed an old cluster-admin binding and proved it with oc auth can-i.

The strong answer covers subjects, roleRef, scope and immutability, then shows that the candidate prefers the narrowest working fix.

---

## 11. Try This Today

The free Developer Sandbox for Red Hat OpenShift is enough for this, since everything here is project scoped. OpenShift Local works too.

- **Make a service account:** `oc create serviceaccount deployer-bot` in your project.
- **Check before:** `oc auth can-i create deployments --as=system:serviceaccount:$(oc project -q):deployer-bot` prints *no*.
- **Bind:** `oc create rolebinding bot-edit --clusterrole=edit --serviceaccount=$(oc project -q):deployer-bot`.
- **Check after:** run the same can-i command and see *yes*, then try `delete rolebindings` and see *no*.
- **Try immutability:** `oc edit rolebinding bot-edit`, change roleRef.name to view and read the error.

---

## 12. Key Takeaways

- A RoleBinding gives subjects the rules of one Role or ClusterRole, only inside its namespace.
- Subjects can be users, groups or service accounts, including service accounts from other projects.
- roleRef is immutable; delete and recreate to change the role.
- Every new project gets admin, system:deployers, system:image-builders and system:image-pullers bindings.
- Read the forbidden message, fix with the narrowest RoleBinding and prove it with oc auth can-i.
- Next up is **ClusterRoleBindings**, which shows when access really should span the whole cluster and how to keep that list short.
