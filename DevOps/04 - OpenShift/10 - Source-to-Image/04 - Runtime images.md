# Runtime images

*OpenShift › Source-to-Image*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-runtime-images

Meher was a platform engineer at a health insurance company in Hyderabad. The claims team ran a Spring Boot service called `claims-api` on OpenShift, built with Source-to-Image from the Red Hat `ubi9/openjdk-21` builder image. It worked, and nobody had looked at the output image in a year. Then two things landed in the same week.

First, an auto scaling event during a hospital network outage added four worker nodes, and the new `claims-api` pods sat in *ContainerCreating* for about 95 seconds each while they pulled a 1.06 GB image. Customers waiting on claim status saw timeouts. Second, the security team ran their scanner and sent Meher a report with 184 findings, most of them in Maven plugins, compiler packages and a 420 MB local Maven repository that had no reason to be in production. The service itself was a 22 MB jar. Meher's job was to ship only that jar and the Java runtime it needed.

![Map of this topic. A black header node reads Runtime images and points to six parts. Builder vs runtime: build tools stay behind. Chained builds: two BuildConfigs in a row. Wiring the YAML: source.images and triggers. Multi stage Dockerfile: the same idea in one file. Picking the image: JVM, Node, nginx, micro. Interview questions: what they really ask.](../images/openshift-runtime-images/1796025777313-69645092.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Runtime Image Actually Is

> 💡 **In one line**
> 
> A runtime image is a small base image that contains only what an application needs to run, such as a JRE, a Node.js runtime or a web server, and the final application image is built by copying the finished artifact from a builder image into it.

A normal S2I build has one image doing two jobs. The builder image compiles the code and then becomes the base of the image you deploy. That is convenient, but everything used during the build ships to production with the app: compilers, Maven or npm, caches, source code and test files.

A runtime image splits those jobs. The builder image still does the heavy work. Then only the output, a jar, a `dist` folder or a Go binary, is copied into a lean runtime base. The deployed image is smaller, pulls faster and has far fewer packages for a scanner to complain about.

---

## 2. Builder Image vs Runtime Image

Red Hat publishes matching pairs for most stacks in the Red Hat Ecosystem Catalog. The sizes below are rough uncompressed figures to show the scale; check the catalog for the current numbers.

|  | Builder image | Runtime image |
|---|---|---|
| Example (Java) | ubi9/openjdk-21 | ubi9/openjdk-21-runtime |
| Example (Node.js) | ubi9/nodejs-22 | ubi9/nodejs-22-minimal |
| Contains | JDK, Maven or npm, S2I scripts, build tools | JRE or runtime only, start script |
| Rough size | Often 500 MB or more | Often well under half of that |
| Who uses it | The build pod, for a few minutes | Every app pod, all day |
| Security surface | Large, many packages | Small, fewer packages to patch |

The key point is who uses each image. A builder image runs for a few minutes inside a build pod. The runtime image is pulled by every node that runs your app and lives in production for weeks, so that is the one worth keeping small.

---

## 3. How Chained Builds Work in OpenShift

OpenShift BuildConfigs do not have a single switch that says "use this runtime image". The supported pattern is a **chained build**: two BuildConfigs, where the second one copies files out of the first one's output image.

![Chained build flow in two rows. Top row: the Git repo with the claims-api code goes into an S2I build using the openjdk-21 builder, which produces an artifact image holding the jar, Maven and the cache. An arrow labelled jar only leads to the bottom row: a Docker build on the runtime base, which produces the final image with a JRE plus one jar, which the Deployment's pods pull.](../images/openshift-runtime-images/1796025778169-13073715.png)

*The first build makes the jar. The second build copies just the jar into a small runtime base.*

- **Build one:** a normal S2I build. Its output image is only an intermediate holder for the artifact and is never deployed.
- **Build two:** a Docker strategy build with an inline Dockerfile. Its `source.images` field pulls named paths out of the first image into the build context.
- **The link:** an ImageChange trigger on build two, so every new artifact image starts the runtime build automatically.

You can do the same thing with a multi stage Dockerfile, which section 5 shows. Chained builds are handy when your teams already rely on S2I builder images and do not want to maintain Dockerfiles for the build step.

---

## 4. Writing the Chained BuildConfigs

First Meher imported the builder and runtime images into the project as image streams and created the two output image streams. A BuildConfig fails with an invalid output reference if its output image stream does not exist.

```bash
oc project claims
oc import-image openjdk-21:1.21 --from=registry.access.redhat.com/ubi9/openjdk-21:1.21 --confirm
oc import-image openjdk-21-runtime:1.21 --from=registry.access.redhat.com/ubi9/openjdk-21-runtime:1.21 --confirm
oc create imagestream claims-artifact
oc create imagestream claims-api
```

*Import the pinned builder and runtime tags, then create the two output image streams.*

Then the two BuildConfigs went into one file. The Maven `pom.xml` sets `<finalName>claims-api</finalName>`, so the jar name never changes between versions.

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: claims-artifact
spec:
  source:
    git:
      uri: https://git.example.in/claims/claims-api.git
      ref: main
  strategy:
    sourceStrategy:
      from:
        kind: ImageStreamTag
        name: openjdk-21:1.21
  output:
    to:
      kind: ImageStreamTag
      name: claims-artifact:latest
  triggers:
    - type: ConfigChange
---
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: claims-runtime
spec:
  source:
    dockerfile: |
      FROM openjdk-21-runtime:1.21
      COPY claims-api.jar /deployments/claims-api.jar
      EXPOSE 8080
    images:
      - from:
          kind: ImageStreamTag
          name: claims-artifact:latest
        paths:
          - sourcePath: /deployments/claims-api.jar
            destinationDir: "."
  strategy:
    dockerStrategy:
      from:
        kind: ImageStreamTag
        name: openjdk-21-runtime:1.21
  output:
    to:
      kind: ImageStreamTag
      name: claims-api:latest
  triggers:
    - type: ImageChange
      imageChange:
        from:
          kind: ImageStreamTag
          name: claims-artifact:latest
    - type: ImageChange
      imageChange: {}
```

*chained-builds.yaml: an S2I build that makes the jar and a Docker build that copies it into the runtime image.*

- **sourceStrategy.from:** the builder image. The openjdk S2I scripts run Maven and place the built jar in `/deployments`.
- **source.images:** copies `/deployments/claims-api.jar` out of the artifact image into the build context, so the Dockerfile can `COPY` it.
- **dockerStrategy.from:** replaces the `FROM` line of the inline Dockerfile with the imported runtime image stream tag.
- **Two ImageChange triggers:** the first rebuilds when a new artifact image appears; the empty one rebuilds when the runtime base image itself is updated, which is how security patches reach your app.

```bash
oc apply -f chained-builds.yaml
oc start-build claims-artifact --follow
oc get builds
```

*Apply, run the first build and watch the second one start on its own.*

On an OpenShift 4.16 cluster the build list looks like this a few minutes later; your names and timings will differ.

```plaintext
NAME                TYPE     FROM          STATUS     STARTED         DURATION
claims-artifact-1   Source   Git@9f2c1e7   Complete   6 minutes ago   3m41s
claims-runtime-1    Docker   Dockerfile    Complete   2 minutes ago   48s
```

---

## 5. The Same Idea as One Multi Stage Dockerfile

Outside OpenShift builds, or for local testing, the same split is a two stage Dockerfile. The first stage uses the builder image, the second starts fresh from the runtime image and takes only the jar.

```dockerfile
FROM registry.access.redhat.com/ubi9/openjdk-21:1.21 AS build
WORKDIR /home/default
COPY --chown=185:0 pom.xml .
COPY --chown=185:0 src ./src
RUN mvn -B -q package -DskipTests

FROM registry.access.redhat.com/ubi9/openjdk-21-runtime:1.21
COPY --from=build /home/default/target/claims-api.jar /deployments/claims-api.jar
EXPOSE 8080
```

*The build stage runs Maven as the image's default user 185; the final stage holds only the runtime and the jar.*

```bash
podman build -t claims-api:runtime .
podman images | grep claims-api
```

On Meher's laptop, comparing the old S2I image with the new one gave numbers like these. Podman shows uncompressed sizes, so registry sizes will be smaller.

```plaintext
localhost/claims-api  runtime  3f9c1d2a7b10  2 minutes ago  412 MB
localhost/claims-api  s2i      a81e44c0d9f2  9 minutes ago  1.06 GB
```

> **Note**
> 
> The standalone `s2i` command line tool also has `--runtime-image` and `--runtime-artifact` flags for this pattern, but the runtime image then needs its own S2I scripts. Inside OpenShift, chained builds or a multi stage Dockerfile are the patterns teams actually run.

---

## 6. Picking the Right Runtime Image

Choose the runtime image by asking what the app needs while it runs, not while it builds.

![Decision diagram. A black header asks what the app needs to run, not to build. A yellow question asks whether it is one static binary. If yes, use ubi9/ubi-micro, which has no shell and no package manager. If no, a second yellow question asks whether it is only static files. If yes, use ubi9/nginx-124 to serve the built bundle. If no, use a language runtime image such as openjdk-21-runtime or nodejs-22-minimal.](../images/openshift-runtime-images/1796025778875-158896711.png)

*Start from what runs in production and pick the smallest base that covers it.*

| App type | Build with | Run on | What gets copied |
|---|---|---|---|
| Spring Boot or Quarkus jar | ubi9/openjdk-21 | ubi9/openjdk-21-runtime | The jar into /deployments |
| Node.js API | ubi9/nodejs-22 | ubi9/nodejs-22-minimal | App code plus production node_modules |
| React or Angular frontend | ubi9/nodejs-22 | ubi9/nginx-124 | The built dist or build folder |
| Go service | ubi9/go-toolset | ubi9/ubi-micro or ubi9/ubi-minimal | One static binary |

Minimal and micro images often have no `bash`, no `curl` and sometimes no package manager. That is the point, but it changes how you debug. Use `oc debug` or an ephemeral debug container instead of expecting tools inside the pod.

---

## 7. Meher's Image, Rebuilt Properly

Here is the order Meher followed over two days, with the claims team's sign off before switching production.

1. **Measure first:** recorded the old image size, the pull time on a fresh node and the scanner finding count.
2. **Fix the jar name:** set `finalName` in the `pom.xml` so the copy path is stable.
3. **Import pinned tags:** builder and runtime image streams at `1.21`, not `latest`.
4. **Add the chained BuildConfigs:** applied the YAML from section 4 and ran one full build.
5. **Test the image:** deployed `claims-api:latest` to the staging project and ran the smoke tests.
6. **Switch the Deployment:** pointed the production Deployment's image trigger at the new image stream tag.

The final image was 412 MB instead of 1.06 GB. Pull time on a new node dropped from about 95 seconds to about 30, and the scanner report went from 184 findings to 23, all in the JRE and base OS packages that Red Hat patches. The next outage drill added three nodes and the pods were serving within a minute.

> 💡 **What changed**
> 
> The code, the builder image and the cluster stayed exactly the same. Meher only stopped shipping the build kitchen along with the meal, and every node, scan and rollout got faster because of it.

---

## 8. Common Myths

**✅ Pros**

- Reality: build tools in production add size and attack surface without helping the app run.
- Reality: the builder still does all the work; only the copy step is new.
- Reality: an ImageChange trigger on the runtime base rebuilds the app when Red Hat ships a patched base.
- Reality: debugging moves to oc debug and ephemeral containers, which is safer anyway.

**❌ Cons**

- Myth: a working S2I image is good enough, size does not matter.
- Myth: runtime images mean giving up S2I and writing everything by hand.
- Myth: a smaller base image means you stop getting security patches.
- Myth: you cannot debug a pod that has no shell.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying a versioned jar name | The copy fails after the next version bump | Set finalName or copy a fixed path |
| Deploying the artifact image by mistake | Production still runs the 1 GB builder image | Point the Deployment at the runtime build's output |
| Forgetting the empty ImageChange trigger | Base image patches never reach the app | Trigger the runtime build on its base image too |
| Using the latest tag for the base | A silent major update breaks the app | Import and pin a specific tag |
| Copying the whole node_modules from a dev build | Dev dependencies ship to production | Install with production only flags before copying |

---

## 10. Interview Questions on This Topic

OpenShift and container interviews ask this as a size and security question more than an S2I question.

| Question | What a strong answer includes |
|---|---|
| What is a runtime image? | A lean base with only what runs, artifact copied in from a builder |
| How do you do it with S2I in OpenShift? | Chained builds: S2I build, then Docker build with source.images |
| Why bother? | Smaller pulls, faster scaling, fewer CVEs, no build tools in production |
| How do base image patches reach the app? | ImageChange trigger on the runtime base image stream |
| How do you debug a minimal image? | oc debug, ephemeral containers, logs and metrics, not tools in the image |

#### A weak answer and a strong one

> A runtime image is the image that runs the app. We use S2I so OpenShift handles it.

> S2I normally ships the builder with the app, so our Java image had Maven and a 420 MB cache inside it. I split it into a chained build: S2I makes the jar, then a Docker build with source.images copies only the jar into ubi9/openjdk-21-runtime. The image went from 1.06 GB to 412 MB, pulls got about three times faster and scanner findings dropped from 184 to 23. An ImageChange trigger on the runtime base keeps it patched.

The strong answer names the mechanism, gives measured results and covers patching, which is the follow up most interviewers ask next.

---

## 11. Try This Today

You can try the whole idea free in under an hour.

- **Locally:** create a small Spring Boot or Node.js app, write the two stage Dockerfile from section 5 and build it with Podman or Docker.
- **Compare:** build a single stage version from the builder image and compare both with `podman images`.
- **On OpenShift:** use the free Developer Sandbox for Red Hat OpenShift, apply the two BuildConfigs and watch the second build start by itself.
- **Check the trigger:** run `oc describe bc/claims-runtime` and confirm both ImageChange triggers are listed.

---

## 12. Key Takeaways

- A runtime image holds only what the app needs to run; the builder image stays behind in the build.
- In OpenShift the standard pattern is a chained build: S2I makes the artifact, a Docker build copies it with source.images.
- A multi stage Dockerfile gives the same result in a single file.
- Pin base image tags and add an ImageChange trigger on the runtime base so patches flow in.
- Smaller images mean faster scaling, faster rollouts and fewer scanner findings.
- Next up is **Custom S2I images**, which shows how to build your own builder image when the Red Hat ones do not fit your stack.
