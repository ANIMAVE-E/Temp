# Versioning

*CI/CD › CI/CD Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-versioning

Aadhya was the only DevOps engineer at a logistics SaaS company in Pune. The shipment tracking API served 40 warehouse clients, and every build of it was pushed as `shipment-api:latest`. One Thursday evening a client in Bhiwandi called: label printing had stopped working, and 1,800 parcels were stuck on the packing floor.

The first question from the support lead was simple. Which version is running? Nobody could say. Three servers had pulled `latest` at three different times, so they were running three different builds with the same name. Aadhya spent almost three hours comparing image digests and Git history before finding the commit that changed the label API. The company paid about ₹4 lakh in SLA credits that month. The bug itself was a one line fix. Not knowing what was deployed was the real outage.

![Map of this topic. In the centre is Versioning. Around it are six parts: Semantic Versioning with major, minor and patch. Other schemes such as CalVer, build numbers and commit SHA. Where versions live, in tags, images and labels. Automatic bumps from commit messages. Immutable versions, never reuse a tag. And interview questions, what they really ask.](../images/ci-cd-versioning/1796023082699-699124113.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Versioning Means in CI/CD

> 💡 **In one line**
> 
> Versioning gives every release a unique, meaningful and permanent name, so anyone can tell exactly which code is running, what changed since the last release and how risky an upgrade is.

A good version answers three questions at once. **Which build is this?** It points to exactly one commit and one artifact. **What kind of change is it?** A bug fix should look different from a breaking change. **Can I go back?** If 1.4.0 is bad, 1.3.2 still exists and still means the same thing.

In a CI/CD pipeline the version is created once, early, and then carried everywhere: the Git tag, the container image, the JAR or zip file, the Helm chart, the release notes and the `/version` endpoint of the running app.

---

## 2. Semantic Versioning, the Rules

Most libraries, APIs and services use **Semantic Versioning** (SemVer 2.0.0). A version looks like `MAJOR.MINOR.PATCH`, for example `2.7.3`.

| Change you made | Bump | Example |
|---|---|---|
| Backward compatible bug fix | PATCH | 1.4.0 to 1.4.1 |
| New feature that does not break existing users | MINOR, reset patch | 1.4.1 to 1.5.0 |
| Removed or changed something users depend on | MAJOR, reset minor and patch | 1.5.0 to 2.0.0 |
| Early testing build before a release | Pre-release label | 2.0.0-rc.1 |
| Extra build information | Build metadata | 2.0.0+build.512 |

- **Pre-release:** comes after a hyphen and sorts *before* the final release, so `2.0.0-alpha` < `2.0.0-rc.1` < `2.0.0`.
- **Build metadata:** comes after a plus sign and is ignored when comparing versions. `1.4.0+512` and `1.4.0+513` count as the same precedence.
- **Major version zero:** `0.x.y` means initial development. Anything may change at any time, so do not promise stability before 1.0.0.

> **Note**
> 
> Docker image tags cannot contain a plus sign. Teams usually write the commit into the tag with a hyphen instead, like `1.4.0-9f2c1ab`, or keep it in an image label.

---

## 3. Other Versioning Schemes

SemVer is not the only option. Pick the scheme based on who consumes the version.

| Scheme | Looks like | Good for | Weak spot |
|---|---|---|---|
| Semantic Versioning | 2.7.3 | Libraries, public APIs, SDKs, Helm charts | Needs discipline about what counts as breaking |
| Calendar Versioning (CalVer) | 2026.11.2 or 24.04 | Apps released on a schedule, like Ubuntu 24.04 | Says nothing about compatibility |
| Build number | build 1842 | Internal services with one consumer | Means nothing outside your CI system |
| Commit SHA | 9f2c1ab | Tracing a build back to exact code | Not ordered, so you cannot tell newer from older |
| SemVer plus SHA | 1.4.0-9f2c1ab | Container images for services | Longer tags, needs a naming rule |

For an internal microservice deployed many times a day, a common pattern is SemVer for releases plus the short SHA for traceability. For a public library, strict SemVer is what users expect.

---

## 4. Where the Version Lives

One version, decided once, should appear in every place someone might look during an incident.

![Where one version shows up. Commit 9f2c1ab is merged to main. It gets the Git tag v1.4.0, which is annotated and never moved, highlighted in yellow. From the tag come three things: image tags 1.4.0 and 1.4.0-9f2c1ab, release notes with the changelog for 1.4.0, and image labels holding version and revision. The image tags and the labels both lead to production, where the /version endpoint says 1.4.0.](../images/ci-cd-versioning/1796023083646-336931962.png)

*The tag is the single source of truth. Everything else copies from it.*

- **Git tag:** an annotated tag such as `v1.4.0` on the exact commit that was released.
- **Artifact name:** `shipment-api-1.4.0.jar` or a container image tag `shipment-api:1.4.0`.
- **OCI labels:** `org.opencontainers.image.version` and `org.opencontainers.image.revision` stored inside the image.
- **Runtime:** a `/version` or `/health` endpoint that returns the version, so you can ask the running app directly.

---

## 5. Hands On: Tags and Versions From Git

#### Create and push a release tag

```bash
git tag -a v1.4.0 -m "Release 1.4.0: label API v2"
git push origin v1.4.0
git describe --tags
```

*`-a` makes an annotated tag with author, date and message. `git describe` names the current commit relative to the nearest tag.*

Run right after tagging, `git describe` prints just the tag. Three commits later it looks like the second line below.

```plaintext
v1.4.0
v1.4.0-3-g9f2c1ab
```

Read `v1.4.0-3-g9f2c1ab` as: three commits after v1.4.0, and the current commit starts with `9f2c1ab`. The `g` stands for Git. This is perfect for naming snapshot builds that are not releases.

#### Stamp the version into the image

```bash
#!/usr/bin/env bash
set -euo pipefail

TAG=$(git describe --tags --abbrev=0)
SHA=$(git rev-parse --short HEAD)
VERSION="${TAG#v}"

docker build \
  --label "org.opencontainers.image.version=${VERSION}" \
  --label "org.opencontainers.image.revision=${SHA}" \
  -t "shipment-api:${VERSION}" \
  -t "shipment-api:${VERSION}-${SHA}" .

echo "built shipment-api:${VERSION} from ${SHA}"
```

*`${TAG#v}` strips the leading v. The image gets a clean version tag, a version plus SHA tag, and two labels.*

```plaintext
built shipment-api:1.4.0 from 9f2c1ab
```

#### Let the pipeline build on tag push

This GitHub Actions workflow runs only when a tag like `v1.4.0` is pushed. `docker/metadata-action` turns the tag into image tags and OCI labels for you.

```yaml
name: release-image

on:
  push:
    tags:
      - "v*.*.*"

permissions:
  contents: read
  packages: write

jobs:
  image:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - uses: docker/login-action@v3
        with:
          registry: ghcr.io
          username: ${{ github.actor }}
          password: ${{ secrets.GITHUB_TOKEN }}

      - id: meta
        uses: docker/metadata-action@v5
        with:
          images: ghcr.io/${{ github.repository }}
          tags: |
            type=semver,pattern={{version}}
            type=semver,pattern={{major}}.{{minor}}
            type=sha,format=short

      - uses: docker/build-push-action@v6
        with:
          context: .
          push: true
          tags: ${{ steps.meta.outputs.tags }}
          labels: ${{ steps.meta.outputs.labels }}
```

*.github/workflows/release-image.yml*

For the tag `v1.4.0` on commit `9f2c1ab`, the image is pushed with three tags. The repository path below is an example.

```plaintext
ghcr.io/acme-logistics/shipment-api:1.4.0
ghcr.io/acme-logistics/shipment-api:1.4
ghcr.io/acme-logistics/shipment-api:sha-9f2c1ab
```

---

## 6. Automatic Version Bumps From Commits

Deciding the next version by hand is where mistakes creep in. People forget, or call a breaking change a patch. **Conventional Commits** fixes this by putting the type of change in the commit message, so a tool can work out the bump.

```plaintext
fix(labels): handle empty pincode           -> patch, 1.4.0 to 1.4.1
feat(labels): add QR code to shipping label  -> minor, 1.4.1 to 1.5.0
feat(api)!: remove /v1/labels endpoint       -> major, 1.5.0 to 2.0.0
```

*A `!` after the type, or a `BREAKING CHANGE:` footer, means a major bump.*

![Automatic version bump flow in two rows. First row: commits land with feat and fix messages, then a release tool reads the history, then the next version is decided, 1.4.0 to 1.5.0, highlighted in yellow. Second row: the tag v1.5.0 and changelog land in Git, then a versioned image is built once and promoted.](../images/ci-cd-versioning/1796023084712-64375872.png)

*The version comes from the commit history, not from someone's memory.*

Two popular tools do this. **semantic-release** calculates the version, tags, writes release notes and publishes in one pipeline run. **release-please** from Google opens a release pull request with the changelog and version bump; merging that pull request creates the tag and the GitHub release.

```yaml
name: release-please

on:
  push:
    branches:
      - main

permissions:
  contents: write
  pull-requests: write

jobs:
  release:
    runs-on: ubuntu-latest
    steps:
      - uses: googleapis/release-please-action@v4
        with:
          release-type: node
```

*.github/workflows/release-please.yml*

For a Node project, `npm version minor` does a manual version of the same job: it bumps `package.json`, commits and creates the tag `v1.5.0`. Maven projects use `-SNAPSHOT` versions for work in progress and the release plugin to cut a final version.

---

## 7. Versions Must Be Immutable

A version is a promise. If `1.4.0` can be rebuilt and pushed again with different code, the number means nothing, and that is exactly what `latest` did to Aadhya.

- **Never move a release tag:** if v1.4.0 is broken, release v1.4.1. Do not force push the old tag to a new commit.
- **Lock tags in the registry:** Amazon ECR supports tag immutability per repository, and Harbor has tag immutability rules too.
- **Deploy by version, not latest:** Kubernetes manifests and Helm values should name `1.4.0`, or even pin the image digest.
- **Build once, promote everywhere:** the same versioned image goes to dev, staging and production. Do not rebuild per environment.

```bash
aws ecr put-image-tag-mutability \
  --repository-name shipment-api \
  --image-tag-mutability IMMUTABLE
```

*After this, pushing a different image as an existing tag fails instead of silently overwriting it.*

> 💡 **Why this saves you at 2 AM**
> 
> When versions are immutable, rollback is just deploying the previous number. You do not need to remember which commit was good, because 1.3.2 still points to exactly the image that worked yesterday.

---

## 8. Aadhya's Release, Done Properly

Two weeks after the incident, Aadhya rebuilt the release flow. The next label change went out like this.

1. **Commit with intent:** the developer merged `feat(labels): add QR code to shipping label` into main.
2. **Release pull request:** release-please opened a pull request proposing 1.5.0 with a generated changelog.
3. **Tag:** merging it created `v1.5.0` on the exact merge commit.
4. **Build once:** the tag workflow pushed `shipment-api:1.5.0` and `sha-4be81d0` to an immutable repository.
5. **Deploy by version:** staging and then production received `1.5.0`, and `/version` returned 1.5.0 on all three servers.
6. **Rollback ready:** when one client reported a QR size problem, Aadhya redeployed 1.4.1 in four minutes, then shipped 1.5.1 with the fix.

The support lead's question now had an answer in one command: `curl -s https://api.example.in/version`. No more guessing which `latest` was which.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: latest is just a default tag name and can point to a different image after every push.
- Reality: a version number is a contract, so a breaking change needs a major bump even if the diff is small.
- Reality: internal services also benefit, because on call engineers need to know what is running.
- Reality: tools like semantic-release and release-please calculate versions from commits for you.

**❌ Cons**

- Myth: latest always means the newest stable build.
- Myth: a tiny change can only ever be a patch release.
- Myth: versioning only matters for public open source libraries.
- Myth: proper versioning means extra manual work on every release.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying the latest tag | Servers run different builds with the same name | Deploy an exact version or digest |
| Moving or reusing a tag | 1.4.0 means two different things | Release a new patch version |
| Rebuilding per environment | Staging tested a different binary than production runs | Build once and promote the same artifact |
| Bumping by hand | Breaking changes ship as patches | Use Conventional Commits and a release tool |
| Version only in Git | Nobody can tell what is running | Stamp it into labels and a /version endpoint |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Explain Semantic Versioning | MAJOR for breaking, MINOR for features, PATCH for fixes, plus pre-release and build metadata |
| Why avoid the latest tag in production? | It is mutable, untraceable and makes rollback guesswork |
| How do you automate version bumps? | Conventional Commits with semantic-release or release-please |
| How do you trace a running container to code? | Version and SHA tags, OCI revision label, image digest |
| SemVer or CalVer? | SemVer for consumers who care about compatibility, CalVer for scheduled releases |

#### A weak answer and a strong one

> We use version numbers like 1.0, 1.1 and so on, and we increase them when we release.

> We follow SemVer. Commits use Conventional Commits, release-please opens a release pull request, and merging it tags the commit. The tag pipeline builds one image tagged with the version and short SHA, pushes it to an immutable ECR repository, and we deploy that exact version to every environment. Rollback is redeploying the previous version.

The strong answer shows the whole chain from commit to running service and explains why it makes rollback safe.

---

## 11. Try This Today

Set up automatic versioning on a free GitHub repository in about 30 minutes.

- **Create a repo:** with a small Node or Python project and a `CHANGELOG.md`.
- **Add release-please:** using the workflow above, and allow Actions to create pull requests in the repository settings.
- **Make commits:** one `fix:`, one `feat:`, then merge the release pull request and see which version it picks.
- **Inspect:** run `git tag` and `git describe --tags` locally, then try a `feat!:` commit and watch the major bump appear.

---

## 12. Key Takeaways

- A version must point to exactly one commit and one artifact, forever.
- SemVer says MAJOR for breaking changes, MINOR for features and PATCH for fixes.
- Stamp the version into tags, image labels and a /version endpoint.
- Let Conventional Commits and a release tool decide the bump.
- Never reuse a tag or deploy latest; build once and promote the same version.
- Next up is **Fail Fast**, which shows how to order a pipeline so cheap checks catch problems before expensive stages even start.
