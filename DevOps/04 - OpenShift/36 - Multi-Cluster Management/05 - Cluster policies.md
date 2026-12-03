# Cluster policies

*OpenShift › Multi-Cluster Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cluster-policies-2

Kartik was an SRE at an e-commerce company in Hyderabad, three weeks before the Diwali sale. The company ran fourteen OpenShift clusters, all imported into an ACM hub. The security team ran a pre sale audit and came back with a long list. Five of the fourteen clusters still had the `kubeadmin` secret, the bootstrap login that should be deleted once a real identity provider is set up. Twenty three team namespaces had no LimitRange, so pods could start without any CPU or memory limits.

The second finding was not theory. During a load test the week before, one recommendation pod with no limits had grown to 14 GB of memory, starved a worker node and caused 1,200 checkout requests to fail in nine minutes. Kartik's first plan was a shell script that looped over fourteen kubeconfigs. Then a senior engineer asked a simple question: who will run that script next month, and on the fifteenth cluster?

The answer was **cluster policies**: rules written once on the hub that every matching cluster checks, reports on and, when you choose, fixes by itself.

![Map of this topic. At the top is a black header node, Cluster policies, pointing to six parts. What a policy is, one rule for many clusters. Inform or enforce, report or fix. Building blocks: Policy, Placement and PlacementBinding. Certificates and operators, the other policy types. How policies travel from the hub to every cluster. And interview questions, what they really ask.](../images/openshift-cluster-policies-2/1796029679785-800603012.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Cluster Policy Is

> 💡 **In one line**
> 
> A cluster policy in ACM is a Policy resource on the hub that describes the desired state of something on managed clusters, such as an object that must exist or must not exist, and is placed on a chosen set of clusters, which then report whether they comply and optionally fix themselves.

ACM calls this area **governance**. The idea is close to GitOps, with one important difference. GitOps pushes manifests and keeps them in sync. A policy describes a rule and reports compliance per cluster, so the security team gets a live answer to the question "which clusters break this rule right now?" without logging in anywhere.

---

## 2. The Building Blocks

| Resource | API group | What it does |
|---|---|---|
| Policy | policy.open-cluster-management.io/v1 | Wraps one or more policy templates and sets inform or enforce |
| ConfigurationPolicy | policy.open-cluster-management.io/v1 | Template that checks Kubernetes objects with musthave, mustnothave or mustonlyhave |
| CertificatePolicy | policy.open-cluster-management.io/v1 | Template that flags certificates close to expiry |
| OperatorPolicy | policy.open-cluster-management.io/v1beta1 | Template that installs or checks an operator through OLM |
| Placement | cluster.open-cluster-management.io/v1beta1 | Chooses clusters by cluster set and labels |
| PlacementBinding | policy.open-cluster-management.io/v1 | Connects a Placement to one or more Policies |

Keep policies in their own namespace on the hub, such as `platform-policies`, never inside a managed cluster's namespace. The namespace also needs a `ManagedClusterSetBinding` for each cluster set its placements use, as you saw in the previous topic.

---

## 3. How a Policy Travels to Every Cluster

![Policy flow in two rows. First row, left to right: a Policy in the platform-policies namespace, then a PlacementBinding that links it to a Placement and so picks the clusters, then the propagator, highlighted in yellow, which makes one copy per cluster in each cluster namespace on the hub. An arrow goes down to the second row: the policy framework addon syncs the copy to the managed cluster, then the config policy controller, highlighted in yellow, checks live objects, then the status on the hub, Compliant or not, in black.](../images/openshift-cluster-policies-2/1796029681054-155377657.png)

*You write one Policy. ACM makes a copy per cluster and gathers the results.*

- **Propagator:** on the hub, it reads the Placement decision and creates a replicated policy named `platform-policies.policy-remove-kubeadmin` in each chosen cluster namespace.
- **Governance policy framework:** an addon on each managed cluster that pulls its replicated policies and sends status back.
- **Config policy controller:** another addon that evaluates ConfigurationPolicy templates against the live cluster and, in enforce mode, creates, patches or deletes objects.

---

## 4. Your First Policy: Remove kubeadmin

Kartik started with the easiest finding. All clusters already used the company's single sign on, so `kubeadmin` was only a risk. The policy says the secret must not exist, and starts in inform mode.

```yaml
apiVersion: policy.open-cluster-management.io/v1
kind: Policy
metadata:
  name: policy-remove-kubeadmin
  namespace: platform-policies
  annotations:
    policy.open-cluster-management.io/standards: NIST SP 800-53
    policy.open-cluster-management.io/categories: AC Access Control
    policy.open-cluster-management.io/controls: AC-2 Account Management
spec:
  remediationAction: inform
  disabled: false
  policy-templates:
    - objectDefinition:
        apiVersion: policy.open-cluster-management.io/v1
        kind: ConfigurationPolicy
        metadata:
          name: remove-kubeadmin
        spec:
          remediationAction: inform
          severity: high
          object-templates:
            - complianceType: mustnothave
              objectDefinition:
                apiVersion: v1
                kind: Secret
                metadata:
                  name: kubeadmin
                  namespace: kube-system
---
apiVersion: cluster.open-cluster-management.io/v1beta1
kind: Placement
metadata:
  name: placement-all-prod
  namespace: platform-policies
spec:
  clusterSets:
    - prod
  predicates:
    - requiredClusterSelector:
        labelSelector:
          matchExpressions:
            - key: env
              operator: In
              values:
                - prod
---
apiVersion: policy.open-cluster-management.io/v1
kind: PlacementBinding
metadata:
  name: binding-remove-kubeadmin
  namespace: platform-policies
placementRef:
  name: placement-all-prod
  apiGroup: cluster.open-cluster-management.io
  kind: Placement
subjects:
  - name: policy-remove-kubeadmin
    apiGroup: policy.open-cluster-management.io
    kind: Policy
```

*Policy, Placement and PlacementBinding. The annotations map the rule to a control in a standard, which is what auditors want to see.*

A minute after applying it, Kartik checked the result on the hub. The output below is from a hub running ACM 2.14; your names and ages will differ.

```bash
oc get policies -n platform-policies
oc get policy policy-remove-kubeadmin -n platform-policies -o jsonpath='{range .status.status[*]}{.clustername}{"  "}{.compliant}{"\n"}{end}'
```

```plaintext
NAME                      REMEDIATION ACTION   COMPLIANCE STATE   AGE
policy-remove-kubeadmin   inform               NonCompliant       2m
prod-hyd-01  Compliant
prod-hyd-02  NonCompliant
prod-hyd-03  Compliant
prod-blr-01  NonCompliant
prod-blr-02  Compliant
```

The policy shows NonCompliant if even one cluster breaks the rule. The per cluster list tells you exactly where to look.

---

## 5. Inform Versus Enforce

Every policy runs in one of two modes. In `inform` mode the controller only reports. In `enforce` mode it changes the cluster to match the template. A `remediationAction` set on the Policy overrides the value inside its templates, so you can flip a whole policy with one field.

![Evaluation flow from top to bottom. The controller reads the cluster every evaluation interval. A yellow decision asks: does it match the template? If yes, the result is Compliant and nothing is done. If no, a second yellow decision asks for the remediationAction. With inform, the result is NonCompliant, reported but not changed, shown in grey. With enforce, the controller fixes it and the result becomes Compliant, shown in black.](../images/openshift-cluster-policies-2/1796029682329-845462703.png)

*Inform tells you. Enforce fixes it for you.*

| complianceType | Meaning | Example |
|---|---|---|
| musthave | The object must exist and contain at least these fields | Every team namespace has a LimitRange |
| mustnothave | An object matching this must not exist | No kubeadmin secret in kube-system |
| mustonlyhave | The object must exist with exactly these fields, extras removed | A ConfigMap that must match Git exactly |

> 💡 **Always inform first**
> 
> Enforce can delete or rewrite objects on fourteen clusters in one minute. Kartik ran every new policy in inform mode for at least a day, read the NonCompliant list, confirmed each fix was safe, and only then switched to enforce. That one habit prevents most governance outages.

---

## 6. A Policy That Fixes Namespaces

The LimitRange finding needed a policy that works across many namespaces. `namespaceSelector` picks namespaces by name pattern, and `evaluationInterval` controls how often each cluster checks.

```yaml
apiVersion: policy.open-cluster-management.io/v1
kind: Policy
metadata:
  name: policy-team-limitrange
  namespace: platform-policies
  annotations:
    policy.open-cluster-management.io/standards: NIST SP 800-53
    policy.open-cluster-management.io/categories: SC System and Communications Protection
    policy.open-cluster-management.io/controls: SC-6 Resource Availability
spec:
  remediationAction: enforce
  disabled: false
  policy-templates:
    - objectDefinition:
        apiVersion: policy.open-cluster-management.io/v1
        kind: ConfigurationPolicy
        metadata:
          name: team-limitrange
        spec:
          remediationAction: enforce
          severity: medium
          evaluationInterval:
            compliant: 10m
            noncompliant: 30s
          namespaceSelector:
            include:
              - team-*
            exclude:
              - team-sandbox
          object-templates:
            - complianceType: musthave
              objectDefinition:
                apiVersion: v1
                kind: LimitRange
                metadata:
                  name: default-limits
                spec:
                  limits:
                    - type: Container
                      default:
                        cpu: 500m
                        memory: 512Mi
                      defaultRequest:
                        cpu: 100m
                        memory: 256Mi
```

*Every namespace starting with `team-`, except the sandbox, gets a LimitRange. A new team namespace is fixed within 30 seconds of the next check.*

Bind it with another PlacementBinding pointing at the same `placement-all-prod`. One Placement can serve many policies.

---

## 7. Certificate and Operator Policies

An expired ingress certificate is one of the most common fleet outages, and a `CertificatePolicy` catches it weeks early. It scans TLS secrets in the selected namespaces and reports any that expire sooner than `minimumDuration`. Certificate policies only inform; they cannot renew a certificate for you.

```yaml
apiVersion: policy.open-cluster-management.io/v1
kind: CertificatePolicy
metadata:
  name: ingress-cert-expiry
spec:
  namespaceSelector:
    include:
      - openshift-ingress
  remediationAction: inform
  severity: high
  minimumDuration: 720h
```

*This goes inside a Policy's `policy-templates` like the ConfigurationPolicy above. 720h is 30 days of warning.*

An `OperatorPolicy` template manages an operator through OLM on each cluster: which channel, which version and whether upgrades are approved. Teams use it to roll out an operator such as the Compliance Operator to a whole fleet with one object. For large sets of policies, many teams generate them from plain manifests in Git with the **PolicyGenerator** Kustomize plugin and deliver them through OpenShift GitOps.

> **Note**
> 
> Severity does not change behaviour. It only labels how serious a violation is, so dashboards and alerts can sort critical findings first.

---

## 8. Kartik's Rollout, Done Properly

1. **Created a policy namespace**, `platform-policies`, with a ManagedClusterSetBinding to the `prod` set.
2. **Applied both policies in inform mode** and one shared Placement for `env=prod`.
3. **Read the NonCompliant clusters**: five for kubeadmin, eleven clusters for LimitRanges.
4. **Checked with each team** that the default limits of 500m CPU and 512Mi memory suited their pods, and raised them for two Java services.
5. **Switched to enforce**, one policy at a time, and watched compliance turn green within two minutes.
6. **Added the certificate policy** in inform mode and an alert for any NonCompliant high severity policy.

The Diwali load test ran again a week later. One pod hit its memory limit and restarted, as designed, and no checkout requests failed. The security team now opens the Governance page instead of sending a spreadsheet.

---

## 9. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: inform mode is safe and changes nothing, so it is the right way to start.
- Reality: one Policy is copied per cluster automatically; you never write fourteen.
- Reality: policies keep checking on an interval, so drift is caught after the first fix.
- Reality: Policy level remediationAction overrides the templates inside it.

**❌ Cons**

- Myth: applying a policy immediately changes every cluster.
- Myth: you need one policy file per cluster.
- Myth: a policy checks once at creation and then stops.
- Myth: you must edit every template to switch between inform and enforce.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Enforcing a new policy on day one | Objects are deleted or rewritten across the fleet | Run in inform mode first and review the list |
| Using mustonlyhave by default | Fields added by other controllers are stripped | Use musthave unless exact match is required |
| Placing policies in a cluster namespace | The propagator treats them as copies and they misbehave | Use a dedicated policy namespace |
| Forgetting the ManagedClusterSetBinding | The Placement selects no clusters at all | Bind the cluster set into the policy namespace |
| Expecting CertificatePolicy to renew certs | Expired certificates stay expired | Pair it with cert-manager or a renewal process |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What three objects make a working ACM policy? | Policy, Placement and PlacementBinding, in a policy namespace with a cluster set binding |
| Inform versus enforce? | Inform reports, enforce changes the cluster; Policy level value overrides templates |
| musthave versus mustonlyhave? | musthave needs the listed fields; mustonlyhave removes anything extra |
| How does a policy reach a cluster? | Propagator copies it into cluster namespaces; addons sync, evaluate and report |
| How would you roll out a risky policy? | Inform first, review NonCompliant clusters, then enforce in stages |

#### A weak answer and a strong one

> ACM policies let you apply security rules to clusters and see if they are compliant.

> A policy is a Policy with ConfigurationPolicy templates, bound to a Placement through a PlacementBinding. The propagator copies it into each chosen cluster namespace, and the config policy controller on each cluster evaluates it. I start every policy in inform mode, review the NonCompliant clusters, then enforce. Before a sale I used mustnothave to remove kubeadmin and musthave with a namespaceSelector to give every team namespace a LimitRange.

The strong answer names the objects, explains the flow and shows a safe rollout habit with a real example.

---

## 11. Try This Today

- **Use a free lab:** reuse the kind and Open Cluster Management setup from the previous topic. It costs nothing and runs the same policy framework that ACM ships.
- **Install governance:** on the hub run `clusteradm install hub-addon --names governance-policy-framework`, then `clusteradm addon enable --names governance-policy-framework,config-policy-controller --clusters edge-a`.
- **Write a policy:** create a musthave policy for a LimitRange in namespaces matching `team-*`, in inform mode, with a Placement and PlacementBinding.
- **Watch it work:** create `team-demo` on edge-a, see NonCompliant, switch to enforce and confirm the LimitRange appears with `kubectl get limitrange -n team-demo`.
- **Read real examples:** browse the open source policy-collection repository from the open-cluster-management-io project on GitHub.

---

## 12. Key Takeaways

- A cluster policy is one rule on the hub that many clusters check and report on.
- Policy, Placement and PlacementBinding work together, in a dedicated policy namespace.
- musthave, mustnothave and mustonlyhave define the rule; inform reports and enforce fixes.
- Start in inform mode, review the NonCompliant list, then enforce in stages.
- Next up is **Cluster placement**, which goes deeper into how Placements choose clusters with labels, claims, taints and scores.
