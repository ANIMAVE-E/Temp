# Project templates

*OpenShift › Projects & Resource Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-project-templates

Arjun ran the platform team at a logistics company in Gurugram. The company's OpenShift cluster had 6 worker nodes and about 60 developers, and every developer could create their own projects. That freedom was great for speed. It was not great at 1:40 AM on a Tuesday, when a test project called `route-optimiser-exp` started a Java job with no memory limit. It grabbed 48 GiB across the workers, the kubelet began evicting pods, and the live shipment tracking API dropped to half its capacity for 35 minutes.

The post mortem was short. The test project had no ResourceQuota, no LimitRange and no NetworkPolicy. Arjun's team did add these, but by hand, after someone opened a ticket. Each project took about 10 minutes, the cluster had 85 projects, and 23 of them had been missed.

What Arjun needed was a way for every new project to be born with the same guard rails, without a ticket and without anyone remembering. OpenShift has exactly that, and it is called the **project template**.

![Map of this topic. In the centre is Project templates. Around it are six parts: what a template is, defaults for new projects. Installing it, the template plus the cluster config. How a request works, from ProjectRequest to objects. Templates at work, Arjun's 85 projects. Writing the template, with quota, limits and policy. And interview questions, what they really ask.](../images/openshift-project-templates/1796026934395-624218870.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Project Template Is

> 💡 **In one line**
> 
> A project template is an OpenShift Template stored in the openshift-config namespace that the API server processes every time someone requests a new project, so each new project is created together with the same quotas, limits, policies and role bindings.

When a developer runs `oc new-project` or clicks *Create Project* in the web console, they do not create a namespace directly. They send a **ProjectRequest**. OpenShift then creates the project for them, and by default it adds just two things: the project itself and a RoleBinding that makes the requester an `admin` of it.

A custom project template replaces that default. You keep the project and the admin binding, and add anything else every project should have from its first second: a ResourceQuota, a LimitRange, a default NetworkPolicy, extra RoleBindings for a support group, or labels your monitoring depends on.

Two things make this a cluster level setting. The template must live in the `openshift-config` namespace, and the cluster wide `project.config.openshift.io` object named `cluster` must point to it by name. Only cluster admins can change either.

---

## 2. How a Project Request Flows

![Flow of a project request in two rows. First row: a developer runs oc new-project, a ProjectRequest is sent to the API, and the API server checks the cluster config called project.config cluster. Second row: it finds the template in openshift-config, fills in the parameters such as name, admin and requester, and creates the objects: the project, quota and limits.](../images/openshift-project-templates/1796026935087-872976896.png)

*The template is processed on the server side, so developers get the defaults without doing anything.*

The template uses five parameters, which OpenShift fills in for you. You do not set them yourself.

| Parameter | Filled with | Example |
|---|---|---|
| PROJECT_NAME | Name given to oc new-project | fleet-tracking-dev |
| PROJECT_DISPLAYNAME | Value of --display-name | Fleet Tracking (Dev) |
| PROJECT_DESCRIPTION | Value of --description | GPS feed and ETA service |
| PROJECT_ADMIN_USER | User who becomes project admin | arjun.k |
| PROJECT_REQUESTING_USER | User who made the request | arjun.k |

---

## 3. Writing the Template

Never start from a blank file. OpenShift prints the default template for you, and you build on it. Run this as a cluster admin.

```bash
oc adm create-bootstrap-project-template -o yaml > project-request.yaml
```

*Writes the built in default template, named project-request, to a local file.*

Here is the file after Arjun added a quota, default container limits and a NetworkPolicy. The first two objects are exactly what the bootstrap command produced, cleaned up a little.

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
        pods: "20"
        requests.cpu: "4"
        requests.memory: 8Gi
        limits.cpu: "8"
        limits.memory: 16Gi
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
parameters:
  - name: PROJECT_NAME
  - name: PROJECT_DISPLAYNAME
  - name: PROJECT_DESCRIPTION
  - name: PROJECT_ADMIN_USER
  - name: PROJECT_REQUESTING_USER
```

*The Project and admin RoleBinding come from the default. The last three objects are the new guard rails.*

- **Project object:** creates the project with the display name, description and requester annotations.
- **RoleBinding admin:** makes the requester an admin of their own project. Remove it and developers cannot use the projects they create.
- **ResourceQuota:** caps the whole project at 20 pods, 8 GiB of memory requests and 16 GiB of memory limits.
- **LimitRange:** gives every container without its own values a default request of 256 MiB and limit of 512 MiB, and blocks any container above 4 GiB.
- **NetworkPolicy:** lets pods receive traffic only from pods in the same project. Add more policies if routes from the ingress controller must reach the pods.

> **Note**
> 
> Before installing it, render the template locally to catch mistakes: oc process -f project-request.yaml --local -p PROJECT_NAME=demo -p PROJECT_ADMIN_USER=test -o yaml. If a parameter name is wrong or the YAML is broken, you find out on your laptop, not when a developer's request fails.

---

## 4. Installing It on the Cluster

Installing a project template takes two steps: create the Template in `openshift-config`, then point the cluster config at it.

```bash
oc create -f project-request.yaml -n openshift-config
oc get templates -n openshift-config
```

*The template must be in openshift-config. Anywhere else, the cluster cannot find it.*

```plaintext
template.template.openshift.io/project-request created
NAME              DESCRIPTION   PARAMETERS    OBJECTS
project-request                 5 (5 blank)   5
```

Now tell the cluster to use it. The cluster config object looks like this after the change.

```yaml
apiVersion: config.openshift.io/v1
kind: Project
metadata:
  name: cluster
spec:
  projectRequestTemplate:
    name: project-request
```

*spec.projectRequestTemplate.name must match the Template name exactly.*

```bash
oc patch project.config.openshift.io/cluster --type=merge -p '{"spec":{"projectRequestTemplate":{"name":"project-request"}}}'
```

*A merge patch sets the field without opening an editor. oc edit project.config.openshift.io/cluster works too.*

```plaintext
project.config.openshift.io/cluster patched
```

Give the cluster a minute or two to pick up the change, then test with a fresh project. On an OpenShift 4 cluster the check looks like this; your names and ages will differ.

```bash
oc new-project template-test --display-name='Template test'
oc get resourcequota,limitrange,networkpolicy -n template-test
```

```plaintext
Now using project "template-test" on server "https://api.ocp.example.com:6443".
...
NAME                          AGE   REQUEST                                                  LIMIT
resourcequota/project-quota   9s    pods: 0/20, requests.cpu: 0/4, requests.memory: 0/8Gi   limits.cpu: 0/8, limits.memory: 0/16Gi

NAME                        CREATED AT
limitrange/project-limits   2026-11-30T05:12:44Z

NAME                                                   POD-SELECTOR   AGE
networkpolicy.networking.k8s.io/allow-same-namespace   <none>         9s
```

---

## 5. Which Projects Get the Template

The template runs only on the ProjectRequest path. That catches beginners out more than anything else in this topic.

![Decision diagram. At the top: how is the project made? Left path: oc new-project or the console Create Project button leads to the ProjectRequest path, where the template is applied. Right path: oc create namespace or applying Namespace YAML leads to a direct create, where the template is skipped.](../images/openshift-project-templates/1796026935776-449503088.png)

*Only project requests run the template. Namespaces created directly skip it completely.*

- **Applied:** `oc new-project`, the console Create Project dialog, and anything else that creates a ProjectRequest.
- **Skipped:** `oc create namespace`, `oc apply` of a Namespace manifest, and GitOps tools that create namespaces directly. These need their defaults from somewhere else.
- **Never changed:** existing projects. A template only acts at creation time, so older projects need a one time backfill.

---

## 6. Ways to Give Every Project the Same Defaults

| Approach | Covers | Good for | Watch out for |
|---|---|---|---|
| By hand per project | Whatever someone remembers | A tiny lab cluster | Missed projects, as Arjun found |
| Project template | Every ProjectRequest | Self service developer clusters | Skips direct namespace creates |
| GitOps, for example Argo CD | Everything defined in Git | Platform teams that create namespaces in Git | Developers cannot self serve without a pull request |
| Policy engine generate rules | Any new namespace, however made | Large multi team clusters | Another component to install and run |

Many teams combine them. The project template covers self service projects, and Git covers the namespaces the platform team creates itself.

---

## 7. Arjun's Fix, Step by Step

1. **Export the default:** `oc adm create-bootstrap-project-template -o yaml` into a file in the platform Git repo.
2. **Add the guard rails:** the quota, LimitRange and NetworkPolicy shown above, sized after checking what a typical dev project actually used.
3. **Render it locally:** `oc process --local` with test parameters, so a typo never reaches the cluster.
4. **Install and point:** create it in openshift-config and patch `project.config.openshift.io/cluster`.
5. **Test:** create `template-test`, check the three objects exist, then delete it.
6. **Backfill old projects:** run a script that applies the same defaults to every existing project that does not have them yet.

```bash
#!/usr/bin/env bash
set -euo pipefail

oc get projects -o name | cut -d/ -f2 | while read -r ns; do
  case "$ns" in
    openshift*|kube*|default) continue ;;
  esac
  if oc get resourcequota project-quota -n "$ns" >/dev/null 2>&1; then
    echo "skip $ns"
  else
    oc apply -f project-defaults.yaml -n "$ns"
  fi
done
```

*project-defaults.yaml holds the same quota, LimitRange and NetworkPolicy without a namespace, so -n decides where they go.*

The backfill covered the 23 missed projects in under two minutes. Two weeks later another experiment tried to allocate 30 GiB. This time the LimitRange rejected the pod at once, the developer saw a clear error about the 4 GiB maximum, and the tracking API never noticed.

> 💡 **What changed**
> 
> Arjun stopped relying on people to remember. The rules moved from a ticket queue into the cluster itself, so every new project now gets them at birth, and the only manual step left was a one time script for the past.

---

## 8. Common Myths

**✅ Pros**

- Reality: the template only runs when a project is created; existing projects need a backfill.
- Reality: oc create namespace and plain Namespace YAML skip the template entirely.
- Reality: it must be in openshift-config and named in project.config.openshift.io/cluster.
- Reality: the template can hold any namespaced object, not just quotas.

**❌ Cons**

- Myth: changing the template updates every project on the cluster.
- Myth: every way of creating a namespace uses the template.
- Myth: any Template in any namespace called project-request is picked up automatically.
- Myth: project templates are only for ResourceQuotas.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing the template from scratch | Admin RoleBinding is missing and requesters are locked out | Start from oc adm create-bootstrap-project-template |
| Creating it in the openshift namespace | Cluster keeps using the default template | Create it in openshift-config |
| Name in cluster config does not match | New projects silently get no defaults | Check spec.projectRequestTemplate.name against oc get templates |
| Quota with no LimitRange | Pods without requests are rejected by the quota | Ship a LimitRange with defaults alongside the quota |
| Deny all NetworkPolicy only | Routes stop working for every new app | Also allow traffic from the ingress controller |
| Testing on an old project | Nothing changes and it looks broken | Test with a brand new oc new-project |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a project template? | Template in openshift-config processed on every ProjectRequest |
| How do you set one up? | create-bootstrap-project-template, edit, create in openshift-config, patch project.config cluster |
| Does it change existing projects? | No, only new ones; backfill with a script or GitOps |
| Why did a new namespace miss the quota? | Created with oc create namespace, which skips the ProjectRequest path |
| What would you put in it? | Quota, LimitRange, NetworkPolicy, admin binding, maybe a support group binding |

#### A weak answer and a strong one

> A project template is a template that creates projects. You can add things to it.

> It is a Template in openshift-config that the API server processes on every ProjectRequest, so oc new-project and the console both use it. I export the default with oc adm create-bootstrap-project-template, add a ResourceQuota, LimitRange and NetworkPolicy, and point project.config.openshift.io/cluster at it. It does not touch existing projects or namespaces made with oc create namespace, so we backfilled 23 old projects with a script after an unlimited test job evicted production pods.

The strong answer names the exact objects and commands, knows the limits of the feature and ties it to a real incident.

---

## 11. Try This Today

Project templates need cluster admin rights, so the free Developer Sandbox is not enough. Use OpenShift Local on your laptop instead, which gives you a single node cluster with the kubeadmin user.

- **Start the cluster:** `crc setup`, then `crc start`, and log in as kubeadmin with the command `crc console --credentials` prints.
- **Export and edit:** run `oc adm create-bootstrap-project-template -o yaml` and add a small LimitRange.
- **Install:** create it in openshift-config and patch project.config.openshift.io/cluster.
- **Prove it:** run `oc new-project lab-a` and `oc create namespace lab-b`, then compare `oc get limitrange` in both.

---

## 12. Key Takeaways

- A project template is a Template in openshift-config that runs on every ProjectRequest.
- Start from oc adm create-bootstrap-project-template so the admin RoleBinding stays.
- Point project.config.openshift.io/cluster at it with spec.projectRequestTemplate.name.
- It never changes existing projects, and direct namespace creates skip it.
- A quota plus a LimitRange plus a NetworkPolicy is a strong default for self service clusters.
- Next up is **Project administrators**, which explains what the admin role in a project can and cannot do, and how to hand it out safely.
