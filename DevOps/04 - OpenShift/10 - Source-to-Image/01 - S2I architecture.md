# S2I architecture

*OpenShift › Source-to-Image*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-s2i-architecture

Aryan was a platform engineer at a mid sized insurance company in Pune. The company ran 40 microservices on OpenShift, mostly Node.js with a few Java services, and every team wrote and owned its own Dockerfile. Over three years those 40 Dockerfiles had drifted onto 23 different base images. Some pinned Node 16, some used Alpine, and a security audit found 11 of them still running as root.

Then a critical OpenSSL fix landed. The security team gave Aryan five working days to patch every image. Aryan opened pull requests in 40 repositories, chased 12 team leads, and fought broken builds caused by base images nobody had touched in a year. The patch took three weeks, missed the deadline, and cost the company a painful conversation with an auditor. Afterwards Aryan sat down to understand why OpenShift kept recommending something called Source to Image, and that is where this topic begins.

![Map of this topic. A black header node S2I architecture points to six parts. What S2I is, source plus builder image. The BuildConfig, the OpenShift recipe. The scripts contract, assemble and run. Aryan's patch day, 40 apps rebuilt. Inside the build pod, sti-build and Buildah. And interview questions, what they really ask.](../images/openshift-s2i-architecture/1796026245767-12004918.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Source to Image Actually Is

> 💡 **In one line**
> 
> Source to Image (S2I) is a build method that takes your application source code and a ready made builder image, runs the builder's own scripts to compile and install the code inside it, and produces a new runnable container image without you writing a Dockerfile.

S2I started as an open source tool from Red Hat, the `s2i` command line in the `openshift/source-to-image` project. OpenShift built it into its build system as the **Source** build strategy, next to the Docker strategy and the Custom strategy. The idea is a clean split of jobs. Developers own the code. The platform team owns the builder image, which knows how to turn that kind of code into a running app.

The result is an ordinary OCI container image. It runs on OpenShift, on plain Kubernetes, or on a laptop with Podman. Nothing about the output is locked to OpenShift. Only the way it was produced is different.

> With S2I, a developer pushes code. The platform decides how that code becomes an image.

---

## 2. The Building Blocks

S2I architecture has a small number of parts. Once you know what each one owns, every build log starts to make sense.

![Architecture of an S2I build on OpenShift from top to bottom. Two inputs sit side by side: the Git repository with only application code, and the builder image nodejs:20-ubi9 with its scripts, highlighted in yellow. Both feed a BuildConfig that holds source, strategy and output. The BuildConfig creates a build pod that runs assemble with Buildah, highlighted in yellow. The pod pushes to the internal registry as the tag quote-api:latest. A Deployment then starts pods via the run script, shown as the black final outcome.](../images/openshift-s2i-architecture/1796026246517-111757600.png)

*Two inputs, one recipe, one build pod, one output image.*

| Part | What it is | Who owns it |
|---|---|---|
| Source | A Git repository, a local folder or a binary upload | The application team |
| Builder image | A base image with a language runtime plus S2I scripts | The platform team or Red Hat |
| S2I scripts | assemble, run, and optionally save-artifacts and usage | Shipped inside the builder image |
| BuildConfig | The OpenShift object that says source, strategy, output and triggers | Platform and app teams together |
| Build pod | A short lived pod that performs one build and exits | Created by the OpenShift controller manager |
| ImageStream | An OpenShift pointer to images, used for input and output tags | Lives in the project |
| Internal registry | image-registry.openshift-image-registry.svc:5000 | The Image Registry Operator |

The important design choice is that the builder image is shared. Aryan's 40 services could all point at one Node.js builder. Patch that builder once, and every app built from it picks up the fix on its next build.

---

## 3. The Scripts Contract Inside a Builder Image

A builder image is a normal image that follows one contract. It carries a set of scripts and tells S2I where to find them through a label.

- **assemble:** required. Installs the source into the image. For Node.js it copies code from `/tmp/src` and runs `npm install`; for Java it runs Maven or Gradle.
- **run:** required. Becomes the image's start command. It starts the app, for example with `npm start`.
- **save-artifacts:** optional. Streams reusable files, such as dependency caches, out of the previous image so an incremental build can reuse them.
- **usage:** optional. Prints help text when someone runs the builder image directly.

You can read the contract without pulling the image. The command below inspects the Red Hat UBI 9 Node.js 20 builder straight from the registry. Labels change between releases, so your output may show a few more or fewer.

```bash
skopeo inspect docker://registry.access.redhat.com/ubi9/nodejs-20:latest \
  | jq '.Labels | with_entries(select(.key | startswith("io.openshift")))'
```

*`skopeo inspect` reads image metadata from a registry. `jq` keeps only the OpenShift labels.*

```plaintext
{
  "io.openshift.expose-services": "8080:http",
  "io.openshift.s2i.scripts-url": "image:///usr/libexec/s2i",
  "io.openshift.tags": "builder,nodejs,nodejs20"
}
```

`io.openshift.s2i.scripts-url` says the scripts live inside the image at `/usr/libexec/s2i`. `io.openshift.tags` with the word *builder* is how tools like the web console know this image can be used for S2I. Application teams can still override a script by adding `.s2i/bin/assemble` to their repository, and can set build time variables in a `.s2i/environment` file.

---

## 4. Inside the Build Pod

In OpenShift 4 there is no Docker daemon on the nodes. When a build starts, the controller manager creates a build pod in your project. The pod has a few containers that run one after another.

![Steps inside an OpenShift S2I build pod in two rows. First row: git-clone fetches code, then manage-dockerfile preps inputs, then sti-build writes a Dockerfile, highlighted in yellow. Second row: Buildah runs assemble, highlighted in yellow, then commit sets CMD to the run script, then push sends the image to the ImageStream, shown in black.](../images/openshift-s2i-architecture/1796026247194-101160171.png)

*OpenShift 4 turns the S2I contract into a generated Dockerfile and builds it with Buildah.*

```bash
oc get pod quote-api-7-build \
  -o jsonpath='{.spec.initContainers[*].name}{"\n"}{.spec.containers[*].name}{"\n"}'
```

*Lists the init containers on the first line and the main container on the second.*

```plaintext
git-clone manage-dockerfile
sti-build
```

The `sti-build` container is the S2I part. It reads the builder image's labels, writes a small Dockerfile and hands it to Buildah inside the pod. Here is a trimmed build log from an OpenShift 4.16 cluster; hashes and times will differ on yours.

```bash
oc logs -f bc/quote-api
```

```plaintext
Cloning "https://github.com/example-insure/quote-api.git" ...
	Commit:	4f9c2ab (Use shared npm mirror)
STEP 1/9: FROM image-registry.openshift-image-registry.svc:5000/openshift/nodejs@sha256:9b1f...
STEP 4/9: USER root
STEP 5/9: COPY upload/src /tmp/src
STEP 6/9: RUN chown -R 1001:0 /tmp/src
STEP 7/9: USER 1001
STEP 8/9: RUN /usr/libexec/s2i/assemble
---> Installing application source ...
---> Installing all dependencies
added 214 packages in 18s
STEP 9/9: CMD /usr/libexec/s2i/run
Pushing image image-registry.openshift-image-registry.svc:5000/policy-team/quote-api:latest ...
Successfully pushed image-registry.openshift-image-registry.svc:5000/policy-team/quote-api@sha256:c41e...
Push successful
```

Read that log once more and the whole architecture is visible: source copied to `/tmp/src`, ownership handed to user 1001, `assemble` run as that non root user, and `run` set as the start command.

---

## 5. The BuildConfig That Ties It Together

Everything above is driven by one BuildConfig. This is the one Aryan wrote for the quote service.

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: quote-api
  namespace: policy-team
spec:
  source:
    type: Git
    git:
      uri: https://github.com/example-insure/quote-api.git
      ref: main
  strategy:
    type: Source
    sourceStrategy:
      from:
        kind: ImageStreamTag
        namespace: openshift
        name: nodejs:20-ubi9
      env:
        - name: NPM_MIRROR
          value: https://nexus.internal.example.com/repository/npm/
  output:
    to:
      kind: ImageStreamTag
      name: quote-api:latest
  triggers:
    - type: ConfigChange
    - type: ImageChange
      imageChange: {}
```

*A Source strategy BuildConfig with an image change trigger.*

- **source:** where the code comes from. Here a Git repository on the main branch.
- **strategy.type: Source:** tells OpenShift to use S2I instead of a Dockerfile.
- **sourceStrategy.from:** the builder image, as an ImageStreamTag in the shared `openshift` project.
- **env:** variables available during `assemble`. The Node.js builder reads `NPM_MIRROR` to install packages from an internal Nexus.
- **output.to:** the ImageStreamTag the finished image is pushed to.
- **ImageChange trigger:** starts a new build whenever the builder image tag points to a new image. This is the line that fixes Aryan's patching problem.

---

## 6. S2I Compared With Other Build Strategies

|  | Source (S2I) | Docker strategy | Custom strategy |
|---|---|---|---|
| What you provide | Code only | Code plus a Dockerfile | Your own builder image and logic |
| Who controls the base image | Platform team, through the builder | Each app team | Whoever writes the custom builder |
| Runs as non root by default | Yes, builders use user 1001 | Only if the Dockerfile says so | Depends entirely on the builder |
| Rebuild when base is patched | Built in with an ImageChange trigger | Possible, but every FROM line must match | Manual design |
| Best for | Many similar apps in common languages | Unusual stacks and full control | Rare, special build pipelines |

> **Note**
> 
> Newer clusters can also run builds with Builds for Red Hat OpenShift, which is based on the Shipwright project and ships a source-to-image build strategy of its own. The S2I contract you learn here, builder image plus assemble and run, stays the same.

---

## 7. Aryan's Patch Day, Replayed Properly

Six months later another OpenSSL fix arrived. This time all 40 services were built with S2I from two builder ImageStreamTags. Here is how the day went.

1. **Red Hat ships the fix:** a new `ubi9/nodejs-20` image appears in the Red Hat registry.
2. **The tag updates:** the `nodejs:20-ubi9` ImageStreamTag in the `openshift` project imports the new image on its next scheduled check, or Aryan runs `oc import-image nodejs:20-ubi9 -n openshift` to pull it at once.
3. **Builds start themselves:** the ImageChange trigger on every BuildConfig fires and 34 Node.js builds begin.
4. **Java follows:** the same happens for the six Java services on their own builder.
5. **Deployments roll:** each new output image updates its ImageStreamTag, and the image trigger on each Deployment rolls out new pods.
6. **Proof for the auditor:** `oc get builds -A --sort-by=.status.startTimestamp` lists every build with its time and status.

All 40 services were rebuilt, tested and running the patched image in under two hours. No pull request touched an application repository.

> 💡 **What changed**
> 
> The patch itself was the same size. What changed was ownership. When the base image lives in one builder and every app points at it through an ImageStreamTag, patching becomes a platform event instead of 40 separate projects.

---

## 8. Common Myths

**✅ Pros**

- Reality: the output is a standard OCI image that runs anywhere containers run.
- Reality: you can override assemble or run per repository with a .s2i/bin folder.
- Reality: the s2i CLI works on a laptop and can even emit a Dockerfile for Podman.
- Reality: S2I suits many apps but the Docker strategy stays available for odd stacks.

**❌ Cons**

- Myth: S2I images only run on OpenShift.
- Myth: S2I is a black box you cannot customise.
- Myth: you need a full cluster to try S2I at all.
- Myth: once you adopt S2I, Dockerfiles are banned.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pointing from at an external image with no ImageStream | No ImageChange trigger, so patched bases never rebuild apps | Reference an ImageStreamTag for the builder |
| Writing files outside /opt/app-root in assemble | Permission denied, because assemble runs as user 1001 | Keep app files under the builder's app root |
| Committing node_modules or target folders | Huge uploads and stale dependencies in the image | Ignore them in Git and let assemble install |
| Putting secrets in .s2i/environment | The values end up in the image and in Git history | Use build secrets or runtime Secrets |
| Forking a builder per team | Back to 23 base images and slow patching | One builder per language version, owned centrally |

---

## 10. Interview Questions on This Topic

S2I questions come up in almost every OpenShift interview, usually right after Deployments and Routes.

| Question | What a strong answer includes |
|---|---|
| What is S2I? | Source plus builder image, assemble and run scripts, output is a normal OCI image |
| Which scripts must a builder provide? | assemble and run are required, save-artifacts and usage are optional |
| How does OpenShift 4 run an S2I build? | A build pod with git-clone, sti-build and Buildah, no Docker daemon on nodes |
| How does S2I help with patching? | Shared builder ImageStreamTag plus ImageChange triggers rebuild every app |
| When would you choose the Docker strategy? | Stacks with no suitable builder or when full control of layers is needed |

#### A weak answer and a strong one

> S2I is an OpenShift feature that builds images from code so you do not need Docker.

> S2I combines application source with a builder image. The builder carries assemble and run scripts, found through the io.openshift.s2i.scripts-url label. In OpenShift 4 a build pod clones the repo, sti-build generates a Dockerfile and Buildah runs assemble as user 1001, then pushes to an ImageStreamTag. We used ImageChange triggers on a shared Node.js builder so an OpenSSL patch rebuilt 40 services in under two hours.

The strong answer names the scripts, explains how the build really runs, and ends with a measurable result the candidate can defend in follow up questions.

---

## 11. Try This Today

You can see the whole architecture for free in about 30 minutes.

- **Get a cluster:** sign up for the free Developer Sandbox for Red Hat OpenShift, or run OpenShift Local on a laptop with enough RAM.
- **Build a sample:** run `oc new-app nodejs:20-ubi9~https://github.com/sclorg/nodejs-ex.git --name=s2i-lab`. The tilde joins the builder and the source.
- **Watch it:** run `oc logs -f bc/s2i-lab` and find the COPY, assemble and CMD lines.
- **Look inside:** run `oc get bc s2i-lab -o yaml` and match each field to the BuildConfig section above.
- **Check the pod:** list the build pod's containers with the jsonpath command from section 4.

---

## 12. Key Takeaways

- S2I turns source code plus a builder image into a runnable OCI image without an app Dockerfile.
- A builder image carries assemble and run scripts, located through the io.openshift.s2i.scripts-url label.
- In OpenShift 4 a build pod clones the code, sti-build writes a Dockerfile and Buildah runs assemble as a non root user.
- The BuildConfig ties source, strategy, output and triggers together, and ImageChange triggers make central patching possible.
- Shared builders move base image ownership to the platform team, which is how Aryan cut a three week patch to two hours.
- Next up is **S2I workflow**, which walks through a build from oc new-app to a running pod, including webhooks, incremental builds and rollouts.
