# Disconnected upgrades

*OpenShift › Cluster Upgrades*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-disconnected-upgrades

Aadhya was a platform engineer at a private bank's technology centre in Mumbai. The core banking integration layer ran on an OpenShift cluster with no internet access at all: 3 control plane nodes, 18 workers and a mirror registry, all behind a firewall that the security team guarded closely. Getting anything into that network meant a signed request, a scanned USB disk and a wait of about a week.

The cluster was on 4.16.30 and needed to reach 4.18.24 before support for 4.16 ended. Aadhya mirrored the 4.18.24 release, carried 38 GB across, and started the upgrade at 11 PM on a Saturday inside a 4 hour window. Within minutes it was clear the cluster could not jump two minor versions in one step. Nobody had mirrored a 4.17 release. The window was wasted, and the next transfer took 9 days to get approved.

Upgrading a disconnected cluster is the same Cluster Version Operator doing the same work. The difference is that everything the cluster normally fetches from Red Hat, the update graph, release signatures and images, must be planned, mirrored and carried in ahead of time. This lesson walks through doing that properly.

![Map of this topic. At the top is Disconnected upgrades. Below it are six parts: why it is different, no graph and no signatures. Plan the path, EUS and shortest path. Mirror and carry, disk, transfer and registry. Apply the resources, IDMS, signatures and catalogs. Local Update Service, a graph inside the network. And interview questions, what they really ask.](../images/openshift-disconnected-upgrades/1796030004719-794884262.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Disconnected Upgrade Actually Is

> 💡 **In one line**
> 
> A disconnected upgrade is an OpenShift cluster update where the release images, release signatures, operator catalogs and update graph are first mirrored into a registry inside the network, so the Cluster Version Operator can update the cluster without reaching any Red Hat service.

A connected cluster asks the Red Hat update service which versions it can move to, downloads the release image from `quay.io`, checks its signature online and then rolls it out. A disconnected cluster can do none of that by itself. If you run `oc adm upgrade` on one with nothing set up, it reports that it cannot retrieve available updates.

| Step | Connected cluster | Disconnected cluster |
|---|---|---|
| Find available versions | Red Hat's public update service | Local OpenShift Update Service, or you pick a digest by hand |
| Get release images | Pulled from quay.io | Mirrored with oc-mirror into your registry |
| Verify the release | Signatures fetched online | Signature config maps applied from oc-mirror output |
| Update operators | Red Hat catalogs online | Mirrored catalog for the new version |
| Lead time | Minutes | Days, because of transfer approvals |

---

## 2. Plan the Path Before You Mirror Anything

This is where Aadhya's first attempt failed. OpenShift updates one minor version at a time. Going from 4.16 to 4.18 means passing through a 4.17 release, and not every 4.17 release has a supported edge to every 4.18 release.

- **Check the update path:** use the Red Hat OpenShift Update Graph tool on the Customer Portal from a connected laptop. Enter your current version, channel and target, and it lists the exact hops.
- **Prefer EUS to EUS:** 4.16 and 4.18 are Extended Update Support releases. With an `eus-4.18` channel you update the control plane twice but reboot workers only once.
- **Mirror every hop:** the intermediate 4.17 release must be in your registry, along with its signature.
- **Mirror the operators too:** operators must support the new version before the cluster moves, so mirror the 4.18 catalog in the same trip.

> **Note**
> 
> Check the upgrade prerequisites from earlier in this module before you mirror: no degraded cluster operators, no pending admin acknowledgements you have not read, and a fresh etcd backup. A failed precheck after a 9 day transfer is the most expensive kind.

---

## 3. Mirroring the Release With oc-mirror

oc-mirror v2 reads an **ImageSetConfiguration** and pulls everything you list. The `shortestPath` field tells it to mirror only the releases on the shortest supported path between `minVersion` and `maxVersion`, instead of every release in between.

```yaml
apiVersion: mirror.openshift.io/v2alpha1
kind: ImageSetConfiguration
mirror:
  platform:
    channels:
      - name: eus-4.18
        type: ocp
        minVersion: 4.16.30
        maxVersion: 4.18.24
        shortestPath: true
    graph: true
  operators:
    - catalog: registry.redhat.io/redhat/redhat-operator-index:v4.18
      packages:
        - name: cincinnati-operator
        - name: openshift-gitops-operator
        - name: cluster-logging

```

*Mirrors the shortest path from 4.16.30 to 4.18.24, the graph data for a local Update Service, and the operators this cluster uses.*

- **graph: true:** also builds a graph data image, which the local Update Service reads to know which updates are safe.
- **cincinnati-operator:** the package name of the OpenShift Update Service operator in the Red Hat catalog.
- **packages:** only the operators you actually run, which keeps the transfer small.

In a fully air gapped network you mirror in two halves. First, on a connected host, mirror to disk:

```bash
oc mirror -c isc.yaml file:///data/mirror --v2
```

*Run on a connected RHEL host with your Red Hat pull secret. It writes archive files into /data/mirror.*

Then carry the folder across through whatever transfer your security team approves, and on a host inside the network push it into the mirror registry:

```bash
oc mirror -c isc.yaml --from file:///data/mirror docker://registry.bank.internal:8443 --v2
ls /data/mirror/working-dir/cluster-resources/
```

*Use the same isc.yaml on both sides. The second command lists the files oc-mirror generated for the cluster.*

After a successful push, the generated folder looks like this. File names can vary slightly between oc-mirror versions.

```plaintext
cs-redhat-operator-index-v4-18.yaml
idms-oc-mirror.yaml
itms-oc-mirror.yaml
signature-configmap.json
signature-configmap.yaml
updateService.yaml
```

![Disconnected upgrade flow. First row: oc-mirror writes to disk on a connected host, then an approved transfer, highlighted in yellow, moves it by USB disk or data diode, then disk to mirror pushes the images to the internal registry. Second row: you apply the generated resources, highlighted in yellow, such as IDMS and signatures. The Update Service then serves the local graph, and finally the Cluster Version Operator updates the cluster from the mirror, shown in black.](../images/openshift-disconnected-upgrades/1796030007182-70636016.png)

*Everything the cluster needs must cross the gap before the maintenance window starts.*

---

## 4. Applying the Generated Resources

The cluster does not know about the new content until you apply these files.

```bash
oc apply -f /data/mirror/working-dir/cluster-resources/
```

*Applies the IDMS and ITMS, the new CatalogSource, the release signature config map and the UpdateService.*

- **IDMS and ITMS:** redirect image pulls from quay.io and registry.redhat.io to the mirror. New releases may add new repositories, so always apply the latest files.
- **Signature config map:** lands in `openshift-config-managed` with the label `release.openshift.io/verification-signatures`. The CVO reads it to verify the release, so you never need `--force`.
- **CatalogSource:** points OperatorHub at the mirrored 4.18 operator catalog.

Before the window, confirm every hop is actually in the registry. This small script uses `skopeo` from the bastion:

```bash
#!/usr/bin/env bash
set -euo pipefail

REPO="registry.bank.internal:8443/openshift/release-images"

for version in 4.17.38 4.18.24; do
  if skopeo inspect --raw "docker://${REPO}:${version}-x86_64" > /dev/null; then
    echo "OK       ${version}"
  else
    echo "MISSING  ${version}"
  fi
done

```

*oc-mirror v2 keeps the version tags, so each release can be checked by name.*

```plaintext
OK       4.17.38
OK       4.18.24
```

---

## 5. Running a Local OpenShift Update Service

The **OpenShift Update Service** (OSUS) is Red Hat's update graph server, packaged as an operator you run inside your network. With it, the console and `oc adm upgrade` show recommended updates exactly as they do on a connected cluster.

```yaml
apiVersion: updateservice.operator.openshift.io/v1
kind: UpdateService
metadata:
  name: update-service
  namespace: openshift-update-service
spec:
  replicas: 2
  releases: registry.bank.internal:8443/openshift/release-images
  graphDataImage: registry.bank.internal:8443/openshift/graph-image:latest

```

*oc-mirror writes a file like this as updateService.yaml. Install the OpenShift Update Service operator from the mirrored catalog first.*

OSUS reads releases from the registry, so the cluster must trust the registry's CA under a key named `updateservice-registry` in the config map referenced by `image.config.openshift.io/cluster`. Then point the cluster at the local graph:

```bash
GRAPH=$(oc get updateservice update-service -n openshift-update-service -o jsonpath='{.status.policyEngineURI}/api/upgrades_info/v1/graph')
oc patch clusterversion version --type merge -p "{\"spec\":{\"upstream\":\"${GRAPH}\"}}"
oc adm upgrade channel eus-4.18
oc adm upgrade
```

*Reads the policy engine URL, sets it as the cluster's upstream, selects the EUS channel and lists updates.*

On Aadhya's cluster the last command printed something like this; your versions and digests will differ.

```plaintext
Cluster version is 4.16.30

Upstream: https://update-service-policy-engine-route-openshift-update-service.apps.ocp.bank.internal/api/upgrades_info/v1/graph
Channel: eus-4.18

Recommended updates:

  VERSION     IMAGE
  4.17.38     registry.bank.internal:8443/openshift/release-images@sha256:5c1f0e2a9b7d4e6f8a3c2b1d0e9f8a7b6c5d4e3f2a1b0c9d8e7f6a5b4c3d2e1f
```

#### Without the Update Service

Small teams sometimes skip OSUS and update by digest. Find the digest on a connected host, then pass the mirrored image to the cluster:

```bash
DIGEST=$(oc adm release info -o 'jsonpath={.digest}' quay.io/openshift-release-dev/ocp-release:4.17.38-x86_64)
echo "$DIGEST"
oc adm upgrade --allow-explicit-upgrade --to-image "registry.bank.internal:8443/openshift/release-images@${DIGEST}"
```

*Run the first line on a connected host and carry the digest across; the last line runs against the cluster. You lose the graph's safety checks, so verify the path yourself.*

---

## 6. The EUS to EUS Update, Step by Step

![EUS to EUS update flow. First row: pause the worker machine config pool so workers stay on 4.16. Then update the control plane from 4.16 to 4.17, highlighted in yellow, and then from 4.17 to 4.18, also yellow. Second row: unpause the workers, which reboot once each, and the cluster ends on 4.18.24 in one window with one drain per worker, shown in black.](../images/openshift-disconnected-upgrades/1796030008439-912753843.png)

*Workers skip the middle version, so applications see only one round of node drains.*

1. **Take an etcd backup** and copy it off the cluster.
2. **Pause the worker pool:** `oc patch mcp/worker --type merge -p '{"spec":{"paused":true}}'`.
3. **Update to 4.17:** `oc adm upgrade --to=4.17.38`, then watch `oc get clusterversion` until it completes.
4. **Read and acknowledge** any admin gate the cluster raises before the next hop.
5. **Update to 4.18:** `oc adm upgrade --to=4.18.24` and wait for all cluster operators to settle.
6. **Unpause workers:** set `paused` back to false and watch `oc get mcp` until the worker pool shows UPDATED True.
7. **Update operators** from the mirrored 4.18 catalog.

> 💡 **Aadhya's second attempt**
> 
> Three weeks later Aadhya carried one 52 GB transfer containing 4.17.38, 4.18.24, their signatures, the graph data and the 4.18 operator catalog. Everything was applied and checked on the Thursday before. On Saturday night the control plane went through both hops and the 18 workers rebooted once each. The cluster reached 4.18.24 in 3 hours 10 minutes, inside the window, with no second transfer needed.

---

## 7. Common Myths

**✅ Pros**

- Reality: the same CVO does the update; only the sources of images, graph and signatures change.
- Reality: applied signature config maps let the CVO verify releases offline.
- Reality: shortestPath mirrors only the hops you need, which keeps transfers small.
- Reality: a local Update Service gives the same recommended updates as a connected cluster.

**❌ Cons**

- Myth: disconnected clusters need a completely different upgrade process.
- Myth: you have to use --force because signatures cannot be checked offline.
- Myth: you must mirror every release in a channel to be safe.
- Myth: without internet you can only update by guessing digests.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Mirroring only the target version | The cluster cannot skip a minor version | Use minVersion, maxVersion and shortestPath |
| Forgetting the operator catalog | Operators block or break after the update | Mirror the new catalog in the same trip |
| Using --force to skip signatures | No verification of what you install | Apply the signature config map |
| Updating by tag | Tags can move; you may install the wrong payload | Always update by digest |
| Not applying the new IDMS | Pulls go to quay.io and fail | Apply every file in cluster-resources |
| Checking the mirror on the night | Missing images found mid window | Run the skopeo check days before |

---

## 9. Interview Questions on This Topic

Banks, telecoms and government projects run many disconnected clusters, so this topic comes up often in their interviews.

| Question | What a strong answer includes |
|---|---|
| How do you upgrade a disconnected cluster? | Plan the path, oc-mirror with shortestPath, apply cluster-resources, OSUS or digest |
| How does the cluster verify releases offline? | Signature config maps in openshift-config-managed |
| What is the OpenShift Update Service? | A local update graph server; set spec.upstream in ClusterVersion |
| Why update by digest? | Digests are immutable; tags can change |
| What is an EUS to EUS update? | Pause workers, two control plane hops, one worker reboot |

#### A weak answer and a strong one

> We download the new release, push it to our registry and run oc adm upgrade.

> I first check the path with the Update Graph tool, for example 4.16 to 4.18 through 4.17 on the EUS channel. oc-mirror v2 mirrors that shortest path plus graph data and the new operator catalog to disk, we carry it across and push it to the mirror registry. We apply IDMS, signatures and catalogs, point ClusterVersion at our local Update Service, check every hop with skopeo, then pause workers and do both control plane hops in one window.

The strong answer covers the path, the transfer, signatures and the actual update, in the right order.

---

## 10. Try This Today

Practise the planning half for free from any laptop in about 20 minutes, no cluster needed.

- **Plan a path:** open the Red Hat OpenShift Update Graph tool on the Customer Portal with a free Red Hat Developer account and plan 4.16 to 4.18 on the EUS channel. Write down each hop.
- **Write the config:** create an ImageSetConfiguration with those versions, `shortestPath: true`, `graph: true` and two operators, and lint it with `yamllint`.
- **Dry run:** install oc-mirror on a Linux VM and run `oc mirror -c isc.yaml file:///tmp/mirror --v2 --dry-run` with your pull secret to see which images it would copy and how large the transfer would be.
- **Write the runbook:** list the seven EUS steps from this lesson with the exact commands for your versions.

---

## 11. Key Takeaways

- A disconnected upgrade uses the normal CVO; you supply images, signatures, catalogs and the graph yourself.
- Plan the path first, then mirror every hop with minVersion, maxVersion and shortestPath.
- Apply everything in cluster-resources, especially IDMS and the signature config map, and never use --force.
- A local OpenShift Update Service restores recommended updates; otherwise update by digest only.
- EUS to EUS updates pause workers so they reboot once across two control plane hops.
- Next up is **Backup strategy**, which starts the backup and disaster recovery module by deciding what to protect, how often and where.
