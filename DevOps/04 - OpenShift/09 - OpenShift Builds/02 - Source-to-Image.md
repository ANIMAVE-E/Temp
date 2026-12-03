# Source-to-Image

*OpenShift › OpenShift Builds*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-source-to-image

Yuvan worked on the platform team of an edtech company in Pune. The company ran 14 Node.js and Python microservices on OpenShift, and every team had written its own Dockerfile. Some started from `node:16` on Docker Hub, some from `python:3.9-slim`, and one service was still on an image nobody had rebuilt in two years. It worked, so nobody touched it.

Then a large school board asked for a security audit before signing a contract worth 1.8 crore rupees. The image scanner flagged 186 critical and high vulnerabilities across the 14 images. Six engineers spent four days editing Dockerfiles, bumping base images and fixing what broke. Two services failed in production because someone jumped from Node 16 to Node 20 without testing. Yuvan sat in the review meeting and asked a simple question: why does every developer have to be a base image expert? That question led straight to Source-to-Image.

![Map of this topic. A black header node reads Source-to-Image and points to six parts. What S2I is, code in and image out. How a build runs, builder image plus source. Builder images such as nodejs, python and java. Your first build, oc new-app with a tilde. Auto rebuilds, patched base and new image. And interview questions, what they really ask.](../images/openshift-source-to-image/1796026012594-703208161.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Source-to-Image Actually Is

> 💡 **In one line**
> 
> Source-to-Image, or S2I, is an OpenShift build strategy that takes your application source code, combines it with a ready made builder image for your language, and produces a runnable container image without you writing a Dockerfile.

A **builder image** is a normal container image that already contains a language runtime (Node.js, Python, Java, PHP, Ruby, .NET) plus a few scripts that know how to build and start an app in that language. You bring only the code. OpenShift brings the build steps.

In OpenShift this is the **Source** strategy of a BuildConfig, written as `type: Source` with a `sourceStrategy` block. The output is a standard OCI image. It can run on OpenShift, plain Kubernetes or Podman on your laptop, because nothing about it is special once it is built.

> With a Dockerfile, every developer owns the base image. With S2I, the platform team owns it once for everyone.

---

## 2. How an S2I Build Runs

When you start an S2I build, OpenShift creates a short lived **build pod** in your project. That pod clones your Git repository, starts from the builder image, copies the source into it and runs the builder's `assemble` script. For Node.js that script runs `npm install`; for Python it runs `pip install` on your `requirements.txt`.

![Flow of an S2I build in three rows of two. First the Git repo with your code and no Dockerfile, then the build pod that starts from the builder image. Next the assemble script that installs dependencies and builds the app, then the new image whose command is the run script, both highlighted in yellow. Last the internal registry storing edu/courses:latest, then the Deployment rolling out new pods, shown in black.](../images/openshift-source-to-image/1796026013397-158336916.png)

*Your code goes in at the top left. A running app comes out at the bottom right.*

- **Clone:** the build pod fetches your repository at the branch or commit in the BuildConfig.
- **Inject:** the source is copied into the builder image, usually under `/tmp/src`.
- **Assemble:** the builder's `assemble` script moves the code into place and installs dependencies.
- **Commit:** the result becomes a new image whose start command is the builder's `run` script.
- **Push:** the image goes to the internal registry and updates an image stream tag such as `courses:latest`.

In OpenShift 4 there is no Docker daemon in the cluster. The build pod uses Buildah under the hood, and the image ends up in the internal registry at `image-registry.openshift-image-registry.svc:5000`.

---

## 3. Builder Images You Already Have

A fresh OpenShift cluster ships image streams for common builder images in the `openshift` namespace. The Cluster Samples Operator manages them. List the ones you care about:

```bash
oc get imagestreams -n openshift nodejs python
```

*Each image stream tag points to a Red Hat Universal Base Image (UBI) builder for one language version.*

On an OpenShift 4.16 cluster the output looks like this; tags differ between versions, so check yours:

```plaintext
NAME     IMAGE REPOSITORY                                                     TAGS                                          UPDATED
nodejs   image-registry.openshift-image-registry.svc:5000/openshift/nodejs   22-ubi9,20-ubi9,20-ubi8,18-ubi9,latest        3 days ago
python   image-registry.openshift-image-registry.svc:5000/openshift/python   3.12-ubi9,3.11-ubi9,3.9-ubi9,3.9-ubi8,latest  3 days ago
```

The tag name tells you two things: the language version (`20`) and the base operating system image (`ubi9`). Pick an exact version tag like `20-ubi9` rather than `latest`, because `latest` moves to a new major version when the cluster is upgraded.

| Builder image stream | Language | What assemble does | Default port |
|---|---|---|---|
| nodejs:20-ubi9 | Node.js 20 | npm install, optional npm run build | 8080 |
| python:3.11-ubi9 | Python 3.11 | pip install -r requirements.txt | 8080 |
| php | PHP | Copies code, runs Composer if composer.json exists | 8080 |
| ruby | Ruby | bundle install from the Gemfile | 8080 |
| dotnet | .NET | dotnet publish of the project | 8080 |

---

## 4. Your First S2I Build

The quickest way to try S2I is `oc new-app` with the tilde syntax: `builder~repository`. The part before the tilde is the builder image, the part after it is your code.

```bash
oc new-project edu
oc new-app nodejs:20-ubi9~https://github.com/sclorg/nodejs-ex.git --name=courses
```

*sclorg/nodejs-ex is a small public sample app maintained alongside the Red Hat Node.js builder images.*

On the cluster above the output looks like this (trimmed); image IDs will differ:

```plaintext
--> Found image 3f1c2e9 (2 weeks old) in image stream "openshift/nodejs" under tag "20-ubi9" for "nodejs:20-ubi9"

    Node.js 20
    ----------
    Tags: builder, nodejs, nodejs20

    * A source build using source code from https://github.com/sclorg/nodejs-ex.git will be created
      * The resulting image will be pushed to image stream tag "courses:latest"
      * Use 'oc start-build' to trigger a new build

--> Creating resources ...
    imagestream.image.openshift.io "courses" created
    buildconfig.build.openshift.io "courses" created
    deployment.apps "courses" created
    service "courses" created
--> Success
    Build scheduled, use 'oc logs -f buildconfig/courses' to track its progress.
```

One command created four objects: an image stream to hold the output, a BuildConfig that describes the build, a Deployment and a Service. Follow the build log:

```bash
oc logs -f bc/courses
```

```plaintext
Cloning "https://github.com/sclorg/nodejs-ex.git" ...
	Commit:	4a1e9c2 (Update dependencies)
STEP 1/9: FROM image-registry.openshift-image-registry.svc:5000/openshift/nodejs@sha256:7d2c41...
...
STEP 8/9: RUN /usr/libexec/s2i/assemble
---> Installing application source ...
---> Installing all dependencies
added 142 packages in 9s
---> Cleaning up npm cache
STEP 9/9: CMD /usr/libexec/s2i/run
COMMIT temp.builder.openshift.io/edu/courses-1:5e6f7a8b
Pushing image image-registry.openshift-image-registry.svc:5000/edu/courses:latest ...
Push successful
```

Look at STEP 8 and STEP 9. The build really is running the builder's `assemble` script, and the final image starts with the `run` script. Expose it and you have a working app: `oc expose service/courses`, then `oc get route courses`.

---

## 5. The BuildConfig Behind It

`oc new-app` is handy for learning, but teams keep the BuildConfig in Git. Here is the one Yuvan wrote for the courses service. It builds from a subfolder of a monorepo and uses the platform team's own builder image stream:

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: courses
  namespace: edu
  labels:
    app: courses
spec:
  source:
    type: Git
    git:
      uri: https://github.com/example-edu/courses-api.git
      ref: main
    contextDir: services/courses
  strategy:
    type: Source
    sourceStrategy:
      from:
        kind: ImageStreamTag
        namespace: builders
        name: nodejs:20-ubi9
      env:
        - name: NPM_RUN
          value: start
  output:
    to:
      kind: ImageStreamTag
      name: courses:latest
  triggers:
    - type: ConfigChange
    - type: ImageChange
      imageChange: {}
  runPolicy: Serial
  successfulBuildsHistoryLimit: 5
  failedBuildsHistoryLimit: 5
```

*Checked with kubeconform and yamllint.*

- **source.git and contextDir:** which repository, which branch and which folder holds this service.
- **strategy.type: Source:** this is what makes it an S2I build.
- **sourceStrategy.from:** the builder image. Here it is an image stream tag in a shared `builders` project.
- **sourceStrategy.env:** build time environment variables. `NPM_RUN` tells the Node.js builder which npm script to start.
- **output.to:** where the finished image goes.
- **triggers:** `ConfigChange` builds when the BuildConfig is created or edited; `ImageChange` builds again whenever the builder image changes.
- **runPolicy: Serial:** builds run one after another instead of in parallel.

Apply it with `oc apply -f buildconfig.yaml` and start a build by hand with `oc start-build courses --follow`.

---

## 6. Patched Base Images Without a Pull Request

This is the feature that sold S2I to Yuvan's team. The ImageChange trigger means every service rebuilds itself when its builder image changes. All the platform team has to do is keep the builder image fresh.

```bash
oc new-project builders
oc tag --source=docker registry.access.redhat.com/ubi9/nodejs-20:latest builders/nodejs:20-ubi9 --scheduled
```

*Creates an image stream tag that follows Red Hat's published Node.js 20 builder and re-imports it on a schedule.*

With `--scheduled`, OpenShift checks the source registry periodically (every 15 minutes by default, set by the cluster's image import interval). When Red Hat publishes a patched image, the tag moves, and every BuildConfig that uses it gets a new build.

![Flow in three rows of two. Red Hat ships a patched nodejs-20 image, then the scheduled import moves the nodejs:20-ubi9 tag. Next the ImageChange trigger fires on each BuildConfig, highlighted in yellow. Then S2I rebuild with the same code and a new base, also yellow. Last, the new image is pushed to the image stream, then every S2I service is patched with no code change, shown in black.](../images/openshift-source-to-image/1796026014323-347754570.png)

*One tag moves, and every service built on it rebuilds by itself.*

> 💡 **Why this matters**
> 
> The base image becomes a shared, centrally patched dependency instead of a line copied into 14 Dockerfiles. Developers stop owning operating system patches, and the platform team can prove every service is on the current base.

> **Note**
> 
> Deployments created by `oc new-app` carry an `image.openshift.io/triggers` annotation, so a new image in the image stream also rolls out new pods. If you write your own Deployment, add that annotation or roll out from your CD tool.

---

## 7. S2I Compared With Other Ways to Build

|  | S2I (Source strategy) | Docker strategy | Cloud Native Buildpacks | Custom strategy |
|---|---|---|---|---|
| Who writes the build steps | Builder image authors | You, in a Dockerfile | Buildpack authors | You, in a builder image |
| Needs a Dockerfile | No | Yes | No | No |
| Base image patching | Central, with ImageChange triggers | Each team edits FROM lines | Rebase by the platform | Whatever you build |
| Control over layers | Low to medium | Full | Low | Full |
| Best fit | Standard web apps and APIs | Unusual stacks, multi-stage builds | Teams on other Kubernetes platforms | Rare special cases |

S2I is not always the answer. An app that needs system packages, a C extension or a carefully tuned multi stage build is often simpler as a Docker strategy build, which a later topic covers. Most CRUD APIs and web apps fit S2I well.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: S2I produces a normal OCI image that runs on any Kubernetes cluster or with Podman.
- Reality: every step can be changed with scripts in a .s2i/bin folder in your repository.
- Reality: you can write a builder image for any language, Go and Rust included.
- Reality: Docker strategy builds are still fully supported; S2I is one option among several.

**❌ Cons**

- Myth: S2I images only run on OpenShift.
- Myth: S2I is a black box you cannot customise.
- Myth: S2I only works for languages Red Hat supports.
- Myth: using S2I means Dockerfiles are banned on OpenShift.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using the latest tag of a builder | A cluster upgrade moves you to a new major runtime | Pin a version tag such as nodejs:20-ubi9 |
| Removing the ImageChange trigger | Patched base images never reach your app | Keep the trigger and rebuild on base changes |
| App listens on port 3000 or localhost | Route returns 503 because nothing answers on 8080 | Listen on 0.0.0.0 and the PORT the builder expects |
| Committing secrets in .s2i/environment | Tokens end up in Git and in the image | Use build secrets or env values from a Secret |
| Doing heavy setup in the app's start command | Every pod restart is slow | Do installs and compiles in assemble, at build time |

---

## 9. Yuvan's Rollout, Step by Step

Yuvan did not migrate all 14 services in one go. This is the order that worked:

1. **Create the builders project** with scheduled image stream tags for `nodejs:20-ubi9` and `python:3.11-ubi9`.
2. **Pick a pilot:** the courses API, a plain Express app with no native modules.
3. **Write the BuildConfig** with the Source strategy, a pinned builder tag and the ImageChange trigger.
4. **Fix the port:** the app listened on 3000, so it now reads `process.env.PORT` and defaults to 8080.
5. **Compare images:** the scanner showed 0 critical findings on the S2I image against 23 on the old one.
6. **Move the rest** two services a week, keeping the Docker strategy for one service that needed native image libraries.

Three months later a critical OpenSSL fix landed in the UBI 9 images. Red Hat published new builder images, the scheduled import moved the tags, and 13 services rebuilt and rolled out in 25 minutes. No developer opened a pull request. The audit report that had taken four days now took one scanner run.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Source-to-Image? | Build strategy that combines source with a builder image to make a runnable image, no Dockerfile |
| What is a builder image? | Language runtime plus assemble and run scripts, usually UBI based |
| How does an S2I image get security patches? | Builder tag updates, ImageChange trigger rebuilds, Deployment rolls out |
| What does the tilde mean in oc new-app? | builder~repo, the left side is the builder image, the right side is the source |
| When would you not use S2I? | Native dependencies, custom system packages, tuned multi stage builds |

#### A weak answer and a strong one

> S2I is an OpenShift feature that builds Docker images from code automatically.

> S2I is the Source build strategy. A builder image such as nodejs:20-ubi9 holds the runtime and an assemble script; the build pod injects my code, runs assemble and commits an image that starts with the run script. The big win is patching: with an ImageChange trigger, when the platform team updates the builder tag every service rebuilds on its own. On my last team that turned a four day CVE clean up into a 25 minute automatic rebuild.

The strong answer names the moving parts, explains the trigger and gives a real outcome. Interviewers often follow up with when S2I is the wrong choice, so have one example ready.

---

## 11. Try This Today

This takes about 20 minutes on the free Developer Sandbox for Red Hat OpenShift or on OpenShift Local on your laptop.

- **List builders:** `oc get is -n openshift nodejs` and note an exact version tag.
- **Build:** `oc new-app nodejs:20-ubi9~https://github.com/sclorg/nodejs-ex.git --name=hello` (use the tag you found).
- **Watch:** `oc logs -f bc/hello` and find the lines where assemble runs and the image is pushed.
- **Expose:** `oc expose service/hello`, then open the URL from `oc get route hello`.
- **Inspect:** `oc get bc hello -o yaml` and find the strategy, the builder image and the triggers.
- **Rebuild:** `oc start-build hello --follow` and compare how long the second build takes.

---

## 12. Key Takeaways

- Source-to-Image builds a runnable image from source code and a language builder image, without a Dockerfile.
- In a BuildConfig it is `type: Source` with a `sourceStrategy.from` that names the builder image.
- The builder's assemble script installs and builds the app; its run script becomes the image's start command.
- Pin builder tags like `nodejs:20-ubi9` and keep the ImageChange trigger so base image patches flow in automatically.
- The output is a standard OCI image that runs anywhere containers run.
- Next up is **S2I**, which opens up the builder image and shows the assemble, run and save-artifacts scripts, the s2i command line tool and how to customise a build from your own repository.
