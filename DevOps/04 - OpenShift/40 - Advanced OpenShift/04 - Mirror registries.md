# Mirror registries

*OpenShift › Advanced OpenShift*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-mirror-registries

Advik was a platform engineer at a telecom billing software company in Bengaluru. The company ran four OpenShift clusters in its own data centre: dev, QA and two production clusters, 46 nodes in all. Every one of those nodes pulled its images straight from quay.io, registry.redhat.io and Docker Hub over a single 200 Mbps internet link that it shared with 600 people on video calls.

The 4.19 to 4.20 upgrade of the first production cluster was supposed to take about 90 minutes. It took 4 hours and 40 minutes. Eighteen nodes were downloading the same new images at the same time, three of them hit pull timeouts, and the upgrade sat half finished while customers ran month end billing. The next Monday, 37 CI pipelines failed with `toomanyrequests` errors from Docker Hub because every build pod shared one public IP. Advik needed one copy of those images inside the building.

![Map of this topic. A black header node, Mirror registries, points to six parts in two rows of three. What a mirror is, the same image with the same digest. Filling the mirror, with oc-mirror and skopeo. How pulls find it, through IDMS and ITMS. Keeping it healthy, with sync, delete and back up. Install the mirror, a small Quay on port 8443. Interview questions, what they really ask.](../images/openshift-mirror-registries/1796028567355-115976040.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Mirror Registry Is

> 💡 **In one line**
> 
> A mirror registry is a container registry inside your network that holds exact copies of images from public registries, with the same digests, so that OpenShift nodes can pull from it instead of going to quay.io, registry.redhat.io or Docker Hub.

The key word is **exact**. An image digest such as `sha256:3f1c...` is a hash of the image manifest. If the copy has the same digest, the node can prove it got the same bits it asked for, wherever they came from. That is why OpenShift can quietly swap the registry host name for a mirror without changing a single Deployment.

| Approach | How images get in | What happens on a miss | Typical use |
|---|---|---|---|
| Pre mirrored registry | You copy a planned list ahead of time | Pull fails or falls back to the source | OpenShift release and operator images |
| Pull through cache | First pull fetches from upstream and keeps a copy | Cache fetches it from upstream | Docker Hub base images for builds |
| Private registry | Your CI pipeline pushes builds | Nothing, the image does not exist | Your own application images |

---

## 2. How a Pull Finds the Mirror

Pods still ask for `quay.io/openshift-release-dev/ocp-v4.0-art-dev@sha256:...`. The redirect happens on each node, inside CRI-O, which reads `/etc/containers/registries.conf`. You create cluster objects, and the Machine Config Operator writes that file on every node.

- **ImageDigestMirrorSet (IDMS):** redirects pulls that use a digest. All OpenShift release and operator images are pulled by digest.
- **ImageTagMirrorSet (ITMS):** redirects pulls that use a tag, such as `nginx:1.27`.
- **mirrorSourcePolicy:** `AllowContactingSource`, the default, falls back to the original registry if the mirror fails. `NeverContactSource` blocks the original completely.

![How a node pulls an image when a mirror is configured, top to bottom. A pod needs an image by its quay.io path and digest. CRI-O on the node reads registries.conf. It tries the mirror first at mirror.corp.internal:8443, highlighted in yellow. If the image is found on the mirror, it is pulled over the LAN, shown in black. If the image is missing on the mirror, shown in grey, the mirrorSourcePolicy decides: with AllowContactingSource the node falls back to quay.io, and with NeverContactSource the pull fails and nothing leaks out.](../images/openshift-mirror-registries/1796028568025-784401769.png)

*The mirror is always tried first. The policy only decides what happens when the mirror does not have the image.*

Advik's network still had internet access, just a slow and shared link. So the right choice was `AllowContactingSource`: use the mirror for speed, but do not break a pull if one image was missed. A fully disconnected network would use `NeverContactSource`.

---

## 3. Choosing the Registry That Will Be the Mirror

Any registry that supports the Docker v2 schema 2 and OCI formats can be a mirror. The choice depends on what else it must do.

| Registry | High availability | Pull through cache | Best fit |
|---|---|---|---|
| Mirror registry for Red Hat OpenShift | No, single host | Not intended for it | Release and Red Hat operator images only, included with OpenShift |
| Red Hat Quay | Yes, with the Quay Operator | Proxy cache organizations | One registry for mirrors and apps, Clair scanning |
| Harbor | Yes, with an external database and Redis | Proxy cache projects | Open source, Trivy scanning, replication |
| Nexus or Artifactory | Yes, in paid editions | Proxy or remote repositories | Teams already proxying Maven and npm there |

Advik used two: the free mirror registry for Red Hat OpenShift for platform images, and the company's existing Harbor for a Docker Hub pull through cache.

---

## 4. Installing the Mirror Registry for Red Hat OpenShift

The mirror registry is a small Quay that runs under Podman on one RHEL 8 or RHEL 9 host. Red Hat asks for at least 2 vCPUs and 8 GB of RAM, and the disk depends on what you mirror: roughly a dozen GB for one release, and a few hundred GB if you take whole operator catalogs. Advik gave it a 500 GB volume mounted at `/data`.

```bash
./mirror-registry install \
  --quayHostname mirror.corp.internal \
  --quayRoot /opt/quay \
  --quayStorage /data/quay-storage \
  --initPassword 'Rotate-Me-After-Install-26'
```

*Run as a user with sudo on the registry host. Quay listens on port 8443. Without --initPassword a random password is generated and printed.*

On a RHEL 9.6 host the last lines look like this; timestamps will differ.

```plaintext
INFO[2026-11-24 09:12:44] Quay installed successfully, config data is stored in /opt/quay
INFO[2026-11-24 09:12:44] Quay is available at https://mirror.corp.internal:8443 with credentials (init, Rotate-Me-After-Install-26)
```

The installer creates its own root CA. The bastion that runs `oc-mirror` must trust it, and the mirror login must sit in the same auth file as your Red Hat pull secret.

```bash
sudo cp /opt/quay/quay-rootCA/rootCA.pem /etc/pki/ca-trust/source/anchors/mirror-corp.pem
sudo update-ca-trust extract
podman login --authfile "${XDG_RUNTIME_DIR}/containers/auth.json" -u init mirror.corp.internal:8443
```

*Trust the Quay CA on the bastion, then add the mirror login to the auth file oc-mirror reads.*

> **Note**
> 
> Log in to the Quay web UI on port 8443, create a robot account with write access for oc-mirror and a read only one for the clusters, and stop using the init user for anything automated.

---

## 5. Filling the Mirror With oc-mirror

Advik's bastion had internet access and could reach the mirror, so it used the **mirror to mirror** workflow: one command copies straight from Red Hat to the internal registry. The input is an ImageSetConfiguration.

```yaml
kind: ImageSetConfiguration
apiVersion: mirror.openshift.io/v2alpha1
mirror:
  platform:
    channels:
      - name: stable-4.20
        minVersion: 4.20.6
        maxVersion: 4.20.8
    graph: true
  operators:
    - catalog: registry.redhat.io/redhat/redhat-operator-index:v4.20
      packages:
        - name: openshift-gitops-operator
        - name: cluster-logging
        - name: loki-operator
  additionalImages:
    - name: registry.redhat.io/ubi9/ubi-minimal:latest
    - name: registry.redhat.io/rhel9/postgresql-16:latest
```

*imageset-config.yaml. A narrow version range and three operator packages, not the whole catalog.*

```bash
oc mirror -c imageset-config.yaml --workspace file:///data/oc-mirror docker://mirror.corp.internal:8443 --v2
```

*--workspace holds oc-mirror's state and the cluster resources it generates. --v2 selects the current oc-mirror engine.*

When the run finishes, check that the releases really landed. On the bastion the output looks like this:

```bash
skopeo list-tags docker://mirror.corp.internal:8443/openshift/release-images
```

```plaintext
{
    "Repository": "mirror.corp.internal:8443/openshift/release-images",
    "Tags": [
        "4.20.6-x86_64",
        "4.20.7-x86_64",
        "4.20.8-x86_64"
    ]
}
```

oc-mirror also wrote ready to apply objects into `/data/oc-mirror/working-dir/cluster-resources/`: an IDMS file, an ITMS file, a CatalogSource for the mirrored operator index and the release signatures.

#### One off images with skopeo

For a single image outside the plan, `skopeo copy` is quicker. The `--all` flag copies every architecture in the manifest list, which keeps the digest identical.

```bash
skopeo copy --all docker://registry.redhat.io/rhel9/redis-7:latest docker://mirror.corp.internal:8443/rhel9/redis-7:latest
skopeo inspect --raw docker://registry.redhat.io/rhel9/redis-7:latest | sha256sum
skopeo inspect --raw docker://mirror.corp.internal:8443/rhel9/redis-7:latest | sha256sum
```

*Copy, then hash the raw manifest on both sides. Matching hashes mean matching digests.*

```plaintext
4a8f1c2e9b7d05e3c6a1f48d2b9e7c03a5d6f1e8b2c4a7d9e0f3b6c1a8d5e2f7  -
4a8f1c2e9b7d05e3c6a1f48d2b9e7c03a5d6f1e8b2c4a7d9e0f3b6c1a8d5e2f7  -
```

---

## 6. Pointing the Clusters at the Mirror

Apply the generated files on each cluster, or write your own. This is the release part of Advik's IDMS:

```yaml
apiVersion: config.openshift.io/v1
kind: ImageDigestMirrorSet
metadata:
  name: corp-release
spec:
  imageDigestMirrors:
    - source: quay.io/openshift-release-dev/ocp-v4.0-art-dev
      mirrors:
        - mirror.corp.internal:8443/openshift/release
      mirrorSourcePolicy: AllowContactingSource
    - source: quay.io/openshift-release-dev/ocp-release
      mirrors:
        - mirror.corp.internal:8443/openshift/release-images
      mirrorSourcePolicy: AllowContactingSource
```

*AllowContactingSource fits a network that still has an internet link. Switch to NeverContactSource in a disconnected network.*

For Docker Hub base images, Harbor had a proxy cache project called `dockerhub`. Build pods pull by tag, so this needs an ITMS, not an IDMS:

```yaml
apiVersion: config.openshift.io/v1
kind: ImageTagMirrorSet
metadata:
  name: dockerhub-cache
spec:
  imageTagMirrors:
    - source: docker.io/library
      mirrors:
        - harbor.corp.internal/dockerhub/library
```

*A pull of docker.io/library/nginx:1.27 now goes to harbor.corp.internal/dockerhub/library/nginx:1.27 first.*

```bash
oc apply -f idms-corp-release.yaml -f itms-dockerhub-cache.yaml
oc get mcp
```

*The Machine Config Operator rolls the new registries.conf to every node. Watch the pools.*

```plaintext
imagedigestmirrorset.config.openshift.io/corp-release created
imagetagmirrorset.config.openshift.io/dockerhub-cache created
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
master   rendered-master-7c1e0b5d9a3f4e2b8d6c1a0f9e8d7c6b   False     True       False      3              2                   2                     0                      212d
worker   rendered-worker-2b9d4f6a8c0e1d3f5a7b9c1e3d5f7a9b   False     True       False      15             13                  13                    0                      212d
```

Then confirm the redirect on one node:

```bash
oc debug node/worker-3.prod-a.corp.internal -- chroot /host grep -B3 -A1 'openshift/release"' /etc/containers/registries.conf
```

```plaintext
  location = "quay.io/openshift-release-dev/ocp-v4.0-art-dev"

  [[registry.mirror]]
    location = "mirror.corp.internal:8443/openshift/release"
    pull-from-mirror = "digest-only"
```

The `digest-only` line comes from the IDMS. Entries written from an ITMS say `tag-only` instead. The clusters also need the read only robot account in the global pull secret and the Quay CA in `image.config.openshift.io/cluster`, both covered in the private registries topic.

---

## 7. Keeping the Mirror Healthy

A mirror is not a one time job. Every month there are new z stream releases and new operator versions, and the disk only grows unless you remove old ones.

![The monthly mirror loop in two rows. First row: raise maxVersion in the image set file, then run oc-mirror mirror to mirror, highlighted in yellow, then apply the generated resources such as IDMS, ITMS and catalogs. Second row: upgrade the clusters, dev first and then prod, then delete the old release with oc mirror delete, highlighted in yellow, and finally the mirror stays lean with disk under 60 percent, shown in black.](../images/openshift-mirror-registries/1796028568924-442920165.png)

*The same loop every month: add the new release, upgrade, then remove what no cluster runs any more.*

oc-mirror v2 remembers what it already copied, so raising `maxVersion` only fetches new images. Deleting is a two step job: generate a plan, read it, then run it.

```yaml
kind: DeleteImageSetConfiguration
apiVersion: mirror.openshift.io/v2alpha1
delete:
  platform:
    channels:
      - name: stable-4.20
        minVersion: 4.20.6
        maxVersion: 4.20.6
```

*delete-isc.yaml removes 4.20.6 once every cluster runs 4.20.8.*

```bash
oc mirror delete --config delete-isc.yaml --workspace file:///data/oc-mirror --v2 --generate docker://mirror.corp.internal:8443
oc mirror delete --v2 --delete-yaml-file /data/oc-mirror/working-dir/delete/delete-images.yaml docker://mirror.corp.internal:8443
```

*The first command only writes delete-images.yaml. Review it before running the second one. Quay frees the disk space later during garbage collection.*

- **Watch the disk:** alert when `/data` crosses 75 percent. A full mirror disk breaks every pull at once.
- **Back it up:** copy the `--quayRoot` and `--quayStorage` folders on a schedule. Rebuilding by re mirroring takes hours.
- **Upgrade it:** download the newer mirror registry bundle and run `./mirror-registry upgrade` with the same `--quayRoot` and `--quayStorage` values you installed with.

---

## 8. Advik's Mirror, Done Properly

1. **Install the mirror registry:** one RHEL 9 VM, 500 GB on `/data`, robot accounts for writing and reading.
2. **Plan the image set:** stable-4.20 from 4.20.6 to 4.20.8, three operators, two extra Red Hat images.
3. **Mirror once:** about 21 GB crossed the internet link one time, overnight.
4. **Redirect the clusters:** IDMS for release images, ITMS for Docker Hub through Harbor's proxy cache.
5. **Verify on a node:** registries.conf shows the mirror entries on every pool.
6. **Schedule the loop:** monthly sync, upgrade, delete, and a disk alert at 75 percent.

The next production upgrade, 4.20.6 to 4.20.8, finished in 1 hour and 25 minutes with zero pull timeouts. Docker Hub rate limit failures in CI dropped from 37 in a day to none the following month.

> 💡 **What changed**
> 
> Advik stopped letting 46 nodes fetch the same layers separately. The internet link now carries each image once, the LAN carries it everywhere else, and the digest guarantees every node gets exactly what it asked for.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: mirrors help any cluster with a slow, metered or rate limited link, not only air gapped ones.
- Reality: a mirrored image keeps its digest, so pods do not change at all.
- Reality: the free mirror registry is for platform images; apps belong in Quay, Harbor or Nexus.
- Reality: oc-mirror v2 only fetches what is new, and oc mirror delete clears old releases.

**❌ Cons**

- Myth: a mirror registry is only for air gapped clusters.
- Myth: you must change every Deployment to point at the mirror host.
- Myth: the mirror registry for Red Hat OpenShift can host all your app images too.
- Myth: every monthly sync downloads everything again.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying without --all in skopeo | Only one architecture is copied, so the digest changes and digest pulls miss | Use skopeo copy --all for manifest lists |
| Using an IDMS for tag based images | Tag pulls ignore the rule and still go to Docker Hub | Use an ITMS for anything pulled by tag |
| NeverContactSource on a half mirrored setup | Any image you forgot fails with no fallback | Use AllowContactingSource until the list is complete |
| Never deleting old releases | The disk fills and every pull fails together | Run oc mirror delete after each upgrade cycle |
| Short image names like nginx:1.27 | Name resolution depends on node search settings | Always use fully qualified names like docker.io/library/nginx |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why can OpenShift pull from a mirror without changing manifests? | Digests stay the same; CRI-O rewrites the host through registries.conf |
| IDMS versus ITMS? | IDMS for digest pulls, ITMS for tag pulls, both written to registries.conf by the MCO |
| AllowContactingSource versus NeverContactSource? | Fallback to the original registry or block it completely |
| Mirror registry for Red Hat OpenShift versus Quay? | Single host, no HA, platform images only, versus full HA registry for everything |
| How do you keep a mirror from filling up? | Incremental oc-mirror runs, oc mirror delete with a generated plan, disk alerts, garbage collection |

#### A weak answer and a strong one

> A mirror registry is a local copy of images so the cluster does not need internet.

> A mirror registry holds exact copies of upstream images with the same digests. I fill it with oc-mirror v2 from an ImageSetConfiguration that lists a narrow release range and only the operators we use, and with skopeo copy --all for one off images. Clusters get an IDMS for digest pulls and an ITMS for tag pulls, so CRI-O tries the mirror first; the source policy decides whether it may fall back. Every month we raise maxVersion, upgrade, then run oc mirror delete. At my last job this cut a production upgrade from 4 hours 40 minutes to under 90 minutes.

The strong answer explains why the redirect is safe, names the right object per pull type and ends with a measured result.

---

## 11. Try This Today

You can build a working mirror on a laptop for free in about 30 minutes.

- **Start a registry:** run `podman run -d --name lab-registry -p 5000:5000 docker.io/library/registry:2`.
- **Mirror an image:** run `skopeo copy --all --dest-tls-verify=false docker://docker.io/library/alpine:3.20 docker://localhost:5000/library/alpine:3.20`.
- **Compare digests:** hash `skopeo inspect --raw` output from both sides and confirm they match. Then repeat the copy without `--all` and see the digest change.

---

## 12. Key Takeaways

- A mirror registry holds exact copies of upstream images, so digests match and manifests do not change.
- CRI-O redirects pulls using registries.conf, written by the MCO from IDMS for digests and ITMS for tags.
- The mirror registry for Red Hat OpenShift is a free single host Quay for platform images; use Quay, Harbor or Nexus for apps and pull through caches.
- oc-mirror v2 fills the mirror from an ImageSetConfiguration; skopeo copy --all handles one off images.
- Run a monthly loop: sync new releases, upgrade, delete old ones, and watch the disk.
- Next up is **Restricted networks**, which uses this mirror to install and run a cluster that cannot reach the internet at all.
