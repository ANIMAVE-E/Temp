# Build strategies

*OpenShift › OpenShift Builds*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-build-strategies

Nitya led the DevOps team at an edtech company in Noida that served live classes to about 2 lakh students. The platform had 30 services on OpenShift: 18 Spring Boot APIs, 7 Node.js apps, 3 Python workers, a Go video worker and one old report generator. Every single one was built with its own Dockerfile, because that was what the first engineer knew.

Then a critical OpenSSL CVE landed on a Friday. The security team wanted every image patched by Monday. Nitya's team had to open 30 Dockerfiles, find 11 different base images, bump each one, fix the 6 builds that broke, and redeploy. It took three people almost three days, and the images averaged 900 MB because many Dockerfiles copied the whole Maven cache. The real problem was not the CVE. It was that every service used the same build strategy, whether it needed it or not.

![Map of this topic. A black header node, Build strategies, points to six parts. Source strategy, code plus builder image. Docker strategy, your own Dockerfile. Custom and pipeline, rare and special cases. Choosing one, a simple decision path. Nitya's 30 services, from 3 days to 1 hour. Interview questions, what they really ask.](../images/openshift-build-strategies/1796026184952-63517206.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Build Strategy Is

> 💡 **In one line**
> 
> A build strategy is the method a BuildConfig uses to turn your source into a container image: Source to Image with a builder image, a Dockerfile run by Buildah, or a custom builder image you supply.

Every BuildConfig has a `spec.strategy` section with a `type` field. That one field decides who owns the image recipe. With the **Source** strategy, the builder image owns it and you only bring code. With the **Docker** strategy, you own a Dockerfile. With the **Custom** strategy, you own an entire builder image that does whatever you want.

Everything else in the BuildConfig, such as the Git source, triggers, output image stream and resources, works the same way whichever strategy you pick. So switching strategy is a small YAML change, but it changes who has to maintain what for years.

> Pick the strategy by asking one question: who should own the recipe for this image?

---

## 2. The Strategies at a Glance

| Strategy | You provide | The image recipe comes from | Best for |
|---|---|---|---|
| Source (S2I) | Application code | The builder image's assemble and run scripts | Java, Node.js, Python, .NET, PHP, Ruby, Go apps |
| Docker | Code plus a Dockerfile | Your Dockerfile, run by Buildah | Special OS packages, multi stage builds, unusual runtimes |
| Custom | A whole builder image | Your builder image's own logic | Rare tooling that the other two cannot handle |
| JenkinsPipeline | A Jenkinsfile | A Jenkins server | Deprecated since OpenShift 4.3; use OpenShift Pipelines |

You can see which strategy each BuildConfig uses with one command. The output below is from an OpenShift 4.16 cluster; your names will differ.

```bash
oc get bc -n edu-prod
```

*The TYPE column shows the strategy of each BuildConfig.*

```plaintext
NAME            TYPE     FROM       LATEST
courses-api     Source   Git@main   14
live-class-ui   Source   Git@main   22
video-worker    Docker   Git@main   6
report-gen      Custom   Git@main   3
```

---

## 3. The Source Strategy

Source to Image, or S2I, combines your code with a **builder image** that already knows how to build that language. The Red Hat Java builder runs Maven or Gradle, the Node.js builder runs `npm install`, and so on. The builder's `assemble` script builds the app and its `run` script becomes the start command. You never write a Dockerfile.

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: courses-api
  namespace: edu-prod
spec:
  source:
    type: Git
    git:
      uri: https://github.com/learnly-edu/courses-api.git
      ref: main
  strategy:
    type: Source
    sourceStrategy:
      from:
        kind: ImageStreamTag
        namespace: openshift
        name: java:openjdk-17-ubi8
      incremental: true
      env:
        - name: MAVEN_ARGS_APPEND
          value: -DskipTests
  output:
    to:
      kind: ImageStreamTag
      name: courses-api:latest
  triggers:
    - type: ConfigChange
    - type: ImageChange
      imageChange: {}
```

*A Source build. The ImageChange trigger rebuilds this app whenever the java builder image stream is updated.*

- **sourceStrategy.from:** the builder image, usually an ImageStreamTag in the `openshift` namespace.
- **incremental:** reuses artifacts such as the Maven repository from the previous image, so builds get faster.
- **env:** passes settings to the builder. Each builder image documents the variables it reads.
- **ImageChange trigger:** is the big win: when Red Hat ships a patched builder and the image stream updates, every app built on it rebuilds by itself.

That last point is what Nitya needed during the CVE weekend. With S2I, patching the base means updating one image stream, not 30 files. The next lesson, *S2I architecture*, opens up how assemble and run work inside.

---

## 4. The Docker Strategy

The Docker strategy runs a Dockerfile from your repository. On OpenShift 4 there is no Docker daemon involved; the build pod runs the Dockerfile with **Buildah**. Use it when you need control that a builder image cannot give you.

```dockerfile
ARG GO_VERSION=1.22
FROM registry.access.redhat.com/ubi9/go-toolset:${GO_VERSION} AS build
WORKDIR /opt/app-root/src
COPY --chown=1001:0 go.mod go.sum ./
RUN go mod download
COPY --chown=1001:0 . .
RUN CGO_ENABLED=0 go build -o /tmp/video-worker ./cmd/worker

FROM registry.access.redhat.com/ubi9/ubi-minimal:9.4
COPY --from=build /tmp/video-worker /usr/local/bin/video-worker
USER 1001
ENTRYPOINT ["/usr/local/bin/video-worker"]
```

*deploy/Dockerfile for the Go video worker: a multi stage build that ships a small UBI minimal image running as a non root user.*

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: video-worker
  namespace: edu-prod
spec:
  source:
    type: Git
    git:
      uri: https://github.com/learnly-edu/video-worker.git
      ref: main
  strategy:
    type: Docker
    dockerStrategy:
      dockerfilePath: deploy/Dockerfile
      buildArgs:
        - name: GO_VERSION
          value: "1.22"
      noCache: false
  output:
    to:
      kind: ImageStreamTag
      name: video-worker:latest
```

*A Docker build. buildArgs fill ARG lines in the Dockerfile; dockerfilePath points at a file outside the repository root.*

- **dockerfilePath:** the path to the Dockerfile, relative to the source context.
- **buildArgs:** values for `ARG` instructions, the same as `--build-arg` on a laptop.
- **from:** optional. When set, it replaces the base image in the Dockerfile's final `FROM`, which lets a platform team control base images centrally.
- **noCache:** set to true to ignore cached layers when you suspect a stale layer.

> **Note**
> 
> With the Docker strategy, you own patching. When a base image has a CVE, someone must bump the FROM line, unless you use the `from` override with an image stream and an ImageChange trigger.

---

## 5. Custom and Pipeline Strategies

#### Custom strategy

The Custom strategy runs a builder image you provide. That image receives the build details as environment variables and must produce and push the result itself. It is powerful and rarely needed. Nitya's old report generator used a licensed PDF toolchain that only worked inside a vendor image, so it was the one real case.

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: report-gen
  namespace: edu-prod
spec:
  source:
    type: Git
    git:
      uri: https://github.com/learnly-edu/report-gen.git
  strategy:
    type: Custom
    customStrategy:
      from:
        kind: DockerImage
        name: quay.io/learnly-edu/report-builder:2.3
      forcePull: true
      env:
        - name: REPORT_PROFILE
          value: release
  output:
    to:
      kind: ImageStreamTag
      name: report-gen:latest
```

*A Custom build. The builder image does all the work, so it needs careful review.*

Because a custom builder can run anything with the build pod's privileges, normal users cannot create Custom builds by default. A cluster admin grants it on purpose:

```bash
oc adm policy add-role-to-user system:build-strategy-custom nitya -n edu-prod
```

*Grants the custom build strategy role to one user in one project. The source and docker strategy roles are granted to authenticated users by default.*

#### Pipeline builds

The `JenkinsPipeline` strategy ran a Jenkinsfile on a Jenkins server. It has been deprecated since OpenShift 4.3. For multi step work such as test, scan, build and deploy, Red Hat recommends **OpenShift Pipelines**, based on Tekton, which can call a BuildConfig or run Buildah and S2I tasks directly. There is also **Builds for Red Hat OpenShift**, based on Shipwright, with its own strategies such as buildah and source to image.

---

## 6. Choosing the Right Strategy

The decision is short once you ask the right questions in order.

![Decision flow. A yellow question: standard runtime such as Java, Node, Python or .NET? If yes, use the Source strategy, no Dockerfile to maintain, shown in black. If no, a second yellow question: have a Dockerfile with special OS packages? If yes, use the Docker strategy, where Buildah runs your file. If no and the tooling is odd, use the Custom strategy with an admin approved builder, in grey. From both Source and Docker, an arrow leads to: many steps? Wrap them in OpenShift Pipelines.](../images/openshift-build-strategies/1796026185589-769004854.png)

*Start with Source, fall back to Docker, and treat Custom as the exception.*

![Two rows comparing how each strategy makes an image. First row: Source strategy with Git code goes to the builder image, which runs assemble, highlighted yellow, and ends in an app image that the run script starts. Second row: Docker strategy with code and a Dockerfile goes to Buildah, which runs each step, highlighted yellow, and ends in an app image built from your recipe.](../images/openshift-build-strategies/1796026186404-52689176.png)

*Same input and output. The difference is who owns the middle step.*

| Question | Source | Docker | Custom |
|---|---|---|---|
| Who patches the base image? | Builder image owner, then ImageChange rebuilds | You, in every Dockerfile | You, inside your builder |
| Dockerfile needed? | No | Yes | No, a builder image instead |
| Control over OS packages | Limited to what the builder allows | Full | Full |
| Default permission for users | Yes | Yes | No, admin must grant it |
| Typical share in a large team | Most services | A handful | Almost none |

---

## 7. Nitya's 30 Services, Replayed Properly

After the CVE weekend, Nitya spent two sprints regrouping the services by strategy.

1. **Sort the services:** 28 used plain Java, Node.js or Python with no special OS packages. The Go worker needed a static binary and the report generator needed vendor tooling.
2. **Move the 28 to Source:** each BuildConfig changed from `dockerStrategy` to `sourceStrategy` with the right builder image stream, and the Dockerfiles were deleted.
3. **Keep Docker where it earns its place:** the Go worker kept a multi stage Dockerfile and dropped from 900 MB to 38 MB.
4. **Keep Custom for one service:** the report generator got the custom strategy role in its own project only.
5. **Add ImageChange triggers:** every Source build watches its builder image stream.
6. **Test the next CVE:** when a patched Java builder arrived, the image stream import triggered 18 rebuilds with no manual work.

```bash
oc new-app https://github.com/learnly-edu/notify-svc.git --strategy=source --name=notify-svc -n edu-prod
oc new-build https://github.com/learnly-edu/video-worker.git --strategy=docker --name=video-worker-test -n edu-dev
```

*`--strategy` forces the choice. Without it, oc new-app picks Docker when it finds a Dockerfile in the repository, which is how Nitya's team ended up with 30 Docker builds.*

> 💡 **What really changed**
> 
> The next OpenSSL patch took about one hour, mostly spent watching rebuilds. The tools were the same. What changed was matching each service to the strategy that puts patching work in the right hands: builder image owners for standard apps, the team for the two special ones.

---

## 8. Common Myths

**✅ Pros**

- Reality: OpenShift 4 runs Docker strategy builds with Buildah; no Docker daemon is needed.
- Reality: S2I images are production grade and come from maintained Red Hat builder images.
- Reality: the strategy is one field in the BuildConfig; triggers and outputs stay the same.
- Reality: Custom builds are a last resort, locked behind an admin granted role.

**❌ Cons**

- Myth: the Docker strategy means Docker must be installed on the nodes.
- Myth: S2I is only for quick demos, real apps need a Dockerfile.
- Myth: changing strategy means rewriting the whole build setup.
- Myth: Custom builds are the most flexible, so use them for everything.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Docker strategy for every standard app | Many Dockerfiles to patch on each CVE | Use Source for Java, Node.js and Python apps |
| Letting oc new-app guess | A stray Dockerfile silently picks Docker | Pass --strategy=source or --strategy=docker |
| No ImageChange trigger on Source builds | Patched builder images never reach your app | Add an ImageChange trigger |
| Using JenkinsPipeline for new work | It is deprecated and needs a Jenkins server | Use OpenShift Pipelines |
| Granting the custom role cluster wide | Anyone can run arbitrary builders | Grant it per project and per user |

---

## 10. Interview Questions on This Topic

This is a favourite OpenShift interview topic because the answer shows how you think about ownership, not just syntax.

| Question | What a strong answer includes |
|---|---|
| Which build strategies does OpenShift support? | Source, Docker, Custom, and the deprecated JenkinsPipeline |
| When would you choose Docker over Source? | Special OS packages, multi stage builds, runtimes without a builder image |
| How do Source builds help with CVEs? | Builder image stream update plus ImageChange trigger rebuilds every app |
| Why is Custom restricted? | The builder runs arbitrary code; needs system:build-strategy-custom |
| What replaces JenkinsPipeline? | OpenShift Pipelines on Tekton, optionally calling BuildConfigs |

#### A weak answer and a strong one

> OpenShift has S2I and Docker builds. I usually use Docker because I know Dockerfiles.

> A BuildConfig's strategy can be Source, Docker or Custom; JenkinsPipeline is deprecated in favour of OpenShift Pipelines. I default to Source for standard runtimes because the builder image owns the recipe, and with an ImageChange trigger a patched builder rebuilds every app. I use Docker when I need OS packages or a multi stage build, and Custom only with an admin granted role. On one platform that moved a CVE patch from three days to about an hour.

The strong answer explains why, not just what, and ends with a measurable result.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. It takes about 30 minutes.

- **Source build:** `oc new-app nodejs~https://github.com/sclorg/nodejs-ex.git --name=s2i-demo` and follow it with `oc logs -f bc/s2i-demo`.
- **Docker build:** fork the same repository, add a small Dockerfile based on `registry.access.redhat.com/ubi9/nodejs-20`, and run `oc new-build <your fork> --strategy=docker --name=docker-demo`.
- **Compare:** run `oc get bc` to see both TYPE values, then compare build times and image sizes with `oc get istag`.
- **Read the YAML:** `oc get bc/s2i-demo -o yaml` and `oc get bc/docker-demo -o yaml`, and spot the one block that differs.

---

## 12. Key Takeaways

- The strategy field decides who owns the image recipe: the builder image, your Dockerfile or your custom builder.
- Source is the default choice for standard runtimes and pairs with ImageChange triggers for easy patching.
- Docker strategy runs your Dockerfile with Buildah and suits special packages and multi stage builds.
- Custom is rare and needs the system:build-strategy-custom role; JenkinsPipeline is deprecated.
- Always pass --strategy to oc new-app so a stray Dockerfile does not choose for you.
- Next up is **S2I architecture**, which opens the builder image and shows how assemble, run and the build process fit together.
