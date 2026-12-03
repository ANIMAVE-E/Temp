# Cluster policies

*OpenShift › Cluster Administration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cluster-policies

Esha was the only platform engineer at a health tech company in Hyderabad that processed insurance claims for 400 hospitals. Nine product teams, about 70 developers, shared one OpenShift 4.17 cluster with 12 worker nodes. For a year the rule was simple: anyone could create a project and run anything. It felt fast, until one Thursday in March.

At 7:05 PM a developer deployed a test job with no memory limit. It grew to 30 GB on one node, and the kernel started killing pods, including two replicas of the claims API. Hospitals saw errors for 26 minutes. During the review Esha counted 63 projects, 21 of them named things like `test2` or `rahul-try`, images pulled from 14 random public registries, and 38 Deployments using the `:latest` tag. The CTO asked for one thing: guardrails that work without a meeting every time.

![Map of this topic. A black header node called Cluster policies points to a dashed box with six parts. Where rules apply, RBAC, admission and nodes, in yellow. Custom rules with CEL admission policies, in yellow. Who makes projects, access and templates. Safe rollout, warn first then deny. Images and quotas, registries and team limits. And interview questions, what they really ask, in grey.](../images/openshift-cluster-policies/1796030209323-326194395.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cluster Policies Are

> 💡 **In one line**
> 
> Cluster policies are the cluster wide rules a cluster admin sets once, such as who may create projects, which registries images may come from, how much each team may use and what a workload must look like, so that every project follows them automatically.

In OpenShift these rules are not one feature. They are spread across a few cluster scoped resources, each owned by an operator: the `Project` and `Image` config resources, RBAC bindings, Security Context Constraints, `ClusterResourceQuota` and Kubernetes admission policies. Learning where each kind of rule lives is most of the skill.

This lesson is about rules inside one cluster. When you manage many clusters, Red Hat Advanced Cluster Management pushes policies to all of them, and that is covered later in the multi cluster module.

---

## 2. Where Each Rule Is Checked

Every request passes through the same checkpoints. Knowing them tells you where to put a rule.

![Request flow from top to bottom. A developer runs oc apply for a new Deployment. RBAC checks whether this user is allowed at all. Admission, in yellow, runs SCC, quota and admission policies. The object is stored in etcd and the scheduler places the pod. The node pulls the image, and the registry policy is checked here, in yellow. Finally the pod runs inside every guardrail, the black final node.](../images/openshift-cluster-policies/1796030210776-540231028.png)

*Most cluster policies act at admission time. The registry policy acts later, on the node.*

| Rule you want | OpenShift tool | Checked at |
|---|---|---|
| Only the platform team creates projects | self-provisioners ClusterRoleBinding | RBAC |
| Every new project gets default limits | Project request template | Project creation |
| Images only from approved registries | Image config, allowedRegistries | Node, at image pull |
| A team gets at most 96 GiB across its projects | ClusterResourceQuota | Admission |
| No privileged or root containers | SCC restricted-v2 and Pod Security Admission | Admission |
| No :latest tags, required labels and so on | ValidatingAdmissionPolicy | Admission |

Pod security already has strong defaults, so Esha left it mostly alone. Every pod is admitted under a Security Context Constraint, and ordinary workloads get `restricted-v2`: no root user, no privileged mode, no host network, and a random user ID from the project's range. On top of that, Pod Security Admission labels are synced on each project. The policy work here is about discipline: never grant `anyuid` or `privileged` to a whole project to make one image work, and check who holds them with `oc adm policy who-can use scc privileged`.

Order matters too. A request that RBAC rejects never reaches admission, and a pod that admission rejects never reaches a node. So when a developer reports "my deploy failed", the error text tells you which checkpoint said no: *forbidden: User cannot create* is RBAC, *exceeded quota* or *denied request* is admission, and *rejected by policy* during a pull is the node.

---

## 3. Who Creates Projects and What They Get

#### Turning off self service projects

By default the `self-provisioners` binding lets every logged in user create projects. Esha removed it and told the cluster not to add it back on upgrade.

```bash
oc describe clusterrolebinding.rbac self-provisioners
oc patch clusterrolebinding.rbac self-provisioners -p '{"subjects": null}'
oc patch clusterrolebinding.rbac self-provisioners \
  -p '{"metadata": {"annotations": {"rbac.authorization.kubernetes.io/autoupdate": "false"}}}'
```

*Without the autoupdate annotation set to false, the API server restores the default subjects on restart.*

The describe output before the change, on Esha's cluster:

```plaintext
Name:         self-provisioners
Labels:       <none>
Annotations:  rbac.authorization.kubernetes.io/autoupdate: true
Role:
  Kind:  ClusterRole
  Name:  self-provisioner
Subjects:
  Kind   Name                        Namespace
  ----   ----                        ---------
  Group  system:authenticated:oauth
```

#### A project template with defaults

Every new project is created from a template. Esha generated the default one and added a `LimitRange`, so containers without limits get sensible ones.

```bash
oc adm create-bootstrap-project-template -o yaml > template.yaml
oc create -f template.yaml -n openshift-config
oc edit project.config.openshift.io/cluster
```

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
          max:
            memory: 4Gi
parameters:
  - name: PROJECT_NAME
  - name: PROJECT_DISPLAYNAME
  - name: PROJECT_DESCRIPTION
  - name: PROJECT_ADMIN_USER
  - name: PROJECT_REQUESTING_USER
```

*The first two objects come from the bootstrap template. The LimitRange is the addition: default requests and limits, and a 4 GiB ceiling per container.*

```yaml
apiVersion: config.openshift.io/v1
kind: Project
metadata:
  name: cluster
spec:
  projectRequestTemplate:
    name: project-request
  projectRequestMessage: "Projects are created by the platform team. Raise a PLAT ticket."
```

*The message is what a developer sees when `oc new-project` is refused.*

> **Note**
> 
> The template only applies to projects created through a project request, such as `oc new-project`. `oc adm new-project` skips the template, so use `oc new-project` even as an admin.

---

## 4. Which Images Are Allowed

The cluster `Image` config resource controls registries for the whole cluster. With `allowedRegistries`, CRI-O on every node refuses to pull from anywhere else.

```yaml
apiVersion: config.openshift.io/v1
kind: Image
metadata:
  name: cluster
spec:
  registrySources:
    allowedRegistries:
      - quay.io
      - registry.redhat.io
      - registry.access.redhat.com
      - image-registry.openshift-image-registry.svc:5000
      - harbor.medi.internal
```

*Keep the Red Hat registries and the internal registry in the list. Without them, cluster components and builds stop pulling their own images.*

The Machine Config Operator writes the new policy to every node, pool by pool. Watch `oc get mcp` until both pools show UPDATED as True. After that, a pod using a blocked image fails with an event like this one from Esha's cluster:

```plaintext
Warning  Failed  12s  kubelet  Failed to pull image "docker.io/library/nginx:1.27": SignatureValidationFailed: Source image rejected: Running image docker://docker.io/library/nginx:1.27 is rejected by policy.
```

---

## 5. How Much Each Team Can Use

A normal `ResourceQuota` covers one namespace. The claims team had three projects, so Esha used a `ClusterResourceQuota`, which spans every project with a matching label.

```yaml
apiVersion: quota.openshift.io/v1
kind: ClusterResourceQuota
metadata:
  name: team-claims
spec:
  selector:
    labels:
      matchLabels:
        team: claims
  quota:
    hard:
      pods: "60"
      requests.cpu: "24"
      requests.memory: 96Gi
```

```bash
oc label namespace claims-dev claims-uat claims-prod team=claims
oc describe clusterresourcequota team-claims
```

```plaintext
Name:		team-claims
Created:	3 minutes ago
Labels:		<none>
Annotations:	<none>
Namespace Selector: ["claims-dev" "claims-prod" "claims-uat"]
Label Selector: team=claims
AnnotationSelector: map[]
Resource		Used	Hard
--------		----	----
pods			41	60
requests.cpu		14500m	24
requests.memory		61Gi	96Gi
```

Once the team reaches 96 GiB of requested memory, new pods in any of the three projects are rejected at admission with a clear quota error, instead of starving a node at 7 PM.

---

## 6. Custom Rules With ValidatingAdmissionPolicy

Some rules are specific to your company, like banning `:latest`. Since Kubernetes 1.30, which OpenShift 4.17 is based on, `ValidatingAdmissionPolicy` is generally available. You write the rule in CEL, a small expression language, and the API server checks it with no webhook to run.

```yaml
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicy
metadata:
  name: no-latest-tag
spec:
  failurePolicy: Fail
  matchConstraints:
    resourceRules:
      - apiGroups: ["apps"]
        apiVersions: ["v1"]
        operations: ["CREATE", "UPDATE"]
        resources: ["deployments"]
  validations:
    - expression: "object.spec.template.spec.containers.all(c, !c.image.endsWith(':latest'))"
      message: "Images must use a fixed tag or digest, not :latest."
---
apiVersion: admissionregistration.k8s.io/v1
kind: ValidatingAdmissionPolicyBinding
metadata:
  name: no-latest-tag-binding
spec:
  policyName: no-latest-tag
  validationActions: ["Warn", "Audit"]
  matchResources:
    namespaceSelector:
      matchExpressions:
        - key: team
          operator: Exists
```

*The policy holds the rule. The binding decides where it applies (only namespaces with a team label, so openshift-* projects are untouched) and what happens on failure.*

The expression reads like plain English: for *all* containers `c` in the pod template, the image must not end with `:latest`. One gap remains. An image with no tag at all, like `nginx`, also means latest. A stricter rule checks that each image contains `@sha256:` or has a colon and tag after the last slash; start simple and tighten once teams are used to it.

- **Warn:** the request succeeds, and the user sees a warning line in their terminal.
- **Audit:** the failure is written to the API audit log for you to review.
- **Deny:** the request is rejected. Deny cannot be combined with Warn.

With Warn, a developer in claims-dev sees this and the Deployment is still created:

```plaintext
Warning: Validation failed for ValidatingAdmissionPolicy 'no-latest-tag' with binding 'no-latest-tag-binding': Images must use a fixed tag or digest, not :latest.
deployment.apps/web created
```

> 💡 **Why not just Deny on day one**
> 
> A policy that suddenly blocks 38 Deployments turns the next release night into an outage you caused. Warn and Audit tell you exactly who breaks the rule, so teams can fix their manifests first. Deny becomes a one line change nobody notices.

---

## 7. Esha's Rollout, Done Properly

![Rollout flow in two rows. Top row from left to right: policy in Git, reviewed like code. Warn and Audit, nothing blocked yet, in yellow. Read the warnings and list the offending teams. Then down to the second row: teams fix their manifests with fixed tags and limits. Switch to Deny with one binding patch, in yellow. Guardrail live with no surprise outages, the black final node.](../images/openshift-cluster-policies/1796030212150-808095108.png)

*Every guardrail goes through the same two stage rollout.*

1. **Week 1:** remove self-provisioners, set the project template and message, and archive the 21 abandoned projects after asking their owners.
2. **Week 1:** label every project with its team and create one ClusterResourceQuota per team.
3. **Week 2:** move the 14 public images into Harbor, then set allowedRegistries and watch `oc get mcp`.
4. **Week 2:** apply the no-latest-tag policy with Warn and Audit, and share the list of warnings with each team.
5. **Week 4:** once warnings reach zero, switch the binding to Deny.

```bash
oc patch validatingadmissionpolicybinding no-latest-tag-binding --type=merge \
  -p '{"spec":{"validationActions":["Deny"]}}'
oc create deployment web --image=harbor.medi.internal/claims/web:latest -n claims-dev
```

```plaintext
error: failed to create deployment: deployments.apps "web" is forbidden: ValidatingAdmissionPolicy 'no-latest-tag' with binding 'no-latest-tag-binding' denied request: Images must use a fixed tag or digest, not :latest.
```

Two months later, the cluster had 39 named projects, every team had a visible budget, and the 7 PM style incident had not repeated. Platform requests dropped too, because the rules explained themselves in error messages.

---

## 8. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: OpenShift policies live in several resources, each built for one kind of rule.
- Reality: ValidatingAdmissionPolicy covers many custom rules with no extra operator.
- Reality: a warn first rollout makes strict rules safe to introduce.
- Reality: a ClusterResourceQuota caps a team across all of its projects.

**❌ Cons**

- Myth: cluster policy means one big policy file somewhere.
- Myth: custom rules always need Gatekeeper or Kyverno.
- Myth: strict guardrails always slow developers down.
- Myth: quotas only work inside a single namespace.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Removing self-provisioners without the annotation | The default subjects come back on restart | Set autoupdate to false |
| allowedRegistries without Red Hat registries | Cluster operators and builds cannot pull images | Keep quay.io, registry.redhat.io and the internal registry |
| Policy bound to every namespace | openshift-* system pods get blocked | Bind with a namespaceSelector on team projects |
| Using oc adm new-project | The project template is skipped | Use oc new-project |
| Deny on day one | Live releases fail without warning | Warn and Audit first, then Deny |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you stop users creating projects? | Remove subjects from self-provisioners and set autoupdate to false |
| How do you give new projects defaults? | Project request template with LimitRange or quota, set in project.config |
| How do you restrict image sources? | allowedRegistries in the Image config, rolled out by MCO, keep system registries |
| Quota across several projects? | ClusterResourceQuota with a label or annotation selector |
| Custom rule without a webhook? | ValidatingAdmissionPolicy with CEL, binding with Warn, Audit or Deny |

#### A weak answer and a strong one

> We use RBAC to control what people can do, and if someone breaks something we remove their access.

> I split guardrails by where they are enforced. RBAC decides who creates projects, so I removed self-provisioners. A project template adds a LimitRange to every new project. The Image config restricts registries on the nodes. Each team has a ClusterResourceQuota across its projects. For company rules like no latest tags I use ValidatingAdmissionPolicy, rolled out with Warn and Audit first and switched to Deny once the warnings were zero.

The strong answer maps each rule to the right tool and shows a safe rollout, which is exactly what an interviewer wants from a cluster admin.

---

## 10. Try This Today

Use Red Hat OpenShift Local on your laptop; it is free with a Red Hat developer account and gives you cluster admin rights.

- **Projects:** remove self-provisioners, then log in as the developer user and confirm `oc new-project demo` shows your custom message.
- **Template:** add the LimitRange to the bootstrap template and check `oc get limitrange -n` on a new project.
- **Quota:** create a ClusterResourceQuota for two labelled projects and watch the Used column change as you scale a Deployment.
- **Admission:** apply the no-latest-tag policy with Warn, create a Deployment using nginx:latest, then switch to Deny and try again.

---

## 11. Key Takeaways

- Cluster policies are spread across several cluster scoped resources; learn which rule lives where.
- Remove self-provisioners with autoupdate set to false to control project creation.
- A project request template gives every new project default limits.
- allowedRegistries in the Image config restricts image sources on every node.
- ClusterResourceQuota caps a team across all of its projects.
- ValidatingAdmissionPolicy handles custom rules; roll out with Warn and Audit before Deny.
- Next up is **Machine API**, which explains how OpenShift creates, replaces and scales the machines underneath your nodes.
