# Project policies

*OpenShift › Projects & Resource Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-project-policies

Parth ran the OpenShift platform at a general insurance company in Pune. The cluster had 24 worker nodes and 140 projects, and every authenticated developer could run `oc new-project` whenever they liked. For two years nobody complained. Then one Monday the motor claims team could not deploy a hotfix. Their pods sat in *Pending* for 50 minutes because the cluster had no CPU left to give.

The cause took Parth most of the morning to find. A hackathon team had created a project called `ml-sandbox-temp` on Friday with no quota, launched 60 pods with no CPU requests, and gone home. Those pods had grabbed 48 cores. Three other projects had no network policies, and one intern had been given `admin` on a production project because it was "faster" than working out the right role. The cluster was not broken. It simply had no rules that every new project received automatically.

This topic is about those rules. In OpenShift they are called project policies, and once they are in place a new project is safe from the minute it is created.

![Map of this topic. A black header node reads Project policies and points to six parts. What a policy is, the rules every project gets. Project request template, with quota, limits and network. Roles in a project, admin, edit and view. Who can create projects, self provisioner control. Checking access, with who-can and can-i. And interview questions, what they really ask.](../images/openshift-project-policies/1796026640227-413449348.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Project Policies Are

> 💡 **In one line**
> 
> Project policies are the access rules and resource guard rails attached to an OpenShift project: role bindings that decide who can do what, plus quotas, limit ranges and network policies that decide how much the project can use and who can talk to it.

A **project** in OpenShift is a Kubernetes namespace with extra annotations, such as a display name, a description and the name of the person who requested it. On its own, a namespace is just a box for objects. The policies are what make the box safe to hand to a team.

The word "policy" in OpenShift has history. In OpenShift 3, access rules lived in objects called policies and policy bindings. Today OpenShift uses standard Kubernetes RBAC, but the command group kept its old name. That is why you still type `oc policy add-role-to-user` and `oc adm policy` to manage access.

---

## 2. The Four Layers of a Project Policy

When platform teams talk about a project's policy, they usually mean four kinds of objects living inside that namespace.

| Layer | Kubernetes object | Question it answers | Example |
|---|---|---|---|
| Access | RoleBinding | Who can do what here? | claims-devs group gets edit |
| Total size | ResourceQuota | How much can the whole project use? | 4 CPU requested, 30 pods, 50Gi storage |
| Per container defaults | LimitRange | What does a container get if it asks for nothing? | 100m CPU request, 512Mi memory limit |
| Traffic | NetworkPolicy | Who is allowed to connect to these pods? | Same project and the router only |

Security context constraints (SCCs) also shape what pods can do, but they are cluster scoped. A project does not own an SCC. Instead, a service account in the project is granted permission to use one, which is itself a role binding.

> **Note**
> 
> A quota without a LimitRange causes trouble. Once a quota sets limits on CPU or memory, every pod must declare those values or it is rejected. A LimitRange fills in sensible defaults so developers are not blocked by a missing field.

---

## 3. Roles You Hand Out Inside a Project

OpenShift ships default cluster roles that you bind inside a single project. Binding a cluster role with a RoleBinding limits it to that one namespace.

| Role | What the user can do in the project | Give it to |
|---|---|---|
| admin | Everything in the project, including role bindings; quotas stay read only | The team lead or platform owner |
| edit | Create, change and delete most objects, but not role bindings | Developers who deploy |
| view | Read most objects, but not secrets | QA, support and auditors |
| system:image-puller | Pull images from this project's image streams | Service accounts in other projects |

Here is how Parth gave the claims developers deploy access, and the QA team read access. The commands are run as a project admin or cluster admin.

```bash
oc policy add-role-to-group edit claims-devs -n claims-api
oc policy add-role-to-group view claims-qa -n claims-api
oc policy remove-role-from-user admin intern.rahul -n claims-api
```

*Grant edit to a group, view to another group, and take back the admin role given to one user.*

```plaintext
clusterrole.rbac.authorization.k8s.io/edit added: "claims-devs"
clusterrole.rbac.authorization.k8s.io/view added: "claims-qa"
clusterrole.rbac.authorization.k8s.io/admin removed: "intern.rahul"
```

In GitOps setups the same access is stored as YAML in Git instead of typed by hand. Binding to a group rather than individual users means joiners and leavers are handled in your identity provider, not in 140 namespaces.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: claims-devs-edit
  namespace: claims-api
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: edit
subjects:
  - apiGroup: rbac.authorization.k8s.io
    kind: Group
    name: claims-devs
```

*The declarative version of the first command.*

---

## 4. Checking Who Can Do What

Before changing access, look at what exists. These three commands answer most access questions. The output below is from an OpenShift 4.18 cluster; your names will differ.

```bash
oc get rolebindings -n claims-api
oc auth can-i delete networkpolicy -n claims-api --as=meera.k
oc policy who-can delete pods -n claims-api
```

*List bindings, test one user's permission, then list everyone who has a permission.*

```plaintext
NAME                    ROLE                                    AGE
admin                   ClusterRole/admin                       412d
edit                    ClusterRole/edit                        3m
system:deployers        ClusterRole/system:deployer             412d
system:image-builders   ClusterRole/system:image-builder        412d
system:image-pullers    ClusterRole/system:image-puller         412d
view                    ClusterRole/view                        2m

yes
```

The `yes` at the end is the answer from `oc auth can-i`. Meera is in `claims-devs`, and the `edit` role allows deleting network policies. If that worries you, a custom role with fewer verbs is the answer, which a later topic covers. The three `system:` bindings are created by OpenShift in every project so builds, deployments and image pulls work.

`oc policy who-can` prints every user, group and service account that holds the permission, including cluster admins. It is the fastest way to answer an auditor's question like "who can read secrets in production?"

![Flow of one request in two rows. Top row: a user request such as oc delete networkpolicy, then authentication to learn who the user is, then the RBAC check against role bindings in the project, highlighted in yellow. Bottom row: admission checks for SCC, quota and limits, highlighted in yellow, then the final answer, allowed or forbidden, in black.](../images/openshift-project-policies/1796026641855-373484269.png)

*Every request passes RBAC first, then admission checks such as quota and SCC.*

---

## 5. The Project Request Template

Fixing 140 projects by hand is one job. Making sure project 141 is born correct is a different job, and it is the one that matters. OpenShift handles it with a **project request template**. When anyone runs `oc new-project` or clicks Create Project in the web console, OpenShift creates every object in that template.

![Flow from top to bottom. A developer runs oc new-project claims-api. A self provisioner check asks whether this user is allowed, highlighted in yellow. OpenShift reads the project-request template from the openshift-config namespace, highlighted in yellow. It creates the objects together: namespace, admin binding, quota, limits and network policies. The result, in black, is a ready project with guard rails from minute one.](../images/openshift-project-policies/1796026641133-92974590.png)

*One request, one template, and every new project starts with the same rules.*

Start from the default template OpenShift would use, then add your objects to it.

```bash
oc adm create-bootstrap-project-template -o yaml > template.yaml
```

*Writes the built in template to a file so you can extend it.*

Parth's finished template, trimmed to the important parts, looks like this. The parameters at the bottom are filled in by OpenShift on each request.

```yaml
apiVersion: template.openshift.io/v1
kind: Template
metadata:
  name: project-request
  namespace: openshift-config
objects:
  - apiVersion: project.openshift.io/v1
    kind: Project
    metadata:
      name: ${PROJECT_NAME}
      annotations:
        openshift.io/description: ${PROJECT_DESCRIPTION}
        openshift.io/display-name: ${PROJECT_DISPLAYNAME}
        openshift.io/requester: ${PROJECT_REQUESTING_USER}
  - apiVersion: rbac.authorization.k8s.io/v1
    kind: RoleBinding
    metadata:
      name: admin
      namespace: ${PROJECT_NAME}
    roleRef:
      apiGroup: rbac.authorization.k8s.io
      kind: ClusterRole
      name: admin
    subjects:
      - apiGroup: rbac.authorization.k8s.io
        kind: User
        name: ${PROJECT_ADMIN_USER}
  - apiVersion: v1
    kind: ResourceQuota
    metadata:
      name: project-quota
      namespace: ${PROJECT_NAME}
    spec:
      hard:
        requests.cpu: "4"
        requests.memory: 8Gi
        limits.cpu: "8"
        limits.memory: 16Gi
        pods: "30"
        persistentvolumeclaims: "5"
        requests.storage: 50Gi
  - apiVersion: v1
    kind: LimitRange
    metadata:
      name: project-limits
      namespace: ${PROJECT_NAME}
    spec:
      limits:
        - type: Container
          default:
            cpu: 500m
            memory: 512Mi
          defaultRequest:
            cpu: 100m
            memory: 256Mi
          max:
            cpu: "2"
            memory: 4Gi
  - apiVersion: networking.k8s.io/v1
    kind: NetworkPolicy
    metadata:
      name: allow-same-namespace
      namespace: ${PROJECT_NAME}
    spec:
      podSelector: {}
      ingress:
        - from:
            - podSelector: {}
  - apiVersion: networking.k8s.io/v1
    kind: NetworkPolicy
    metadata:
      name: allow-from-openshift-ingress
      namespace: ${PROJECT_NAME}
    spec:
      podSelector: {}
      policyTypes:
        - Ingress
      ingress:
        - from:
            - namespaceSelector:
                matchLabels:
                  policy-group.network.openshift.io/ingress: ""
parameters:
  - name: PROJECT_NAME
  - name: PROJECT_DISPLAYNAME
  - name: PROJECT_DESCRIPTION
  - name: PROJECT_ADMIN_USER
  - name: PROJECT_REQUESTING_USER
```

*The template must live in the openshift-config namespace.*

- **ResourceQuota:** caps the whole project at 4 requested CPUs, 30 pods and 50Gi of storage. The hackathon project could never have taken 48 cores.
- **LimitRange:** gives every container a default request of 100m CPU and 256Mi memory, and stops any single container from asking for more than 2 CPUs.
- **allow-same-namespace:** lets pods in the project talk to each other. Once any policy selects a pod, all other incoming traffic is denied.
- **allow-from-openshift-ingress:** lets the OpenShift router reach the pods, so Routes keep working. The label is the one OpenShift puts on its ingress namespaces.

Load the template and point the cluster at it. The Project config object is a cluster wide setting, so this needs cluster admin.

```bash
oc create -f template.yaml -n openshift-config
oc patch project.config.openshift.io/cluster --type=merge -p '{"spec":{"projectRequestTemplate":{"name":"project-request"}}}'
```

```plaintext
template.template.openshift.io/project-request created
project.config.openshift.io/cluster patched
```

The API server pods roll out with the new setting, which takes a few minutes. Existing projects are not touched. The template applies only to projects created after the change, so old projects need the same objects applied once, usually from Git.

---

## 6. Controlling Who Can Create Projects

By default every user who logs in through OAuth belongs to the group `system:authenticated:oauth`, and that group is bound to the `self-provisioner` cluster role. That is why the hackathon team could create a project at all.

Parth decided only the platform team could create projects directly, and everyone else would raise a ticket. Removing the group from the binding is not enough on its own, because OpenShift restores default bindings when the API server restarts. The annotation stops that.

```bash
oc patch clusterrolebinding.rbac self-provisioners -p '{"subjects": null}'
oc patch clusterrolebinding.rbac self-provisioners -p '{"metadata":{"annotations":{"rbac.authorization.kubernetes.io/autoupdate":"false"}}}'
oc adm policy add-cluster-role-to-group self-provisioner platform-team
```

*Empty the default binding, stop OpenShift from restoring it, then allow one group.*

A friendly message helps the developers who now get refused. It goes in the same cluster Project config.

```yaml
apiVersion: config.openshift.io/v1
kind: Project
metadata:
  name: cluster
spec:
  projectRequestTemplate:
    name: project-request
  projectRequestMessage: "Raise a ticket in the PLAT queue to get a project."
```

When a developer outside the platform team now runs `oc new-project test-abc`, they get a Forbidden error that carries the message, roughly like this.

```plaintext
Error from server (Forbidden): You may not request a new project via this API.  Raise a ticket in the PLAT queue to get a project.
```

---

## 7. Rolling It Out Without Breaking Teams

Parth did not flip everything on a Friday evening. The rollout took one week, in this order.

1. **Measure first:** list projects without quotas and their real usage with `oc adm top pods -A`, so the quota numbers fit real teams.
2. **Fix access:** replace user bindings with group bindings and remove stray `admin` grants.
3. **Add the template:** create `project-request` in `openshift-config` and patch the cluster Project config.
4. **Test it:** create a throwaway project and check it has the quota, limit range and both network policies.
5. **Back fill:** apply the same objects to the 140 existing projects from a Git repository, a few teams per day.
6. **Lock creation:** remove self provisioning from `system:authenticated:oauth` and publish the request message.

```bash
oc new-project policy-test
oc get resourcequota,limitrange,networkpolicy -n policy-test
```

*Step 4, a quick check that the template did its job.*

```plaintext
NAME                          AGE   REQUEST                                                                                        LIMIT
resourcequota/project-quota   8s    persistentvolumeclaims: 0/5, pods: 0/30, requests.cpu: 0/4, requests.memory: 0/8Gi, requests.storage: 0/50Gi   limits.cpu: 0/8, limits.memory: 0/16Gi

NAME                        CREATED AT
limitrange/project-limits   2026-11-24T06:12:41Z

NAME                                                           POD-SELECTOR   AGE
networkpolicy.networking.k8s.io/allow-from-openshift-ingress   <none>         8s
networkpolicy.networking.k8s.io/allow-same-namespace           <none>         8s
```

> 💡 **What changed for Parth**
> 
> Two months later another hackathon happened. The team asked for a project through the ticket queue, got one in 20 minutes, and hit their 4 CPU quota on day one. They asked for more, Parth raised it to 8, and the motor claims team never noticed anything. The cluster had the same 24 nodes. It just had rules now.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift today uses standard Kubernetes RBAC; the oc policy commands simply create role bindings.
- Reality: the template only affects new projects, so existing ones need the same objects applied once.
- Reality: edit cannot change role bindings, so a developer with edit cannot hand out access.
- Reality: a quota without a LimitRange blocks pods that do not set requests and limits.

**❌ Cons**

- Myth: OpenShift policies are a separate system from Kubernetes RBAC.
- Myth: changing the project template fixes every project on the cluster.
- Myth: giving a developer edit is the same as giving them admin.
- Myth: adding a quota alone is enough to control resource use.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Granting admin to everyone in a team | Anyone can change access and delete quotas | Give edit to the team and admin to one or two owners |
| Binding individual users | Leavers keep access in dozens of projects | Bind identity provider groups |
| Removing self provisioner without the annotation | The binding comes back after an API server restart | Set rbac.authorization.kubernetes.io/autoupdate to false |
| Deny all network policy with no router rule | Every Route returns 503 errors | Add allow-from-openshift-ingress in the template |
| Template created in the wrong namespace | New projects get no extra objects | Create it in openshift-config |

---

## 10. Interview Questions on This Topic

Platform and OpenShift admin interviews nearly always include a multi tenancy question, and project policies are the core of the answer.

| Question | What a strong answer includes |
|---|---|
| How do you give a team deploy access to one project? | Bind the edit cluster role to their group with a RoleBinding in that namespace |
| What is a project request template? | A Template in openshift-config referenced by the cluster Project config, applied on every new project |
| How do you stop users creating projects? | Remove system:authenticated:oauth from self-provisioners and set autoupdate to false |
| Quota versus LimitRange? | Quota caps the project total; LimitRange sets per container defaults and maximums |
| How do you check who can read secrets? | oc policy who-can get secrets -n project, or oc auth can-i with --as |

#### A weak answer and a strong one

> We give developers admin on their project and set a quota if somebody uses too much.

> Every project is created from a project request template in openshift-config that adds a quota, a LimitRange, an admin binding and default network policies, so it is safe from minute one. Teams get edit through identity provider groups, owners get admin, and only the platform group has self-provisioner. On my last cluster that stopped a sandbox project from taking 48 cores again.

The strong answer explains how the rules are applied automatically, names the actual objects, and ends with a real outcome. Interviewers usually follow up on the self provisioner annotation, so know why it is needed.

---

## 11. Try This Today

You can practise all of this for free on Red Hat's Developer Sandbox for access commands, or on OpenShift Local (formerly CodeReady Containers) on a laptop with 16 GB of RAM for the cluster wide parts.

- **Access:** create a project, then run `oc policy add-role-to-user view developer` and confirm it with `oc get rolebindings`.
- **Test permissions:** run `oc auth can-i create deployments --as=developer` before and after granting edit.
- **Template:** on OpenShift Local as kubeadmin, export the bootstrap template, add a ResourceQuota and a LimitRange, and patch the cluster Project config.
- **Verify:** create a new project and run `oc get resourcequota,limitrange` to see your rules applied.

---

## 12. Key Takeaways

- Project policies are role bindings plus quotas, limit ranges and network policies attached to a project.
- Bind the default admin, edit and view cluster roles to groups inside a project with RoleBindings.
- A project request template in openshift-config makes every new project start with the same guard rails.
- Control project creation through the self-provisioner role, and set the autoupdate annotation to false.
- Use oc auth can-i and oc policy who-can to check access before and after a change.
- Next up is **Pods**, which explains the smallest unit OpenShift runs and how these project rules shape every pod you start.
