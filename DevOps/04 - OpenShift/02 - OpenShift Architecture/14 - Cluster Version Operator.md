# Cluster Version Operator

*OpenShift › OpenShift Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cluster-version-operator

Charvi was a platform engineer at a payments company in Pune. The merchant APIs ran on a self managed OpenShift 4.19 cluster on VMware vSphere, with 3 control plane nodes and 12 workers handling about 4,000 transactions a minute at peak. One Monday the security team sent a note: a fixed CVE in a platform component had to be patched on every cluster within 7 days, or the auditors would mark it as a finding.

Charvi opened the web console, went to the cluster settings page and saw no updates listed at all. `oc adm upgrade` printed a warning nobody on the team had read before. Two colleagues suggested downloading a newer installer and rebuilding the cluster, which would have meant a weekend of work and a planned outage for 1,200 merchants. Charvi spent the evening learning how OpenShift actually upgrades itself, and the fix turned out to be one command plus a careful plan.

![Map of this topic. A black header node called Cluster Version Operator points to a dashed box with six parts in two rows of three. What the CVO is, the operator of operators, in yellow. Channels and updates, candidate, fast, stable and eus, in yellow. The release payload, one image with every manifest. Charvi's patch night, a zero downtime upgrade. ClusterVersion, its spec, status and history. And interview questions, what they really ask, in grey.](../images/openshift-cluster-version-operator/1796033159330-444134463.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Cluster Version Operator Is

> 💡 **In one line**
> 
> The Cluster Version Operator, or CVO, is the top level operator in OpenShift 4 that installs and keeps every platform component at the version named by the cluster's release image, and that finds, checks and drives every cluster update.

In the last topic you saw that each platform component, such as ingress or authentication, has its own cluster operator. Something has to install those operators, keep their deployments, CRDs and RBAC exactly as Red Hat shipped them, and replace all of them together during an upgrade. That something is the CVO, which is why people call it the operator of operators.

The CVO runs as a single deployment called `cluster-version-operator` in the `openshift-cluster-version` namespace. It reads one cluster scoped object, a **ClusterVersion** named `version`, and works out from it which release the cluster should be on and which updates it may move to.

| Piece | Where it lives | What it does |
|---|---|---|
| CVO deployment | openshift-cluster-version namespace | Applies the release and drives updates |
| ClusterVersion version | Cluster scoped, config.openshift.io/v1 | Holds channel, desired update, history and conditions |
| Release image | quay.io/openshift-release-dev/ocp-release | Contains every manifest for one exact version |
| Update service | api.openshift.com, or OSUS when disconnected | Tells the cluster which updates are safe from its version |

---

## 2. The Release Payload

Every OpenShift version is one container image, the **release payload**. It contains the CVO binary itself, a list of image references for every component, and a folder of manifests: namespaces, CRDs, deployments of the cluster operators, RBAC and more.

```bash
oc adm release info quay.io/openshift-release-dev/ocp-release:4.19.21-x86_64 | head -8
```

*Shows what is inside a release. Needs network access to quay.io and a valid pull secret.*

```plaintext
Name:           4.19.21
Digest:         sha256:5e0a7c2f9d41b38e6a1f0c47d9b2e85f31c6a0d47e9b8f2c51a3d06e7f4b9c182
Created:        2026-11-12T08:41:19Z
OS/Arch:        linux/amd64
Manifests:      812
Metadata files: 1

Pull From: quay.io/openshift-release-dev/ocp-release@sha256:5e0a7c2f9d41b38e6a1f0c47d9b2e85f31c6a0d47e9b8f2c51a3d06e7f4b9c182
```

The manifest files are named with run level prefixes such as `0000_50_cluster-ingress-operator_...`. The CVO applies them in run level order, with lower numbers first, and in parallel within a run level. That is why etcd and the API server are always updated before the operators that depend on them, and why the Machine Config Operator, which reboots nodes, comes near the end.

> **Note**
> 
> The CVO also verifies the release image's signature before it applies a new version. An image from an unknown source is rejected unless an admin forces it, which you should never do on a real cluster.

---

## 3. The ClusterVersion Object

Everything you need to know about a cluster's version is in one object. These outputs are from Charvi's cluster on the Monday, before the upgrade; your versions and dates will differ.

```bash
oc get clusterversion
```

```plaintext
NAME      VERSION   AVAILABLE   PROGRESSING   SINCE   STATUS
version   4.19.14   True        False         58d     Cluster version is 4.19.14
```

- **spec.channel:** which stream of updates to follow, such as `stable-4.19`. If it is empty, the cluster never asks for updates.
- **spec.desiredUpdate:** the version you asked for. `oc adm upgrade --to` sets it.
- **spec.upstream:** the update service URL. Empty means Red Hat's hosted service.
- **spec.overrides:** a list of components the CVO should stop managing. Any override sets Upgradeable False and blocks minor updates.
- **status.history:** every version the cluster has run, with state *Completed* or *Partial*.
- **status.conditions:** Available, Progressing, Failing, RetrievedUpdates, ReleaseAccepted and Upgradeable.

```bash
oc get clusterversion version \
  -o jsonpath='{range .status.history[*]}{.version}{"\t"}{.state}{"\t"}{.completionTime}{"\n"}{end}'
```

```plaintext
4.19.14	Completed	2026-10-03T21:47:12Z
4.19.9	Completed	2026-08-22T20:15:36Z
4.18.24	Completed	2026-07-11T22:02:55Z
```

---

## 4. Channels and How the Cluster Finds Updates

The CVO does not guess which versions are safe. It sends its current version and channel to the **update service**, which returns an update graph: which versions you can reach from here and which paths carry known risks.

![How the cluster finds updates, from top to bottom. The ClusterVersion object named version, in yellow, holds the channel stable-4.19 and is read by the Cluster Version Operator in the openshift-cluster-version namespace. The CVO asks the update service, api.openshift.com or a self hosted OpenShift Update Service, for the graph. A dashed arrow returns versions and known risks to the CVO. The CVO writes status.availableUpdates plus conditionalUpdates, shown in black.](../images/openshift-cluster-version-operator/1796033160032-990613885.png)

*No channel means no question is asked, and no updates appear.*

| Channel | What it contains | Use it for |
|---|---|---|
| candidate-4.x | Every release as soon as it is built, including release candidates | Testing new versions in a lab |
| fast-4.x | Generally available releases as soon as Red Hat declares them so | Non production clusters that should stay current |
| stable-4.x | The same releases after a delay while data from fast clusters is reviewed | Most production clusters |
| eus-4.x | Even numbered releases with Extended Update Support | Clusters that hop from one EUS version to the next |

Some updates come back as **conditional updates**. They are supported, but a known issue applies to some clusters. Each risk carries a rule, often a PromQL query, that the CVO evaluates against the cluster's own monitoring. If the risk applies, the update is listed as not recommended and comes with a link explaining why.

---

## 5. What Went Wrong on Charvi's Cluster

This is what `oc adm upgrade` printed on Monday evening.

```bash
oc adm upgrade
```

```plaintext
Cluster version is 4.19.14

Upstream is unset, so the cluster will use an appropriate default.
warning: Cannot display available updates:
  Reason: NoChannel
  Message: The update channel has not been configured.
```

The cluster had been built months earlier from a script that left `spec.channel` empty. With no channel, the CVO never asked the update service anything, so the console looked as if no updates existed. Setting the channel fixed it in seconds.

```bash
oc adm upgrade channel stable-4.19
oc adm upgrade
```

```plaintext
Cluster version is 4.19.14

Upstream is unset, so the cluster will use an appropriate default.
Channel: stable-4.19 (available channels: candidate-4.19, candidate-4.20, eus-4.20, fast-4.19, fast-4.20, stable-4.19, stable-4.20)

Recommended updates:

  VERSION     IMAGE
  4.19.21     quay.io/openshift-release-dev/ocp-release@sha256:5e0a7c2f9d41b38e6a1f0c47d9b2e85f31c6a0d47e9b8f2c51a3d06e7f4b9c182
  4.19.18     quay.io/openshift-release-dev/ocp-release@sha256:a83f16c0e5d9274b1c3e8f60d27a49b5c1e07f3d8a96b2c4e05f1d7a39c8b6e21
```

4.19.21 contained the CVE fix. Because it is a patch update within 4.19, a minor version blocker such as Upgradeable False would not have stopped it, but Charvi still checked every operator before starting.

---

## 6. How the CVO Drives an Update

![Update flow in two rows. First row from left to right: oc adm upgrade --to sets desiredUpdate. The CVO verifies the release with a signature check, in yellow. The CVO updates itself and a new CVO pod starts. Second row: it applies manifests run level by run level. Operators roll out, etcd first and nodes last, in yellow. In black, the cluster reaches the new version and history shows Completed.](../images/openshift-cluster-version-operator/1796033161396-956368621.png)

*The CVO replaces itself first, then walks through the release in run level order.*

1. **Request:** `oc adm upgrade --to=4.19.21` writes `spec.desiredUpdate`.
2. **Accept:** the CVO downloads the payload, verifies its signature and sets ReleaseAccepted True.
3. **Replace itself:** a new CVO pod from the new payload takes over.
4. **Apply:** manifests are applied run level by run level; each cluster operator updates its own operands and reports the new version.
5. **Nodes last:** the Machine Config Operator drains and reboots nodes pool by pool, respecting PodDisruptionBudgets.
6. **Finish:** Progressing goes False and the history entry moves to Completed.

While it runs, `oc get clusterversion` shows live progress in its STATUS column.

```plaintext
NAME      VERSION   AVAILABLE   PROGRESSING   SINCE   STATUS
version   4.19.14   True        True          24m     Working towards 4.19.21: 517 of 812 done (63% complete), waiting on machine-config
```

If an operator cannot reach the new version, the CVO sets **Failing** True and names it. That is your cue to run `oc describe co` on the operator, exactly as in the last topic.

---

## 7. Charvi's Patch Night, Done Properly

Charvi wrote a short pre check script and ran it before the change window on Wednesday at 11 PM.

```bash
set -euo pipefail
target="${1:?usage: precheck.sh VERSION}"
echo "Current: $(oc get clusterversion version -o jsonpath='{.status.desired.version}')"
bad=$(oc get co --no-headers | awk '$3!="True" || $4!="False" || $5!="False" {print $1}')
if [[ -n "$bad" ]]; then
  echo "Unhealthy operators:"
  echo "$bad"
  exit 1
fi
oc get nodes --no-headers | awk '$2!="Ready" {print "Node not ready: " $1; f=1} END {exit f}'
oc get mcp --no-headers | awk '$3!="True" {print "Pool not updated: " $1; f=1} END {exit f}'
upd=$(oc adm upgrade)
grep -qw "$target" <<<"$upd" || { echo "$target is not a recommended update"; exit 1; }
echo "Ready to run: oc adm upgrade --to=$target"
```

*precheck.sh: stops on any unhealthy operator, node or machine config pool, and confirms the target is a recommended update.*

```plaintext
Current: 4.19.14
Ready to run: oc adm upgrade --to=4.19.21
```

```bash
oc adm upgrade --to=4.19.21
```

```plaintext
Requested update to 4.19.21
```

The control plane finished in 28 minutes and the 12 workers rebooted two at a time over the next 42. The merchant APIs had three replicas each with PodDisruptionBudgets, so traffic never dropped. At 12:14 AM `oc get clusterversion` showed 4.19.21, and on Thursday morning the security team closed the finding five days early.

> 💡 **What changed**
> 
> Charvi did not need a new installer or a rebuilt cluster. The CVO had been ready to upgrade the whole time. It only needed a channel to ask about updates and an admin who checked health before pressing the button.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift 4 upgrades in place through the CVO; you never reinstall to move between versions.
- Reality: stable is the usual production choice, and fast is fully supported too.
- Reality: an empty channel only means the cluster is not asking about updates.
- Reality: overrides make the CVO stop managing a component and block minor updates while present.

**❌ Cons**

- Myth: moving to a new OpenShift version means building a new cluster.
- Myth: only the stable channel is supported by Red Hat.
- Myth: no updates in the console means no newer versions exist.
- Myth: a CVO override is a harmless way to tweak a platform deployment.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving spec.channel empty | The cluster never sees updates and falls behind on security fixes | Set a channel with oc adm upgrade channel |
| Forcing an update with --force or --allow-explicit-upgrade | Signature and safety checks are skipped on an untested path | Pick a version from the recommended list |
| Upgrading with Degraded operators | The update stalls halfway with Failing True | Make every operator healthy first |
| Leaving overrides in place | Upgradeable stays False and minor updates are blocked | Remove overrides as soon as debugging ends |
| Ignoring conditional update risks | A known bug hits your exact setup | Read the linked risk and wait for a fixed version |

---

## 10. Interview Questions on This Topic

Upgrade questions are standard in OpenShift admin interviews, and the CVO is at the centre of every good answer.

| Question | What a strong answer includes |
|---|---|
| What does the CVO do? | Applies the release payload, keeps platform manifests in place, drives updates |
| Why might a cluster show no updates? | No channel set, no network to the update service, or nothing newer in the channel |
| What is the difference between fast and stable? | Same releases; stable waits for data from fast clusters |
| What order does an upgrade follow? | CVO first, run levels in order, control plane operators, nodes last through the MCO |
| What blocks a minor upgrade? | Upgradeable False from any operator or from CVO overrides |

#### A weak answer and a strong one

> The CVO upgrades the cluster. You click update in the console and it upgrades.

> The CVO reads the ClusterVersion object, applies every manifest from the signed release payload and asks the update service for safe paths from its channel. During an update it replaces itself, applies run levels in order and leaves node reboots to the Machine Config Operator. When our console showed no updates, I found spec.channel was empty, set stable-4.19, ran a pre check and patched to 4.19.21 with no downtime.

The strong answer explains the payload, the channel and the update order, and ends with a real problem the candidate diagnosed from the CVO's own warning.

---

## 11. Try This Today

Spend 30 minutes on OpenShift Local, which needs a free Red Hat developer account, or on any test cluster where you can read cluster scoped objects.

- **Read the object:** run `oc get clusterversion version -o yaml` and find the channel, desired version and every condition.
- **Check updates:** run `oc adm upgrade` and explain each line of its output in your own words.
- **Find the CVO:** run `oc get pods -n openshift-cluster-version` and read the first lines of its log.
- **Write the pre check:** save the script from section 7, run `shellcheck` on it and try it against your cluster without starting an upgrade.

---

## 12. Key Takeaways

- The CVO installs every cluster operator from one signed release payload and keeps their manifests exactly as shipped.
- The ClusterVersion object named version holds the channel, desired update, history and conditions.
- No channel means no update checks; set one with oc adm upgrade channel.
- Updates run CVO first, then run levels in order, with node reboots last through the Machine Config Operator.
- Overrides and Upgradeable False block minor updates, so remove overrides and fix operators before upgrade night.
- Next up is **Cluster Operator lifecycle**, which follows a single cluster operator from install through updates, degraded states and recovery.
