# Managed clusters

*OpenShift › Multi-Cluster Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-managed-clusters

Vanya joined a health insurance company in Mumbai as a platform engineer. The company ran nine Kubernetes clusters: six OpenShift clusters in its own data centres in Mumbai and Chennai, two ROSA clusters on AWS, and one Amazon EKS cluster owned by the data science team. A consultant had set up an ACM hub the year before, and the fleet view looked tidy on the first day.

Then came the quarterly security audit. The auditors asked for the OpenShift version of every cluster. The fleet view showed eight clusters, not nine, because the EKS cluster had never been imported. Two of the Chennai clusters showed `Unknown` in the AVAILABLE column, and nobody had noticed for 11 days. A firewall change had blocked port 6443 towards the hub. Those two clusters were three patch releases behind, and the compliance report for them was 11 days stale. The audit note cost the team a month of extra reviews.

Vanya's job was to make every cluster a properly managed cluster, with clear names, labels and health checks that nobody could miss. This topic follows that work.

![Map of this topic. At the top is a black header node, Managed clusters, pointing to six parts. The klusterlet, the agents on each cluster. Labels and cluster sets, which group the fleet. Adding clusters, by creating or importing them. Health and leases, and why Unknown appears. Import with YAML, kept in Git. And interview questions, what they really ask.](../images/openshift-managed-clusters/1796029513808-608188344.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Managed Cluster Is

> 💡 **In one line**
> 
> A managed cluster is any Kubernetes cluster registered with an ACM hub, represented on the hub by a ManagedCluster resource and running a klusterlet agent that connects back to the hub to report health and pull its work.

Every managed cluster has two halves. On the **hub** there is a cluster scoped `ManagedCluster` object plus a namespace with the same name as the cluster. That namespace holds everything aimed at the cluster: addon settings, ManifestWork objects and copies of policies. On the **managed cluster** there is the klusterlet, which watches that namespace on the hub and applies what it finds.

A managed cluster keeps its own control plane. It schedules pods, serves traffic and stores its own etcd data. ACM adds central visibility and control on top. It does not replace the cluster's own API server.

---

## 2. What the Klusterlet Installs

When a cluster is imported, two namespaces appear on it. Pod names vary a little between ACM versions, but the roles stay the same.

| Namespace on the managed cluster | What runs there | Job |
|---|---|---|
| open-cluster-management-agent | Klusterlet operator, registration agent, work agent | Registers with the hub, renews the lease, applies ManifestWork |
| open-cluster-management-agent-addon | Addon agents such as application-manager, config-policy-controller, search-collector, cluster-proxy | Deliver apps, check policies, send search data, proxy console requests |

Addons are switched on per cluster. On the hub they show up as `ManagedClusterAddOn` objects in the cluster namespace. On one of Vanya's Mumbai clusters the list looked like this; your list depends on your ACM version and settings.

```bash
oc get managedclusteraddons -n prod-mum-01
```

```plaintext
NAME                          AVAILABLE   DEGRADED   PROGRESSING   AGE
application-manager           True                   False         6d
cert-policy-controller        True                   False         6d
cluster-proxy                 True                   False         6d
config-policy-controller      True                   False         6d
governance-policy-framework   True                   False         6d
managed-serviceaccount        True                   False         6d
search-collector              True                   False         6d
work-manager                  True                   False         6d
```

---

## 3. Ways to Bring a Cluster Under the Hub

| Method | How it works | Best for |
|---|---|---|
| Create from the hub | ACM provisions a new cluster with Hive or hosted control planes and imports it automatically | New OpenShift clusters on AWS, Azure, vSphere, bare metal |
| Import with a command | The console generates a command you run on the target cluster while logged in as cluster admin | One off imports when you have direct access |
| Import with auto-import-secret | You give the hub a token or kubeconfig; the hub installs the klusterlet for you | Scripted and GitOps imports, existing ROSA, ARO, EKS, AKS, GKE |
| Manual import YAML | Extract the klusterlet CRDs and import manifest from a hub secret and apply them yourself | Clusters the hub cannot reach even once |

The consultant had imported clusters by pasting console commands, so there was no record of names or labels. Vanya chose auto import from YAML kept in Git, with manual import YAML as the fallback for one air gapped Chennai cluster.

---

## 4. Importing a Cluster with YAML

The cluster name you choose becomes a namespace on the hub and appears in every report, so pick a clear pattern early. Vanya used environment, city code and a number.

```yaml
apiVersion: cluster.open-cluster-management.io/v1
kind: ManagedCluster
metadata:
  name: prod-mum-01
  labels:
    cloud: auto-detect
    vendor: auto-detect
    env: prod
    region: mumbai
spec:
  hubAcceptsClient: true
---
apiVersion: agent.open-cluster-management.io/v1
kind: KlusterletAddonConfig
metadata:
  name: prod-mum-01
  namespace: prod-mum-01
spec:
  applicationManager:
    enabled: true
  certPolicyController:
    enabled: true
  policyController:
    enabled: true
  searchCollector:
    enabled: true
```

*`hubAcceptsClient: true` tells the hub to accept this cluster's registration. `auto-detect` lets ACM fill in the real cloud and vendor labels.*

The hub creates the `prod-mum-01` namespace when the ManagedCluster appears. Next, give the hub a way to reach the target cluster once, with a short lived token from a cluster admin service account and the target API URL.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: auto-import-secret
  namespace: prod-mum-01
type: Opaque
stringData:
  autoImportRetry: "5"
  server: https://api.prod-mum-01.example.in:6443
  token: REPLACE_WITH_TOKEN
```

*The import controller uses this once to install the klusterlet, then deletes the secret. Never commit a real token to Git; inject it from a vault at apply time.*

![Auto import flow in two rows. First row, left to right: a ManagedCluster created on the hub, then the cluster namespace made by the hub, then the auto-import-secret holding a token and API URL, highlighted in yellow. An arrow goes down to the second row: the klusterlet installed on the target cluster, then the agent registers with a CSR approved by the hub, highlighted in yellow, then JOINED and AVAILABLE both True, shown in black.](../images/openshift-managed-clusters/1796029514636-967866874.png)

*The hub only needs to reach the target once. After that, the klusterlet does all the talking.*

For the air gapped Chennai cluster, Vanya pulled the import manifests out of the hub and carried them across.

```bash
oc get secret prod-che-02-import -n prod-che-02 -o jsonpath='{.data.crds\.yaml}' | base64 --decode > klusterlet-crd.yaml
oc get secret prod-che-02-import -n prod-che-02 -o jsonpath='{.data.import\.yaml}' | base64 --decode > import.yaml
```

*Run on the hub. Then log in to the target cluster and run `oc apply -f klusterlet-crd.yaml` followed by `oc apply -f import.yaml`.*

> **Note**
> 
> Even an air gapped import needs the managed cluster to reach the hub API on 6443 afterwards. Manual import only removes the need for the hub to reach the target during setup.

---

## 5. Labels, Cluster Claims and Cluster Sets

Labels are how the rest of ACM finds clusters. Policies, applications and placements all select clusters by label, never by a hard coded list. ACM adds some labels for you from **cluster claims**, such as `cloud`, `vendor`, `name` and `openshiftVersion`. You add your own for environment, region, team or compliance scope.

```bash
oc label managedcluster data-eks-01 env=prod region=mumbai team=datascience
oc get managedclusters -L cloud,vendor,env,region
```

On Vanya's hub after the clean up, the output looked like this; your URLs and ages will differ.

```plaintext
managedcluster.cluster.open-cluster-management.io/data-eks-01 labeled
NAME            HUB ACCEPTED   MANAGED CLUSTER URLS                                     JOINED   AVAILABLE   AGE   CLOUD     VENDOR      ENV    REGION
data-eks-01     true           https://4F2A9C1E.gr7.ap-south-1.eks.amazonaws.com        True     True        2d    Amazon    EKS         prod   mumbai
local-cluster   true           https://api.hub.example.in:6443                          True     True        1y    VSphere   OpenShift   hub    mumbai
prod-che-01     true           https://api.prod-che-01.example.in:6443                  True     True        6d    VSphere   OpenShift   prod   chennai
prod-mum-01     true           https://api.prod-mum-01.example.in:6443                  True     True        6d    VSphere   OpenShift   prod   mumbai
rosa-mum-01     true           https://api.rosa-mum-01.ab12.p1.openshiftapps.com:6443   True     True        6d    Amazon    OpenShift   prod   mumbai
```

A **ManagedClusterSet** groups clusters for access control. Teams get permission on a set, not on each cluster. Every cluster starts in the `default` set, and the special `global` set always contains every cluster.

```yaml
apiVersion: cluster.open-cluster-management.io/v1beta2
kind: ManagedClusterSet
metadata:
  name: prod
---
apiVersion: cluster.open-cluster-management.io/v1beta2
kind: ManagedClusterSetBinding
metadata:
  name: prod
  namespace: platform-policies
spec:
  clusterSet: prod
```

*The binding makes the `prod` set usable from the `platform-policies` namespace, where policies and placements will live.*

```bash
oc label managedcluster prod-mum-01 cluster.open-cluster-management.io/clusterset=prod --overwrite
```

*Moving a cluster into a set is just a label, but it needs permission on that set.*

---

## 6. Health, Leases and the Unknown Status

The hub knows a cluster is alive because the klusterlet keeps renewing a lease on the hub, by default about every 60 seconds. If renewals stop for longer than a grace period of several lease intervals, the hub cannot tell what is happening and sets AVAILABLE to `Unknown`.

![Health check flow from top to bottom. The klusterlet renews its lease about every 60 seconds. A yellow decision asks: is the lease fresh? If yes, AVAILABLE is True and policies and apps flow. If no, after a grace period AVAILABLE becomes Unknown, shown in black. From Unknown an arrow leads to a grey step: check the cluster side, meaning the agent pods, port 6443 and certificates.](../images/openshift-managed-clusters/1796029515518-306151882.png)

*Unknown means the hub has stopped hearing from the cluster. It does not mean the cluster is down.*

That is exactly what happened in Chennai. The clusters were healthy and serving users, but the klusterlet could not reach the hub. Unknown is a signal to check the link, not the apps.

```bash
oc get managedcluster prod-che-01 -o jsonpath='{range .status.conditions[*]}{.type}{"  "}{.status}{"  "}{.reason}{"\n"}{end}'
oc get pods -n open-cluster-management-agent
oc logs -n open-cluster-management-agent deploy/klusterlet-registration-agent --tail=20
```

*The first command runs on the hub. The other two run on the managed cluster.*

```plaintext
HubAcceptedManagedCluster  True  HubClusterAdminAccepted
ManagedClusterJoined  True  ManagedClusterJoined
ManagedClusterConditionAvailable  Unknown  ManagedClusterLeaseUpdateStopped
```

> 💡 **Make Unknown loud**
> 
> A status nobody looks at is not monitoring. Vanya added an alert on the hub that fires when any managed cluster is not Available for 10 minutes, and routed it to the same on call channel as production incidents. The 11 day silence could never happen again.

---

## 7. Detaching a Cluster Cleanly

To stop managing a cluster, delete its ManagedCluster on the hub. If the klusterlet is still reachable, ACM removes the agents and addons from that cluster. The cluster and its workloads keep running.

```bash
oc delete managedcluster qa-mum-03
```

Be careful with clusters that ACM *created*. In the console, **Detach** stops management, while **Destroy** deletes the cloud resources through Hive. Deleting the `ClusterDeployment` of a cluster also destroys the cluster. Read twice before you click.

---

## 8. Vanya's Fleet, Fixed Properly

1. **Agreed a naming pattern**: environment, city code, number, such as `prod-mum-01`.
2. **Wrote ManagedCluster and KlusterletAddonConfig YAML** for all nine clusters and stored it in Git.
3. **Imported the EKS cluster** with an auto-import-secret using a short lived token from the data science team.
4. **Fixed the firewall** so the Chennai clusters reach the hub on 6443, and watched AVAILABLE flip back to True.
5. **Labelled every cluster** with env, region and team, and created `prod` and `nonprod` cluster sets.
6. **Added an alert** for any cluster not Available for 10 minutes.

At the next audit Vanya ran one command and handed over a list of nine clusters with versions, owners and live health. The review took 20 minutes instead of a month.

---

## 9. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: managed clusters keep their own control plane and keep serving traffic without the hub.
- Reality: Unknown means the hub lost contact; the cluster itself may be perfectly healthy.
- Reality: ACM can import EKS, AKS and GKE clusters, not only OpenShift.
- Reality: detaching removes the agents and leaves workloads running.

**❌ Cons**

- Myth: importing a cluster moves its control plane onto the hub.
- Myth: Unknown means the cluster is down.
- Myth: only OpenShift clusters can be managed clusters.
- Myth: removing a cluster from ACM deletes its apps.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Random cluster names | Reports and placements become hard to read | Agree a pattern before the first import |
| Selecting clusters by name in policies | Every new cluster needs edits everywhere | Select by labels and cluster sets |
| Committing import tokens to Git | A cluster admin token leaks | Inject short lived tokens at apply time |
| Ignoring Unknown status | Policies and versions silently go stale | Alert when a cluster is not Available |
| Clicking Destroy instead of Detach | A real cluster is deleted from the cloud | Detach to stop managing; destroy only on purpose |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What makes a cluster a managed cluster? | A ManagedCluster on the hub, a matching namespace and a klusterlet that registers back |
| How do you import a cluster without logging in to it? | auto-import-secret with a token or kubeconfig in the cluster namespace |
| What does AVAILABLE Unknown mean? | The lease stopped renewing; check agent pods, network to 6443 and certificates |
| What is a ManagedClusterSet? | A group of clusters for access control, bound to namespaces with a ManagedClusterSetBinding |
| Detach versus destroy? | Detach removes management only; destroy deletes a cluster ACM provisioned |

#### A weak answer and a strong one

> A managed cluster is a cluster that shows up in the ACM console so we can see it.

> A managed cluster has a ManagedCluster object and its own namespace on the hub, and runs a klusterlet that registers, renews a lease and pulls ManifestWork. I import clusters from Git with auto-import-secret and short lived tokens, label them by env and region, and group them into cluster sets. When one went Unknown, I knew it meant a lost link, checked the registration agent logs and found a firewall block on 6443.

The strong answer explains the mechanism, shows a repeatable process and ends with a real troubleshooting story.

---

## 11. Try This Today

- **Set up:** install Docker, kind and `clusteradm` from the open source Open Cluster Management project. It uses the same ManagedCluster, klusterlet and ManagedClusterSet objects as ACM, at no cost.
- **Create three clusters:** `kind create cluster --name hub`, then the same for `edge-a` and `edge-b`.
- **Make a hub:** switch to the hub context and run `clusteradm init --wait`. It prints a `clusteradm join` command; run it in each edge context with `--cluster-name edge-a` or `edge-b` and `--force-internal-endpoint-lookup`, because kind clusters share a Docker network.
- **Accept and label:** back on the hub run `clusteradm accept --clusters edge-a,edge-b`, label one `env=dev` and one `env=qa`, and list them with `kubectl get managedclusters -L env`.
- **Break it:** stop one cluster with `docker stop edge-a-control-plane` and watch AVAILABLE change to Unknown after a few minutes.

---

## 12. Key Takeaways

- A managed cluster is a ManagedCluster on the hub plus a klusterlet on the cluster that dials back.
- Import from YAML with auto-import-secret so names, labels and addons are repeatable.
- Labels and ManagedClusterSets decide which clusters policies and apps reach.
- Unknown means the lease stopped renewing, so alert on it and check the link first.
- Next up is **Cluster policies**, which shows how the hub checks and enforces the same rules on every managed cluster.
