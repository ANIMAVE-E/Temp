# Projects vs Kubernetes Namespaces

*OpenShift › OpenShift Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-projects-vs-kubernetes-namespaces

Advik was a DevOps engineer at a lending company in Mumbai. The company was moving 40 microservices from Amazon EKS to a self managed OpenShift 4.18 cluster in its own data centre. The CI scripts had worked for three years on EKS. Each pipeline started with `kubectl create namespace` and then applied a RoleBinding. On the first day on OpenShift, every developer run failed with a Forbidden error, and 15 tickets landed in Advik's queue by Friday.

Under pressure, Advik logged in as a cluster admin and created 12 namespaces by hand with `oc create namespace`. The tickets stopped. Two weeks later a load test in one of those namespaces scaled to 30 pods with no memory requests or limits. The shared workers ran short of memory, the kubelet evicted 9 `loan-api` pods, and about 1,800 loan applications failed over 25 minutes. Other projects on the cluster had a quota that would have stopped that load test. These 12 did not. Nobody even knew who owned the namespace, because it had no requester recorded.

Advik had treated projects and namespaces as two names for one thing. They are one thing underneath, but the way you create it changes what you get.

![Map of this topic. In the centre is Projects vs Namespaces. Around it are six parts: the same object underneath, a project is a namespace. What projects add, metadata, requests and filtering. Who can create, the self-provisioner role. Project template, quota and limits by default. Which to use when, self service or GitOps. And interview questions, what they really ask.](../images/openshift-projects-vs-kubernetes-namespaces/1796033485066-708751609.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Each One Is

> 💡 **In one line**
> 
> A Kubernetes namespace is the boundary that groups and isolates objects, and an OpenShift project is that same namespace seen through an extra API that adds descriptive metadata, a self service request flow and default objects from a template.

A **namespace** is plain Kubernetes. It scopes names, role bindings, quotas and network policies. A **project** is OpenShift's view of a namespace through the `project.openshift.io/v1` API. There is no separate project stored in etcd. When you create a project, OpenShift creates a namespace. When anyone creates a namespace, it also appears as a project to users who have access to it.

> Every project is a namespace. What differs is how it was born and what came with it.

---

## 2. Side by Side

|  | Kubernetes namespace | OpenShift project |
|---|---|---|
| API | v1 Namespace | project.openshift.io/v1 Project, backed by a Namespace |
| Normal user can create it | No, it is cluster scoped | Yes, through a ProjectRequest, if self provisioning is on |
| Listing | Needs cluster wide list rights | Shows only the projects you have a role in |
| Creator gets admin | No, someone must add a RoleBinding | Yes, the template binds admin to the requester |
| Default quota and limits | Only if you add them | Added by a custom project template |
| Display name and description | Not built in | openshift.io/display-name and openshift.io/description |
| Who asked for it | Not recorded | openshift.io/requester annotation |
| Switch into it | kubectl config set-context --current --namespace=x | oc project x |

---

## 3. The Same Object, Seen Two Ways

Create a project the OpenShift way. The output is from an OpenShift 4.18 cluster; your server URL will differ.

```bash
oc new-project payments-dev --display-name="Payments Dev" --description="Loan payments, dev"
```

*Sends a ProjectRequest and switches you into the new project.*

```plaintext
Now using project "payments-dev" on server "https://api.ocp-prod.example.com:6443".

You can add applications to this project with the 'new-app' command. For example, try:

    oc new-app rails-postgresql-example

to build a new example application in Ruby. Or use kubectl to deploy a simple Kubernetes application:

    kubectl create deployment hello-node --image=registry.k8s.io/e2e-test-images/agnhost:2.43 -- /agnhost serve-hostname
```

Now ask for the namespace with the same name. It already exists, because the project created it.

```bash
oc get namespace payments-dev -o yaml
```

*Output trimmed to the metadata that matters here.*

```plaintext
apiVersion: v1
kind: Namespace
metadata:
  annotations:
    openshift.io/description: Loan payments, dev
    openshift.io/display-name: Payments Dev
    openshift.io/requester: advik
    openshift.io/sa.scc.mcs: s0:c27,c14
    openshift.io/sa.scc.supplemental-groups: 1000720000/10000
    openshift.io/sa.scc.uid-range: 1000720000/10000
  labels:
    kubernetes.io/metadata.name: payments-dev
  name: payments-dev
status:
  phase: Active
```

- **display-name and description:** come from the project request and show in the console project list.
- **requester:** records who asked. Advik's hand made namespaces had none, so nobody knew who owned the load test.
- **sa.scc annotations:** are added to every namespace, project or not. They give it a UID range and SELinux labels used by security context constraints.

---

## 4. How a Project Request Works

`oc new-project` does not create a namespace directly. It sends a **ProjectRequest**. The API server checks that you may request projects, then processes the cluster's project template and creates every object in it.

![Project request flow in two rows. First row: a developer runs oc new-project, a ProjectRequest is sent to the API, and an RBAC check asks whether the user has the self-provisioner role, highlighted in yellow. Second row: the project-request template is processed, highlighted in yellow, the namespace is created with annotations, and extras such as the admin role binding and quota are created.](../images/openshift-projects-vs-kubernetes-namespaces/1796033485916-638894788.png)

*A project request runs a template. A plain namespace create does not.*

This is exactly where Advik's 12 namespaces went wrong. `oc create namespace` and `kubectl create namespace` talk to the Namespace API, so the template never runs. No admin binding, no quota, no limit range, no requester.

> **Note**
> 
> Project names must be valid DNS labels: lowercase letters, numbers and hyphens, at most 63 characters. Names starting with `openshift-` or `kube-` are reserved for the platform and a project request for them is refused.

---

## 5. Who Can List and Create

Log in as a normal developer and try both commands.

```bash
oc get projects
oc get namespaces
```

```plaintext
NAME           DISPLAY NAME   STATUS
payments-dev   Payments Dev   Active
loan-dev       Loan Dev       Active
Error from server (Forbidden): namespaces is forbidden: User "riya" cannot list resource "namespaces" in API group "" at the cluster scope
```

The projects API filters the list to what you can access, so a developer can always see their own spaces. Listing namespaces needs a cluster wide permission developers do not have. The same Forbidden error is what Advik's pipelines hit on `create namespace`.

Who may request projects is controlled by the `self-provisioner` cluster role. By default it is bound to every user who logs in through OAuth.

```bash
oc get clusterrolebinding self-provisioners -o wide
oc auth can-i create projectrequests --as=riya
```

```plaintext
NAME                ROLE                           AGE    USERS   GROUPS                       SERVICEACCOUNTS
self-provisioners   ClusterRole/self-provisioner   214d           system:authenticated:oauth
yes
```

Many companies switch this off so that only the platform team creates projects. Removing the binding is not enough on its own, because the cluster restores default bindings unless you mark it as managed by you.

```bash
oc annotate clusterrolebinding self-provisioners rbac.authorization.kubernetes.io/autoupdate=false --overwrite
oc adm policy remove-cluster-role-from-group self-provisioner system:authenticated:oauth
```

*Stops the cluster from restoring the binding, then removes the role from all OAuth users.*

---

## 6. The Project Request Template

The template is where projects earn their keep. Generate the default one, add your guardrails, and point the cluster at it.

```bash
oc adm create-bootstrap-project-template -o yaml > template.yaml
```

Advik added a quota and a limit range. A trimmed version of the result:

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
      name: default-quota
      namespace: ${PROJECT_NAME}
    spec:
      hard:
        pods: "40"
        requests.cpu: "8"
        requests.memory: 16Gi
        limits.memory: 32Gi
  - apiVersion: v1
    kind: LimitRange
    metadata:
      name: default-limits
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
parameters:
  - name: PROJECT_NAME
  - name: PROJECT_DISPLAYNAME
  - name: PROJECT_DESCRIPTION
  - name: PROJECT_ADMIN_USER
  - name: PROJECT_REQUESTING_USER
```

*The LimitRange gives every container default requests and limits, so the memory quota can always be counted.*

```bash
oc create -f template.yaml -n openshift-config
oc patch project.config.openshift.io/cluster --type merge \
  -p '{"spec":{"projectRequestTemplate":{"name":"project-request"}}}'
```

*Run as a cluster admin. The OpenShift API server pods roll out with the new setting within a few minutes.*

The template only affects projects created after the change. Existing ones keep what they had, so old namespaces need the same objects applied separately.

---

## 7. Which One to Use When

![Decision flow from top to bottom: a team needs a new space. Who creates it, highlighted in yellow. If a developer uses self service with oc new-project, the template adds defaults: admin binding, quota and limits. If the platform team writes Namespace YAML in Git, then Git must hold the defaults: binding, quota and limits.](../images/openshift-projects-vs-kubernetes-namespaces/1796033486689-347639000.png)

*Both paths are fine. Only one of them gets defaults for free.*

Teams that run GitOps with Argo CD often create plain namespaces from Git. That is a good practice, as long as the same commit carries what the template would have added.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: loan-perf
  labels:
    team: loans
  annotations:
    openshift.io/display-name: Loan Performance Tests
    openshift.io/requester: advik
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: loans-admin
  namespace: loan-perf
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: admin
subjects:
  - apiGroup: rbac.authorization.k8s.io
    kind: Group
    name: loans-team
---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: default-quota
  namespace: loan-perf
spec:
  hard:
    pods: "20"
    requests.memory: 8Gi
    limits.memory: 16Gi
```

*A namespace from Git with its owner, admin group and quota in the same file. Add a LimitRange like the template's too.*

---

## 8. Advik's Migration, Fixed

1. **Change the pipelines:** replace `kubectl create namespace` with `oc new-project` for developer spaces, so the template runs.
2. **Write the template:** admin binding, a quota, a limit range and a default deny network policy, applied in openshift-config.
3. **Fix the 12 old namespaces:** apply the same quota, limit range and owner annotation to each one from Git.
4. **Move shared spaces to GitOps:** staging and production namespaces now live in the platform repo with their defaults beside them.
5. **Turn off open self provisioning:** only a `project-creators` group keeps the self-provisioner role.

The next load test hit its quota at 16 GiB, and the extra pods stayed Pending with a clear quota message instead of starving `loan-api`. Tickets about missing namespaces dropped to zero, and every namespace on the cluster now had an owner.

> 💡 **What changed**
> 
> Nothing new was installed. Advik stopped creating namespaces in a way that skipped OpenShift's own defaults, and made sure the GitOps path carried the same defaults by hand.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: a project is a view of a namespace, there is only one object underneath.
- Reality: oc create namespace works for admins but skips the project template.
- Reality: plain namespaces from Git are fine if they carry quota, limits and bindings.
- Reality: deleting a project deletes its namespace and everything inside.

**❌ Cons**

- Myth: projects and namespaces are two separate objects you must keep in sync.
- Myth: any way of creating a namespace gives the same result.
- Myth: on OpenShift you must never create plain namespaces.
- Myth: deleting a project leaves the namespace behind.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Porting kubectl create namespace scripts as is | Developers get Forbidden, admins work around it | Use oc new-project for self service spaces |
| Creating namespaces by hand as cluster admin | No quota, no limits, no owner | Apply the same defaults from Git |
| Editing the template and expecting old projects to change | Only new projects get the new objects | Apply changes to existing namespaces separately |
| Removing the self-provisioners binding without the annotation | The cluster quietly restores it | Set autoupdate to false first |
| Granting cluster wide namespace list to developers | Everyone sees every team's spaces | Let them use oc get projects |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Project vs namespace? | Same object underneath; projects add metadata, filtered listing, request flow and a template |
| Why can developers create projects but not namespaces? | ProjectRequest plus self-provisioner role versus cluster scoped Namespace create |
| How do you give every new project a quota? | Custom project request template in openshift-config, set in project.config.openshift.io |
| How do you stop users creating projects? | Remove self-provisioner from system:authenticated:oauth and set autoupdate false |
| A namespace from GitOps has no quota. Why? | Namespace create skips the template; Git must hold the defaults |

#### A weak answer and a strong one

> A project is the OpenShift name for a namespace. They are basically the same thing.

> Underneath they are the same namespace, but a project adds a request flow, filtered listing and a template. oc new-project sends a ProjectRequest, so a developer with self-provisioner gets admin, a quota and limits automatically. oc create namespace skips all that. On a migration I found 12 hand made namespaces with no quota after a load test evicted production pods, so I fixed the template and moved shared namespaces to GitOps with their defaults in the same commit.

The first answer is not wrong, but it misses the part that causes real outages: how the namespace was created decides what protection it has.

---

## 11. Try This Today

- **Free cluster:** use OpenShift Local with `crc start`, or the free Red Hat Developer Sandbox for the parts that need no admin rights.
- **Compare:** run `oc new-project demo-a`, then as kubeadmin `oc create namespace demo-b`. Compare `oc get namespace demo-a demo-b -o yaml` and `oc get rolebindings -n demo-a` against demo-b.
- **Template:** on OpenShift Local, add a ResourceQuota to the bootstrap template, apply it, create `demo-c` and run `oc describe quota -n demo-c`.
- **Clean up:** `oc delete project demo-a demo-b demo-c`.

---

## 12. Key Takeaways

- Every project is a namespace; the project API adds metadata, filtered listing and a request flow.
- oc new-project runs the project request template, while oc create namespace skips it.
- The self-provisioner role decides who may request projects, and it is open to all OAuth users by default.
- A custom template in openshift-config is the place for default quotas, limits, bindings and policies.
- Plain namespaces from GitOps are fine when Git carries the same defaults.
- Next up is **Nodes**, which looks at the machines under all these projects and how OpenShift keeps them healthy.
