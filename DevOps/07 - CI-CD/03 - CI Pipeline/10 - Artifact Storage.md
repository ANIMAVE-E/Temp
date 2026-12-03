# Artifact Storage

*CI/CD › CI Pipeline*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-artifact-storage

Harsh was the only DevOps engineer at a logistics company in Ahmedabad. Nine Java services ran the warehouses, and Jenkins built all of them. The built JAR files lived on the Jenkins controller's own disk, as build artifacts of each job. To save space, every job had *Discard old builds* set to keep the last 10 builds.

One Tuesday, version 2.14.4 of the shipment service broke label printing in 40 warehouses. The fix was obvious: roll back to 2.14.3. But 2.14.3 had been built as job number 212, and that build had been discarded a week earlier. Harsh rebuilt from the Git tag, but one dependency was declared with a version range, and a newer library version had been released since. The rebuilt JAR failed in a new way. The rollback took 2 hours and 40 minutes, and about 1,900 shipments missed the evening courier pickup.

The same week the Jenkins disk alert fired at 94 percent, with 180 GB of old artifacts. Both problems had one cause: build outputs were stored in a place that was never meant to keep them. This lesson is about the place that is.

![Map of this topic. A black header node reads Artifact Storage and points to six parts. What it is, a home for every release. Publish from CI, build once and upload once. Job versus repository, temporary versus durable storage. Fetch any version, rollback in minutes. Hosted, proxy and group, how repositories are organised. Interview questions, what they really ask.](../images/ci-cd-artifact-storage/1796034469851-925248764.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Artifact Storage Is

> 💡 **In one line**
> 
> Artifact storage is a dedicated, versioned repository, such as Nexus Repository, JFrog Artifactory, AWS CodeArtifact or a container registry, where CI publishes every release build once so any environment can fetch the exact same file later, long after the pipeline run is gone.

An **artifact** is anything your build produces that gets deployed or reused: a JAR, a wheel, an npm package, a Docker image, a Helm chart, a zip of a static site. An **artifact repository** stores these by name and version, keeps checksums, controls who can read and write them and serves them over standard protocols that Maven, pip, npm and Docker already understand.

Your CI tool is very good at running builds. It is not designed to be a long term warehouse. The artifact repository is that warehouse.

> If you cannot fetch the exact bytes of last month's release in five minutes, you do not really have a rollback plan.

---

## 2. CI Job Artifacts vs an Artifact Repository

Both are called "artifacts", which confuses beginners. They solve different problems.

|  | CI job artifacts | Artifact repository |
|---|---|---|
| Examples | Jenkins archiveArtifacts, GitHub Actions upload-artifact, GitLab artifacts: | Nexus Repository, Artifactory, CodeArtifact, GitHub Packages, Amazon ECR |
| Purpose | Pass files between jobs, keep reports for review | Store releases for deploys, rollbacks and other teams |
| Lifetime | Days or a few builds, then deleted | Months or years, by policy |
| Addressed by | Pipeline run or build number | Package name and version |
| Who uses it | The same pipeline, people reading reports | Deploy tools, servers, other builds |
| Typical retention default | GitHub Actions: 90 days, GitLab: 30 days | Whatever cleanup policy you set |

The rule Harsh adopted: job artifacts are scratch space. Anything that might be deployed goes to the artifact repository, addressed by version, never by build number.

---

## 3. How an Artifact Repository Is Organised

Nexus and Artifactory use the same three building blocks, and cloud services follow similar ideas under different names.

- **Hosted repository:** stores artifacts your own teams publish, for example `releases` and `snapshots`.
- **Proxy repository:** sits in front of a public source such as Maven Central, PyPI or npmjs and caches every download. If the public site is slow or a package is removed, your builds still work. AWS CodeArtifact calls this an *upstream* with an external connection.
- **Group repository:** one URL that combines several hosted and proxy repositories, so build tools need only one address. Artifactory calls this a *virtual* repository.

![How repositories combine. A black node, the CI pipeline, publishes version 2.14.3 into the hosted releases repository, which holds your own artifacts and is highlighted yellow. Separately, Maven Central with public packages feeds a proxy repository that caches downloads. Both the hosted repository and the proxy feed a group repository, one URL for both, also yellow. A black final node: builds and deploys pull everything from that one place.](../images/ci-cd-artifact-storage/1796034470495-673062405.png)

*One URL for your builds, your own releases kept forever, and public packages cached close to you.*

#### Releases and snapshots

Java teams also split repositories by version type. A **release** such as `2.14.3` is immutable: once published, it never changes. A **snapshot** such as `2.15.0-SNAPSHOT` is a moving development build that can be overwritten many times a day. Deploy only releases to production.

#### Tools you will meet

| Tool | Type | Formats | Good fit |
|---|---|---|---|
| Sonatype Nexus Repository | Self hosted, free Community Edition and paid Pro | Maven, npm, PyPI, Docker, Helm, raw and more | Teams that want one server on their own infrastructure |
| JFrog Artifactory | Self hosted or SaaS | Very wide format support | Large enterprises, many languages |
| AWS CodeArtifact | Managed AWS service | Maven, npm, PyPI, NuGet, generic and more | Teams already on AWS who want no server |
| GitHub Packages | Managed with GitHub | Maven, npm, NuGet, RubyGems, containers | Code and CI already on GitHub |
| Azure Artifacts, Google Artifact Registry | Managed cloud services | Maven, npm, Python and more | Teams on Azure DevOps or Google Cloud |
| Amazon ECR, Docker Hub, GHCR | Container registries | OCI images and Helm charts | Docker images specifically |

---

## 4. Publishing From the Pipeline

The company was already on AWS, so Harsh chose **AWS CodeArtifact** and moved builds to GitHub Actions. A release starts when someone pushes a tag like `v2.14.3`. The pipeline builds the JAR once, computes its checksum and publishes it as a generic package version.

```yaml
name: release

on:
  push:
    tags: ["v*"]

permissions:
  id-token: write
  contents: read

jobs:
  publish:
    runs-on: ubuntu-24.04
    timeout-minutes: 20
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-java@v5
        with:
          distribution: temurin
          java-version: "21"
          cache: maven
      - name: Set version from tag
        run: echo "VERSION=${GITHUB_REF_NAME#v}" >> "$GITHUB_ENV"
      - run: mvn -B -ntp versions:set -DnewVersion="$VERSION"
      - run: mvn -B -ntp package
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::111122223333:role/ci-artifact-publisher
          aws-region: ap-south-1
      - name: Publish to CodeArtifact
        run: |
          JAR="target/shipment-service-${VERSION}.jar"
          SHA=$(sha256sum "$JAR" | cut -d ' ' -f 1)
          aws codeartifact publish-package-version \
            --domain logiship --domain-owner 111122223333 \
            --repository releases --format generic \
            --namespace backend --package shipment-service \
            --package-version "$VERSION" \
            --asset-content "$JAR" \
            --asset-name "shipment-service-${VERSION}.jar" \
            --asset-sha256 "$SHA"

```

*`.github/workflows/release.yml`. The workflow uses OIDC through `id-token: write`, so no long lived AWS keys are stored in GitHub. The IAM role allows publishing to this one repository only.*

- **--asset-sha256:** CodeArtifact checks the uploaded bytes against this hash and rejects a corrupted upload.
- **versions:set:** makes the JAR's version match the Git tag, so name, tag and repository version always agree.
- **Tag trigger:** only tagged commits become releases. Normal pushes stop at tests and job artifacts.

The step prints the published version. From the GitHub Actions log of the 2.14.3 release:

```plaintext
{
    "format": "generic",
    "namespace": "backend",
    "package": "shipment-service",
    "version": "2.14.3",
    "versionRevision": "REVISION-SAMPLE-1-C7F4S5E9B772FC",
    "status": "Published",
    "asset": {
        "name": "shipment-service-2.14.3.jar",
        "size": 48213117,
        "hashes": {
            "MD5": "3df9a80a74a0788e1b99fc187518b571",
            "SHA-1": "1588dc50016e17806be9b545ca1e7b596c663c62",
            "SHA-256": "8c17430f1bbab3261d4121b5b37a1033158a3f1a24c709a6ece7168060cd22db",
            "SHA-512": "9ef015001d35ff6e0193950d03c4bb31700d9607d9956ef4824545b9b43724744ddabaf9a426be573ba3fda63d6ee7899d13036edb04af2b708bd8d1ad10397c"
        }
    }
}
```

![Release flow in two rows. First row from left to right: a black node, Git tag v2.14.3 pushed. Build once with mvn package. Checksum, sha256sum of the JAR. Second row: publish to the releases repository, highlighted yellow. Deploy pulls the same bytes everywhere. A black final node: rollback to any old version.](../images/ci-cd-artifact-storage/1796034471086-103427929.png)

*Build once, publish once, and every environment and every rollback uses the same file.*

> **Note**
> 
> If your company runs Nexus instead, the same JAR is usually published with `mvn deploy` to a Maven hosted repository. You will set that up in the next topic.

---

## 5. Fetching an Exact Version

Deploy scripts and humans in an incident need two things: which versions exist, and the exact file for one of them.

```bash
aws codeartifact list-package-versions \
  --domain logiship --repository releases --format generic \
  --namespace backend --package shipment-service \
  --sort-by PUBLISHED_TIME --max-results 3 \
  --query 'versions[].[version,status]' --output text
```

*Lists the three most recently published versions with their status.*

```plaintext
2.14.4	Published
2.14.3	Published
2.14.2	Published
```

```bash
aws codeartifact get-package-version-asset \
  --domain logiship --repository releases --format generic \
  --namespace backend --package shipment-service \
  --package-version 2.14.3 \
  --asset shipment-service-2.14.3.jar shipment-service-2.14.3.jar
sha256sum shipment-service-2.14.3.jar
```

*Downloads the asset to a local file of the same name, then prints its checksum to compare with the published SHA-256.*

```plaintext
8c17430f1bbab3261d4121b5b37a1033158a3f1a24c709a6ece7168060cd22db  shipment-service-2.14.3.jar
```

The checksum matches the one recorded at publish time. That proves the file being deployed today is byte for byte the file that passed tests on release day.

---

## 6. Retention, Immutability and Access

A repository that keeps everything forever becomes the next 94 percent disk alert, just more expensive. Good storage has three policies.

- **Immutability:** a published release can never be overwritten. CodeArtifact will not let you replace the assets of a published version, and Amazon ECR supports immutable tags with `aws ecr put-image-tag-mutability --repository-name shipment-service --image-tag-mutability IMMUTABLE`.
- **Retention:** keep every production release for as long as you might roll back or be audited. Clean up snapshots and pull request builds aggressively.
- **Access:** CI publishes with a role that can write to one repository. Servers and developers get read only access. Nobody publishes from a laptop.

Container images need cleanup most of all, because every pull request can push one. This Amazon ECR lifecycle policy removes untagged images after 7 days and keeps only the 50 newest pull request images.

```json
{
  "rules": [
    {
      "rulePriority": 1,
      "description": "Expire untagged images after 7 days",
      "selection": {
        "tagStatus": "untagged",
        "countType": "sinceImagePushed",
        "countUnit": "days",
        "countNumber": 7
      },
      "action": { "type": "expire" }
    },
    {
      "rulePriority": 2,
      "description": "Keep only the newest 50 pull request images",
      "selection": {
        "tagStatus": "tagged",
        "tagPrefixList": ["pr-"],
        "countType": "imageCountMoreThan",
        "countNumber": 50
      },
      "action": { "type": "expire" }
    }
  ]
}
```

*Release tags such as `2.14.3` match neither rule, so they are kept.*

> 💡 **Why build once matters**
> 
> Rebuilding the same tag later is not the same as fetching the old artifact. Dependencies, base images and compilers move on, so a rebuild can produce a different file. Store the bytes that passed testing, and deploy exactly those bytes everywhere.

---

## 7. Harsh's Rollback, Replayed Properly

Two months later version 2.16.1 shipped with a bug in the delivery slot calculation. This time the rollback looked like this.

1. **Spot it:** alerts show slot errors rising five minutes after the deploy.
2. **Pick the version:** `list-package-versions` shows 2.16.0 as the previous release.
3. **Fetch it:** the deploy job downloads `shipment-service-2.16.0.jar` from CodeArtifact.
4. **Verify it:** the SHA-256 matches the hash recorded at publish time.
5. **Deploy it:** the same deploy job used for every release rolls it out to all servers.
6. **Confirm:** slot errors drop to zero and the incident is closed.

The whole rollback took 6 minutes instead of 2 hours and 40 minutes. The Jenkins disk alert also never returned, because the CI server no longer stores releases at all.

---

## 8. Common Myths

**✅ Pros**

- Reality: CI job artifacts expire by design and are addressed by run, not by version.
- Reality: a rebuild from the same tag can pull different dependencies and produce a different file.
- Reality: managed services like CodeArtifact, GitHub Packages and Azure Artifacts need no server.
- Reality: proxy repositories also protect builds when a public registry is slow or a package disappears.

**❌ Cons**

- Myth: Jenkins or GitHub Actions already stores artifacts, so a repository is not needed.
- Myth: you can always rebuild an old version from Git when you need it.
- Myth: artifact repositories are only for big companies with their own servers.
- Myth: artifact repositories only store your own code.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Keeping release builds only on the CI server | Old builds are discarded and rollbacks fail | Publish every release to an artifact repository |
| Overwriting a release version | Two different files share one version number | Make releases immutable and bump the version |
| Deploying snapshots to production | The file can change between deploys | Deploy only release versions |
| No cleanup policy | Storage bills and disk usage grow every week | Expire snapshots and PR builds, keep releases |
| Publishing with personal credentials | Anyone can push anything, no audit trail | Publish only from CI with a scoped role |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why use an artifact repository? | Durable versioned storage, build once deploy many, rollback, proxying public packages |
| Job artifacts vs repository? | Temporary and run scoped versus durable and version addressed |
| Hosted, proxy and group? | Own artifacts, cached public packages, one combined URL |
| Snapshot vs release? | Mutable development build versus immutable versioned release |
| How do you keep storage costs down? | Retention and cleanup policies, ECR lifecycle rules, keep releases, expire PR builds |

#### A weak answer and a strong one

> We store our builds in Nexus so we can deploy them.

> CI builds each release once on a Git tag, computes a SHA-256 and publishes it to a hosted releases repository. Releases are immutable, snapshots and PR images are cleaned up by policy, and builds pull public packages through a proxy. Deploys and rollbacks fetch by version and verify the checksum. After we moved off storing JARs on Jenkins, our rollback time went from over two hours to about six minutes.

The strong answer covers the flow, immutability, cleanup, verification and a measured result.

---

## 11. Try This Today

This uses GitHub Packages, which is free for public repositories. It takes about 20 minutes.

- **Build an image:** create a tiny Dockerfile from `nginx:alpine` and run `docker build -t ghcr.io/YOUR_USER/hello:1.0.0 .`
- **Log in:** create a classic personal access token with the `write:packages` scope, then `echo $TOKEN | docker login ghcr.io -u YOUR_USER --password-stdin`.
- **Publish:** `docker push ghcr.io/YOUR_USER/hello:1.0.0` and open the Packages tab on your GitHub profile.
- **Fetch by version:** delete the local image, then `docker pull ghcr.io/YOUR_USER/hello:1.0.0` and compare the digest with the one shown on GitHub.

---

## 12. Key Takeaways

- Artifact storage is a versioned repository where CI publishes each release once, for deploys and rollbacks long after the run.
- CI job artifacts are temporary scratch space, addressed by run. Repositories are durable, addressed by name and version.
- Hosted repositories hold your releases, proxies cache public packages and groups give builds one URL.
- Make releases immutable, record checksums and clean up snapshots and PR builds by policy.
- Rebuilding a tag is not a rollback. Fetching the stored artifact is.
- Next up is **Maven**, which starts the build tools module with how Java projects are built, versioned and deployed to a repository.
