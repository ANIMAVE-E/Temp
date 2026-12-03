# Build Artifacts

*CI/CD › CI Pipeline*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-build-artifacts

Pihu was the only DevOps engineer at a logistics company in Gurugram. The shipment tracking API, a Spring Boot service, powered the app that 3,800 delivery drivers used all day. The pipeline looked sensible on paper: when someone wanted to deploy to an environment, a job checked out main and ran `mvn package` for that environment.

On a Tuesday the team deployed to staging, and QA spent two days testing it. On Thursday at 6 PM, the evening peak, they deployed the same commit to production. The production job ran `mvn package` again, and in those two days an internal library, `common-auth:2.1.0-SNAPSHOT`, had been republished with a change to token checks. Every driver was logged out. About 1,900 deliveries were delayed. The rollback rebuilt the previous commit, which pulled the same new snapshot and failed in the same way. The outage lasted 70 minutes.

Staging and production had run the same commit but not the same file. QA had approved one JAR and production got another. The fix Pihu put in place is the core idea of this lesson: build the artifact once, give it a name and a checksum, and deploy those exact bytes everywhere.

![Map of this topic. A black header node reads Build Artifacts and points to six parts. What an artifact is, the deployable output of CI. Docker images, with tags, digests and labels. Artifact types, JAR, wheel, image and zip. Passing between jobs, upload and download. Build once, deploy many, the same bytes everywhere. Interview questions, what they really ask.](../images/ci-cd-build-artifacts/1796024664493-47807701.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Build Artifact Is

> 💡 **In one line**
> 
> A build artifact is the versioned, deployable file or image that a CI pipeline produces from one commit, such as a JAR, a Python wheel, a zip of static files or a container image, which is stored and then deployed unchanged to every environment.

Source code is what developers write. An artifact is what servers run. The build step turns one into the other: compiling, bundling, downloading dependencies and packaging the result. Everything after the build, testing in staging, approval and production deployment, should act on that same artifact.

Logs, test reports and coverage files are also called artifacts in tools like GitHub Actions and GitLab CI, because the CI system stores them the same way. In this lesson, artifact mostly means the deployable output, but the storage mechanics are identical for reports.

> If you build it twice, you have two different things, even when the commit is the same.

---

## 2. Common Artifact Types

| Stack | Build command | Artifact produced | Typical home |
|---|---|---|---|
| Java with Maven | mvn -B package | target/app-1.8.0.jar | Maven repository such as Nexus or Artifactory |
| Python library | python -m build | .whl and .tar.gz in dist/ | PyPI or a private package index |
| Node.js library | npm pack | A .tgz package tarball | npm registry or GitHub Packages |
| Go service | go build -o bin/app | A single static binary | Release assets or object storage |
| Frontend app | npm run build | A dist/ folder, often zipped | S3 bucket, CDN or a container image |
| Any service | docker build | A container image | ECR, GCR, ACR, Docker Hub or GHCR |
| Kubernetes app | helm package | A versioned chart .tgz | OCI registry or chart repository |

Today the container image is the most common deployable artifact, because it wraps the JAR or binary together with the runtime it needs. Where those artifacts live long term is the subject of the next topic.

---

## 3. Build Once, Deploy Many

The rule that would have saved Pihu's Thursday is simple: one build per commit, and every environment receives the output of that build. Environments differ only in configuration, such as database URLs and secrets, injected at deploy time.

![Build once, deploy many, in two rows. First row: commit 3f9c2ab merged to main. Then, in yellow, CI builds once, running tests, packaging and writing a checksum. Then a black node, artifact 1.8.0-3f9c2ab with one image digest. Second row: Dev gets the same digest. Staging gets the same digest and QA signs off. Then a black node, production, with the same digest where only config differs.](../images/ci-cd-build-artifacts/1796024665283-952032717.png)

*The artifact moves through environments. The build never runs again.*

- **What you tested is what you ship:** QA's approval applies to the exact bytes production runs.
- **Faster deployments:** deploying is a download, not a ten minute rebuild.
- **Real rollbacks:** rolling back means redeploying the previous artifact, which still exists unchanged.
- **Traceability:** from a running container you can trace back to the commit and the pipeline run.

---

## 4. Building Artifacts by Hand

The outputs below are from a GitHub Actions Ubuntu runner; paths and timings on your machine will differ.

#### A Java JAR

```bash
mvn -B -ntp package
sha256sum target/shipment-api-1.8.0.jar
```

*`-B` is batch mode for CI logs and `-ntp` hides download progress. `sha256sum` prints a fingerprint of the file.*

```plaintext
[INFO] Building jar: /home/runner/work/shipment-api/shipment-api/target/shipment-api-1.8.0.jar
[INFO] ------------------------------------------------------------------------
[INFO] BUILD SUCCESS
[INFO] ------------------------------------------------------------------------
[INFO] Total time:  41.212 s
cc16beebe46bc169f7b666e9f93a081d17a5484a53a3007a192fc9e34924cc2d  target/shipment-api-1.8.0.jar
```

That 64 character hash changes if even one byte of the JAR changes. Recording it at build time lets any later step prove it has the same file.

#### A Python package

```bash
python -m pip install build
python -m build
```

*Produces a source distribution and a wheel in `dist/`.*

```plaintext
Successfully built routing_engine-2.3.1.tar.gz and routing_engine-2.3.1-py3-none-any.whl
```

> **Note**
> 
> Release builds must not depend on moving targets. In Maven that means no SNAPSHOT dependencies, which the maven-enforcer-plugin rule requireReleaseDeps can block. In Node and Python it means committing the lock file and installing with npm ci or pinned requirements.

---

## 5. Docker Images as Artifacts

Pihu's team now packages the tested JAR into an image in the same pipeline run. The Dockerfile copies the JAR instead of building it again.

```dockerfile
FROM eclipse-temurin:21-jre-noble
ARG GIT_SHA=unknown
LABEL org.opencontainers.image.revision=$GIT_SHA
WORKDIR /app
RUN groupadd --system --gid 10001 app && useradd --system --uid 10001 --gid app app
COPY target/shipment-api-1.8.0.jar app.jar
USER 10001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
```

*Dockerfile: a Java 21 runtime image, a non root user, and a label recording the commit.*

```bash
docker build --build-arg GIT_SHA=3f9c2ab -t ghcr.io/example-logistics/shipment-api:1.8.0-3f9c2ab .
docker push ghcr.io/example-logistics/shipment-api:1.8.0-3f9c2ab
```

```plaintext
1.8.0-3f9c2ab: digest: sha256:b29814cf5792e684cd75d6a7fce7a67a11887e312f87ca2ac2496d81f365ff72 size: 1789
```

A **tag** like `1.8.0-3f9c2ab` is a friendly name, and tags can be moved to point at a different image. A **digest** like `sha256:b298...` is calculated from the image content and can never point at anything else. For promotion between environments, deploy by digest:

```bash
kubectl set image deployment/shipment-api api=ghcr.io/example-logistics/shipment-api@sha256:b29814cf5792e684cd75d6a7fce7a67a11887e312f87ca2ac2496d81f365ff72
```

*Every environment receives exactly this image, whatever happens to tags later.*

---

## 6. Naming, Versioning and Metadata

An artifact you cannot trace is almost as bad as no artifact. Every one Pihu's pipeline produces carries these details.

| Detail | Example | Why it matters |
|---|---|---|
| Semantic version | 1.8.0 | Humans and changelogs talk in versions |
| Commit SHA | 3f9c2ab | Links the artifact to the exact source |
| Pipeline run | Actions run number 482 | Shows who built it, when and with which logs |
| Checksum or digest | sha256:b298... | Proves the bytes did not change |
| Image labels | org.opencontainers.image.revision | Lets anyone inspect the image and find the commit |
| Fixed version tag | 1.8.0-3f9c2ab, never latest | A moving tag like latest hides what is really running |

---

## 7. Passing Artifacts Between Jobs

Each CI job runs on a fresh machine, so files built in one job do not exist in the next. GitHub Actions moves them with `actions/upload-artifact` and `actions/download-artifact`. GitLab CI does the same with the `artifacts:` keyword, which later stages download automatically.

![Passing an artifact between jobs, in two rows. First row: the build job, package and checksum. Then, in yellow, upload-artifact, where the files are zipped and named. Then run storage, kept 30 days. Second row: the smoke-test job downloads the files to a dist folder. Then a black node, sha256sum check, where the bytes match and the job goes on.](../images/ci-cd-build-artifacts/1796024666042-959022407.png)

*Jobs never share a disk. The artifact store sits between them.*

```yaml
name: build

on:
  push:
    branches: [main]

jobs:
  build:
    runs-on: ubuntu-latest
    outputs:
      version: ${{ steps.meta.outputs.version }}
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: "21"
          cache: maven
      - id: meta
        run: echo "version=1.8.0-${GITHUB_SHA::7}" >> "$GITHUB_OUTPUT"
      - run: mvn -B -ntp package
      - name: Write checksum
        working-directory: target
        run: sha256sum shipment-api-*.jar > SHA256SUMS
      - uses: actions/upload-artifact@v4
        with:
          name: shipment-api-${{ steps.meta.outputs.version }}
          path: |
            target/shipment-api-*.jar
            target/SHA256SUMS
          retention-days: 30
          if-no-files-found: error

  smoke-test:
    needs: build
    runs-on: ubuntu-latest
    steps:
      - uses: actions/download-artifact@v4
        with:
          name: shipment-api-${{ needs.build.outputs.version }}
          path: dist
      - name: Verify checksum
        working-directory: dist
        run: sha256sum -c SHA256SUMS
```

*.github/workflows/build.yml*

- **outputs and GITHUB_OUTPUT:** the build job publishes the version string so later jobs download the right artifact by name.
- **working-directory: target:** the checksum file stores bare file names, so it still verifies after download into another folder.
- **retention-days: 30:** GitHub keeps artifacts 90 days by default; set what you need to control storage costs.
- **if-no-files-found: error:** a build that produced nothing should fail loudly, not upload an empty artifact.
- **sha256sum -c:** rechecks every file and fails the job if anything was altered or corrupted.

In version 4 of these actions, an artifact name can be uploaded only once per workflow run unless you set `overwrite: true`. That is a good thing: it stops two jobs from silently replacing each other's output. Workflow artifacts are also temporary. They are for handing files between jobs and for downloading reports, not for keeping releases. Releases belong in a registry or repository, which the next topic covers.

---

## 8. Pihu's Pipeline, Rebuilt

1. **One build per merge to main:** tests, `mvn package` and the checksum run once.
2. **Ban snapshots in releases:** the enforcer rule fails any build that depends on a SNAPSHOT.
3. **Package into an image in the same run:** tag it `1.8.0-3f9c2ab` and push it.
4. **Record the digest:** the deploy jobs receive the digest, never a rebuilt file.
5. **Promote, do not rebuild:** staging and production deployments take the same digest with different config.
6. **Roll back by redeploying:** the previous digest is one command away.

> 💡 **What changed for Pihu's team**
> 
> Three months later a bad release did reach production. This time Pihu redeployed the previous digest, which QA had already approved, and drivers were back in 2 minutes instead of 70. Deployments dropped from 11 minutes to under 3 because nothing was rebuilt, and every running container could be traced to its commit with one label.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: two builds of one commit can differ because dependencies, base images and tools change.
- Reality: environments should differ only in config injected at deploy time, not in the artifact.
- Reality: workflow artifacts are temporary handoffs; releases need a registry or repository.
- Reality: an image digest is fixed forever, while a tag can be moved at any time.

**❌ Cons**

- Myth: building the same commit twice gives the same artifact.
- Myth: each environment needs its own build with its settings baked in.
- Myth: CI workflow artifacts are a safe place to keep releases.
- Myth: deploying a tag is just as safe as deploying a digest.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rebuilding for each environment | Production runs untested bytes | Build once and promote the same artifact |
| SNAPSHOT or unpinned dependencies | Builds change without any code change | Pin versions, use lock files, ban snapshots |
| Deploying latest | Nobody knows what is running | Deploy a version tag or a digest |
| Baking secrets into the artifact | Secrets leak to anyone who pulls it | Inject config and secrets at deploy time |
| No checksum or digest | Corrupt or altered files go unnoticed | Record sha256 at build time and verify it |
| Relying on CI artifacts for rollback | They expire and the old build is gone | Push releases to a registry with retention rules |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a build artifact? | The versioned deployable output of one build: JAR, wheel, binary, image |
| Why build once, deploy many? | Tested bytes equal shipped bytes, faster deploys, real rollbacks |
| Tag vs digest? | Tags are movable names; digests are content hashes that never change |
| How do jobs share files in CI? | upload-artifact and download-artifact, or GitLab artifacts; jobs have separate machines |
| Staging passed, production broke on the same commit. Why? | Separate builds pulled different dependencies or base images |

#### A weak answer and a strong one

> An artifact is the output of the build, like a JAR file, that we deploy to the server.

> An artifact is the versioned output of a single build, for us a Spring Boot JAR wrapped in an image tagged with the version and commit SHA. We build it once per merge, record its sha256 and image digest, and promote that digest through dev, staging and production with only config changing. That is how our rollback went from 70 minutes to 2: we redeploy the previous digest instead of rebuilding.

The strong answer explains why the practice matters, shows how traceability works and ends with a measurable result.

---

## 11. Try This Today

About 25 minutes with a free GitHub account.

- **Create a tiny project:** any language works; even a shell script zipped with `zip app.zip app.sh` is an artifact.
- **Add a workflow:** build the artifact, write `SHA256SUMS` and upload it with `actions/upload-artifact@v4`.
- **Add a second job:** download it, run `sha256sum -c SHA256SUMS` and print the file list.
- **Break it on purpose:** upload twice with the same name and read the error, then try `if-no-files-found: error` with a wrong path.
- **Check the run page:** download the zip from the Artifacts section and compare its hash on your laptop.

---

## 12. Key Takeaways

- A build artifact is the versioned deployable output of one build of one commit.
- Build once and promote the same bytes through every environment; only config changes.
- Version, commit SHA, run ID and a checksum or digest make every artifact traceable.
- Deploy images by digest, because tags can move and digests cannot.
- CI workflow artifacts hand files between jobs; they are temporary, not a release store.
- Next up is **Artifact Storage**, which covers where artifacts live long term, from Nexus and Artifactory to container registries, and how retention and access rules keep them safe.
