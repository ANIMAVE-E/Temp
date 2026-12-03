# OpenShift release channels

*OpenShift › Cluster Upgrades*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-release-channels

Esha was the platform engineer for a health insurance company in Pune. Three OpenShift clusters ran the business: a 12 node dev cluster, a staging cluster, and a 36 node production cluster behind the claims portal, which handled about 40,000 claims a day. Updates were Esha's job, and the routine was simple. When the web console showed a new version, Esha read the release notes and clicked Update in the evening.

One Tuesday a new 4.18 patch appeared, and Esha applied it to production at 7 PM. On Thursday morning claim document uploads started taking 40 seconds instead of 3. Over three hours, about 2,300 claims were stuck in a queue and the call centre phones did not stop. The cause was a regression in that patch. A week later Red Hat flagged the update as carrying a known risk, and it never reached the stable channel. Production had been on the `fast-4.18` channel since a proof of concept two years earlier. Nobody had looked at the channel since.

Esha learnt that clicking Update was never the real decision. The real decision was which channel the cluster listened to. This topic is about that choice.

![Map of this topic. A black header node, OpenShift release channels, points to six parts. The four channels, candidate, fast, stable and eus. Reading your channel, oc adm upgrade. How releases move, from candidate to stable. Esha's slow uploads, fast channel in production. Update graph and risks, conditional updates. And interview questions, what they ask.](../images/openshift-openshift-release-channels/1796029616372-761565704.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Release Channel Is

> 💡 **In one line**
> 
> A release channel is a named list of OpenShift versions, such as stable-4.18, that your cluster subscribes to, and it decides which updates the cluster is offered and how quickly new versions reach it.

Every OpenShift 4 cluster has one object called `ClusterVersion`, named `version`. Its `spec.channel` field holds the channel name. The **Cluster Version Operator** (CVO) running inside the cluster regularly asks Red Hat's update service a question: "I am on this version and this channel, where can I go next?" The answer is the list of updates you see in the console and in `oc adm upgrade`.

A channel does not install anything by itself. It is a filter. It controls what you are offered, and you still choose when to start an update.

---

## 2. The Four Channel Types

Each channel name has a type and a minor version, for example `fast-4.18`. There are four types.

| Channel | What it contains | Supported? | Good for |
|---|---|---|---|
| candidate-4.y | Every build Red Hat ships, including release candidates of the next minor such as 4.19.0-rc.2 | Release candidates are not supported | Lab clusters, early testing of what is coming |
| fast-4.y | A version as soon as Red Hat declares it generally available | Yes, fully supported | Dev and test clusters, getting fixes early |
| stable-4.y | A version after it has run on many clusters in fast with no serious problems found | Yes, fully supported | Production |
| eus-4.y | The same releases as stable, for even numbered minors like 4.16, 4.18 and 4.20 | Yes, with Extended Update Support | Teams that update minor versions once a year or so |

Two points confuse beginners. First, fast is not a beta channel. A release in fast is a fully supported GA release; it has simply had less time in the field. Second, a release in fast is not guaranteed to reach stable. If a serious bug turns up, Red Hat can hold it back or mark the path to it as risky. That is what Esha's production cluster walked into.

---

## 3. How a Release Moves Through the Channels

A new patch version follows the same journey every time. The exact delay between channels changes from release to release, so treat it as days to a few weeks, not a fixed number.

![Two rows showing how a release moves. Top row from left to right: a new 4.18.z build from Red Hat goes into candidate-4.18, which is for testing and not supported, then into fast-4.18 once it is GA and fully supported, highlighted in yellow. Bottom row: real world data from connected clusters and Red Hat SRE checks leads to stable-4.18, the safest choice for production, shown in black, and then to eus-4.18, which exists only for even numbered minors, shown in grey.](../images/openshift-openshift-release-channels/1796029618479-429164785.png)

*A release earns its place in stable by running safely in fast first.*

- **Candidate:** the build appears here first. Engineers who want to see the next version early use it on throwaway clusters.
- **Fast:** on the GA date the release lands in fast. Many connected clusters update to it and send health data back through Telemetry.
- **Stable:** once Red Hat is confident from that data and from its own SRE fleets, the release is promoted to stable.
- **EUS:** for even numbered minors, the same releases appear in the eus channel, which is also the channel used for EUS to EUS updates.

Red Hat ships a new minor version about every four months, and a new patch version of a supported minor usually every week or two. Even numbered minors can get a longer support window through Extended Update Support, which is why some banks and insurers move only from one even release to the next.

---

## 4. The Update Graph and the Update Service

Behind the channels is a graph. Each **node** is a version, and each **edge** is a tested path from one version to another. You can only update along an edge. Red Hat publishes this graph through the **OpenShift Update Service** (OSUS), whose upstream project is called Cincinnati. Connected clusters use the hosted service at `api.openshift.com`. Disconnected clusters can run their own copy of OSUS as an Operator.

![Flow from top to bottom. The Cluster Version Operator, in yellow, sends its channel and version to the OpenShift Update Service, which is api.openshift.com by default. The service returns the update graph of versions and edges. The graph splits into two outputs: recommended updates with no known risk for this cluster, in black, and conditional updates with a known risk to read first, in yellow. Both lead to the admin picking a target with oc adm upgrade --to.](../images/openshift-openshift-release-channels/1796029619913-646930937.png)

*Your cluster asks, the update service answers, and you choose the target.*

Some edges are **conditional**. They carry a named risk and a rule that checks whether your cluster is exposed, for example a bug that only hits clusters on a certain platform or using a certain storage driver. If the rule matches, the CVO lists that update as supported but not recommended. This is how Red Hat warns you about a problem found after a release shipped.

---

## 5. Reading and Changing Your Channel

The fastest check is `oc get clusterversion`. The outputs in this section are from a connected 4.18 cluster; your versions and digests will differ.

```bash
oc get clusterversion
```

```plaintext
NAME      VERSION   AVAILABLE   PROGRESSING   SINCE   STATUS
version   4.18.12   True        False         9d      Cluster version is 4.18.12
```

It shows the version but not the channel. For the full picture, use `oc adm upgrade` with no arguments. It changes nothing; it only reads.

```bash
oc adm upgrade
```

```plaintext
Cluster version is 4.18.12

Upstream is unset, so the cluster will use an appropriate default.
Channel: fast-4.18 (available channels: candidate-4.18, candidate-4.19, eus-4.18, fast-4.18, fast-4.19, stable-4.18, stable-4.19)

Recommended updates:

  VERSION     IMAGE
  4.18.14     quay.io/openshift-release-dev/ocp-release@sha256:9c4e7a1b2f63d08e5a71c4b9e2d6f3a80c15b7e94d2a6f8c3b01e5d7a9c4f2e6
  4.18.13     quay.io/openshift-release-dev/ocp-release@sha256:2b7f0d9e4c13a86b5e2f7c0d91a4b3e68f2c5d07a1e9b4c6d3f8a2e0b7c5d1f9

Additional updates which are not recommended for your cluster configuration are available, to view those re-run the command with --include-not-recommended.
```

- **Upstream is unset:** the cluster uses Red Hat's hosted update service. A disconnected cluster shows its own OSUS URL here.
- **Channel:** the current channel, plus the channels this version can join. Note that stable-4.19 is listed even though you are on 4.18, because 4.18 releases with a path to 4.19 also appear in the 4.19 channels.
- **Recommended updates:** versions you can move to with no known risk for this cluster.

When you look after several clusters, a small script saves time. Esha now runs this every Monday.

```bash
#!/usr/bin/env bash
set -euo pipefail
for ctx in dev-cluster staging-cluster prod-cluster; do
  channel=$(oc --context "$ctx" get clusterversion version -o jsonpath='{.spec.channel}')
  version=$(oc --context "$ctx" get clusterversion version -o jsonpath='{.status.desired.version}')
  printf '%-16s %-14s %s\n' "$ctx" "$channel" "$version"
done
```

*Prints the channel and the target version of every cluster context in one table.*

```plaintext
dev-cluster      fast-4.18      4.18.14
staging-cluster  stable-4.18    4.18.12
prod-cluster     stable-4.18    4.18.12
```

#### Changing the channel

You need cluster admin rights. The cleanest way is the purpose built subcommand.

```bash
oc adm upgrade channel stable-4.18
```

*Switches the channel. The CVO fetches the new list of updates within a minute or two.*

Under the hood this edits `spec.channel` on the ClusterVersion object, so a `oc patch` or a GitOps tool can set it too.

```bash
oc patch clusterversion version --type merge -p '{"spec":{"channel":"stable-4.18"}}'
```

```yaml
apiVersion: config.openshift.io/v1
kind: ClusterVersion
metadata:
  name: version
spec:
  clusterID: 5b1d7c3e-8f4a-4b6e-9c21-0d7a3e9f6b42
  channel: stable-4.18
```

*The relevant part of the ClusterVersion object. Keep the clusterID your cluster already has; never copy one from another cluster.*

In the web console the same setting lives under **Administration**, then **Cluster Settings**, then the **Details** tab, where the channel has a small pencil icon next to it.

> **Note**
> 
> Changing the channel never starts an update and never downgrades the cluster. If you move from fast-4.18 to stable-4.18 while running a version that is not yet in stable, you simply see no recommended updates until stable catches up with you.

---

## 6. Conditional Updates and Known Risks

The last line of the earlier output said more updates exist. Here is what it was hiding.

```bash
oc adm upgrade --include-not-recommended
```

```plaintext
Cluster version is 4.18.12

Upstream is unset, so the cluster will use an appropriate default.
Channel: fast-4.18 (available channels: candidate-4.18, candidate-4.19, eus-4.18, fast-4.18, fast-4.19, stable-4.18, stable-4.19)

Recommended updates:

  VERSION     IMAGE
  4.18.14     quay.io/openshift-release-dev/ocp-release@sha256:9c4e7a1b2f63d08e5a71c4b9e2d6f3a80c15b7e94d2a6f8c3b01e5d7a9c4f2e6
  4.18.13     quay.io/openshift-release-dev/ocp-release@sha256:2b7f0d9e4c13a86b5e2f7c0d91a4b3e68f2c5d07a1e9b4c6d3f8a2e0b7c5d1f9

Supported but not recommended updates:

  Version: 4.18.15
  Image: quay.io/openshift-release-dev/ocp-release@sha256:e1a6c3f9b4d27a05c8e3f1b6d9a2c74e0b5f8d3a6c1e9f2b7d4a0c5e8f3b6a19
  Recommended: False
  Reason: CSIVolumeAttachLatency
  Message: Clusters using some CSI drivers may see volume attach take several minutes after this update.
```

The cluster can still go to 4.18.15. Red Hat supports it. But Red Hat is telling you that clusters like yours hit a problem on that path. A sensible engineer reads the linked bug, waits for a later patch that fixes it, and picks a recommended version instead.

> 💡 **Why Esha got burnt**
> 
> On fast, Esha updated production on the day the release came out, before any risk had been found. A week later Red Hat marked that path as conditional and the release never reached stable. A production cluster on stable would not have been offered it at all. The channel was doing the risk check that Esha thought the Update button was doing.

---

## 7. Esha's Clusters, Set Up Properly

After the incident Esha wrote a channel policy for all three clusters and got it approved in one meeting.

1. **Dev on fast:** `oc adm upgrade channel fast-4.18` on the 12 node dev cluster, updated within a few days of each release, so problems show up there first.
2. **Staging and production on stable:** both switched to `stable-4.18`, so they only see releases that have survived fast.
3. **Soak time:** a version must run on dev for at least seven days before staging, and on staging for a week before production.
4. **Always check risks:** every change ticket includes the output of `oc adm upgrade --include-not-recommended`.
5. **Pin the target:** production updates use `oc adm upgrade --to=4.18.14`, the exact version tested in staging, never "latest".
6. **Plan the next minor:** because 4.18 is an EUS release, the team will decide each year whether to go to 4.19 or wait and use the eus channel to reach 4.20.

Two months later a patch release showed a known risk for clusters on their storage driver. The dev cluster had already flagged slow volume mounts in testing, production was never offered the release, and the claims portal kept its normal 3 second uploads. Esha spent that week on other work.

---

## 8. Common Myths

**✅ Pros**

- Reality: fast releases are GA and fully supported; they have just had less time in the field.
- Reality: switching channels only changes what you are offered; it never starts or reverses an update.
- Reality: Red Hat can still flag risks after promotion, so check before every update even on stable.
- Reality: eus channels only exist for even numbered minors.

**❌ Cons**

- Myth: fast is a beta channel and Red Hat will not support it.
- Myth: changing the channel upgrades or downgrades the cluster right away.
- Myth: once a release is in stable, nothing can ever go wrong with it.
- Myth: every minor version has an eus channel.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving production on fast or candidate | Production meets new bugs before anyone else does | Use stable for production and fast for dev |
| Never checking the channel after install | A test setting from years ago decides production risk | List channels for every cluster on a schedule |
| Ignoring not recommended updates | You update straight into a known risk | Run oc adm upgrade --include-not-recommended first |
| Using --to-latest in production | You get a version no lower environment has run | Use --to with the exact version tested in staging |
| Copying a ClusterVersion YAML between clusters | A wrong clusterID confuses Telemetry and support | Patch only spec.channel |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What release channels does OpenShift have? | candidate, fast, stable, eus, with the minor version in the name, and what each is for |
| Is fast supported? | Yes, fast releases are GA; stable adds field time and data before promotion |
| How does a cluster find updates? | The CVO asks the OpenShift Update Service with its channel and version and gets a graph |
| What is a conditional update? | A supported edge with a known risk for some clusters, shown with --include-not-recommended |
| How would you set channels across environments? | Dev on fast, staging and production on stable, soak time, pinned target versions |

#### A weak answer and a strong one

> OpenShift has stable and fast channels. Stable is for production and fast is for testing new features.

> Each cluster subscribes to a channel like stable-4.18 through the ClusterVersion object. Candidate has every build, fast gets a release on its GA date, stable gets it after Red Hat has data from fast, and eus exists for even minors. All but release candidates are supported. In my last role dev ran on fast and production on stable, and before each change I checked oc adm upgrade --include-not-recommended for known risks.

The strong answer knows that fast is supported, explains the flow between channels and ends with a policy the candidate actually followed.

---

## 11. Try This Today

You can explore the real update graph for free, with no cluster and no login. Red Hat's hosted update service answers plain HTTP requests.

```bash
curl -s -H 'Accept: application/json' 'https://api.openshift.com/api/upgrades_info/v1/graph?channel=stable-4.18&arch=amd64' | jq -r '.nodes[].version' | sort -V | tail -5
```

```plaintext
4.18.10
4.18.11
4.18.12
4.18.13
4.18.14
```

- **Compare channels:** run it again with `fast-4.18` and `candidate-4.18` and note which versions exist only in the faster channels.
- **Count risks:** replace the jq part with `jq '.conditionalEdges | length'` to see how many conditional paths the channel has.
- **Look ahead:** try `stable-4.19` and spot the 4.18 versions that appear there; those are the ones with a path to 4.19.

---

## 12. Key Takeaways

- A release channel is a filter on the update graph; it decides what a cluster is offered, not when it updates.
- candidate is for testing, fast gets GA releases first, stable gets them after field data, and eus exists for even minors.
- The Cluster Version Operator asks the OpenShift Update Service with its channel and version, and gets recommended and conditional updates back.
- Check `oc adm upgrade --include-not-recommended` before every update, and pin production to a version tested lower down.
- Dev on fast and production on stable gives you an early warning system for free.
- Next up is **Minor upgrades**, which walks through moving a cluster from one minor version to the next, such as 4.18 to 4.19, safely.
