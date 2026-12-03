# External registries

*OpenShift › Container Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-external-registries

Ira ran the platform team at an online grocery startup in Pune. Every Saturday morning the company ran a flash sale, and the OpenShift cluster on AWS grew from 28 to 40 worker nodes as the autoscaler reacted to traffic. Most services were built on public base images: `nginx`, `redis` and a few Python images, all pulled straight from Docker Hub.

On one sale morning the twelve new nodes came up, and 37 pods refused to start. Every one of them showed `ImagePullBackOff`. All 40 nodes reached the internet through one NAT gateway, so Docker Hub saw a single IP address asking for hundreds of images in a few minutes, and it answered with *toomanyrequests*. For 25 minutes checkout ran on half the planned capacity, and the support team logged about 1,400 complaints about slow payments. The registry had never been part of anyone's design. It was just a place images came from. That afternoon Ira decided that every registry outside the cluster would be chosen, controlled and mirrored on purpose.

![Map of this topic. A black header node reads External registries and points to six parts. What counts as external, such as Quay, Docker Hub, ECR and Harbor. How a node pulls, covering CRI-O, auth and TLS. Allow, block, trust, using the image.config cluster resource. Mirroring Docker Hub with an ImageTagMirrorSet. Image streams, with import and pullthrough. And interview questions, what they really ask.](../images/openshift-external-registries/1796026007138-550283373.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an External Registry Is

> 💡 **In one line**
> 
> An external registry is any container registry that lives outside your OpenShift cluster, such as Quay.io, Docker Hub, registry.redhat.io, Amazon ECR or a company Harbor server, and that your nodes and builds pull images from over the network using the registry's hostname, credentials and TLS certificate.

The previous topic covered the **internal registry**, the one that runs inside the cluster at `image-registry.openshift-image-registry.svc:5000`. Everything else is external. In real companies most images come from outside: Red Hat base images from `registry.redhat.io`, open source images from Docker Hub or Quay.io, and the company's own application images from a private Quay, Harbor, Artifactory or cloud registry.

OpenShift does not need a special object to use an external registry. A pod spec that says `image: quay.io/acme/cart:2.4.1` is enough. What OpenShift does give you is control: which registries are allowed, which certificates are trusted, where pulls are redirected, and how external images are tracked inside image streams.

> The image name is an address. The part before the first slash decides which registry your node will call.

---

## 2. The Registries You Will Meet

| Registry | Hostname pattern | How OpenShift logs in | Worth knowing |
|---|---|---|---|
| Red Hat registry | registry.redhat.io | Global pull secret from your Red Hat account | Needs auth; registry.access.redhat.com serves some images without it |
| Quay.io | quay.io/org/repo | Robot account token in a pull secret | Public repos need no login |
| Docker Hub | docker.io/library/nginx | Access token, or anonymous | Anonymous pulls are rate limited per IP |
| Amazon ECR | ACCOUNT.dkr.ecr.REGION.amazonaws.com | Token from aws ecr get-login-password | That token expires after 12 hours |
| Azure Container Registry | NAME.azurecr.io | Service principal or token | Private by default |
| Google Artifact Registry | REGION-docker.pkg.dev/project/repo | Service account key | Replaced Container Registry for new work |
| Self hosted Harbor or Quay | registry.company.internal | Robot account in a pull secret | Often uses a private CA |

Short names like `nginx:1.27` are risky. OpenShift nodes expand them using a search list, and different nodes or tools can end up resolving them differently. Write the full name, `docker.io/library/nginx:1.27`, in every manifest.

---

## 3. How a Node Pulls From Outside

The pull is done by **CRI-O**, the container runtime on every OpenShift node, not by the API server. That matters, because the rules CRI-O follows live in files on each node, and OpenShift manages those files for you.

![Flow of an external pull from top to bottom. A pod is scheduled with the image docker.io/library/nginx:1.27. CRI-O on the node reads registries.conf and policy.json, highlighted in yellow. It decides between mirror and source and tries mirrors first if they are set. It uses credentials and TLS, the pull secret and trusted CA, highlighted in yellow. Finally the layers are downloaded and cached on the node disk, shown in black.](../images/openshift-external-registries/1796026008082-383925214.png)

*Every external pull passes through the same checks on the node.*

- **/etc/containers/registries.conf:** mirrors, blocked registries and insecure registries.
- **/etc/containers/policy.json:** which registries are allowed to run at all.
- **/var/lib/kubelet/config.json:** the cluster wide pull secret copied to every node.
- **/etc/pki/ca-trust and /etc/docker/certs.d:** certificates the node trusts for TLS.

When a pull fails, the pod events tell you which step broke. This is what Ira saw on sale morning, from `oc get events -n cart`; your pod names will differ.

```plaintext
LAST SEEN   TYPE      REASON    OBJECT                      MESSAGE
3m          Warning   Failed    pod/cart-7d9f8c6b5-x2k4p    Failed to pull image "docker.io/library/nginx:1.27": reading manifest 1.27 in docker.io/library/nginx: toomanyrequests: You have reached your unauthenticated pull rate limit. https://www.docker.com/increase-rate-limit
3m          Warning   Failed    pod/cart-7d9f8c6b5-x2k4p    Error: ErrImagePull
1m          Normal    BackOff   pod/cart-7d9f8c6b5-x2k4p    Back-off pulling image "docker.io/library/nginx:1.27"
```

To test a registry from the node itself, use a debug pod. It runs on the node, and `chroot /host` gives you the node's own tools and files.

```bash
oc debug node/ip-10-0-41-17.ap-south-1.compute.internal -- chroot /host \
  podman pull --authfile /var/lib/kubelet/config.json registry.shop.internal/dockerhub/library/nginx:1.27
```

*Pulls with the same credentials CRI-O uses. If this works and the pod still fails, look at the pod's own pull secret or the image name.*

---

## 4. Allowing, Blocking and Trusting Registries

All registry rules for the cluster live in one resource: `image.config.openshift.io/cluster`. You edit it with `oc edit image.config.openshift.io/cluster`, and the Machine Config Operator writes the result into the files above on every node.

```yaml
apiVersion: config.openshift.io/v1
kind: Image
metadata:
  name: cluster
spec:
  additionalTrustedCA:
    name: registry-cas
  registrySources:
    allowedRegistries:
      - registry.shop.internal
      - quay.io
      - registry.redhat.io
      - registry.access.redhat.com
      - image-registry.openshift-image-registry.svc:5000
    insecureRegistries: []
```

*Only the listed registries can be used. The Red Hat and Quay entries keep the cluster's own components working.*

- **allowedRegistries:** only these registries can be pulled from. Anything else is rejected by policy.
- **blockedRegistries:** the opposite approach: everything except these. You set one or the other, never both.
- **insecureRegistries:** registries reached over plain HTTP or with unverified TLS. Avoid it outside a lab.
- **additionalTrustedCA:** a ConfigMap in `openshift-config` holding CA certificates for private registries.

Ira's Harbor server used a certificate from the company's private CA. The ConfigMap key is the registry hostname, and if the registry uses a port, the colon becomes two dots, like `registry.shop.internal..8443`.

```bash
oc create configmap registry-cas -n openshift-config \
  --from-file=registry.shop.internal=./shop-root-ca.crt
oc get mcp
```

*Create the CA ConfigMap, then watch the machine config pools roll the change out node by node.*

```plaintext
NAME     CONFIG                                             UPDATED   UPDATING   DEGRADED   MACHINECOUNT   READYMACHINECOUNT   UPDATEDMACHINECOUNT   DEGRADEDMACHINECOUNT   AGE
master   rendered-master-6b1f0c2e9d4a7f3b8e5c1d2a9f6b4e07   True      False      False      3              3                   3                     0                      214d
worker   rendered-worker-3e8a5d1c7b9f2e4a6d0c8b1f5e3a7d92   False     True       False      40             31                  31                    0                      214d
```

If someone runs an image from a registry that is not allowed, the pod fails before any download starts, with an event like this one:

```plaintext
Failed to pull image "ghcr.io/someone/tool:latest": SignatureValidationFailed: Source image rejected: Running image docker://ghcr.io/someone/tool:latest is rejected by policy.
```

> **Note**
> 
> Be careful with allowedRegistries. Leave out quay.io or registry.redhat.io and cluster operators can fail to pull their own images during the next upgrade.

---

## 5. Mirroring Docker Hub With an ImageTagMirrorSet

The real fix for Ira's rate limit was a mirror. The team set up a **proxy cache project** in Harbor called `dockerhub`. Harbor fetches an image from Docker Hub once, using a paid account, and serves every later pull from its own storage. Then the cluster was told to send Docker Hub pulls to Harbor.

OpenShift has two objects for this. An **ImageDigestMirrorSet** redirects pulls by digest (`@sha256:...`). An **ImageTagMirrorSet** redirects pulls by tag (`:1.27`). Ira's manifests used tags, so a digest mirror alone would have changed nothing.

```yaml
apiVersion: config.openshift.io/v1
kind: ImageTagMirrorSet
metadata:
  name: dockerhub-via-harbor
spec:
  imageTagMirrors:
    - source: docker.io/library
      mirrors:
        - registry.shop.internal/dockerhub/library
      mirrorSourcePolicy: AllowContactingSource
```

*Pods keep asking for docker.io/library images. CRI-O quietly tries Harbor first.*

![Mirror flow in two rows. Top row from left to right: the pod asks for redis:7.4 on Docker Hub, the tag mirror set redirects the pull, highlighted in yellow, and the Harbor cache inside the company, highlighted in yellow. Harbor then contacts Docker Hub once, and all 40 nodes, shown in black, pull from Harbor.](../images/openshift-external-registries/1796026008795-944078698.png)

*Docker Hub sees one Harbor server instead of 40 nodes.*

`AllowContactingSource` lets the node fall back to Docker Hub if Harbor is down. `NeverContactSource` forbids that, which is what air gapped clusters use. After the pools update, you can read the result on any node:

```bash
oc debug node/ip-10-0-41-17.ap-south-1.compute.internal -- chroot /host \
  grep -A 6 'location = "docker.io/library"' /etc/containers/registries.conf
```

```plaintext
  location = "docker.io/library"

  [[registry.mirror]]
    location = "registry.shop.internal/dockerhub/library"
    pull-from-mirror = "tag-only"
```

---

## 6. Bringing External Images Into Image Streams

Image streams can point at external images too. This gives you a stable name inside the project, and OpenShift can check the external tag on a schedule and trigger a rollout when it changes.

```bash
oc import-image nginx:1.27 \
  --from=registry.shop.internal/dockerhub/library/nginx:1.27 \
  --confirm --scheduled --reference-policy=local -n cart
```

*`--scheduled` rechecks the tag periodically, every 15 minutes by default. `--reference-policy=local` makes pods pull through the internal registry.*

```plaintext
imagestream.image.openshift.io/nginx imported

Name:			nginx
Namespace:		cart
Image Repository:	image-registry.openshift-image-registry.svc:5000/cart/nginx
Tags:			1

1.27
  updates automatically from registry registry.shop.internal/dockerhub/library/nginx:1.27
  prefer registry pullthrough when referencing this tag

  * registry.shop.internal/dockerhub/library/nginx@sha256:5f9b2c4e1a7d3086bfe1c2d9a44e8b71c6f0d35e9a2b7c4d81e6f3a0b9c2d147
      Less than a second ago
```

With the local reference policy, the internal registry pulls from the external one on first use and keeps a copy. That is called **pullthrough**. It is handy when the external registry is slow, but remember the internal registry then needs enough storage for those copies.

---

## 7. Ira's Sale Day, Replayed Properly

Three weeks later, the next big sale scaled the cluster to 44 nodes. Here is what Ira had put in place, and what happened.

1. **Inventory:** listed every image in use with `oc get pods -A -o jsonpath='{..image}'` and found 23 distinct Docker Hub images.
2. **Mirror:** created a Harbor proxy cache project for Docker Hub, logged in with a paid Docker account.
3. **Trust:** added the company root CA through `additionalTrustedCA`.
4. **Redirect:** applied the ImageTagMirrorSet and an ImageDigestMirrorSet for the same source.
5. **Lock down:** set `allowedRegistries` so new images could only come from approved places.
6. **Test:** pulled from a node with `oc debug` before the sale, and watched Harbor's access log show the request.

On sale morning 16 new nodes joined, and every pod started within 90 seconds. Docker Hub saw a handful of requests from Harbor, not hundreds from the NAT gateway.

> 💡 **What changed**
> 
> The images were the same and the manifests were the same. What changed was that the cluster no longer depended on a public registry's mood. Every external registry was a deliberate choice with a mirror, a trusted certificate and an allow list behind it.

---

## 8. Common Myths

**✅ Pros**

- Reality: a mirror set redirects pulls without changing a single deployment manifest.
- Reality: anonymous Docker Hub pulls are rate limited per IP, and a NAT gateway makes all nodes share one IP.
- Reality: allowedRegistries is enforced on every node by CRI-O, not by a human review.
- Reality: an ImageDigestMirrorSet only applies to digest pulls; tag pulls need an ImageTagMirrorSet.

**❌ Cons**

- Myth: to use a mirror you must rewrite every image name in every YAML file.
- Myth: public images are free to pull as often as you like.
- Myth: an allow list is just documentation that teams are expected to follow.
- Myth: one digest mirror covers every pull from that registry.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Short image names like nginx:1.27 | Different tools resolve them to different registries | Always write the full registry path |
| allowedRegistries without Red Hat and Quay | Operators cannot pull images during upgrades | Include every registry the cluster itself needs |
| Adding a registry to insecureRegistries | Images travel without TLS verification | Trust the private CA with additionalTrustedCA |
| Only a digest mirror for tag based manifests | Pulls still go to Docker Hub | Add an ImageTagMirrorSet for tag pulls |
| Testing the pull from a laptop | Laptop has different credentials and network | Test from the node with oc debug |

---

## 10. Interview Questions on This Topic

Platform and OpenShift admin interviews like this topic because it mixes networking, security and operations.

| Question | What a strong answer includes |
|---|---|
| Where do you control which registries a cluster may use? | image.config.openshift.io/cluster, allowedRegistries or blockedRegistries, applied by the MCO |
| How do you trust a registry with a private CA? | ConfigMap in openshift-config keyed by hostname, referenced by additionalTrustedCA |
| IDMS versus ITMS? | Digest pulls versus tag pulls, mirrorSourcePolicy options |
| Pods fail with toomanyrequests. What now? | Rate limit, shared NAT IP, proxy cache mirror, authenticated pulls |
| What does reference policy local do? | Pullthrough via the internal registry, cached copy, stable internal name |

#### A weak answer and a strong one

> If an image is in another registry, I just put the full URL in the deployment and add the password.

> Pulls are done by CRI-O on each node, so I control them cluster wide through image.config.openshift.io/cluster: an allow list, private CAs through additionalTrustedCA, and mirror sets for redirects. When our Docker Hub pulls hit the rate limit behind one NAT gateway, we put a Harbor proxy cache in front and used an ImageTagMirrorSet, so no manifest had to change.

The strong answer names the component that pulls, the exact resources, and a real incident with a fix that did not touch application teams.

---

## 11. Try This Today

You can practise most of this for free with OpenShift Local (formerly CodeReady Containers) on a laptop with 16 GB of RAM, or the free Developer Sandbox for the project level parts.

- **Inspect:** run `oc get image.config.openshift.io/cluster -o yaml` and note which fields are set.
- **Import:** run `oc import-image hello:latest --from=docker.io/openshift/hello-openshift:latest --confirm` in a test project and read `oc describe is hello`.
- **Break it:** deploy an image with a misspelt registry host and read the exact event message.
- **On OpenShift Local:** apply an ImageTagMirrorSet for a test source, wait for `oc get mcp` to finish, and grep registries.conf on the node.

---

## 12. Key Takeaways

- Any registry outside the cluster is external, and the hostname in the image name decides where a node pulls from.
- CRI-O on each node does the pull, following files the Machine Config Operator writes from image.config.openshift.io/cluster.
- Use allowedRegistries for control and additionalTrustedCA for private certificates, not insecureRegistries.
- ImageTagMirrorSet and ImageDigestMirrorSet redirect pulls to a mirror without changing any manifest.
- Image streams can track external tags on a schedule and cache them through pullthrough.
- Next up is **Pull secrets**, which shows how OpenShift stores registry credentials and hands them to the right pods.
