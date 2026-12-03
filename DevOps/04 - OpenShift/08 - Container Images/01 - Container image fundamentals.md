# Container image fundamentals

*OpenShift › Container Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-container-image-fundamentals

Advik was a DevOps engineer at an edtech company in Chennai. The exam results portal, a Node.js app, had run for years on two Docker hosts. In August the company moved it to an OpenShift 4.16 cluster, and Advik reused the old Dockerfile as it was: `FROM node:20`, copy everything into `/app`, listen on port 80, write uploaded answer sheets to `/app/uploads`.

The first deploy failed straight away. The pods logged `Error: listen EACCES: permission denied 0.0.0.0:80` and went into `CrashLoopBackOff`. Advik changed the port and hit a second error, `EACCES: permission denied, mkdir '/app/uploads'`. Then on results day, with 60,000 students refreshing the page, the cluster autoscaler added four new worker nodes, and each one took about 90 seconds just to pull the 1.2 GB image before a single pod could start.

None of these were OpenShift bugs. They all came from not knowing what a container image really is and what OpenShift expects from one. This lesson fills that gap, and by the end Advik's image is a fifth of the size and starts cleanly.

![Map of this topic. A black header node reads Container image fundamentals and points to six parts. What an image is, layers plus a config. Tags and digests, names versus fingerprints. Registries, where images live. Inspecting images, skopeo and oc image info. OpenShift rules, random UID and group 0. And interview questions, what they really ask.](../images/openshift-container-image-fundamentals/1796026358027-633614372.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Container Image Really Is

> 💡 **In one line**
> 
> A container image is a read only bundle of file system layers plus a small JSON config, described by a manifest and identified by a sha256 digest, that a container runtime unpacks to start a container.

An image is not a running thing and not a virtual machine disk. It is a set of files sitting in a registry. When OpenShift starts a pod, the container runtime on the node, **CRI-O**, downloads those files, stacks the layers into one file system and starts a process inside it using the settings from the config.

The format is an open standard, the **OCI image specification** from the Open Container Initiative. That is why an image built with Docker on a laptop, Podman on Fedora or Buildah inside an OpenShift build runs the same on CRI-O. The tool that built the image does not matter, only the format.

> Build once, run anywhere works because every runtime agrees on what an image looks like on the inside.

---

## 2. Layers, Config and Manifest

Every image has three kinds of parts. Learn these names, because tools, errors and interviewers all use them.

- **Layers:** compressed tar archives of files. Each `RUN`, `COPY` or `ADD` instruction in a Containerfile usually adds one. Layers are read only and shared: ten images built on the same base share the base layers on disk and in the registry.
- **Config:** a JSON document holding the user, working directory, environment variables, exposed ports, command and the ordered list of layer digests.
- **Manifest:** a short JSON file that points to the config and the layers by their digests. The sha256 hash of the manifest is the image digest.
- **Image index:** also called a manifest list. It points to one manifest per platform, such as linux/amd64 and linux/arm64, so one name works on both Intel and ARM nodes. The index has its own digest, different from each manifest inside it.

![Structure of an image from top to bottom. A tag, exam-portal:3.2.0, is a movable name. It points to an image index with one entry per CPU type. The index points to a manifest for linux/amd64, highlighted in yellow, which has its own digest, and a manifest for linux/arm64, shown in grey, with the same app for another CPU. The amd64 manifest points to a config JSON with the user, ports, environment and command, and to the layers, shown in black, which are compressed tar files.](../images/openshift-container-image-fundamentals/1796026358680-510143047.png)

*A tag finds the index, the index finds the right manifest, and the manifest finds the config and layers.*

Because a running container needs to write somewhere, the runtime adds a thin writable layer on top of the read only ones. Anything written there disappears when the container is removed. That is why uploads and databases belong on persistent volumes, not inside the image.

---

## 3. Tags Versus Digests

There are two ways to name the same image, and the difference causes real outages.

|  | Tag | Digest |
|---|---|---|
| Looks like | quay.io/acme/exam-portal:3.2.0 | quay.io/acme/exam-portal@sha256:9b0b2570... |
| Can it change? | Yes, anyone with push rights can move it | Never, it is a hash of the manifest |
| Good for | Humans, release names, CI pipelines | Production Deployments, audits, rollbacks |
| Risk | latest today may be a different image tomorrow | Hard to read, so keep the tag in a label or note |

Pinning a Deployment by digest guarantees every node runs exactly the same bytes, even if someone pushes a new build under the same tag.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: exam-portal
spec:
  replicas: 6
  selector:
    matchLabels:
      app: exam-portal
  template:
    metadata:
      labels:
        app: exam-portal
    spec:
      containers:
        - name: exam-portal
          image: quay.io/acme/exam-portal@sha256:9b0b25708ed6b50d3dfb73e9030f50fb2cee51395f20995c5e9208336da909e8
          imagePullPolicy: IfNotPresent
          ports:
            - containerPort: 8080
```

*With a digest, IfNotPresent is safe: if the node has these exact bytes cached, there is nothing newer to fetch.*

> **Note**
> 
> OpenShift adds a third option on top of tags and digests: the ImageStream, which tracks tags and their digests inside the cluster. It is the next topic, and it builds directly on what you learn here.

---

## 4. Registries an OpenShift Cluster Pulls From

A registry is an HTTP server that stores manifests and layers and serves them through the OCI distribution API. These are the ones you will meet most on OpenShift.

| Registry | What lives there | Needs login? |
|---|---|---|
| registry.redhat.io | Red Hat supported images, such as databases and runtimes | Yes, through the cluster's global pull secret |
| registry.access.redhat.com | Universal Base Images (UBI) and other freely usable images | No |
| quay.io | Public and private images from Red Hat and many companies | Only for private repositories |
| image-registry.openshift-image-registry.svc:5000 | The cluster's internal registry, fed by builds and pushes | Uses the pod's service account |
| docker.io | Docker Hub community images | Anonymous pulls are rate limited |

The **Universal Base Images** deserve a special mention. UBI 9 images such as `ubi9/ubi-minimal` and `ubi9/nodejs-20-minimal` are built on Red Hat Enterprise Linux packages, can be freely redistributed and are designed to run without root, which is exactly what OpenShift wants.

---

## 5. Inspecting Images With skopeo and oc image info

You can read an image's metadata straight from the registry without pulling gigabytes. `skopeo inspect` is the classic tool, and `oc image info` is built into the OpenShift CLI.

```bash
skopeo inspect --format '{{.Digest}}' docker://quay.io/acme/exam-portal:3.2.0
oc image info quay.io/acme/exam-portal:3.2.0
```

*If a tag points to a multi arch image index, add `--filter-by-os=linux/amd64` to `oc image info`.*

Advik builds only for amd64, so this tag points straight at one manifest. The output looks like this; your digests and sizes will differ.

```plaintext
sha256:9b0b25708ed6b50d3dfb73e9030f50fb2cee51395f20995c5e9208336da909e8
Name:          quay.io/acme/exam-portal:3.2.0
Digest:        sha256:9b0b25708ed6b50d3dfb73e9030f50fb2cee51395f20995c5e9208336da909e8
Media Type:    application/vnd.oci.image.manifest.v1+json
Created:       12m ago
Image Size:    71.84MB in 6 layers
Layers:        38.91MB sha256:f047d219cbba2df5e932965166ab3b8b37a997fb5641a1bfbdcf64661eeefdbb
               11.97MB sha256:7d238f9cfc3429516484568c5bb2bb30187f36b32dff014def2f992c4b7b042c
               1.2kB   sha256:9e6bbaafc0e46c96fb2b7104bea01a02ba07103bcdf0013aa4721141ee70425b
               18.67MB sha256:1dc1d4fdc43fd047b51b359c53e8db35eac683aac952efb6fcef9b5433e31cfd
               2.29MB  sha256:0eb77cf9a3ab8c0c4ca4f44d6c8b849f7cd2757e6b8a8e399a1ad81fff309b4c
               1.1kB   sha256:36280262cf01e29f39b0dd98e50a1dcebd95d2413aec9a3b7b129dbc5dc19fc2
OS:            linux
Arch:          amd64
Command:       node dist/server.js
Working Dir:   /opt/app-root/src
User:          1001
Exposed Ports: 8080/tcp
Environment:   PATH=/opt/app-root/src/node_modules/.bin/:/opt/app-root/src/.npm-global/bin/:/opt/app-root/src/bin:/opt/app-root/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
               PORT=8080
```

- **Image Size:** the compressed download size. On the node, unpacked, this image takes about 210 MB.
- **Layers:** the first two come from the UBI Node.js base; the next four are package.json, node_modules, the built app and the uploads folder.
- **User 1001:** a non root user. OpenShift will override the number, as the next section explains, but a non root default is what you want.

---

## 6. What OpenShift Expects From an Image

This is where OpenShift differs most from plain Docker. Under the default `restricted-v2` security context constraint, a pod does not run as the user in the image. It runs as a random high UID picked from a range assigned to the project, with **group 0** as a supplementary group.

```bash
oc exec deploy/exam-portal -- id
```

```plaintext
uid=1000680000(1000680000) gid=0(root) groups=0(root),1000680000
```

Three rules follow from that, and each one matches an error Advik hit.

- **No ports below 1024:** a non root process cannot bind port 80 or 443. Listen on 8080 or 8443 and let the Service and Route handle the outside port.
- **Writable paths must belong to group 0:** the random UID owns nothing in the image, but it is always in group 0. Give group 0 the same rights as the owner with `chgrp 0` and `chmod g=u` on the folders the app writes to.
- **No root only steps at runtime:** installing packages or editing files under `/etc` must happen at build time, never in an entrypoint script.

![How a node gets an image and starts it, in two rows. First row: the pod is scheduled and the kubelet asks CRI-O. CRI-O resolves the tag and the registry returns the manifest. CRI-O picks the platform, amd64 from the index, highlighted in yellow. Second row: it pulls only the missing layers, skipping cached ones, highlighted in yellow. It unpacks them to storage, stacked read only. The container starts, shown in black, as a random UID with group 0.](../images/openshift-container-image-fundamentals/1796026359447-378482848.png)

*Smaller images and shared base layers make the pull step fast. The last step is why permissions matter.*

---

## 7. Advik's Image, Rebuilt Properly

Here is the Containerfile Advik ended up with. It uses a multi stage build: a full UBI Node.js image compiles the app, and only the results are copied into the minimal runtime image.

```dockerfile
FROM registry.access.redhat.com/ubi9/nodejs-20:1 AS build
WORKDIR /opt/app-root/src
COPY --chown=1001:0 package*.json ./
RUN npm ci
COPY --chown=1001:0 . .
RUN npm run build && npm prune --omit=dev

FROM registry.access.redhat.com/ubi9/nodejs-20-minimal:1
WORKDIR /opt/app-root/src
COPY --from=build --chown=1001:0 /opt/app-root/src/package.json ./
COPY --from=build --chown=1001:0 /opt/app-root/src/node_modules ./node_modules
COPY --from=build --chown=1001:0 /opt/app-root/src/dist ./dist
USER 0
RUN mkdir -p /opt/app-root/src/uploads && chgrp -R 0 /opt/app-root/src/uploads && chmod -R g=u /opt/app-root/src/uploads
USER 1001
ENV PORT=8080
EXPOSE 8080
CMD ["node", "dist/server.js"]
```

*Package files are copied before the source, so the npm ci layer is reused when only code changes.*

Notice that `chmod` runs only on the uploads folder. Running `chmod -R` on the whole app would rewrite every file into a new layer and double the image size. In production the uploads folder is also a mount point for a persistent volume, so the permission fix matters even more there.

1. **Measure the old image:** `podman images` showed 1.21 GB for the `node:20` based build.
2. **Switch base and split stages:** the UBI minimal runtime without compilers or npm caches brought it to about 210 MB.
3. **Fix the runtime rules:** port 8080, a non root user and group 0 write access to the uploads folder.
4. **Test like OpenShift:** `podman run --rm --user 1000680000:0 -p 8080:8080 quay.io/acme/exam-portal:3.2.0` to catch permission errors on a laptop.
5. **Push and pin:** push to Quay, read the digest with `skopeo inspect`, and put the digest in the Deployment.
6. **Check the pull time:** a fresh node now pulled the image in about 12 seconds instead of 90.

> 💡 **What changed**
> 
> The app code did not change at all. Advik changed what the image contained and how it expected to run, and that removed every error from the first deploy and most of the scale up delay on results day.

---

## 8. Common Myths

**✅ Pros**

- Reality: an image is files and metadata; nothing runs until a runtime starts a container from it.
- Reality: OCI images built with Docker, Podman or Buildah all run on CRI-O.
- Reality: a tag is a pointer that can move; only a digest is fixed.
- Reality: OpenShift runs images as a random UID, so root only images fail by default.

**❌ Cons**

- Myth: an image is a small virtual machine.
- Myth: OpenShift needs special images that Docker cannot build.
- Myth: a version tag like 3.2.0 can never change.
- Myth: if an image runs as root in Docker, it will run the same way on OpenShift.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Listening on port 80 inside the container | EACCES at startup on OpenShift | Listen on 8080 and map ports in the Service |
| Writable folders owned only by a fixed user | Permission denied for the random UID | chgrp 0 and chmod g=u on those folders |
| Using latest in production | Different nodes can run different builds | Pin by digest or promote fixed tags |
| Shipping compilers and caches in the runtime image | Slow pulls and more CVEs to patch | Multi stage builds on a minimal base |
| chmod -R on the whole app | Every file is copied into a new layer | Change only the paths the app writes to |

---

## 10. Interview Questions on This Topic

Image basics come up early in OpenShift interviews, often as a warm up before builds and ImageStreams.

| Question | What a strong answer includes |
|---|---|
| What is inside a container image? | Layers, a config JSON and a manifest; the digest is the manifest's sha256 |
| Tag versus digest? | Tags move, digests never change; pin production by digest |
| Why does an image that works in Docker fail on OpenShift? | Random UID under restricted-v2, ports below 1024, files not writable by group 0 |
| How do you make an image OpenShift friendly? | Non root USER, port 8080, chgrp 0 and chmod g=u on writable paths, UBI base |
| How do you shrink an image? | Multi stage builds, minimal base, order layers for caching, no build tools at runtime |

#### A weak answer and a strong one

> An image is like a template for a container. You build it with Docker and push it to a registry.

> An image is a set of read only layers plus a config, tied together by a manifest whose sha256 is the digest. Tags are movable names, so I pin production by digest. On OpenShift the pod runs as a random UID in group 0, so I use a UBI minimal base, listen on 8080 and give group 0 write access to the folders the app writes to. That took our exam portal from 1.2 GB to about 210 MB and fixed its permission errors.

The strong answer names the parts, explains why digests matter and connects it all to an OpenShift specific problem the candidate actually solved.

---

## 11. Try This Today

You only need Podman and skopeo, both free. Install Podman Desktop on Windows or a Mac, or `sudo dnf install podman skopeo` on Fedora.

- **Read a manifest without pulling:** `skopeo inspect docker://registry.access.redhat.com/ubi9/ubi-minimal:latest` and find the digest, architecture and layer list.
- **See the multi arch index:** `skopeo inspect --raw docker://registry.access.redhat.com/ubi9/ubi-minimal:latest` and look for the amd64 and arm64 entries.
- **Run as OpenShift would:** `podman run --rm --user 1000680000:0 registry.access.redhat.com/ubi9/ubi-minimal:latest id` and compare it with the default user.
- **Break and fix:** build a tiny image that writes to a folder owned by root, run it with the random UID, watch it fail, then add `chgrp 0` and `chmod g=u` and run it again.

---

## 12. Key Takeaways

- An image is read only layers plus a config JSON, tied together by a manifest; its sha256 is the digest.
- Tags are movable names, digests are fixed fingerprints, so production should pin digests.
- An image index lets one name serve amd64 and arm64 nodes.
- OpenShift runs containers as a random UID in group 0, so use ports above 1024 and group 0 writable paths.
- Multi stage builds on a UBI minimal base keep images small and pulls fast.
- Next up is **Image streams**, which shows how OpenShift tracks image tags and digests inside the cluster and triggers rollouts when they change.
