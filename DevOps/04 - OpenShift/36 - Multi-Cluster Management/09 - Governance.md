# Governance

*OpenShift › Multi-Cluster Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-governance

Advik led the platform team at a general insurance company in Pune. The company ran 18 OpenShift clusters: 12 in two on premises data centres and 6 on AWS. The security team had a short list of rules every cluster had to follow. Remove the `kubeadmin` secret once SSO works. Give every team namespace a LimitRange. Keep OAuth pointed at the company identity provider. Every quarter, two engineers spent two days checking the list by hand on each cluster.

In October the list failed in production. A claims processing pod in a namespace with no LimitRange grew to 28 GB of memory, starved a worker node, and the claims portal was down for 35 minutes for about 9,000 policyholders. The review after the outage found 41 team namespaces without a LimitRange and the `kubeadmin` secret still present on 3 clusters that had been built in a hurry. The quarterly check had passed six weeks earlier. The clusters had simply drifted since then. Advik already had Red Hat Advanced Cluster Management running on a hub cluster for deployments, and decided the rules would now live there too.

![Map of this topic. A black header node, Governance, points to six parts: what it is, rules on every cluster. Building blocks, Policy and Placement. How it travels, hub to cluster. Inform or enforce, report or fix. Watching compliance, dashboard and oc. Interview questions, what they ask.](../images/openshift-governance/1796029239680-600862304.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Governance Means in ACM

> 💡 **In one line**
> 
> Governance in Red Hat Advanced Cluster Management is a policy framework on the hub cluster that writes your rules once as Policy objects, sends them to the managed clusters you choose, checks each cluster continuously, and either reports violations or fixes them automatically.

Without governance, a rule lives in a wiki page and a script someone runs when they remember. With governance, the rule is a Kubernetes object that a controller on each managed cluster evaluates again and again, and the result flows back to the hub.

Three ideas make this work. A **policy** says what must or must not exist. A **placement** says which clusters it applies to. A **remediation action** says whether to only report, called `inform`, or to fix, called `enforce`.

---

## 2. The Building Blocks

All governance objects are created on the hub, usually in a dedicated namespace such as `policies`. You never create them on the managed clusters yourself.

| Object | API group | What it does |
|---|---|---|
| Policy | policy.open-cluster-management.io/v1 | Wraps one or more policy templates and sets inform or enforce |
| ConfigurationPolicy | policy.open-cluster-management.io/v1 | The template that checks Kubernetes objects: musthave, mustonlyhave, mustnothave |
| PolicySet | policy.open-cluster-management.io/v1beta1 | Groups related policies so they are placed and reported together |
| Placement | cluster.open-cluster-management.io/v1beta1 | Selects managed clusters by cluster set and labels |
| ManagedClusterSetBinding | cluster.open-cluster-management.io/v1beta2 | Lets a namespace use a cluster set in its placements |
| PlacementBinding | policy.open-cluster-management.io/v1 | Connects a Placement to Policies or PolicySets |

Policies also carry three annotations: `standards`, `categories` and `controls`. They do not change behaviour, but the Governance dashboard groups results by them, so an auditor asking about NIST SP 800-53 control AC-2 can see every related policy at once.

---

## 3. How a Policy Travels From Hub to Cluster

When you apply a Policy and bind it to a Placement, a chain of controllers takes over.

![Flow of a policy in two rows. Top row: the Policy on the hub with its Placement. The propagator copies it once per selected cluster, into that cluster's namespace on the hub. The framework addon, highlighted in yellow, syncs it down to the managed cluster. Bottom row: the config policy controller, highlighted in yellow, checks the live objects on that cluster. The status goes back to the hub. Finally the dashboard, in black, gives a view of the whole fleet.](../images/openshift-governance/1796029240526-909610811.png)

*The hub holds the rule. Each managed cluster checks itself and reports back.*

- **Policy propagator:** runs on the hub. For each selected cluster it creates a replicated policy in that cluster's namespace on the hub, named `<namespace>.<policy name>`, for example `policies.policy-kubeadmin-removed`.
- **Governance policy framework addon:** runs on each managed cluster. It copies the replicated policy down and sends status back up.
- **Config policy controller:** also runs on the managed cluster. It reads the ConfigurationPolicy, compares it with the live objects, and creates, updates or deletes objects when the action is enforce.

Because evaluation happens on the managed cluster, a policy keeps being checked and enforced even if the hub is down for a while. Only the reporting waits until the hub is back.

---

## 4. Writing Your First Policy

Advik started with the most embarrassing finding: the `kubeadmin` secret. Red Hat recommends removing it after an identity provider is configured, so a policy only needs to say the secret must not exist.

```yaml
apiVersion: policy.open-cluster-management.io/v1
kind: Policy
metadata:
  name: policy-kubeadmin-removed
  namespace: policies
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
          name: kubeadmin-secret-absent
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
```

*A Policy wrapping one ConfigurationPolicy. `mustnothave` means the cluster is compliant only when this Secret is absent.*

The policy is set to `inform` on purpose. With `enforce`, the controller would delete the secret on every cluster immediately, and on a cluster where SSO was broken that would lock everyone out of the console. Report first, act second.

Next comes the placement. Advik had already grouped the production clusters into a ManagedClusterSet called `prod-clusters` and labelled them `env=prod`. The binding below also groups the two policies into a PolicySet, so they are reported as one baseline.

```yaml
apiVersion: cluster.open-cluster-management.io/v1beta2
kind: ManagedClusterSetBinding
metadata:
  name: prod-clusters
  namespace: policies
spec:
  clusterSet: prod-clusters
---
apiVersion: cluster.open-cluster-management.io/v1beta1
kind: Placement
metadata:
  name: prod-placement
  namespace: policies
spec:
  clusterSets:
    - prod-clusters
  predicates:
    - requiredClusterSelector:
        labelSelector:
          matchExpressions:
            - key: env
              operator: In
              values:
                - prod
---
apiVersion: policy.open-cluster-management.io/v1beta1
kind: PolicySet
metadata:
  name: insurance-baseline
  namespace: policies
spec:
  description: Baseline every production cluster must meet
  policies:
    - policy-kubeadmin-removed
    - policy-namespace-limits
---
apiVersion: policy.open-cluster-management.io/v1
kind: PlacementBinding
metadata:
  name: baseline-binding
  namespace: policies
placementRef:
  name: prod-placement
  kind: Placement
  apiGroup: cluster.open-cluster-management.io
subjects:
  - name: insurance-baseline
    kind: PolicySet
    apiGroup: policy.open-cluster-management.io
```

*Four objects: allow the namespace to use the cluster set, pick clusters with env=prod, group the policies, and bind the set to the placement.*

```bash
oc apply -f policy-kubeadmin-removed.yaml -f policy-namespace-limits.yaml -f baseline-placement.yaml
oc get placementdecisions -n policies
oc get policies -A
```

*Apply everything on the hub, check which clusters the placement picked, then list root and replicated policies.*

On an ACM 2.14 hub the output looks like this; cluster names and ages will differ.

```plaintext
NAME                        AGE
prod-placement-decision-1   40s

NAMESPACE    NAME                                 REMEDIATION ACTION   COMPLIANCE STATE   AGE
mum-dc-03    policies.policy-kubeadmin-removed    inform               NonCompliant       38s
mum-dc-03    policies.policy-namespace-limits     enforce              Compliant          38s
policies     policy-kubeadmin-removed             inform               NonCompliant       41s
policies     policy-namespace-limits              enforce              Compliant          41s
pune-dc-07   policies.policy-kubeadmin-removed    inform               NonCompliant       38s
pune-dc-07   policies.policy-namespace-limits     enforce              Compliant          38s
```

The rows in the `policies` namespace are the root policies. The rows in `mum-dc-03` and `pune-dc-07` are the replicated copies, one per managed cluster, which is how you see the result per cluster from the command line.

---

## 5. Inform, Enforce and Compliance Types

The second policy fixed the outage cause. It says every namespace whose name starts with `team-` must have a LimitRange called `default-limits`, and it is set to enforce.

```yaml
apiVersion: policy.open-cluster-management.io/v1
kind: Policy
metadata:
  name: policy-namespace-limits
  namespace: policies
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
          name: team-namespace-limits
        spec:
          remediationAction: enforce
          severity: medium
          namespaceSelector:
            include:
              - "team-*"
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
                        memory: 1Gi
                      defaultRequest:
                        cpu: 100m
                        memory: 256Mi
                      max:
                        memory: 8Gi
```

*`namespaceSelector` picks the namespaces to check. With enforce, a missing LimitRange is created within the evaluation interval.*

> **Note**
> 
> When `remediationAction` is set on the Policy, it overrides the value inside the templates. Many teams keep both the same to avoid confusion when someone reads only the template.

| Setting | Meaning | Typical use |
|---|---|---|
| complianceType: musthave | The object must exist with at least these fields | Required LimitRange, labels, ConfigMaps |
| complianceType: mustonlyhave | The object must match exactly, extra fields are violations | Strict RBAC bindings, OAuth config |
| complianceType: mustnothave | The object must not exist | kubeadmin secret, risky ClusterRoleBindings |
| remediationAction: inform | Report the violation only | New rules, rules that could break access |
| remediationAction: enforce | Create, patch or delete to fix drift | Safe, well tested baseline objects |

![Decision flow for a new rule. A new rule is written as a Policy. Start with inform, highlighted in yellow, to see who violates it. Then a yellow decision: is an automatic fix safe? If yes, switch to enforce and the controller fixes drift. If no, stay on inform and fix by hand with a ticket. Both paths end at a black node: fleet compliant, and stays that way.](../images/openshift-governance/1796029241194-448205830.png)

*Every new policy starts on inform. Only safe fixes graduate to enforce.*

---

## 6. More Than ConfigurationPolicy

ConfigurationPolicy covers most needs, but a Policy can wrap other templates too.

| Template | What it checks | Example rule |
|---|---|---|
| ConfigurationPolicy | Any Kubernetes object, cluster scoped or namespaced | Every team namespace has a LimitRange |
| CertificatePolicy | Certificates stored in Secrets, by remaining validity | No certificate expires within 30 days |
| OperatorPolicy | An operator's Subscription, version and upgrade approval | Compliance Operator installed from the stable channel |
| Gatekeeper constraints | Admission rules written in Rego, if Gatekeeper is installed | Block images from unapproved registries |

Two more features help at scale. **Hub templates**, written as `{{hub ... hub}}`, let one policy read values from the hub, such as a ConfigMap of per cluster settings. And the **PolicyGenerator** plugin for Kustomize turns plain manifests in Git into Policy objects, which fits the GitOps flow from the previous topic. The public `policy-collection` repository on GitHub has ready made examples.

---

## 7. Watching Compliance Every Day

The ACM console has a **Governance** page under the fleet view. It shows how many policies have violations, groups them by standard and category, and lets you open a policy to see each cluster's status and history. For daily use and alerts, the same data is available from `oc` on the hub.

```bash
#!/usr/bin/env bash
set -euo pipefail
ns="${1:-policies}"
echo "Policy state on the hub:"
oc get policies -n "$ns" -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.compliant}{"\n"}{end}'
echo "Clusters that violate each policy:"
for policy in $(oc get policies -n "$ns" -o name); do
  bad=$(oc get "$policy" -n "$ns" -o jsonpath='{range .status.status[?(@.compliant=="NonCompliant")]}{.clustername}{" "}{end}')
  if [ -n "$bad" ]; then
    echo "${policy#*/}: $bad"
  fi
done
```

*governance-report.sh: prints each root policy's state, then the clusters that violate it. Run it on the hub with a logged in oc session.*

```plaintext
Policy state on the hub:
policy-kubeadmin-removed	NonCompliant
policy-namespace-limits	Compliant
Clusters that violate each policy:
policy-kubeadmin-removed: mum-dc-03 pune-dc-07 pune-dc-11 
```

To see why a single cluster is red, describe its replicated policy. The status history shows messages such as *found but not as specified* or *violation, secrets [kubeadmin] found in namespace kube-system*, with timestamps, which also makes good audit evidence.

```bash
oc describe policy policies.policy-kubeadmin-removed -n pune-dc-07 | tail -8
```

*Replicated policies live in the cluster namespace on the hub, so you never need to log in to the managed cluster for this.*

---

## 8. Advik's Rollout, Done Properly

1. **Write the rules as policies:** four rules from the security list became four Policies in a Git repository.
2. **Start everything on inform:** the first run showed 3 clusters with the kubeadmin secret and 41 namespaces missing a LimitRange.
3. **Check SSO first:** the team confirmed company login worked on the 3 clusters, then removed the secret by hand with a change ticket.
4. **Enforce the safe one:** the LimitRange policy moved to enforce after a week of testing on two non production clusters.
5. **Group and bind:** a PolicySet called insurance-baseline was bound to every cluster labelled env=prod.
6. **Alert on violations:** the policy compliance metric on the hub feeds an alert, so drift pages the team within minutes.

A month later a new cluster joined the fleet with three team namespaces and no limits. The LimitRanges appeared within a minute of the cluster being labelled `env=prod`. The next security review took 20 minutes: Advik exported the Governance view and the history of each policy.

> 💡 **What changed**
> 
> The rules did not change. What changed was where they lived. A wiki page and a quarterly script became objects on the hub that every cluster checks continuously, and drift became something the team hears about in minutes, not in an outage review.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: most rules should start on inform; enforce is earned after testing.
- Reality: evaluation runs on the managed cluster, so checks continue when the hub is briefly down.
- Reality: governance reports drift; it does not replace RBAC or admission control.
- Reality: a policy only applies where a Placement and PlacementBinding send it.

**❌ Cons**

- Myth: enforce everything from day one so the fleet fixes itself.
- Myth: if the hub goes down, every cluster stops following the rules.
- Myth: with governance in place, nobody can make a risky change.
- Myth: creating a Policy on the hub applies it to every cluster.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Enforcing mustnothave on access objects | The controller deletes what people need and locks them out | Inform first and check access paths |
| Forgetting the ManagedClusterSetBinding | The Placement selects zero clusters and nothing happens | Bind the cluster set into the policy namespace |
| Using mustonlyhave for loose rules | Harmless extra fields show as violations | Use musthave unless exact match matters |
| Creating policies on managed clusters | They are not reported or kept in sync | Create policies only on the hub, from Git |
| Changing policies in the console only | Changes are lost and nobody can review them | Keep policies in Git and deploy with GitOps |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does ACM governance work? | Policy on the hub, Placement and PlacementBinding, replicated policies, evaluation on the managed cluster, status back to the hub |
| Inform versus enforce? | Inform only reports; enforce creates, patches or deletes; start on inform for risky rules |
| musthave versus mustonlyhave? | musthave allows extra fields; mustonlyhave needs an exact match |
| A policy shows no clusters. Why? | Missing ManagedClusterSetBinding, labels that do not match, or no PlacementBinding |
| How do you prove compliance to an auditor? | Standards annotations, Governance dashboard, policy history and policies kept in Git |

#### A weak answer and a strong one

> We use ACM policies to make sure clusters are secure and compliant.

> Our rules are Policies on the ACM hub, grouped into a PolicySet and bound to a Placement that selects env=prod clusters. The framework addon syncs them down and the config policy controller checks each cluster. New rules start on inform. Only safe ones like default LimitRanges move to enforce. That caught 41 namespaces without limits after a 35 minute outage, and now drift alerts us within minutes.

The strong answer names the real objects, explains the safety choice between inform and enforce, and ends with a concrete result.

---

## 11. Try This Today

You do not need paid OpenShift clusters. ACM governance is built on the open source Open Cluster Management project, which runs on kind on a laptop with about 16 GB of RAM.

- **Create the clusters:** install kind and clusteradm, then run the local setup script from the Open Cluster Management quick start. It creates a hub and two managed clusters named cluster1 and cluster2.
- **Add governance:** on the hub run `clusteradm install hub-addon --names governance-policy-framework`, then `clusteradm addon enable --names governance-policy-framework,config-policy-controller --clusters cluster1,cluster2`.
- **Write a policy:** create a `team-demo` namespace on cluster1 only, then apply the LimitRange policy from this lesson on inform with a Placement that selects both clusters.
- **Watch it work:** run `kubectl get policies -A` on the hub, switch the policy to enforce, and check that the LimitRange appears in `team-demo` on cluster1.

---

## 12. Key Takeaways

- Governance in ACM turns rules into Policy objects on the hub that every selected cluster checks continuously.
- A Policy needs a Placement and a PlacementBinding, and the namespace needs a ManagedClusterSetBinding.
- musthave, mustonlyhave and mustnothave decide what compliant means; inform and enforce decide what happens next.
- Start new rules on inform and move only safe, tested fixes to enforce.
- Replicated policies in each cluster namespace on the hub show per cluster status and history.
- Next up is **Compliance**, which shows how to run framework scans like CIS across the whole fleet and turn the results into audit ready evidence.
