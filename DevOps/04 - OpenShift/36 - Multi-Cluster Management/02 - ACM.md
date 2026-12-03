# ACM

*OpenShift › Multi-Cluster Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-acm

Harsh joined the platform team of a digital lending company in Chennai and inherited an ACM hub with 14 managed clusters. The hub had been installed a year earlier, every cluster had been imported, and the console looked impressive. Under the surface it was messy: some clusters had an `env` label, some had `environment`, and four had no labels at all.

In Harsh's second week, a team deployed a loan reminder service through ACM with a placement that selected clusters by `region=south`. That label was on the two production clusters, and also on a development cluster and a forgotten test cluster that both pointed at the real SMS gateway. Before anyone noticed, four copies of the reminder job ran that morning, and about 18,000 customers received the same EMI reminder up to four times. The extra SMS cost around ₹11,000, and the support team took more than 600 angry calls in one day.

ACM had done exactly what it was told. The problem was how the hub was being used day to day: labels, cluster sets and health checks. That daily practice is what this lesson covers.

![Map of this topic. A black header node reads ACM and points to six parts in a dashed box. Top row: ACM day to day, what the hub team does, in yellow; importing a cluster with ManagedCluster and the klusterlet; and labels, the language of targeting. Bottom row: cluster sets, groups with access control, in yellow; add ons and search, health across the fleet; and interview questions, what they really ask, in grey.](../images/openshift-acm/1796029773995-251270826.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. ACM as a Daily Tool

> 💡 **In one line**
> 
> ACM is the short name for Red Hat Advanced Cluster Management, and working with it day to day means importing clusters, labelling them consistently, grouping them into cluster sets, keeping their add ons healthy and using the hub to see and act on the whole fleet.

The previous topic explained what ACM is and how the hub is installed. This one is about the job after installation. Most ACM problems in real companies are not bugs in ACM. They come from loose habits: clusters without owners, labels that mean different things, and nobody noticing when a cluster stops reporting.

Almost everything in this lesson is a Kubernetes resource on the hub, so it can live in Git and be reviewed like any other change.

> ACM is only as accurate as the labels you give it.

---

## 2. The Hub Resources You Touch Every Week

| Resource | Scope | What it is for |
|---|---|---|
| ManagedCluster | Cluster scoped | One entry per cluster, with labels and status |
| KlusterletAddonConfig | Cluster's namespace on the hub | Which ACM add ons to install on that cluster |
| ManagedClusterSet | Cluster scoped | A named group of clusters |
| ManagedClusterSetBinding | Namespaced | Lets a namespace on the hub use a cluster set |
| ManagedClusterAddOn | Cluster's namespace on the hub | Status of each add on on that cluster |
| Placement | Namespaced | Picks target clusters for policies and apps |

Every managed cluster also gets a namespace on the hub with the same name as the cluster. Add on status, import secrets and per cluster resources live there, so `-n chn-prod` is something you will type a lot.

---

## 3. Importing a Cluster

You can import from the console in a few clicks, but doing it from YAML keeps it repeatable. On the hub, create the namespace, the ManagedCluster and the KlusterletAddonConfig.

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: blr-prod
---
apiVersion: cluster.open-cluster-management.io/v1
kind: ManagedCluster
metadata:
  name: blr-prod
  labels:
    cloud: auto-detect
    vendor: auto-detect
    env: prod
    region: south
    owner: lending-platform
    cluster.open-cluster-management.io/clusterset: prod-set
spec:
  hubAcceptsClient: true
---
apiVersion: agent.open-cluster-management.io/v1
kind: KlusterletAddonConfig
metadata:
  name: blr-prod
  namespace: blr-prod
spec:
  clusterName: blr-prod
  clusterNamespace: blr-prod
  clusterLabels:
    cloud: auto-detect
    vendor: auto-detect
  applicationManager:
    enabled: true
  certPolicyController:
    enabled: true
  policyController:
    enabled: true
  searchCollector:
    enabled: true
```

*blr-prod.yaml: labels are set at import time, including the cluster set membership label.*

- **hubAcceptsClient:** true means the hub accepts this cluster's registration request.
- **cloud and vendor: auto-detect:** ACM fills in values such as Amazon and OpenShift after the cluster joins.
- **clusterset label:** puts the cluster into the `prod-set` cluster set from the start.
- **KlusterletAddonConfig:** switches on the add ons for apps, policies, certificate checks and search.

The hub then generates an import secret named `blr-prod-import`. Extract its two files, switch your context to the target cluster, and apply them there.

```bash
oc apply -f blr-prod.yaml
oc get secret blr-prod-import -n blr-prod -o jsonpath='{.data.crds\.yaml}' | base64 --decode > klusterlet-crd.yaml
oc get secret blr-prod-import -n blr-prod -o jsonpath='{.data.import\.yaml}' | base64 --decode > import.yaml
oc --context blr-prod apply -f klusterlet-crd.yaml
oc --context blr-prod apply -f import.yaml
```

*The last two commands run against the cluster being imported, here through a kubeconfig context named blr-prod.*

![Import flow in two rows. Top row from left to right: hub objects, a ManagedCluster and its add on config; the hub creates an import secret holding two YAML files, crds.yaml and import.yaml; apply them on the target cluster and the klusterlet starts, in yellow. Bottom row: registration, where the certificate signing request is approved on the hub; then joined and available with add ons deployed, in black.](../images/openshift-acm/1796029775374-59980874.png)

*The hub prepares, the target applies, and the klusterlet does the rest.*

A few minutes later the cluster shows up as joined and available. On Harsh's hub the output looked like this; your URLs will differ:

```bash
oc get managedclusters -L env,region
```

```plaintext
NAME            HUB ACCEPTED   MANAGED CLUSTER URLS                           JOINED   AVAILABLE   AGE    ENV    REGION
blr-prod        true           https://api.blr-prod.lendco.example.com:6443   True     True        6m     prod   south
chn-dev         true           https://api.chn-dev.lendco.example.com:6443    True     True        341d   dev    south
chn-prod        true           https://api.chn-prod.lendco.example.com:6443   True     True        362d   prod   south
local-cluster   true           https://api.hub.lendco.example.com:6443        True     True        365d
```

> **Note**
> 
> For OpenShift clusters you can instead create an auto-import-secret in the cluster's hub namespace holding a token or kubeconfig, and the hub applies the klusterlet for you. Use a short lived token and let ACM delete the secret after import.

---

## 4. Labels: The Language of Targeting

Placements, policies and application rollouts all select clusters by label. If labels are vague, targeting is vague. This is exactly what hit Harsh: `region=south` described geography, not purpose.

| Label | Example values | Used for |
|---|---|---|
| env | prod, staging, dev, test | Never letting dev and prod mix |
| region | south, west, north | Data residency and latency |
| owner | lending-platform, data-team | Knowing whom to call |
| tier | critical, standard | Policy strictness and upgrade order |
| cluster.open-cluster-management.io/clusterset | prod-set, nonprod-set | Cluster set membership |

```bash
oc label managedcluster chn-dev env=dev tier=standard --overwrite
oc get managedclusters -l '!env'
```

*The second command lists clusters that have no env label at all, which should always return nothing.*

```plaintext
managedcluster.cluster.open-cluster-management.io/chn-dev labeled
No resources found
```

---

## 5. Cluster Sets and Bindings

A **ManagedClusterSet** groups clusters. A **ManagedClusterSetBinding** makes that set visible inside one namespace on the hub. A Placement in that namespace can only ever choose clusters from sets bound there. This is the safety rail Harsh's team was missing.

```yaml
apiVersion: cluster.open-cluster-management.io/v1beta2
kind: ManagedClusterSet
metadata:
  name: prod-set
spec:
  clusterSelector:
    selectorType: ExclusiveClusterSetLabel
---
apiVersion: cluster.open-cluster-management.io/v1beta2
kind: ManagedClusterSetBinding
metadata:
  name: prod-set
  namespace: lending-apps
spec:
  clusterSet: prod-set
```

*With ExclusiveClusterSetLabel, membership comes from the clusterset label, so a cluster belongs to exactly one set.*

![Cluster set flow. A black node, ManagedClusterSet prod-set with exclusive label membership, points to two yellow member clusters, chn-prod and blr-prod, both labelled env=prod. A grey node, chn-dev, sits apart and is not in the set. Both members point to a ManagedClusterSetBinding into the namespace lending-apps, which points to a black node: a Placement in that namespace can only pick set members.](../images/openshift-acm/1796029776780-889245709.png)

*A placement cannot reach a cluster whose set is not bound to its namespace.*

Cluster sets also carry access control. Giving a team the `admin` role on a set, through the cluster set ClusterRoles that ACM creates, lets them manage those clusters without seeing the rest. The `default` set catches clusters with no set label, and the `global` set always contains every cluster, so be careful about binding `global` into application namespaces.

> 💡 **Why sets beat clever selectors**
> 
> A label selector is a filter that can match more than you meant, as it did with region=south. A bound cluster set is a fence. Even a sloppy placement in lending-apps cannot step over it onto a dev cluster.

---

## 6. Add Ons and Fleet Health

Each feature reaches managed clusters through add on agents. When something stops working on one cluster, check its add ons first.

```bash
oc get managedclusteraddons -n blr-prod
```

```plaintext
NAME                          AVAILABLE   DEGRADED   PROGRESSING
application-manager           True                   False
cert-policy-controller        True                   False
cluster-proxy                 True                   False
config-policy-controller      True                   False
governance-policy-framework   True                   False
managed-serviceaccount        True                   False
search-collector              True                   False
work-manager                  True                   False
```

Harsh also wrote a small check that runs every 15 minutes from a CI job and fails if any cluster is not available. A cluster that silently stops reporting is invisible to policies and placements.

```bash
#!/usr/bin/env bash
set -euo pipefail

oc get managedclusters -o json \
  | jq -r '.items[] | [.metadata.name, ((.status.conditions // []) | map(select(.type == "ManagedClusterConditionAvailable")) | (.[0].status // "Unknown"))] | @tsv' \
  | awk -F'\t' '$2 != "True" { print "NOT AVAILABLE: " $1 " (" $2 ")"; bad = 1 } END { exit bad }'
```

*fleet-health.sh: prints every managed cluster whose Available condition is not True and exits non zero if there is one.*

```plaintext
NOT AVAILABLE: chn-test-old (Unknown)
```

*Unknown* usually means the klusterlet has stopped renewing its lease with the hub: the cluster is down, its outbound network is blocked, or its certificates have expired. On that cluster, look at the pods and events in `open-cluster-management-agent`.

#### Search

The search add on indexes resources from every cluster. In the console, a query such as `kind:Pod status:CrashLoopBackOff` or `kind:CronJob name:loan-reminder` answers in seconds the question that used to need 14 logins. Harsh used the second query to find the two extra reminder jobs during the incident.

---

## 7. Harsh's Cleanup, Step by Step

1. **Agreed a label standard:** `env`, `region`, `owner` and `tier`, written in the platform wiki and checked in pull requests.
2. **Relabelled all 14 clusters** and confirmed `oc get managedclusters -l '!env'` returned nothing.
3. **Created two cluster sets,** `prod-set` and `nonprod-set`, and bound only `prod-set` into `lending-apps`.
4. **Detached the forgotten test cluster** with `oc delete managedcluster chn-test-old` after its owner confirmed it was unused.
5. **Added the fleet health job** and an alert to the platform channel.
6. **Moved all hub YAML into Git,** so every import, label and binding is reviewed.

The reminder service was redeployed the next week with the same placement. This time it landed only on `chn-prod` and `blr-prod`, because the dev and test clusters were outside the bound set. Each customer got exactly one EMI reminder.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: ACM does exactly what labels and sets allow, so hygiene matters more than features.
- Reality: importing from YAML in Git is repeatable and reviewable.
- Reality: an Unknown cluster is invisible to policies until someone notices.
- Reality: cluster sets give teams access to their clusters only.

**❌ Cons**

- Myth: once clusters are imported, ACM keeps everything safe by itself.
- Myth: the console import wizard is the only proper way to add clusters.
- Myth: a cluster that drops off the hub will raise an obvious alarm on its own.
- Myth: every team needs full hub admin to work with ACM.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Inconsistent label keys | Placements match the wrong clusters | One documented label standard |
| Binding the global set into app namespaces | Apps can land on any cluster | Bind only the set the namespace needs |
| Leaving dead clusters imported | Noise, wrong counts, stale policies | Detach clusters nobody owns |
| Long lived tokens in auto import secrets | A leaked secret gives cluster admin | Short lived token, removed after import |
| Ignoring add on status | Policies or search silently stop on a cluster | Check managedclusteraddons and alert |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you import a cluster into ACM? | ManagedCluster plus KlusterletAddonConfig, apply import files or use auto import |
| What is a ManagedClusterSet? | A group of clusters, with RBAC, made usable in a namespace by a binding |
| Why might a cluster show Available Unknown? | Lease not renewed: cluster down, network, expired certificates |
| How do you stop apps landing on dev clusters? | Clear env labels and bind only the prod set into that namespace |
| Where do you look when a policy fails on one cluster? | Its managedclusteraddons, then the agent namespaces on that cluster |

#### A weak answer and a strong one

> We import clusters from the console and then deploy apps to them with ACM.

> We import clusters from YAML in Git: a ManagedCluster with env, region and owner labels plus a KlusterletAddonConfig. Clusters belong to exclusive cluster sets, and each app namespace binds only the set it should use, so a loose selector cannot reach dev. A job alerts when any cluster's Available condition is not True. That setup stopped a reminder job from running on dev clusters after we once sent customers duplicate SMS.

The strong answer shows the resources, the guard rails and a lesson learned from a real failure.

---

## 10. Try This Today

Use the free upstream Open Cluster Management on two kind clusters, as in the previous topic, and practise the daily tasks.

- **Label:** `kubectl label managedcluster cluster1 env=dev --context kind-hub`, then list clusters missing `env`.
- **Create a set:** apply a ManagedClusterSet named `dev-set` and add `cluster.open-cluster-management.io/clusterset=dev-set` to cluster1.
- **Bind it:** create a namespace `apps` on the hub and a ManagedClusterSetBinding for `dev-set`.
- **Break it:** stop the cluster1 container with `docker stop cluster1-control-plane` and watch its Available status turn Unknown after a few minutes.

---

## 11. Key Takeaways

- Daily ACM work is imports, labels, cluster sets, add on health and search.
- Import from YAML in Git: ManagedCluster, KlusterletAddonConfig and the generated import files.
- Labels drive all targeting, so agree on a standard and check for missing ones.
- Cluster sets plus bindings fence which clusters a namespace can ever target.
- Alert when a cluster's Available condition is not True, and check managedclusteraddons first.
- Next up is **Hub cluster**, which looks closely at the hub itself: its components, sizing, upgrades and how to back it up and recover it.
