# Disconnected clusters

*OpenShift › Advanced OpenShift*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-disconnected-clusters

Charvi is a platform engineer at a public sector bank in Mumbai. The bank runs two production OpenShift 4.18 clusters with 38 internal apps. After a security audit, a new rule arrived: production networks must have no outbound internet access. On a Thursday evening the network team closed the firewall exactly as written.

Friday morning was rough. Three teams pushed releases and their pods sat in `ImagePullBackOff`, because the nodes could no longer reach `registry.redhat.io` or `quay.io`. An operator upgrade hung half way. The cluster update planned for the weekend could not even list available versions. By noon 26 pods were failing and the firewall was opened again for 4 hours, which the security team was not happy about.

Nothing was wrong with the clusters. They simply had never been built to live without the internet. OpenShift fully supports that way of working, and this lesson shows the pieces Charvi needed: a mirror registry, `oc-mirror`, mirror sets, local catalogs and a local update graph.

![Map of this topic. A black header node reads Disconnected clusters and points to six parts. What disconnected means: no direct internet. How images flow: source, mirror and nodes. Mirroring content: mirror registry and oc-mirror. Pointing the cluster: IDMS, ITMS and catalogs. Updates and operators: signatures and the update graph. Interview questions: what they really ask.](../images/openshift-disconnected-clusters/1796028956533-450965527.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Disconnected Cluster Is

> 💡 **In one line**
> 
> A disconnected cluster is an OpenShift cluster whose nodes cannot reach the internet, so every release image, operator and app image it needs is first copied into a registry inside the network, and the cluster is told to pull from there instead.

Red Hat documentation calls this a **disconnected** or **restricted network** installation. Banks, defence, telecom and government sites use it for compliance, and factories or ships use it because the link is slow or unreliable. The cluster still needs internal DNS, NTP and a load balancer; only the outside world is missing.

The key idea is **mirroring**. A host that is allowed to reach Red Hat's registries copies the exact images you need into a **mirror registry** inside your network. The cluster then gets rules that say "when you want an image from `quay.io`, fetch the same digest from the mirror".

---

## 2. Connected, Proxy, Disconnected and Air Gapped

| Mode | How the cluster reaches content | Typical use |
|---|---|---|
| Connected | Direct internet from the nodes | Most cloud and startup clusters |
| Behind a proxy | Cluster wide proxy with httpProxy, httpsProxy and noProxy | Enterprises that allow filtered egress |
| Disconnected with a mirror host | Mirror registry inside, fed by a host that has internet | Banks and regulated companies |
| Fully air gapped | Content carried in on disks, no network path at all | Defence and critical infrastructure |

A proxy is not disconnected: the cluster still talks to the internet, just through a gate. This lesson covers the third row, where a mirror host bridges the gap over the network. The fourth row, where content moves on physical media, is the next topic.

---

## 3. How Images Flow

![Image flow in two rows. Top row from left to right: Red Hat registries such as quay.io and registry.redhat.io. The mirror host, which runs oc-mirror, highlighted in yellow. The mirror registry inside the network, highlighted in yellow. An arrow drops to the bottom row: IDMS and ITMS rules redirect image pulls. CRI-O on each node pulls from the mirror. Pods run in black, with no internet needed.](../images/openshift-disconnected-clusters/1796028957496-102548681.png)

*Images are copied once to the mirror. Nodes never talk to the internet.*

- **Mirror host:** a RHEL machine, often in a DMZ, allowed to reach Red Hat registries and to push to the mirror registry.
- **Mirror registry:** any registry that supports Docker v2 schema 2, such as Red Hat Quay, Harbor, JFrog Artifactory or Nexus. Red Hat also ships a small free Quay based *mirror registry for Red Hat OpenShift* for exactly this job.
- **Mirror sets:** `ImageDigestMirrorSet` (IDMS) for pulls by digest and `ImageTagMirrorSet` (ITMS) for pulls by tag. The Machine Config Operator writes them into `/etc/containers/registries.conf` on every node.
- **CRI-O:** the container runtime on each node. It reads those rules and pulls the same image from the mirror, without the pod spec changing.

---

## 4. Mirroring Content with oc-mirror

Charvi set up the small Red Hat mirror registry on a RHEL 9 VM with 1 TB of disk. A single OpenShift release is roughly 20 to 30 GB, and operator catalogs add much more, so size the disk for several versions.

```bash
./mirror-registry install \
  --quayHostname mirror.corp.example.in \
  --quayRoot /opt/quay

podman login mirror.corp.example.in:8443
```

*The installer starts Quay on port 8443 and prints the generated init user password. Log in once so oc-mirror can push.*

Next comes the **ImageSetConfiguration**, the shopping list for `oc-mirror`. It says which OpenShift versions, which operators from which catalog, and which extra images to copy. Mirroring a whole operator catalog can run into hundreds of GB, so list only the packages you use.

```yaml
apiVersion: mirror.openshift.io/v2alpha1
kind: ImageSetConfiguration
mirror:
  platform:
    channels:
      - name: stable-4.18
        minVersion: 4.18.20
        maxVersion: 4.18.24
    graph: true
  operators:
    - catalog: registry.redhat.io/redhat/redhat-operator-index:v4.18
      packages:
        - name: openshift-gitops-operator
        - name: rhbk-operator
        - name: cluster-logging
  additionalImages:
    - name: registry.redhat.io/ubi9/ubi-minimal:latest
    - name: registry.redhat.io/ubi9/openjdk-21:latest

```

*A v2 ImageSetConfiguration. graph: true also mirrors the update graph data for a local OpenShift Update Service.*

Run the mirror from the mirror host. On OpenShift 4.18 and later the `--v2` flag selects the current version of the plugin, and the pull secret from the Red Hat Hybrid Cloud Console must be in your container auth file.

```bash
oc mirror -c imageset-config.yaml \
  --workspace file:///opt/mirror/ws \
  docker://mirror.corp.example.in:8443 \
  --v2
```

```plaintext
[INFO]   : workspace set to file:///opt/mirror/ws
[INFO]   : collecting release images...
[INFO]   : collecting operator images...
[INFO]   : collecting additional images...
[INFO]   : 191 / 191 release images mirrored successfully
[INFO]   : 64 / 64 operator images mirrored successfully
[INFO]   : 2 / 2 additional images mirrored successfully
[INFO]   : /opt/mirror/ws/working-dir/cluster-resources/idms-oc-mirror.yaml file created
[INFO]   : /opt/mirror/ws/working-dir/cluster-resources/itms-oc-mirror.yaml file created
[INFO]   : /opt/mirror/ws/working-dir/cluster-resources/cs-redhat-operator-index-v4-18.yaml file created
[INFO]   : /opt/mirror/ws/working-dir/cluster-resources/updateService.yaml file created
[INFO]   : mirror time     : 38m12s
```

*Trimmed output from a first run; the real output also shows progress bars. Later runs copy only what changed.*

---

## 5. Pointing the Cluster at the Mirror

`oc-mirror` does not change the cluster. It writes the resources you apply. Here is what the generated files look like, shortened.

```yaml
apiVersion: config.openshift.io/v1
kind: ImageDigestMirrorSet
metadata:
  name: idms-release-0
spec:
  imageDigestMirrors:
    - mirrors:
        - mirror.corp.example.in:8443/openshift/release
      source: quay.io/openshift-release-dev/ocp-v4.0-art-dev
    - mirrors:
        - mirror.corp.example.in:8443/openshift/release-images
      source: quay.io/openshift-release-dev/ocp-release
    - mirrors:
        - mirror.corp.example.in:8443/ubi9
      source: registry.redhat.io/ubi9
---
apiVersion: operators.coreos.com/v1alpha1
kind: CatalogSource
metadata:
  name: cs-redhat-operator-index-v4-18
  namespace: openshift-marketplace
spec:
  image: mirror.corp.example.in:8443/redhat/redhat-operator-index:v4.18
  sourceType: grpc

```

*Apply everything with `oc apply -f /opt/mirror/ws/working-dir/cluster-resources/`. Always use the exact paths from the generated files.*

Then stop the cluster from trying the internet catalogs, which otherwise sit in an error state and confuse everyone looking at OperatorHub.

```bash
oc patch OperatorHub cluster --type json \
  -p '[{"op": "add", "path": "/spec/disableAllDefaultSources", "value": true}]'

oc get catalogsource -n openshift-marketplace
```

```plaintext
NAME                             DISPLAY   TYPE   PUBLISHER   AGE
cs-redhat-operator-index-v4-18             grpc               2m
```

If the mirror uses a certificate from the bank's internal CA, the nodes must trust it. Create a config map whose key is the registry host with `..` in place of the port colon, then point the image config at it.

```bash
oc create configmap registry-cas -n openshift-config \
  --from-file=mirror.corp.example.in..8443=/etc/pki/ca-trust/source/anchors/corp-ca.crt

oc patch image.config.openshift.io/cluster --type=merge \
  -p '{"spec":{"additionalTrustedCA":{"name":"registry-cas"}}}'
```

For a brand new cluster you give the installer the same information in `install-config.yaml`, together with the mirror registry credentials in the pull secret.

```yaml
imageDigestSources:
  - mirrors:
      - mirror.corp.example.in:8443/openshift/release
    source: quay.io/openshift-release-dev/ocp-v4.0-art-dev
  - mirrors:
      - mirror.corp.example.in:8443/openshift/release-images
    source: quay.io/openshift-release-dev/ocp-release
additionalTrustBundle: |
  -----BEGIN CERTIFICATE-----
  MIIDdzCCAl+gAwIBAgIUQk3x...
  -----END CERTIFICATE-----

```

*Part of install-config.yaml for a disconnected install. imageDigestSources replaced the older imageContentSources field.*

> **Note**
> 
> An IDMS only redirects pulls by digest. If your own Deployments pull images by tag, such as `openjdk-21:latest`, you also need the ITMS file, or those pods keep trying the internet.

---

## 6. Updates and Operators Without the Internet

A connected cluster asks Red Hat's update service which versions it can move to. A disconnected one cannot, so you bring the update data inside as well.

![Update flow in two rows. Top row from left to right: a nightly oc-mirror run fetches new versions. The mirror registry, highlighted in yellow, stores all images. Then you apply the generated resources, such as IDMS and signatures. An arrow drops to the bottom row: the OpenShift Update Service, highlighted in yellow, serves a local update graph. The cluster then updates from the mirror only, shown in black.](../images/openshift-disconnected-clusters/1796028958589-292013542.png)

*Mirror first, apply resources, then update. The order never changes.*

- **Release signatures:** the cluster version operator verifies every release. oc-mirror writes signature config maps into cluster-resources; apply them so you never need `--force`.
- **OpenShift Update Service:** an operator you install from your mirrored catalog. Point it at the mirrored graph data and set `spec.upstream` in ClusterVersion to its URL, and the console shows available updates as usual.
- **Explicit update:** without the Update Service you can update to a mirrored release by digest.

```bash
oc adm release info \
  mirror.corp.example.in:8443/openshift/release-images:4.18.24-x86_64 \
  -o jsonpath='{.digest}{"\n"}'

oc adm upgrade --allow-explicit-upgrade \
  --to-image=mirror.corp.example.in:8443/openshift/release-images@sha256:DIGEST_FROM_ABOVE
```

Also remove `cloud.openshift.com` from the cluster pull secret if telemetry cannot leave the network, so the Insights operator stops failing quietly.

---

## 7. Charvi's Rollout, Done Properly

Here is how the firewall change goes the second time, two weeks later.

1. **Mirror host:** a RHEL 9 VM in the DMZ allowed to reach only Red Hat registries, and the mirror registry on port 8443 inside.
2. **Shopping list:** an ImageSetConfiguration with stable-4.18, the six operators in use and 31 base images the app teams need.
3. **First mirror:** about 140 GB copied in under two hours, then nightly runs that copy only changes.
4. **Apply:** IDMS, ITMS, CatalogSource, signatures and the registry CA, then default sources disabled.
5. **Prove it:** on a test cluster with egress already blocked, every app and operator pulls successfully.
6. **Close the firewall:** production loses outbound access and nothing breaks.

> 💡 **What changed**
> 
> The next month's update from 4.18.20 to 4.18.24 ran from the mirror in 70 minutes, with zero outbound connections from the clusters. The security team got the rule they wanted, and the app teams did not notice anything at all.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift fully supports disconnected installs, updates and OperatorHub.
- Reality: pod specs stay the same; mirror sets redirect pulls on each node.
- Reality: a proxy still gives the cluster internet access, just filtered.
- Reality: oc-mirror copies only what you list, and later runs copy only changes.

**❌ Cons**

- Myth: a disconnected cluster cannot be updated or use operators.
- Myth: every image reference in every Deployment must be rewritten.
- Myth: putting a proxy in front makes a cluster disconnected.
- Myth: you must mirror the entire Red Hat catalog every time.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Closing the firewall before mirroring | ImagePullBackOff across the cluster | Mirror, apply and test before blocking egress |
| Only an IDMS for tag based images | Pods pulling by tag still try the internet | Apply the ITMS file too, or pull by digest |
| Mirroring whole operator catalogs | Hundreds of GB and very long runs | List only the packages you use |
| Skipping release signatures | Updates need --force and lose verification | Apply the signature config maps from oc-mirror |
| Mirror registry CA not trusted | x509 errors on every pull | Add it with additionalTrustedCA |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a disconnected cluster? | No internet from nodes, mirror registry, mirror sets redirect pulls |
| Proxy versus disconnected? | Proxy still reaches the internet; disconnected relies on mirrored content |
| What does oc-mirror do? | Reads an ImageSetConfiguration, copies images, writes IDMS, ITMS and catalogs |
| IDMS versus ITMS? | Digest pulls versus tag pulls, written to registries.conf by the MCO |
| How do you update? | Mirror the release, apply signatures, Update Service or explicit digest |

#### A weak answer and a strong one

> A disconnected cluster has no internet, so we download images and push them to a local registry.

> The nodes have no internet, so a mirror host runs oc-mirror with an ImageSetConfiguration listing the release channel, the operators we use and extra images. It pushes to a mirror registry and writes IDMS, ITMS, CatalogSource and signature resources, which we apply. We disable the default sources and use a local Update Service for updates. At my bank we mirrored first and blocked egress after, and the next update ran with zero outbound traffic.

The strong answer names every moving part in order and ends with a real result.

---

## 11. Try This Today

Practise the mirroring loop on any Linux machine in about 30 minutes. You need `oc` and the `oc-mirror` plugin, both free downloads from the Red Hat console with a free developer account.

- **Start a local registry:** `podman run -d -p 5000:5000 --name registry docker.io/library/registry:2`.
- **Write a small list:** an ImageSetConfiguration with only `additionalImages` such as `registry.access.redhat.com/ubi9/ubi-minimal:latest`.
- **Mirror it:** `oc mirror -c isc.yaml --workspace file:///tmp/ws docker://localhost:5000 --v2 --dest-tls-verify=false`.
- **Read the results:** open `/tmp/ws/working-dir/cluster-resources/` and explain each generated file in your own words.

---

## 12. Key Takeaways

- A disconnected cluster pulls everything from a mirror registry inside the network.
- oc-mirror reads an ImageSetConfiguration, copies images and writes IDMS, ITMS, catalogs and signatures.
- IDMS handles digest pulls, ITMS handles tag pulls; pod specs stay unchanged.
- Disable default OperatorHub sources and trust the mirror registry CA.
- Mirror and test first, then block egress.
- Next up is **Air-gapped deployments**, which shows how to move the same content across a gap with no network at all, using mirror to disk and disk to mirror.
