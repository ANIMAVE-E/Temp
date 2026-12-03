# Image registry

*OpenShift › Container Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-image-registry

Riya ran the OpenShift platform for a logistics company in Chennai. Every afternoon at 3 PM the dispatch window opened, traffic jumped five times, and the cluster autoscaler added worker nodes. One Monday it added 12 new workers at once, and about 240 pods were scheduled onto them within two minutes.

Half of those pods never started. Three of the team's images were built on base images pulled straight from Docker Hub, and every node reached the internet through a single NAT gateway with one public IP. To Docker Hub, the whole cluster looked like one anonymous client pulling hundreds of images. The registry answered with `toomanyrequests`, the pods sat in `ImagePullBackOff`, and about 9,000 parcels were dispatched 35 minutes late.

The code was fine. The servers were fine. The problem was the one thing nobody on the team had thought about: where the images came from and how the cluster talked to that place. This lesson is about that place, the image registry.

![Map of this topic. A black header node reads Image registry and points to six parts. What a registry is, where image layers live. Registries you meet, Red Hat, Quay and cloud. How a pull works, kubelet, CRI-O and registry. Pull secrets, who may pull what. Allow lists and mirrors, Riya's rate limit fix. And interview questions, what they really ask.](../images/openshift-image-registry/1796026195037-962031913.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Image Registry Is

> 💡 **In one line**
> 
> An image registry is a server that stores container images as manifests and layers and serves them over the OCI Distribution API, so that nodes, build tools and engineers can push and pull images by name, tag or digest.

In the last topic you saw that an image stream tag is only a pointer. The bytes it points to live in a registry. A registry holds **repositories**, such as `acme/claims-api`. Each repository holds many images, and each image is a **manifest** (a small JSON file listing layers and config) plus the **layers** themselves (compressed file system tarballs).

Every image has a **digest**, a sha256 hash of its manifest. Tags such as `1.27` or `latest` are human friendly names that point to a digest, and they can be moved. The digest never changes for the same content. That is why production systems that need certainty pin digests.

#### Reading an image reference

```plaintext
registry.redhat.io/ubi9/nodejs-20:1-58@sha256:3f1a...

registry.redhat.io   registry host
ubi9                 namespace
nodejs-20            repository
1-58                 tag
sha256:3f1a...       digest
```

*When both a tag and a digest are given, the digest wins.*

If the registry host is missing, as in `nginx:1.27`, the node has to guess where to look. On OpenShift that depends on node configuration, and it can fail or pull from somewhere unexpected. Always write fully qualified names like `docker.io/library/nginx:1.27`.

---

## 2. Registries an OpenShift Engineer Meets

A typical OpenShift cluster talks to several registries in a single day. These are the ones you will see most often.

| Registry | Host name | Login needed | Typical use |
|---|---|---|---|
| Red Hat container catalog | registry.redhat.io | Yes, Red Hat account through the pull secret | Supported product images, builder images |
| Red Hat public UBI | registry.access.redhat.com | No | Universal Base Images such as ubi9/ubi-minimal |
| Quay.io | quay.io | Only for private repos | OpenShift release images, team images |
| OpenShift internal registry | image-registry.openshift-image-registry.svc:5000 | Yes, an OpenShift token | Images from builds and image streams |
| Docker Hub | docker.io | Optional, but anonymous pulls are rate limited | Community images such as nginx and postgres |
| Cloud registries | Amazon ECR, Azure Container Registry, Google Artifact Registry | Yes, cloud credentials | Company images near the cluster |
| Self hosted | Red Hat Quay, Harbor, mirror registry | Yes | Mirrors, caches and disconnected clusters |

The OpenShift release itself is pulled from `quay.io/openshift-release-dev` and from `registry.redhat.io`. That is why every cluster ships with a global pull secret holding credentials for those registries.

---

## 3. How a Pull Actually Works

On OpenShift the container runtime on every node is CRI-O. The kubelet never talks to a registry directly. It asks CRI-O, and CRI-O follows the rules written to the node by the Machine Config Operator.

![Pull flow in two rows. First row: a pod is scheduled with the image named in its spec. The kubelet asks CRI-O to pull. CRI-O, highlighted, reads the registry policy and mirror configuration. Second row: auth, CRI-O gets a token using the pull secret. Manifest, highlighted, the registry returns the digest and layer list. Layers are downloaded and the container starts, shown as the black final node.](../images/openshift-image-registry/1796026195856-269015738.png)

*The node checks policy and mirrors before it ever contacts a registry.*

- **Policy check:** CRI-O reads `/etc/containers/policy.json` and `/etc/containers/registries.conf`. Blocked registries fail here, before any network call.
- **Mirrors:** if a mirror rule matches, CRI-O tries the mirror first.
- **Auth:** credentials come from the pod's pull secrets and the global pull secret on the node.
- **Manifest and layers:** CRI-O fetches the manifest, picks the right architecture, and downloads only the layers it does not already have.

This is exactly what Riya saw. The pod events told the whole story; on an OpenShift 4.16 worker the event looks like this.

```bash
oc describe pod dispatch-api-7c9d6b5f4-q2lmx -n dispatch | tail -4
```

```plaintext
  Normal   Pulling    3m (x4 over 5m)  kubelet  Pulling image "docker.io/library/nginx:1.27"
  Warning  Failed     3m (x4 over 5m)  kubelet  Failed to pull image "docker.io/library/nginx:1.27": reading manifest 1.27 in docker.io/library/nginx: toomanyrequests: You have reached your unauthenticated pull rate limit. https://www.docker.com/increase-rate-limit
  Warning  Failed     3m (x4 over 5m)  kubelet  Error: ErrImagePull
  Normal   BackOff    1m (x9 over 5m)  kubelet  Back-off pulling image "docker.io/library/nginx:1.27"
```

---

## 4. Looking Inside an Image Without Running It

Two tools let you inspect images straight from a registry, without pulling all the layers: `skopeo` and `oc image info`.

```bash
skopeo inspect --override-os linux --override-arch amd64 \
  docker://registry.access.redhat.com/ubi9/ubi-minimal:latest
```

*Reads the manifest and config only. Run it on any Linux or Mac machine with skopeo installed.*

```plaintext
{
    "Name": "registry.access.redhat.com/ubi9/ubi-minimal",
    "Digest": "sha256:a50731d3397a4ee28583f1699842183d4d24fadcc565c4688487af9ee4e13a44",
    "RepoTags": ["9.4", "9.5", "9.6", "latest"],
    "Created": "2026-11-18T06:12:40Z",
    "Architecture": "amd64",
    "Os": "linux",
    "Layers": [
        "sha256:5c4e1b2f0a7d..."
    ]
}
```

*Trimmed sample. Your digest, tags and dates will differ.*

```bash
oc image info --filter-by-os=linux/amd64 quay.io/acme/claims-api:1.8.0
```

*`--filter-by-os` picks one platform when the tag is a multi architecture manifest list.*

```plaintext
Name:          quay.io/acme/claims-api:1.8.0
Digest:        sha256:7d2e9a41c0b5f3e8d6a2c4b1e9f0a7d3c5b8e1f2a4d6c9b0e3f5a7c1d2e4b6a8
Media Type:    application/vnd.oci.image.manifest.v1+json
Created:       12d ago
Image Size:    118.4MB in 4 layers
OS:            linux
Arch:          amd64
User:          1001
Exposes Ports: 8080/tcp
```

The `User: 1001` line matters on OpenShift. Images that insist on running as root clash with the default restricted security context, so checking the user before deploying saves a failed rollout.

---

## 5. Pull Secrets: Who May Pull What

Private registries need credentials. OpenShift has two places to put them.

- **Global pull secret:** the secret `pull-secret` in the `openshift-config` namespace. Every node uses it for every pull. It holds the Red Hat credentials from installation.
- **Project pull secrets:** a `docker-registry` secret in one project, linked to a service account. Only pods using that service account get it.

To add a registry to the global pull secret, download it, add credentials, and upload it again. The Machine Config Operator then rolls the new file out to the nodes.

```bash
oc get secret/pull-secret -n openshift-config \
  --template='{{index .data ".dockerconfigjson" | base64decode}}' > pull-secret.json
oc registry login --registry=registry.logi.internal:8443 \
  --auth-basic="ocp-puller:${MIRROR_TOKEN}" --to=pull-secret.json
oc set data secret/pull-secret -n openshift-config \
  --from-file=.dockerconfigjson=pull-secret.json
rm -f pull-secret.json
```

*Delete the local copy afterwards; it holds every registry credential the cluster uses.*

For a single project, a scoped secret is cleaner.

```bash
oc create secret docker-registry dockerhub \
  --docker-server=docker.io \
  --docker-username=logi-ci \
  --docker-password="${DOCKERHUB_TOKEN}" -n dispatch
oc secrets link default dockerhub --for=pull -n dispatch
```

> **Note**
> 
> A pull secret only helps with authentication. It does not raise the limits of a public registry beyond what that account allows, and it does nothing if the registry is unreachable. For both of those, you need a mirror.

---

## 6. Allowing, Blocking and Mirroring Registries

The cluster wide image configuration lives in one object, `image.config.openshift.io/cluster`. Its `registrySources` field decides which registries nodes may pull from.

```yaml
apiVersion: config.openshift.io/v1
kind: Image
metadata:
  name: cluster
spec:
  registrySources:
    allowedRegistries:
      - quay.io
      - registry.redhat.io
      - registry.access.redhat.com
      - image-registry.openshift-image-registry.svc:5000
      - registry.logi.internal:8443
      - 123456789012.dkr.ecr.ap-south-1.amazonaws.com
```

*Once `allowedRegistries` is set, everything not listed is blocked, including Red Hat registries and the internal registry. List them explicitly.*

Mirrors are configured with two resources in the same API group. `ImageDigestMirrorSet` applies to pulls by digest, and `ImageTagMirrorSet` applies to pulls by tag. Both replace the older `ImageContentSourcePolicy`.

```yaml
apiVersion: config.openshift.io/v1
kind: ImageTagMirrorSet
metadata:
  name: dockerhub-cache
spec:
  imageTagMirrors:
    - source: docker.io/library
      mirrors:
        - registry.logi.internal:8443/dockerhub/library
      mirrorSourcePolicy: AllowContactingSource
```

*`AllowContactingSource` falls back to Docker Hub if the mirror fails. `NeverContactSource` is for fully disconnected clusters.*

![Mirror decision, top to bottom. A pod asks for docker.io/library/nginx:1.27. The ImageTagMirrorSet, highlighted, matches docker.io/library. CRI-O tries the mirror first at registry.logi.internal:8443. If the mirror answers, the image is pulled with no rate limit, shown as the black final node. If the mirror fails, shown in grey, CRI-O falls back to docker.io.](../images/openshift-image-registry/1796026196541-532774118.png)

*The pod spec does not change. The node quietly redirects the pull.*

Changing these objects makes the Machine Config Operator update registry files on every node, so apply them in a quiet hour and watch `oc get mcp` until both pools report `UPDATED` as True.

---

## 7. Riya's Fix, Step by Step

Riya did not want developers to change a single image name. The fix had to live in the platform.

1. **Stand up a cache:** a self hosted Red Hat Quay registry in the same region, with a proxy cache organisation that pulls from Docker Hub using a paid Docker account.
2. **Add credentials:** put the cache's robot account into the global pull secret with `oc registry login` and `oc set data`.
3. **Redirect pulls:** apply the `ImageTagMirrorSet` for `docker.io/library` and a second entry for the team's own Docker Hub organisation.
4. **Lock it down:** set `allowedRegistries` so that nobody can quietly add a new public registry later.
5. **Wait for nodes:** watch `oc get mcp` until worker and master pools are updated.
6. **Prove it:** scale a test Deployment to 60 replicas and confirm every pull is served by the mirror.

```bash
oc get mcp
oc scale deployment/pull-test --replicas=60 -n platform-test
oc rollout status deployment/pull-test -n platform-test
```

```plaintext
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
master   rendered-master-6f2b1c9d0e8a7f4b3c2d1e0f9a8b7c6d   True      False      False      3              3                   3                     0                      214d
worker   rendered-worker-1a9e8d7c6b5f4e3d2c1b0a9f8e7d6c5b   True      False      False      18             18                  18                    0                      214d
deployment.apps/pull-test scaled
deployment "pull-test" successfully rolled out
```

> 💡 **What changed**
> 
> The next Monday the autoscaler added 14 nodes during dispatch. Every pull went to the mirror inside the region, the first pod on each node started in seconds, and Docker Hub saw only the cache's occasional refresh. Nobody outside the platform team noticed anything, which is how a platform fix should feel.

---

## 8. Common Myths

**✅ Pros**

- Reality: a tag can move, only the digest is fixed for the same content.
- Reality: OpenShift talks to many registries; the internal one is just one of them.
- Reality: a mirror can sit in front of a public registry without changing any pod spec.
- Reality: allowedRegistries blocks everything unlisted, even Red Hat registries.

**❌ Cons**

- Myth: once an image is tagged 1.27, that tag always means the same bytes.
- Myth: OpenShift only ever pulls from its own internal registry.
- Myth: to use a mirror, every team must rewrite image names in their YAML.
- Myth: allowedRegistries only adds to the defaults, so you can list just your own.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Anonymous pulls from Docker Hub at scale | toomanyrequests during scale out | Use a mirror or authenticated pulls |
| Short image names like nginx:1.27 | Pull fails or resolves somewhere unexpected | Always use the full registry host and path |
| Setting allowedRegistries with only company registries | Cluster operators and builds cannot pull their images | Include quay.io, Red Hat registries and the internal registry |
| Editing the global pull secret by hand in the console | A JSON typo breaks pulls on every node | Use oc registry login and oc set data |
| Leaving pull-secret.json on a laptop | All cluster registry credentials leak | Delete it right after updating the secret |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an image registry? | Stores manifests and layers, serves them over the OCI Distribution API |
| Tag versus digest? | A tag is a movable name; a digest is a content hash that never changes |
| Where are cluster wide registry credentials kept? | The pull-secret secret in openshift-config, rolled out to nodes |
| How do you restrict registries? | registrySources in image.config.openshift.io/cluster, with the required defaults listed |
| How do you mirror images? | ImageDigestMirrorSet and ImageTagMirrorSet, which replace ImageContentSourcePolicy |

#### A weak answer and a strong one

> A registry is where Docker images are stored, like Docker Hub. OpenShift pulls images from there.

> A registry stores image manifests and layers and serves them over the OCI Distribution API. On OpenShift, CRI-O on each node pulls using the global pull secret and the rules in image.config.openshift.io/cluster. When our autoscaler hit Docker Hub rate limits, I put a Quay proxy cache in front of it with an ImageTagMirrorSet, so pods kept their image names and every pull stayed inside our region.

The strong answer explains the mechanism, names the real OpenShift objects and ends with a problem the candidate actually solved.

---

## 11. Try This Today

Everything here is free. You need skopeo or podman on your machine and a free Developer Sandbox for Red Hat OpenShift account.

- **Inspect:** run `skopeo inspect docker://registry.access.redhat.com/ubi9/ubi-minimal:latest` and note the digest and tags.
- **Compare:** run it again a week later and check whether `latest` points to a new digest.
- **Push:** create a free public repository on quay.io, then `podman login quay.io`, `podman tag` and `podman push` a small image.
- **Deploy:** in the sandbox, run `oc create deployment hello --image=quay.io/yourname/hello:v1` and read the pull events with `oc describe pod`.

---

## 12. Key Takeaways

- A registry stores manifests and layers; tags are movable names and digests are fixed content hashes.
- On OpenShift, CRI-O pulls images after checking policy, mirrors and pull secrets on the node.
- The global pull secret lives in openshift-config; project pull secrets are linked to service accounts.
- allowedRegistries blocks everything not listed, so always include Red Hat registries, quay.io and the internal registry.
- ImageTagMirrorSet and ImageDigestMirrorSet redirect pulls to a mirror without changing any pod spec.
- Next up is **Internal registry**, which covers the registry that runs inside every OpenShift cluster, how to give it storage and how to push to it.
