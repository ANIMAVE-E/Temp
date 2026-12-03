# Writing custom Operators

*OpenShift › Operators*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-writing-custom-operators

Reyansh ran the platform team at a B2B analytics company in Hyderabad. Every new customer got their own tenant on the company's OpenShift cluster, and onboarding followed a 14 step wiki page: create a namespace, add a resource quota, add two network policies, bind the customer's admin group, label everything correctly. Each tenant took about 45 minutes, and sales was closing 30 new customers a month. That was more than 22 engineer hours a month spent copying YAML.

Then a quarterly security audit found that one tenant namespace had no network policy at all. Someone had skipped step 9. Pods from one customer could reach another customer's pods. Nothing leaked, but the audit report went to the CTO, and Reyansh was asked a simple question: why is this manual? The answer became the team's first custom Operator. A tenant would be one short YAML file, and the cluster would do the 14 steps itself, every time, without skipping any.

![Map of this topic. A black header node, Writing custom Operators, points to six parts. When to write one and which framework. Build and package, the image, bundle and OLM. Scaffolding with Operator SDK init. Reyansh's tenants, from 45 minutes to 20 seconds. Reconcile logic, watches and roles. And interview questions, what they ask.](../images/openshift-writing-custom-operators/1796023995861-509984499.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Custom Operator Really Is

> 💡 **In one line**
> 
> A custom Operator is your own controller plus your own CustomResourceDefinition, packaged so it can run on a cluster and keep a piece of your platform in the state your custom resources describe.

You have already used Operators from OperatorHub. Writing one means you become the vendor. You define a new API type, such as `Tenant`, and you write the logic that runs whenever a Tenant is created, changed or deleted. That logic is called **reconcile**: read the desired state from the custom resource, look at the actual state of the cluster, and make the two match.

Reconcile must be **idempotent**. It will run many times for the same object: on create, on every change, after an Operator restart and on a timer. Running it ten times must give the same result as running it once. Create if missing, update if different, otherwise do nothing.

---

## 2. Should You Write One, and in What?

An Operator is a long lived piece of software that your team must test, upgrade and support. Pick it only when simpler tools stop being enough.

| Need | Simpler tool that works | When an Operator wins |
|---|---|---|
| Install an app once | Helm chart or Kustomize | Rarely; a chart is enough |
| Keep config in Git | OpenShift GitOps (Argo CD) | When the config must react to live cluster state |
| Repeatable multi object setup | Template plus a pipeline | When people create it on demand, many times a month |
| Day 2 work: backups, failover, upgrades | Runbooks and cron jobs | Almost always; this is what Operators are for |

The Operator Framework describes five capability levels: Basic Install, Seamless Upgrades, Full Lifecycle, Deep Insights and Auto Pilot. Reyansh only needed level one, and that is a fine place to start.

| Framework | Language | Good fit |
|---|---|---|
| Operator SDK, Go plugin (built on Kubebuilder) | Go | Complex logic, high scale, most Red Hat and community Operators |
| Operator SDK, Ansible plugin | Ansible roles | Teams that already automate with Ansible |
| Operator SDK, Helm plugin | Helm chart | Turning an existing chart into a CR driven install |
| Java Operator SDK, often with Quarkus | Java | Java shops that want typed models |
| Kopf | Python | Small internal controllers and prototypes |

Reyansh's team wrote Ansible every day, so they chose the Ansible plugin. In Go, the same logic lives in a `Reconcile(ctx context.Context, req ctrl.Request) (ctrl.Result, error)` function, and the steps below are almost the same apart from the language.

---

## 3. Scaffolding With the Operator SDK

The `operator-sdk` CLI generates the project skeleton. Install it from the Operator SDK releases page on a Linux or macOS machine with Docker or Podman available.

```bash
mkdir tenant-operator
cd tenant-operator
operator-sdk init --plugins=ansible --domain=example.com
operator-sdk create api --group=platform --version=v1alpha1 --kind=Tenant --generate-role
```

*`init` creates the project; `create api` adds the Tenant kind and an empty Ansible role for it.*

The full API group becomes `platform.example.com` and the version `v1alpha1`. Use a domain your company owns so your API names never clash with anyone else's. The generated project looks like this, trimmed to the parts you will touch.

```plaintext
tenant-operator/
  Dockerfile
  Makefile
  PROJECT
  watches.yaml
  requirements.yml
  config/
    crd/        the Tenant CRD
    manager/    the Operator Deployment
    rbac/       roles the Operator runs with
    samples/    an example Tenant
    manifests/  OLM bundle base
  roles/
    tenant/     your reconcile logic
  molecule/     tests
```

---

## 4. The CRD, the Sample and watches.yaml

`watches.yaml` is the heart of an Ansible based Operator. It says which kind to watch and which role to run for it.

```yaml
---
- version: v1alpha1
  group: platform.example.com
  kind: Tenant
  role: tenant
  reconcilePeriod: 10m
  finalizer:
    name: platform.example.com/finalizer
    vars:
      state: absent

```

*Run the tenant role for every Tenant, recheck each one every 10 minutes, and run the role with state absent before deletion.*

- **reconcilePeriod:** forces a rerun even when nothing changed, so a quota someone deleted by hand comes back within 10 minutes.
- **finalizer:** makes the Operator add a finalizer to each Tenant. On delete, the role runs again with `state: absent` before the object goes away, so the tenant namespace is cleaned up too.

A tenant request is now this short.

```yaml
apiVersion: platform.example.com/v1alpha1
kind: Tenant
metadata:
  name: acme
  namespace: platform-tenants
spec:
  cpuQuota: "8"
  memoryQuota: 16Gi
  adminGroup: acme-admins

```

*config/samples/platform_v1alpha1_tenant.yaml*

> **Note**
> 
> The Ansible plugin generates a CRD that accepts any fields under spec. Before going live, add a real schema with required fields and types in `config/crd/bases`, so a typo like `memoryQouta` is rejected by the API server instead of silently ignored. The next topics on CRDs show how.

---

## 5. Writing the Reconcile Logic

![The reconcile loop in two rows. First row, left to right: Tenant CR, oc apply acme. Watch event, the manager queues it. Ansible role runs, with spec as vars, highlighted in yellow. Second row: Desired state, namespace, quota and policy, highlighted in yellow. Status updated, Successful True. Requeue every 10 minutes, the black final node.](../images/openshift-writing-custom-operators/1796023996644-142861443.png)

*Every change, restart or timer runs the same role. That is why it must be idempotent.*

The Ansible Operator passes the custom resource's spec to the role as variables, converted from camelCase to snake_case. So `spec.cpuQuota` becomes `cpu_quota`. The object's own name and namespace arrive as `ansible_operator_meta.name` and `ansible_operator_meta.namespace`.

```yaml
---
- name: Work out names and state
  ansible.builtin.set_fact:
    tenant_ns: "tenant-{{ ansible_operator_meta.name }}"
    tenant_state: "{{ state | default('present') }}"

- name: Tenant namespace
  kubernetes.core.k8s:
    state: "{{ tenant_state }}"
    definition:
      apiVersion: v1
      kind: Namespace
      metadata:
        name: "{{ tenant_ns }}"
        labels:
          platform.example.com/tenant: "{{ ansible_operator_meta.name }}"

- name: Resource quota
  when: tenant_state == 'present'
  kubernetes.core.k8s:
    state: present
    definition:
      apiVersion: v1
      kind: ResourceQuota
      metadata:
        name: tenant-quota
        namespace: "{{ tenant_ns }}"
      spec:
        hard:
          requests.cpu: "{{ cpu_quota }}"
          requests.memory: "{{ memory_quota }}"

- name: Network isolation
  when: tenant_state == 'present'
  kubernetes.core.k8s:
    state: present
    definition:
      apiVersion: networking.k8s.io/v1
      kind: NetworkPolicy
      metadata:
        name: "{{ item.name }}"
        namespace: "{{ tenant_ns }}"
      spec:
        podSelector: {}
        ingress:
          - from:
              - "{{ item.peer }}"
  loop:
    - name: allow-same-namespace
      peer:
        podSelector: {}
    - name: allow-from-openshift-ingress
      peer:
        namespaceSelector:
          matchLabels:
            policy-group.network.openshift.io/ingress: ""

- name: Tenant admins
  when: tenant_state == 'present'
  kubernetes.core.k8s:
    state: present
    definition:
      apiVersion: rbac.authorization.k8s.io/v1
      kind: RoleBinding
      metadata:
        name: tenant-admins
        namespace: "{{ tenant_ns }}"
      roleRef:
        apiGroup: rbac.authorization.k8s.io
        kind: ClusterRole
        name: admin
      subjects:
        - apiGroup: rbac.authorization.k8s.io
          kind: Group
          name: "{{ admin_group }}"

```

*roles/tenant/tasks/main.yml: each task uses kubernetes.core.k8s with state present, which creates or patches and does nothing when already correct.*

The Operator also needs permission to create these objects. The generated ClusterRole only covers the Tenant kind, so Reyansh added rules in `config/rbac/role.yaml`.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: manager-role
rules:
  - apiGroups: ["platform.example.com"]
    resources: ["tenants", "tenants/status", "tenants/finalizers"]
    verbs: ["create", "delete", "get", "list", "patch", "update", "watch"]
  - apiGroups: [""]
    resources: ["namespaces", "resourcequotas"]
    verbs: ["create", "delete", "get", "list", "patch", "update", "watch"]
  - apiGroups: ["networking.k8s.io"]
    resources: ["networkpolicies"]
    verbs: ["create", "delete", "get", "list", "patch", "update", "watch"]
  - apiGroups: ["rbac.authorization.k8s.io"]
    resources: ["rolebindings"]
    verbs: ["create", "delete", "get", "list", "patch", "update", "watch"]
  - apiGroups: ["rbac.authorization.k8s.io"]
    resources: ["clusterroles"]
    verbs: ["bind"]
    resourceNames: ["admin"]

```

*The last rule matters: to create a RoleBinding to the admin ClusterRole, the Operator needs the bind verb on it, because Kubernetes blocks privilege escalation.*

---

## 6. Run, Build, Deploy and Package

While developing, run the Operator on your laptop against a test cluster you are logged in to. It uses your kubeconfig.

```bash
make install
make run
```

*`make install` applies the CRD; `make run` starts the Operator locally and prints its logs.*

When it works, build an image, push it to a registry such as Quay, and deploy it into the cluster.

```bash
make docker-build docker-push IMG=quay.io/yourorg/tenant-operator:v0.1.0
make deploy IMG=quay.io/yourorg/tenant-operator:v0.1.0
oc get pods -n tenant-operator-system
```

```plaintext
NAME                                                  READY   STATUS    RESTARTS   AGE
tenant-operator-controller-manager-6f9c8d7b54-x2kqp   1/1     Running   0          48s
```

For real distribution across clusters, package the Operator for OLM. A **bundle** image carries the CSV, CRD and RBAC; a **catalog** lists bundle versions; OLM installs from the catalog just like any OperatorHub Operator.

![Packaging flow in two rows. First row: Source repo with role, CRD and RBAC. Operator image, pushed with make docker-push. Bundle image with the CSV and CRD, highlighted in yellow. Second row: Catalog, which lists bundle versions, highlighted in yellow. OLM installs it through a Subscription. Tenants reconciled on every cluster, the black final node.](../images/openshift-writing-custom-operators/1796023997679-665361648.png)

*The same OLM chain from the troubleshooting lesson, now with your Operator in it.*

```bash
make bundle IMG=quay.io/yourorg/tenant-operator:v0.1.0 VERSION=0.1.0
make bundle-build bundle-push BUNDLE_IMG=quay.io/yourorg/tenant-operator-bundle:v0.1.0
operator-sdk bundle validate ./bundle
operator-sdk run bundle quay.io/yourorg/tenant-operator-bundle:v0.1.0 -n tenant-operator
```

*`make bundle` asks for CSV details like display name the first time. `run bundle` installs through OLM for testing.*

---

## 7. Reyansh's Tenant Operator in Production

Here is how onboarding works now. The outputs are from an OpenShift 4.16 cluster; yours will differ in names and ages.

1. **Sales ops opens a pull request** adding a ten line Tenant file to the platform Git repository.
2. **Argo CD applies it** to the `platform-tenants` namespace after one approval.
3. **The Operator reconciles** and creates the namespace, quota, both network policies and the admin binding.
4. **Status confirms it**, and a dashboard lists any Tenant whose Successful condition is not True.
5. **Drift heals itself:** if anyone deletes a network policy, the 10 minute reconcile puts it back.

```bash
oc get resourcequota,networkpolicy -n tenant-acme
oc get tenant acme -n platform-tenants \
  -o jsonpath='{range .status.conditions[*]}{.type}={.status} {.message}{"\n"}{end}'
```

```plaintext
NAME                         AGE   REQUEST                                     LIMIT
resourcequota/tenant-quota   19s   requests.cpu: 0/8, requests.memory: 0/16Gi

NAME                                                           POD-SELECTOR   AGE
networkpolicy.networking.k8s.io/allow-from-openshift-ingress   <none>         18s
networkpolicy.networking.k8s.io/allow-same-namespace           <none>         18s

Running=True Awaiting next reconciliation
Successful=True Last reconciliation succeeded
```

> 💡 **What changed**
> 
> Onboarding went from 45 minutes of manual steps to about 20 seconds after merge, and the next audit found zero tenants without network policies. The Operator did not make anyone faster at typing. It removed the typing, and it keeps checking every tenant forever.

---

## 8. Common Myths

**✅ Pros**

- Reality: Ansible and Helm based Operators let teams ship useful Operators without writing Go.
- Reality: a level one Operator that installs and heals config is already valuable.
- Reality: many needs are met by Helm or GitOps; write an Operator only for live, repeated logic.
- Reality: reconcile runs many times, so idempotent logic matters more than clever logic.

**❌ Cons**

- Myth: you must be a Go expert to write an Operator.
- Myth: an Operator is useless unless it reaches Auto Pilot.
- Myth: every internal app deserves its own Operator.
- Myth: reconcile runs once when the object is created.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using shell commands in the role | Reruns create duplicates or fail | Use kubernetes.core.k8s with state present |
| Leaving the CRD schema open | Typos in spec are silently ignored | Add types and required fields to the CRD |
| Forgetting RBAC for child objects | Reconcile fails with forbidden errors | Add a rule for every kind the role touches |
| No finalizer for cluster scoped children | Deleting a Tenant leaves its namespace behind | Use a finalizer that runs cleanup |
| Testing only with make run | Image or RBAC problems appear in production | Test the built image with make deploy and run bundle |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| When would you write an Operator instead of a Helm chart? | Repeated on demand creation, live state, day 2 tasks |
| What does reconcile mean? | Compare desired and actual state, act to close the gap, idempotent |
| Which frameworks can you use? | Operator SDK with Go, Ansible or Helm; Java Operator SDK; Kopf |
| Why use a finalizer? | Run cleanup before delete, especially for resources an owner reference cannot cover |
| How do you ship an Operator to many clusters? | Operator image, bundle with CSV, catalog, OLM Subscription |

#### A weak answer and a strong one

> An Operator is a program that runs in Kubernetes and creates things automatically.

> An Operator pairs a CRD with a controller whose reconcile loop makes the cluster match each custom resource. I built a Tenant Operator with the Operator SDK Ansible plugin: watches.yaml maps the Tenant kind to a role, the role uses kubernetes.core.k8s so it is idempotent, a finalizer cleans up the namespace on delete, and we ship it as an OLM bundle. It cut onboarding from 45 minutes to seconds and fixed a missing network policy problem.

The strong answer names the moving parts, explains why idempotency and finalizers matter, and ties the work to a measurable result.

---

## 11. Try This Today

Build a tiny Operator in about an hour, free, on OpenShift Local or any local Kubernetes cluster such as kind.

- **Scaffold:** install `operator-sdk`, then run the init and create api commands from section 3 with your own kind name.
- **Add one task:** make the role create a single ConfigMap whose data comes from a spec field, using `kubernetes.core.k8s`.
- **Run it:** `make install` and `make run`, then apply the sample and check that the ConfigMap appears.
- **Prove idempotency:** delete the ConfigMap by hand and watch the Operator recreate it on the next reconcile.

---

## 12. Key Takeaways

- A custom Operator is your own CRD plus a controller that reconciles it, again and again.
- Write one only for logic that must react to live state or run on demand many times.
- The Operator SDK supports Go, Ansible and Helm; pick the language your team already knows.
- Keep reconcile idempotent, give the Operator exact RBAC, and add finalizers for cleanup.
- Ship it through OLM as an image, a bundle and a catalog, the same chain every Operator uses.
- Next up is **CRD**, which explains how CustomResourceDefinitions define new API types, with schemas, validation and printer columns.
