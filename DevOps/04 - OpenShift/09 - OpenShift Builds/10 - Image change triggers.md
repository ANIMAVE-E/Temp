# Image change triggers

*OpenShift › OpenShift Builds*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-image-change-triggers-2

Om looked after the OpenShift platform at an insurance technology company in Chennai. Twenty three Java microservices ran there, from claims to policy renewals, and all of them were built with Source to Image on Red Hat's `ubi9/openjdk-17` builder image. Builds were wired to Git, so a code push rebuilt a service within minutes. Nobody thought about the builder image itself.

Then the security team's weekly scan flagged all 23 images for a high severity vulnerability in a system library. Red Hat had already published a fixed `openjdk-17` image four days earlier. The compliance rule gave the team 72 hours to patch. Om and a colleague spent two working days importing the new image, starting 23 builds by hand, chasing three that failed for unrelated reasons, and still missed two services that only showed up on the next scan. The fix had existed the whole time; the cluster simply had no reason to use it. This lesson is about giving it that reason.

![Map of this topic. A black header node says Image change triggers and points to six parts. What they are: rebuild on a new image. Image streams: what is really watched. Keeping tags fresh with scheduled import. Chained builds: base image, then apps. Control and safety: paused, loops and load. And interview questions, what they really ask.](../images/openshift-image-change-triggers-2/1796026235734-150062969.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Image Change Trigger Is

> 💡 **In one line**
> 
> An image change trigger on a BuildConfig starts a new build whenever the image stream tag it watches, usually the builder or base image, starts pointing at a new image, so your application image is rebuilt on top of the latest patched base without anyone asking.

Git triggers answer "my code changed". Image change triggers answer the other half: "the thing my code is built on changed". For S2I that is the builder image. For a Docker strategy build it is the base image named in the strategy's `from` field, which replaces the `FROM` line in the Dockerfile.

The key word is **image stream tag**. An image change trigger never watches a registry like `registry.access.redhat.com` or Docker Hub directly. It watches an OpenShift **ImageStreamTag**, which is a pointer to a specific image digest. When that pointer moves to a new digest, the trigger fires.

---

## 2. How the Trigger Sees a New Image

![Flow in two rows. First row: the Red Hat registry has a patched openjdk-17 image. Scheduled import checks about every 15 minutes. The ImageStreamTag openjdk-17:latest moves to the new image, highlighted in yellow. Second row: the ImageChange trigger, also yellow, sees a new image ID, and a new Build starts that uses the new digest, shown in black.](../images/openshift-image-change-triggers-2/1796026236692-877432345.png)

*The registry update only matters once the image stream tag moves. The trigger watches the tag, not the registry.*

Every BuildConfig remembers which image ID last triggered a build for each image change trigger. When the tag points at a different ID, OpenShift creates a new Build and pins the builder image to that exact digest, so the build uses precisely the image that triggered it.

An image stream tag can move in four ways:

- **Scheduled import:** OpenShift polls the external registry, by default about every 15 minutes, and updates the tag when the remote image changes.
- **Manual import:** `oc import-image` pulls the current metadata right away.
- **A build output:** another BuildConfig pushes a new image to that tag.
- **Tagging:** `oc tag` points the tag at a different image, for example when promoting.

---

## 3. Keeping the Builder Tag Fresh with Scheduled Import

Om's first discovery was that the triggers were never the problem. The image stream tag had been imported once, a year earlier, and never again. A trigger cannot fire on a tag that never moves.

```bash
oc import-image openjdk-17:latest -n claims \
  --from=registry.access.redhat.com/ubi9/openjdk-17:latest --confirm --scheduled
oc describe is/openjdk-17 -n claims
```

*--confirm creates the image stream if needed. --scheduled turns on periodic re import for that tag.*

On an OpenShift 4 cluster the tag part of the output looks like this; digests are shortened here and yours will differ:

```plaintext
latest
  updates automatically from registry registry.access.redhat.com/ubi9/openjdk-17:latest

  * registry.access.redhat.com/ubi9/openjdk-17@sha256:7c1e0b94...
      12 minutes ago
    registry.access.redhat.com/ubi9/openjdk-17@sha256:2b9fd310...
      11 months ago
```

"updates automatically" confirms scheduled import is on. The starred line is where the tag points now. The same setup in YAML, ready for Git:

```yaml
apiVersion: image.openshift.io/v1
kind: ImageStream
metadata:
  name: openjdk-17
  namespace: claims
spec:
  tags:
    - name: latest
      from:
        kind: DockerImage
        name: registry.access.redhat.com/ubi9/openjdk-17:latest
      importPolicy:
        scheduled: true
      referencePolicy:
        type: Local
```

> **Note**
> 
> Scheduled import follows whatever the remote tag points to. A floating tag like `latest` or a minor version tag picks up patches. A fully pinned tag or digest will never move, so an image change trigger on it will never fire. Choose the tag on purpose.

---

## 4. Adding Image Change Triggers

The fastest way is `oc set triggers` with `--from-image`, naming the tag as `namespace/name:tag`:

```bash
oc set triggers bc/claims-api -n claims --from-image=claims/java-base:latest
```

In YAML there are two forms:

- **imageChange: {}:** with no `from` watches the image in the build strategy. This is the common case and needs the strategy to point at an ImageStreamTag, not a plain DockerImage.
- **imageChange.from:** watches a different ImageStreamTag, for example an image the build copies files from through `source.images`. A BuildConfig can have several of these.

```yaml
triggers:
  - type: ImageChange
    imageChange: {}
  - type: ImageChange
    imageChange:
      from:
        kind: ImageStreamTag
        name: otel-agent:2
      paused: true
```

*The second trigger watches another tag and is paused, so it records nothing and starts nothing until paused is removed.*

---

## 5. Chained Builds: Base Image First, Apps After

Om did not want 23 services each pulling straight from Red Hat. The company added its own root CA certificate and the Asia/Kolkata timezone to every Java image, and that was copy pasted into 23 repos. The cleaner design is a chain: one `java-base` build on top of `openjdk-17`, and every service built on top of `java-base`.

![Chained builds from top to bottom. openjdk-17:latest is updated by import. That triggers the java-base build, highlighted in yellow, which adds the company CA and timezone. It outputs java-base:latest, the new company base image. From there three branches rebuild: claims-api, policy-api and 21 more services. All three lead to the final black node: all 23 images patched with no manual builds.](../images/openshift-image-change-triggers-2/1796026237536-466883503.png)

*One upstream change ripples down the chain. Each link is just an image change trigger.*

```dockerfile
FROM registry.access.redhat.com/ubi9/openjdk-17:1.20
USER 0
COPY certs/company-root-ca.pem /etc/pki/ca-trust/source/anchors/
RUN update-ca-trust
ENV TZ=Asia/Kolkata
USER 185
```

*Dockerfile in the java-base repo. In a Docker strategy build, the strategy's from replaces this FROM with the image stream image. User 185 is the default non root user in the UBI OpenJDK images.*

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: java-base
  namespace: claims
spec:
  source:
    type: Git
    git:
      uri: https://git.example.in/platform/java-base.git
      ref: main
  strategy:
    type: Docker
    dockerStrategy:
      from:
        kind: ImageStreamTag
        name: openjdk-17:latest
  output:
    to:
      kind: ImageStreamTag
      name: java-base:latest
  triggers:
    - type: ImageChange
      imageChange: {}
    - type: ConfigChange
---
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: claims-api
  namespace: claims
spec:
  runPolicy: SerialLatestOnly
  source:
    type: Git
    git:
      uri: https://git.example.in/claims/claims-api.git
      ref: main
  strategy:
    type: Source
    sourceStrategy:
      from:
        kind: ImageStreamTag
        name: java-base:latest
  output:
    to:
      kind: ImageStreamTag
      name: claims-api:latest
  triggers:
    - type: ImageChange
      imageChange: {}
```

*java-base watches openjdk-17:latest. claims-api, like the other 22 services, watches java-base:latest. Git webhook triggers are left out here to keep the focus.*

Because `java-base` starts from the S2I builder image, it keeps the S2I labels and scripts, so services can still use it as their S2I builder.

Om moved the 23 services over in this order:

1. Turn on scheduled import for `openjdk-17:latest` and confirm "updates automatically" in `oc describe is`.
2. Create the `java-base` repo with the shared Dockerfile and its BuildConfig, and let ConfigChange produce the first image.
3. Point each service's S2I `from` at `java-base:latest` and keep `imageChange: {}` in its triggers.
4. Delete the copied CA and timezone setup from the 23 service repos.
5. Re import the builder tag once and watch the whole chain build end to end.
6. Add an alert on failed builds so no service quietly stays on an old image.

---

## 6. Watching a Chain Fire

To test the chain without waiting for Red Hat, Om re imported the tag and watched the builds:

```bash
oc import-image openjdk-17:latest -n claims
oc get builds -n claims -w
```

If the remote image has changed since the last import, the output looks like this; numbers will differ on your cluster:

```plaintext
NAME            TYPE     FROM          STATUS    STARTED          DURATION
java-base-7     Docker   Git@e19a4c0   Running   4 seconds ago
java-base-7     Docker   Git@e19a4c0   Complete  58 seconds ago   54s
claims-api-88   Source   Git@3b7d21f   Running   2 seconds ago
policy-api-61   Source   Git@a04c9e8   Running   2 seconds ago
```

The Git commit in the FROM column did not change. Only the base image did. `oc describe build/claims-api-88` confirms the cause:

```plaintext
Build trigger cause:	Image change
Image ID:		image-registry.openshift-image-registry.svc:5000/claims/java-base@sha256:5f8e2c17...
Image Name/Kind:	java-base:latest / ImageStreamTag
```

> 💡 **Triggers rebuild, they do not deploy**
> 
> A new claims-api image in the image stream does not restart any pods by itself. Deployments need their own image trigger, or a pipeline or GitOps step, to roll out the new image. Om checked both halves before calling the job done.

---

## 7. Control and Safety

| Situation | Risk | What to do |
|---|---|---|
| 23 services rebuild at once | Build pods compete for CPU and slow the cluster | Use quotas or limit ranges for builds and schedule big imports off peak |
| A build outputs to the tag it also watches | Every build triggers the next one in a loop | Never output to the image stream tag the trigger watches |
| Release freeze week | Unplanned rebuilds during a freeze | Set paused: true on the trigger, then remove it after the freeze |
| Builder tag is a pinned digest | Trigger never fires, patches never arrive | Watch a floating tag that receives patches |
| Strategy uses DockerImage, not ImageStreamTag | imageChange: {} has nothing to watch | Switch the strategy from to an ImageStreamTag |

---

## 8. Common Myths

**✅ Pros**

- Reality: the trigger watches an ImageStreamTag; the tag must be imported to move.
- Reality: a rebuild only updates the image; rolling it out is a separate trigger or step.
- Reality: one upstream image change can rebuild a whole chain of BuildConfigs.
- Reality: paused: true stops a trigger without deleting it.

**❌ Cons**

- Myth: OpenShift notices new images on registry.access.redhat.com by itself.
- Myth: once the image rebuilds, the new version is already running.
- Myth: each service needs its own manual rebuild when the base image changes.
- Myth: the only way to stop image triggers is to remove them.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Importing the builder image once and forgetting it | The tag never moves, so builds never pick up fixes | Turn on scheduled import for builder tags |
| Copying the base setup into every repo | 23 places to patch by hand | Build one company base image and chain from it |
| Assuming a triggered build deployed the fix | Old pods keep running the vulnerable image | Add a deployment image trigger or a rollout step |
| Ignoring failed triggered builds | Some services silently stay unpatched | Alert on failed builds and check every service after an import |
| Watching your own output tag | An endless rebuild loop | Keep watched tags and output tags separate |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does an image change trigger watch? | An ImageStreamTag, by default the strategy's from image, not a registry |
| How does the tag pick up a new upstream image? | Scheduled import, oc import-image, a build output or oc tag |
| How would you patch 50 images when a base image gets a CVE fix? | Company base image, chained builds with image change triggers, then roll out with deployment triggers |
| How do you pause image triggered builds? | paused: true on the imageChange trigger |
| How do you prove a build was image triggered? | Build trigger cause: Image change in oc describe build, with the image ID |

#### A weak answer and a strong one

> Image change triggers rebuild the app when the image changes.

> An image change trigger watches an ImageStreamTag, by default the builder image in the strategy. With scheduled import on, the tag follows the upstream registry, and when it moves OpenShift starts a build pinned to the new digest. We chain a company base image on top of Red Hat's OpenJDK image and build every service from it, so one upstream fix rebuilds all of them. Rollout is a separate step through deployment image triggers.

The strong answer explains what is watched, how the tag moves and why a rebuilt image is not yet a deployed image.

---

## 11. Try This Today

About 30 minutes on the free Developer Sandbox for Red Hat OpenShift or OpenShift Local.

- **Create a builder tag:** `oc import-image mynode:20 --from=registry.access.redhat.com/ubi9/nodejs-20:latest --confirm --scheduled`.
- **Build on it:** `oc new-app mynode:20~https://github.com/sclorg/nodejs-ex.git --name=imgdemo`, then check `oc describe bc/imgdemo` for the ImageChange trigger.
- **Move the tag:** pick an older tag of ubi9/nodejs-20 from the Red Hat Ecosystem Catalog and run `oc tag registry.access.redhat.com/ubi9/nodejs-20:<older-tag> mynode:20`.
- **Watch:** run `oc get builds -w` and then `oc describe build` on the new build to read the trigger cause.
- **Pause:** edit the BuildConfig to add `paused: true` on the trigger, move the tag again and confirm no build starts.

Om's chain was in place a week later. The next Red Hat update to `openjdk-17` landed on a Thursday night. By Friday morning `java-base` and all 23 services had rebuilt on their own, deployment triggers had rolled them out, and the security scan came back clean without a single manual build.

---

## 12. Key Takeaways

- Image change triggers rebuild a BuildConfig when the ImageStreamTag it watches moves to a new image.
- imageChange: {} watches the strategy's builder or base image; imageChange.from watches any other tag.
- Scheduled import keeps a tag in sync with the upstream registry, roughly every 15 minutes by default.
- Chaining a company base image lets one upstream fix rebuild every service automatically.
- Rebuilt images still need a deployment trigger or rollout step to reach running pods.
- Next up is **Build logs**, which shows how to follow, read and debug the output of every build these triggers start.
