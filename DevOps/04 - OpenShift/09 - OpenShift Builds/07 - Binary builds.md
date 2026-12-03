# Binary builds

*OpenShift › OpenShift Builds*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-binary-builds

Zara was a DevOps engineer at a general insurance company in Chennai. The claims API, a Spring Boot service, went through GitLab CI first: Maven pulled libraries from the company Nexus, ran about 1,400 tests and produced a jar in 14 minutes. Then OpenShift started an S2I build from the same Git commit and ran Maven all over again inside the cluster, which took another 12 minutes.

The double work was annoying, but the real trouble came on a Thursday release. The cluster's builder pods could not reach one Nexus repository, so the S2I build fell back to a different version of a PDF library from Maven Central. The jar that went live was not the jar that passed 1,400 tests, and claim letters for about 600 customers came out with broken formatting. The release manager asked Zara one sharp question: why are we building the same thing twice?

![Map of this topic. A black header node reads Binary builds and points to six parts. What it is, you upload the input. Four upload flags, dir, file, archive and repo. How it flows, from a laptop or CI to the builder. Binary builds in CI, Zara's GitLab job. Creating one, with oc new-build --binary. Interview questions, what they really ask.](../images/openshift-binary-builds/1796026457125-588135282.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Binary Build Is

> 💡 **In one line**
> 
> A binary build is an OpenShift build whose input is not pulled from Git but uploaded by you, as a directory, a single file or an archive, using oc start-build, so the cluster turns exactly the files you sent into an image.

In a normal build the BuildConfig says `source.type: Git`, and the builder pod clones the repository. In a binary build it says `source.type: Binary`. There is no URL at all. When you run `oc start-build` with one of the upload flags, oc packs your files, streams them to the API server, and the builder pod reads them from standard input.

The build strategy stays the same. A binary build can use the **Docker** strategy, where your uploaded folder includes a Dockerfile, or the **Source** strategy, where an S2I builder such as the Java image takes the uploaded jar and places it in the right folder.

> A Git build says: fetch the code and build it. A binary build says: here is what I already built, wrap it in an image.

---

## 2. How a Binary Build Flows

![Flow of a binary build in two rows. First row: a CI job or laptop where the jar is already built and tested, then oc start-build with --from-dir uploads a tar, highlighted in yellow. Second row: the builder pod receives the source from standard input, then the image is pushed and the ImageStreamTag is updated, shown in black.](../images/openshift-binary-builds/1796026461962-185999202.png)

*The upload replaces the Git clone. Everything after it is a normal build.*

- **The upload:** oc turns your folder or file into a tar stream and sends it to the build's instantiate endpoint on the API server.
- **The builder pod:** starts as usual, but instead of cloning Git it unpacks the stream it receives.
- **The build:** runs the chosen strategy on those files and pushes to the output image.
- **No upload, no build:** because the files only exist on the machine that ran the command, triggers that fire on their own cannot start a binary build.

That last point matters. Red Hat's documentation states that binary builds cannot be triggered automatically, for example by an image change trigger, because the binary files cannot be provided. Whoever starts the build must also send the files.

---

## 3. Creating a Binary Build

Zara created the BuildConfig with one command. The output below is from an OpenShift 4.17 lab cluster; yours will show your own project.

```bash
oc new-project claims
oc new-build --name=claims-api --binary --strategy=docker
```

*Create a binary BuildConfig that uses the Docker strategy, plus an ImageStream for the output.*

```plaintext
    * A Docker build using binary input will be created
      * The resulting image will be pushed to image stream tag "claims-api:latest"
      * A binary build was created, use 'oc start-build --from-dir' to trigger a new build

--> Creating resources with label build=claims-api ...
    imagestream.image.openshift.io "claims-api" created
    buildconfig.build.openshift.io "claims-api" created
--> Success
```

The same BuildConfig written as YAML, which is what Zara kept in Git:

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: claims-api
  namespace: claims
spec:
  runPolicy: Serial
  source:
    type: Binary
  strategy:
    type: Docker
    dockerStrategy:
      dockerfilePath: Dockerfile
  output:
    to:
      kind: ImageStreamTag
      name: claims-api:latest
```

*A binary BuildConfig. There is no Git URL, only source.type Binary. It passes kubeconform and yamllint.*

The Dockerfile only copies the tested jar onto a runtime image. No Maven runs inside the cluster any more.

```dockerfile
FROM registry.access.redhat.com/ubi9/openjdk-21-runtime:1.21
COPY target/claims-api.jar /deployments/app.jar
EXPOSE 8080
CMD ["java", "-jar", "/deployments/app.jar"]
```

*The Dockerfile in the uploaded folder. It passes hadolint.*

---

## 4. The Four Upload Flags

`oc start-build` has four ways to send input to a binary build.

| Flag | What it uploads | Good for |
|---|---|---|
| --from-dir=upload | A whole directory, packed as an archive | A Dockerfile plus a jar, or a static site folder |
| --from-file=target/claims-api.jar | One single file | An S2I builder that takes a jar or war |
| --from-archive=site.tar.gz | An existing archive, unpacked in the builder | Artifacts your CI already packed |
| --from-repo=. --commit=3f9c2ab | The contents of a local Git repository at a commit | Testing local commits before you push them |

With the Source strategy and the Java S2I image, the single file form is common. The builder copies the uploaded jar into `/deployments` and the image already knows how to run it.

```bash
oc new-build registry.access.redhat.com/ubi9/openjdk-21:1.21 --binary --name=claims-api-s2i
oc start-build claims-api-s2i --from-file=target/claims-api.jar --follow
```

*A binary S2I build with the Java builder image, fed one jar.*

> **Note**
> 
> --from-dir sends everything in the folder, including large test reports or a whole node_modules folder if they are there. Copy only what the image needs into a small staging folder first, as Zara does below. A 600 MB upload is slow and is held in the builder pod's storage.

---

## 5. Running One and Reading the Output

```bash
mvn -B verify
mkdir -p upload/target
cp Dockerfile upload/
cp target/claims-api.jar upload/target/
oc start-build claims-api --from-dir=upload --follow --wait -n claims
```

*Build and test the jar, stage only what the image needs, then upload and wait. This script passes shellcheck.*

```plaintext
Uploading directory "upload" as binary input for the build ...
.
Uploading finished
build.build.openshift.io/claims-api-3 started
Receiving source from STDIN as archive ...
STEP 1/4: FROM registry.access.redhat.com/ubi9/openjdk-21-runtime:1.21
STEP 2/4: COPY target/claims-api.jar /deployments/app.jar
STEP 3/4: EXPOSE 8080
STEP 4/4: CMD ["java", "-jar", "/deployments/app.jar"]
COMMIT temp.builder.openshift.io/claims/claims-api-3:7d1c2a90
...
Successfully pushed image-registry.openshift-image-registry.svc:5000/claims/claims-api@sha256:5be0...
Push successful
```

Two lines tell you this was a binary build: *Uploading directory* on your side and *Receiving source from STDIN* on the builder side. The listings confirm it too.

```bash
oc get bc claims-api
oc get builds
```

```plaintext
NAME         TYPE     FROM     LATEST
claims-api   Docker   Binary   3

NAME           TYPE     FROM     STATUS      STARTED          DURATION
claims-api-1   Docker   Binary   Complete    2 days ago       51s
claims-api-2   Docker   Binary   Cancelled   2 days ago       4s
claims-api-3   Docker   Binary   Complete    2 minutes ago    48s
```

The `--wait` flag makes the command exit with a non zero code if the build fails, which is exactly what a CI job needs to mark itself red.

---

## 6. Zara's GitLab Job

Zara moved the image step into GitLab CI, right after the tests, so the same pipeline that tested the jar also shipped it.

```yaml
stages:
  - test
  - image

test:
  stage: test
  image: maven:3.9-eclipse-temurin-21
  script:
    - mvn -B verify
  artifacts:
    paths:
      - target/claims-api.jar

image:
  stage: image
  image: quay.io/openshift/origin-cli:4.17
  needs:
    - test
  script:
    - oc login --token="$OCP_TOKEN" --server="$OCP_SERVER"
    - mkdir -p upload/target
    - cp Dockerfile upload/
    - cp target/claims-api.jar upload/target/
    - oc start-build claims-api --from-dir=upload --follow --wait -n claims
```

*.gitlab-ci.yml. The jar moves between jobs as a GitLab artifact and is never rebuilt.*

- **artifacts.paths:** keeps the tested jar so the next job uses the very same file.
- **OCP_TOKEN:** is a masked CI variable holding the token of a service account that may only start builds in the claims project.
- **--follow --wait:** streams the build log into the GitLab job and fails the job if the build fails.

> 💡 **What changed for Zara**
> 
> The jar that passed 1,400 tests became the jar inside the image, byte for byte. The in cluster Maven run was gone, so each release got about 12 minutes faster, and the builder pods no longer needed any route to Nexus. The next three releases went out with no surprises in the claim letters.

---

## 7. When to Choose a Binary Build

![Decision diagram. A yellow question node asks where the artifact is made, inside or outside OpenShift. If outside, in CI, the answer is a binary build that uploads the tested jar, shown in black. If inside the cluster, the answer is a Git source build using S2I or Docker from the repository, shown in white.](../images/openshift-binary-builds/1796026462635-789235883.png)

*Build once. If CI already makes the artifact, upload it rather than building it again.*

|  | Git source build | Binary build |
|---|---|---|
| Input | Cloned from a Git URL | Uploaded by oc start-build |
| Automatic triggers | Webhooks, image change, config change | None, someone must upload |
| Rerun the same build later | Yes, the commit is recorded | Only if you upload the same files again |
| Network needs of the builder | Git, plus Maven or npm registries | Usually only the base image registry |
| Typical use | Teams building everything in the cluster | CI built artifacts, quick tests from a laptop |

One trade off deserves attention during audits. A Git build records the commit it built, so anyone can see exactly what went into an image. A binary build only records that something was uploaded. The uploaded files are not kept by OpenShift, so rerunning an old binary build means uploading the same files again. Zara solved this by keeping the jar as a GitLab artifact for 90 days and by naming the GitLab pipeline ID in the release notes, so an auditor could walk from the running image back to the tests that approved it.

If a binary build hangs, for example because an upload stalled on a slow VPN, `oc cancel-build claims-api-4` stops it and frees the builder pod, and the next upload starts a fresh build.

---

## 8. Common Myths

**✅ Pros**

- Reality: binary only describes the input; the build still uses the Docker or Source strategy.
- Reality: webhooks and image change triggers cannot start it, because nobody is there to upload.
- Reality: it is a solid CI pattern when the tested artifact must be the shipped artifact.
- Reality: the source is not stored in Git by OpenShift, so keep your CI logs and artifacts for audits.

**❌ Cons**

- Myth: a binary build is a separate fourth build strategy.
- Myth: a binary build reacts to Git pushes like any other build.
- Myth: binary builds are only a shortcut for quick laptop experiments.
- Myth: OpenShift keeps a copy of every upload so you can always rebuild it later.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running --from-dir=. at the repo root | Huge uploads with target, .git and test reports | Stage only the needed files in a small folder |
| Expecting a webhook to start the build | Nothing happens after a push | Start it from CI with oc start-build |
| Leaving out --wait in CI | The job stays green when the build fails | Use --follow --wait so failures fail the job |
| Forgetting the Dockerfile in the upload | The Docker strategy build fails straight away | Copy the Dockerfile into the staging folder |
| Using a personal token in CI | Builds stop when that person leaves | Use a service account token limited to one project |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a binary build? | Source type Binary, input uploaded with oc start-build, normal strategy after that |
| Which flags upload input? | --from-dir, --from-file, --from-archive and --from-repo with --commit |
| Can a webhook start a binary build? | No, the files must be uploaded by whoever starts it |
| Why use one in CI? | Ship the exact tested artifact and skip a second compile in the cluster |
| How do you make CI fail on a bad build? | oc start-build with --wait, which exits non zero on failure |

#### A weak answer and a strong one

> Binary builds are for building binaries like jar files on OpenShift.

> A binary build has source type Binary, so it has no Git URL. I upload input with oc start-build using --from-dir, --from-file or --from-archive, and the normal Docker or S2I strategy turns it into an image. Webhooks cannot start it. In GitLab CI I tested a jar once, uploaded that same jar with --follow --wait, and saved about 12 minutes per release.

---

## 11. Try This Today

You can do all of this for free on the Developer Sandbox for Red Hat OpenShift.

1. Log in with `oc login` using the token from the Sandbox web console.
2. Make a folder with an `index.html` and a two line Dockerfile based on `registry.access.redhat.com/ubi9/httpd-24` that copies the file into `/var/www/html/`.
3. Run `oc new-build --name=site --binary --strategy=docker`.
4. Run `oc start-build site --from-dir=. --follow` and find the *Receiving source from STDIN* line.
5. Run `oc new-app site` and `oc expose service/site`, open the route, change the HTML and upload again.

---

## 12. Key Takeaways

- A binary build has source type Binary; you upload its input with oc start-build.
- Use --from-dir, --from-file, --from-archive or --from-repo with --commit to send input.
- The strategy is still Docker or Source; only the input changes.
- Triggers cannot start a binary build, so CI or a person starts it, ideally with --follow --wait.
- Binary builds let you ship the exact artifact your CI tested, with no second compile.
- Next up is **Build triggers**, which covers webhooks, image change and config change triggers that start Git based builds on their own.
