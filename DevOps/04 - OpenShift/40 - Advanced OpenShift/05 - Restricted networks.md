# Restricted networks

*OpenShift › Advanced OpenShift*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-restricted-networks

Aadhya was a platform engineer at a mid sized private bank in Mumbai. The bank wanted its loan processing apps on a new OpenShift 4.20 cluster: 3 control plane nodes and 6 workers on bare metal in its Navi Mumbai data centre. The production network had one hard rule from the information security team. Nothing inside it talks to the internet. Not quay.io, not registry.redhat.io, not even a proxy.

Aadhya got a six hour change window on a Saturday night and started the install. Ninety minutes later the bootstrap node was still stuck, and the logs were full of image pull errors pointing at `quay.io`. The window closed with nothing to show. Worse, the only approved way to bring data into that network was a scanned disk transfer that took two working days per request, and a first guess at "all the images" came to more than 400 GB. Aadhya needed a plan that worked in one transfer and one window.

![Map of this topic. A black header node, Restricted networks, points to six parts in two rows. Top row: what restricted means, no route to the internet. Mirror registry, a small Quay on port 8443. oc-mirror v2, mirror to disk to mirror. Bottom row: install from the mirror, using imageDigestSources. Day 2 redirects, IDMS, ITMS and catalogs. Interview questions, what they really ask.](../images/openshift-restricted-networks/1796028372727-434840204.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Restricted Network Means

> 💡 **In one line**
> 
> A restricted network, which Red Hat now mostly calls a disconnected environment, is one where the OpenShift cluster cannot reach Red Hat's public registries and services, so every image it needs is copied ahead of time into a registry inside the network and the cluster is told to pull from there instead.

OpenShift is built to pull a lot from the internet. Release images, operator catalogs, update recommendations and telemetry all come from Red Hat endpoints by default. Banks, telecoms, defence suppliers and government projects in India often block that path completely, or allow it only through an inspected proxy.

| Setup | What the cluster can reach | What you must do |
|---|---|---|
| Fully connected | Internet directly | Nothing special |
| Behind a proxy | Internet through an approved proxy | Set proxy in install-config and trust the proxy CA |
| Partly disconnected | A bastion host with internet sits next to the cluster | Mirror straight from internet to an internal registry |
| Fully air gapped | No path at all, data moves on approved media | Mirror to disk, carry it, then push to the internal registry |

Aadhya's bank was the last row. The same tools cover every row, so once you learn the fully air gapped flow, the others are easier versions of it.

---

## 2. What OpenShift Normally Pulls From Outside

Before you can cut the cord, you need a list of what goes across it.

| Endpoint | What it provides | Replacement inside the network |
|---|---|---|
| quay.io/openshift-release-dev | Release payload: every core component image | Mirrored release images |
| registry.redhat.io | Operator catalogs and operator images, UBI images | Mirrored catalog with only needed packages |
| api.openshift.com | Update graph, which versions you can upgrade to | OpenShift Update Service, or explicit upgrades |
| cloud.openshift.com | Telemetry and Insights reporting | Turned off by leaving it out of the pull secret |
| github.com, Maven, PyPI, npm | Builds and app dependencies | Internal Nexus or Artifactory mirrors |

The last row is easy to forget. The cluster can be perfectly mirrored and a Source to Image build will still fail when `mvn package` tries to reach Maven Central.

---

## 3. The Mirror Registry

You need a container registry inside the network that the nodes trust. Any registry that supports Docker v2 schema 2 works, such as Red Hat Quay, Harbor, Nexus or Artifactory. If the bank has none, Red Hat ships the **mirror registry for Red Hat OpenShift**, a small single host Quay that is included with an OpenShift subscription and is meant only for mirroring.

```bash
./mirror-registry install --quayHostname mirror.bank.internal --quayRoot /opt/quay
```

*Run on a RHEL host inside the network. It installs Quay with Podman and listens on port 8443 by default.*

At the end the installer prints the address and a generated password for the `init` user. On a RHEL 9 host the last lines look like this; the password will differ.

```plaintext
INFO[2026-11-22 10:41:07] Quay installed successfully, config data is stored in /opt/quay
INFO[2026-11-22 10:41:07] Quay is available at https://mirror.bank.internal:8443 with credentials (init, 8Fq2mX7rVa1LpE9sZ0kT)
```

Copy the generated CA from `/opt/quay/quay-rootCA/rootCA.pem`. Every node, and every machine running `oc-mirror`, must trust it. Then put the registry login next to your Red Hat pull secret.

```bash
cp ~/pull-secret.json "${XDG_RUNTIME_DIR}/containers/auth.json"
podman login -u init mirror.bank.internal:8443
```

*podman login adds the mirror credentials to the same auth file that oc-mirror reads.*

---

## 4. Mirroring Images With oc-mirror v2

`oc-mirror` is an `oc` plugin that reads one YAML file, the **ImageSetConfiguration**, and copies exactly what it lists. Version 2, turned on with the `--v2` flag, is the current one. The trick that saved Aadhya's transfer was being specific: one release channel with a narrow version range, and only four operator packages instead of the whole catalog.

```yaml
kind: ImageSetConfiguration
apiVersion: mirror.openshift.io/v2alpha1
mirror:
  platform:
    channels:
      - name: stable-4.20
        minVersion: 4.20.4
        maxVersion: 4.20.8
    graph: true
  operators:
    - catalog: registry.redhat.io/redhat/redhat-operator-index:v4.20
      packages:
        - name: compliance-operator
        - name: openshift-gitops-operator
        - name: cluster-logging
        - name: cincinnati-operator
  additionalImages:
    - name: registry.redhat.io/ubi9/ubi:latest
```

*imageset-config.yaml. graph: true also mirrors the update graph data for the OpenShift Update Service.*

In a fully air gapped setup the flow has two halves. On the low side, a bastion with internet access, you mirror to disk. On the high side, inside the bank, you push from disk to the registry.

```bash
oc mirror -c imageset-config.yaml file:///data/mirror --v2
```

*Low side: mirror to disk. The result is a tar archive plus a working directory.*

```bash
oc mirror -c imageset-config.yaml --from file:///data/mirror docker://mirror.bank.internal:8443 --v2
```

*High side: disk to mirror, after the folder has crossed through the approved transfer.*

![Air gapped mirroring in two rows. First row: the low side bastion that has internet, then mirror to disk producing one tar archive, highlighted in yellow, then the approved transfer on a scanned disk. Second row: disk to mirror, which pushes the archive, highlighted in yellow, then the mirror registry inside the bank, then the cluster nodes, shown in black, which pull from the mirror only.](../images/openshift-restricted-networks/1796028373498-780053304.png)

*Images cross the air gap once, as a file. After that the cluster only ever talks to the internal registry.*

After the push, oc-mirror writes the cluster objects you need into the working directory. With oc-mirror v2 and this config, the folder looks like this:

```bash
ls /data/mirror/working-dir/cluster-resources/
```

```plaintext
cc-redhat-operator-index-v4-20.yaml  idms-oc-mirror.yaml  signature-configmap.json  updateService.yaml
cs-redhat-operator-index-v4-20.yaml  itms-oc-mirror.yaml  signature-configmap.yaml
```

> **Note**
> 
> oc-mirror v2 keeps track of what it already mirrored. Next month, raise maxVersion and run the same two commands again; only new images go into the archive, so the second transfer is far smaller.

---

## 5. Installing the Cluster From the Mirror

The installer has to know two things: trust the mirror's CA, and pull release images from the mirror instead of quay.io. Both go in `install-config.yaml`.

```yaml
apiVersion: v1
baseDomain: bank.internal
metadata:
  name: core-prod
controlPlane:
  name: master
  replicas: 3
compute:
  - name: worker
    replicas: 0
networking:
  machineNetwork:
    - cidr: 10.20.0.0/16
platform:
  none: {}
pullSecret: '{"auths":{"mirror.bank.internal:8443":{"auth":"aW5pdDouLi4="}}}'
sshKey: 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5... aadhya@bastion'
additionalTrustBundlePolicy: Always
additionalTrustBundle: |
  -----BEGIN CERTIFICATE-----
  MIIDdzCCAl+gAwIBAgIUQ3...
  -----END CERTIFICATE-----
imageDigestSources:
  - mirrors:
      - mirror.bank.internal:8443/openshift/release
    source: quay.io/openshift-release-dev/ocp-v4.0-art-dev
  - mirrors:
      - mirror.bank.internal:8443/openshift/release-images
    source: quay.io/openshift-release-dev/ocp-release
```

*Trimmed for a user provisioned bare metal install. Workers join later. The pull secret only needs the mirror credentials, and leaving out cloud.openshift.com keeps telemetry off.*

- **imageDigestSources:** maps each quay.io source to its mirror path. It replaced the older imageContentSources field.
- **additionalTrustBundle:** the mirror registry CA in PEM format.
- **additionalTrustBundlePolicy: Always:** adds that bundle to the cluster trust even when no proxy is set.

Extract the installer from the mirrored release itself so it points at the same payload:

```bash
oc adm release extract -a ~/pull-secret-mirror.json --idms-file=/data/mirror/working-dir/cluster-resources/idms-oc-mirror.yaml --command=openshift-install --to=./bin mirror.bank.internal:8443/openshift/release-images:4.20.8-x86_64
```

*Use the exact version you mirrored. The installer then runs as usual from the folder holding install-config.yaml.*

---

## 6. Day 2: Image Redirects and Operator Catalogs

After the install, every image pull on every node goes through CRI-O, which reads `/etc/containers/registries.conf`. You never edit that file by hand. You apply cluster objects and the Machine Config Operator writes the file on each node.

```yaml
apiVersion: config.openshift.io/v1
kind: ImageDigestMirrorSet
metadata:
  name: idms-release-0
spec:
  imageDigestMirrors:
    - mirrors:
        - mirror.bank.internal:8443/openshift/release
      source: quay.io/openshift-release-dev/ocp-v4.0-art-dev
    - mirrors:
        - mirror.bank.internal:8443/openshift/release-images
      source: quay.io/openshift-release-dev/ocp-release
```

*An ImageDigestMirrorSet like the idms-oc-mirror.yaml that oc-mirror generates. Adding mirrorSourcePolicy: NeverContactSource to an entry would also stop nodes from ever falling back to quay.io.*

![How a node pulls an image in a restricted network, top to bottom. A pod asks for an image by its quay.io path and digest. CRI-O on the node reads registries.conf. If an IDMS rule matches, highlighted in yellow, the source is rewritten to the mirror, the image is pulled from mirror.bank.internal:8443, and the container starts with no internet needed, shown in black. If the image is asked for by tag only and there is no ITMS rule, shown in grey, CRI-O tries quay.io and times out.](../images/openshift-restricted-networks/1796028374148-36365226.png)

*IDMS only redirects pulls by digest. Pulls by tag need an ITMS, which is why oc-mirror generates both.*

Then switch OperatorHub away from the internet catalogs and apply everything oc-mirror generated:

```bash
oc patch OperatorHub cluster --type json -p '[{"op": "add", "path": "/spec/disableAllDefaultSources", "value": true}]'
dir=/data/mirror/working-dir/cluster-resources
oc apply -f "$dir/idms-oc-mirror.yaml" -f "$dir/itms-oc-mirror.yaml" -f "$dir/cs-redhat-operator-index-v4-20.yaml" -f "$dir/signature-configmap.yaml"
oc get catalogsource -n openshift-marketplace
```

*Disable the default sources, apply the IDMS, ITMS, catalog and release signature objects, then check the catalog. updateService.yaml waits until the Update Service operator is installed.*

```plaintext
operatorhub.config.openshift.io/cluster patched
imagedigestmirrorset.config.openshift.io/idms-release-0 created
imagetagmirrorset.config.openshift.io/itms-generic-0 created
catalogsource.operators.coreos.com/cs-redhat-operator-index-v4-20 created
configmap/mirrored-release-signatures created
NAME                             DISPLAY   TYPE   PUBLISHER   AGE
cs-redhat-operator-index-v4-20             grpc               40s
```

Check a node to confirm the redirect actually landed. On an OpenShift 4.20 worker the relevant part looks like this:

```bash
oc debug node/worker-0.core-prod.bank.internal -- chroot /host grep -A4 'ocp-v4.0-art-dev' /etc/containers/registries.conf
```

```plaintext
  location = "quay.io/openshift-release-dev/ocp-v4.0-art-dev"

  [[registry.mirror]]
    location = "mirror.bank.internal:8443/openshift/release"
    pull-from-mirror = "digest-only"
```

Subscriptions must now use the mirrored catalog name, so `source: cs-redhat-operator-index-v4-20` instead of `redhat-operators`.

---

## 7. Updates and Telemetry Without the Internet

A disconnected cluster cannot ask api.openshift.com which upgrades are safe. You have two options.

| Option | How it works | Good for |
|---|---|---|
| OpenShift Update Service | Operator serves the update graph inside the network from mirrored graph data | Many clusters, normal upgrade flow in the console |
| Explicit upgrade | oc adm upgrade to a mirrored release digest | One or two clusters, rare upgrades |

```bash
oc adm upgrade --allow-explicit-upgrade --to-image mirror.bank.internal:8443/openshift/release-images@sha256:3f1c9a0e7b6d...
```

*Always upgrade by digest. The signature ConfigMap from oc-mirror lets the cluster verify the release.*

Telemetry stays off because the pull secret has no `cloud.openshift.com` entry. Remote health reporting simply does not happen, which is what most bank security teams want anyway.

---

## 8. Aadhya's Install, Done Properly

1. **List the needs:** OpenShift 4.20.8, four operators, one UBI base image. Builds pull from the bank's Nexus.
2. **Mirror on the low side:** a narrow ImageSetConfiguration brought the archive down from over 400 GB to 61 GB.
3. **One transfer:** the scanned disk crossed in two working days.
4. **Set up the mirror:** mirror registry installed, CA copied, images pushed from disk.
5. **Install:** install-config with imageDigestSources and the CA, installer extracted from the mirror.
6. **Day 2:** default sources disabled, cluster-resources applied, one node checked for the redirect.

The second Saturday window took 2 hours and 10 minutes from bootstrap to a healthy cluster, and nobody opened a firewall ticket.

> 💡 **What changed**
> 
> Aadhya stopped treating the air gap as an obstacle and started treating it as a list. Every image the cluster would ever need was named in one file, carried across once, and served from inside the network. The cluster never tried to reach the internet because it was told exactly where else to look.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: OpenShift fully supports disconnected installs and upgrades, with Red Hat tooling for each step.
- Reality: a narrow ImageSetConfiguration keeps the archive to tens of GB.
- Reality: IDMS covers digest pulls only; tag pulls need an ITMS.
- Reality: updates work through the Update Service or explicit digest upgrades.

**❌ Cons**

- Myth: OpenShift cannot run without internet access.
- Myth: you must mirror the entire operator catalog, hundreds of GB.
- Myth: one mirror rule covers every image the cluster pulls.
- Myth: a disconnected cluster is stuck on its first version forever.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Mirroring the full catalog | Huge archive, slow transfer, wasted disk | List only the operator packages you use |
| Forgetting the mirror CA | x509 unknown authority errors on every pull | Set additionalTrustBundle and policy Always |
| Leaving default catalog sources on | OperatorHub shows errors, catalogs never load | Set disableAllDefaultSources to true |
| Subscribing with source redhat-operators | Subscription waits forever | Use the mirrored CatalogSource name |
| Forgetting app dependencies | Builds fail on Maven, npm or PyPI | Point builds at an internal Nexus or Artifactory |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you install OpenShift with no internet? | Mirror registry, oc-mirror, imageDigestSources, trust bundle |
| What is an ImageSetConfiguration? | oc-mirror input listing release channels, operator packages and extra images |
| IDMS versus ITMS? | IDMS redirects digest pulls, ITMS redirects tag pulls; both feed registries.conf |
| How do you upgrade a disconnected cluster? | Mirror the new release, OSUS or oc adm upgrade by digest, apply signatures |
| Why does a Subscription hang after install? | Default sources off, must use the mirrored CatalogSource |

#### A weak answer and a strong one

> We download the images and put them in a local registry, then OpenShift uses them.

> I write an ImageSetConfiguration with one channel range and only the operator packages we need, run oc-mirror v2 to disk on a connected bastion, carry the archive across, and push it to a mirror registry inside. The install-config gets imageDigestSources and the mirror CA. On day 2 I disable the default OperatorHub sources and apply the IDMS, ITMS, CatalogSource and signature objects oc-mirror generates. For upgrades I mirror the next release and either use the OpenShift Update Service or upgrade by digest. At a bank I cut the transfer from over 400 GB to 61 GB this way.

The strong answer names the actual objects, knows the two halves of an air gapped mirror, covers upgrades, and ends with a real number.

---

## 11. Try This Today

You can practise the mirroring half for free, without a cluster.

- **Get the tools:** download `oc` and the `oc-mirror` plugin from the OpenShift mirror site, and a pull secret from a free Red Hat Developer account.
- **Write a small config:** an ImageSetConfiguration with only `additionalImages` for `registry.redhat.io/ubi9/ubi-minimal:latest`, so the download stays small.
- **Mirror to disk:** run `oc mirror -c isc.yaml file:///tmp/lab --v2` and look inside the working directory.
- **Push to a local registry:** start `podman run -d -p 5000:5000 docker.io/library/registry:2`, then mirror from disk to `docker://localhost:5000` with `--dest-tls-verify=false`.
- **Read the output:** open the generated ITMS file and explain which pull it would redirect.

---

## 12. Key Takeaways

- A restricted network means the cluster cannot reach Red Hat's registries, so every image comes from an internal mirror.
- oc-mirror v2 reads an ImageSetConfiguration; keep it narrow to keep the transfer small.
- Fully air gapped mirroring is mirror to disk on the low side and disk to mirror on the high side.
- install-config needs imageDigestSources and the mirror CA; day 2 needs IDMS, ITMS, the mirrored CatalogSource and default sources disabled.
- Upgrades work through the OpenShift Update Service or explicit upgrades by digest.
- Next up is **FIPS**, which covers running OpenShift with only validated cryptography, another common demand from banks and government customers.
