# Artifact Versioning

*CI/CD › Artifact Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-artifact-versioning

Esha was the only DevOps engineer at a logistics SaaS company in Pune. Their `order-service`, a Spring Boot app, was built by Jenkins on every merge and uploaded to Nexus as `order-service-1.0-SNAPSHOT.jar`. Every build had the same name. Every build replaced the one before it. Nobody thought about it, because deployments mostly worked.

Then a Thursday release broke route planning for about 1,800 delivery partners. The fix looked simple: roll back to yesterday's build. But yesterday's build no longer existed. Nexus held only the latest SNAPSHOT, the Jenkins workspace had been cleaned, and three hotfixes that week had all been called `1.4.0` in the release notes. Esha spent two hours and ten minutes finding the right commit, rebuilding it and hoping the dependencies had not moved. Delivery partners waited in vans with no routes. That evening Esha wrote one line on the team whiteboard: *every build gets its own name, forever*.

![Map of this topic. In the centre is Artifact Versioning. Around it are six parts: what a version is, one name per build. Version schemes, SemVer, CalVer and SHA. Reading SemVer, pre-release and metadata. Versions from CI, using git tags and run numbers. Immutability, publish only once. And interview questions, what they really ask.](../images/ci-cd-artifact-versioning/1796034161462-236950513.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Artifact Versioning Really Means

> 💡 **In one line**
> 
> Artifact versioning gives every build output a unique, permanent identifier that points back to one exact commit, so anyone can find, deploy, compare or roll back that exact build months later.

In the previous topic you met artifact repositories such as Nexus, Artifactory and GitHub Packages. A repository stores files. The version is what makes those files usable. Without it, a repository is a folder full of things nobody can tell apart.

A good version answers three questions at a glance. **Which build is this?** **Which commit did it come from?** **How risky is it compared to the last one?** SemVer answers the third question very well. A commit SHA answers the second. A CI run number helps with the first. Most teams combine two of them.

> If two different builds can share a version, you do not have versions. You have labels.

---

## 2. Version Schemes You Will Meet

There is no single correct scheme. Pick one based on who consumes the artifact.

| Scheme | Example | Best for | Weak spot |
|---|---|---|---|
| Semantic Versioning (SemVer) | 2.3.1 | Libraries, SDKs, APIs other teams depend on | Needs a human to judge what is breaking |
| Calendar Versioning (CalVer) | 2026.11.2 | Apps released on a schedule, like Ubuntu 24.04 | Says nothing about compatibility |
| Commit SHA | sha-4e1d9a2 | Internal services deployed many times a day | Not ordered; you cannot tell newer from older |
| Build number | build-1287 | Quick internal tracking | Tied to one CI server; resets if you migrate |
| SemVer plus metadata | 1.4.1-dev.57+4e1d9a2 | Pre-release builds between real releases | Docker tags cannot hold the + sign |

Esha chose SemVer for releases, because two other teams called `order-service` through a shared client library. For builds between releases, the team used a pre-release version that still carried the commit SHA.

---

## 3. Reading a SemVer String Properly

SemVer 2.0.0 has a simple core, `MAJOR.MINOR.PATCH`, plus two optional parts that many engineers misread.

- **MAJOR:** goes up when existing callers can break, such as a removed endpoint or a renamed field.
- **MINOR:** goes up when you add something new that does not break anyone.
- **PATCH:** goes up for backward compatible bug fixes only.
- **Pre-release:** comes after a hyphen, like `1.5.0-rc.1`. It means not final yet, and it sorts *before* the release it leads to.
- **Build metadata:** comes after a plus sign, like `1.5.0+4e1d9a2`. It is ignored when comparing versions.

```plaintext
1.5.0-alpha  <  1.5.0-alpha.1  <  1.5.0-beta  <  1.5.0-rc.1  <  1.5.0
1.5.0+4e1d9a2  ==  1.5.0+9f2c771   (same precedence, build metadata is ignored)
1.9.0  <  1.10.0                    (numbers compare as numbers, not text)
```

*SemVer precedence rules. The last line catches people who sort versions alphabetically.*

![Decision flow for choosing the version bump, from top to bottom. First question, in yellow: does the change break callers, such as a removed or renamed field? If yes, bump MAJOR, 1.4.1 to 2.0.0, shown in black. If no, the next question in yellow: is it a new backward compatible feature? If yes, bump MINOR, 1.4.1 to 1.5.0. If no, bump PATCH, 1.4.1 to 1.4.2.](../images/ci-cd-artifact-versioning/1796034164343-545761324.png)

*Ask the breaking question first. Most wrong bumps happen because someone skipped it.*

> **Note**
> 
> Version 0.x.y is special. SemVer says anything may change at any time before 1.0.0, so consumers should not trust MINOR bumps there. Ship 1.0.0 as soon as other teams depend on your artifact.

---

## 4. Where the Version Comes From in CI

The version should never be typed by hand into a build. It should come from Git, because Git is the one place that already ties a name to an exact commit. Three commands do most of the work.

```bash
git describe --tags --abbrev=0
git describe --tags --always --dirty
git rev-parse --short=7 HEAD
```

*The last tag reachable from HEAD, a full description of where HEAD sits relative to that tag, and the short commit SHA.*

Run inside a repository where `v1.4.0` was tagged and one more commit was added afterwards, the output looks like this; your SHA will differ.

```plaintext
v1.4.0
v1.4.0-1-g1be2197
1be2197
```

The middle line reads as: one commit after `v1.4.0`, at commit `1be2197`. The `g` stands for git. If you had uncommitted changes, `--dirty` would add `-dirty` to the end, which is a useful red flag in a build log.

#### A small script that computes the next version

```bash
#!/usr/bin/env bash
set -euo pipefail

last_tag=$(git describe --tags --abbrev=0 --match 'v[0-9]*' 2>/dev/null || echo "v0.0.0")
sha=$(git rev-parse --short=7 HEAD)

if git describe --tags --exact-match --match 'v[0-9]*' >/dev/null 2>&1; then
  version="${last_tag#v}"
else
  IFS=. read -r major minor patch <<< "${last_tag#v}"
  version="${major}.${minor}.$((patch + 1))-dev.${GITHUB_RUN_NUMBER:-0}+${sha}"
fi

echo "${version}"
```

*next-version.sh: a tagged commit gets the clean release version; any other commit gets a pre-release of the next patch, with the run number and SHA.*

```plaintext
$ bash next-version.sh
1.4.0
$ GITHUB_RUN_NUMBER=57 bash next-version.sh
1.4.1-dev.57+1be2197
```

*First run on the tagged commit, second run one commit later. Output from a local test repository.*

Notice why it bumps the patch first. `1.4.0-dev.57` would sort *below* `1.4.0`, which is wrong for a build made after the release. `1.4.1-dev.57` sorts after `1.4.0` and before the real `1.4.1`. The CI checkout must fetch tags for this to work, which is why `fetch-depth: 0` appears below.

![Flow of a versioned release in two rows. Top row: a tag v1.4.1 is pushed on commit 4e1d9a2. The CI job starts and reads the tag name. The version is set to 1.4.1 with the v stripped, shown in yellow. Bottom row: the version is stamped into pom.xml and the info endpoint. Then it is published once, with overwrites blocked, shown in black.](../images/ci-cd-artifact-versioning/1796034162663-468923318.png)

*A Git tag is the single source of the version. Everything after it only reads it.*

---

## 5. Stamping the Version Into the Artifact

A version in a file name is easy to lose. Rename the jar and the version is gone. So the version should also live *inside* the artifact, where the running app can report it. Here is the GitHub Actions workflow Esha's team moved to when they left Jenkins for this service.

```yaml
name: release
on:
  push:
    tags: ["v*.*.*"]

jobs:
  publish:
    runs-on: ubuntu-24.04
    permissions:
      contents: read
      packages: write
    steps:
      - uses: actions/checkout@v5
        with:
          fetch-depth: 0
      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: "21"
          cache: maven
      - name: Set version from the tag
        run: mvn -B versions:set -DnewVersion="${GITHUB_REF_NAME#v}" -DgenerateBackupPoms=false
      - name: Build and publish
        run: mvn -B deploy
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```

*.github/workflows/release.yml: runs only when a tag like v1.4.1 is pushed.*

- **on.push.tags:** the job runs for tags such as `v1.4.1`, never for ordinary branch pushes.
- **fetch-depth: 0:** fetches full history and tags, so `git describe` works in later steps.
- **versions:set:** the Versions Maven Plugin rewrites the version in `pom.xml` to `1.4.1`. `${GITHUB_REF_NAME#v}` strips the leading v.
- **mvn deploy:** builds, tests and uploads `order-service-1.4.1.jar` to the repository named in `distributionManagement`. setup-java writes a settings.xml that reads `GITHUB_TOKEN` for GitHub Packages.

With Spring Boot, adding the `build-info` goal of `spring-boot-maven-plugin` writes the version into the jar, and Actuator serves it. Once the `info` endpoint is exposed, a running instance tells you exactly what it is.

```bash
curl -s http://localhost:8080/actuator/info
```

```plaintext
{"build":{"artifact":"order-service","name":"order-service","time":"2026-11-30T06:42:18.512Z","version":"1.4.1","group":"in.example.logistics"}}
```

*Output from a Spring Boot 3 service with the build-info goal enabled. Your group and time will differ.*

For container images, the same idea uses OCI labels such as `org.opencontainers.image.version` and `org.opencontainers.image.revision`. You will see those in the Docker module.

---

## 6. Immutability: Publish a Version Once

The most important rule in this topic: **once a version is published, its contents never change**. If `1.4.1` has a bug, the fix is `1.4.2`. Never a second `1.4.1`.

Do not rely on people remembering this. Make the repository enforce it. In Nexus Repository, set the release repository's *Deployment policy* to *Disable redeploy*. In Artifactory, do not give the CI user delete or overwrite permission on release repositories. In Amazon ECR, turn on tag immutability. Public registries like npm and PyPI already refuse to reuse a version. When Esha's pipeline tried to publish `1.4.1` twice against Nexus, Maven stopped like this:

```plaintext
[ERROR] Failed to execute goal org.apache.maven.plugins:maven-deploy-plugin:3.1.2:deploy (default-deploy) on project order-service:
  Failed to deploy artifacts: Could not transfer artifact in.example.logistics:order-service:jar:1.4.1
  from/to nexus-releases (https://nexus.internal.example.in/repository/maven-releases/):
  status code: 400, reason phrase: Repository does not allow updating assets: maven-releases (400)
```

*That failure is the system working. Bump the version and publish again.*

| Repository type | Overwrite allowed? | Why |
|---|---|---|
| Maven SNAPSHOT repo | Yes, by design | 1.5.0-SNAPSHOT means work in progress; each upload gets a timestamp |
| Maven release repo | No, set Disable redeploy | 1.4.1 must mean the same bytes forever |
| npm and PyPI registries | No, enforced by the registry | A published version or file name cannot be uploaded again |
| Container registry tags | Yes by default | Turn on tag immutability for release tags |

---

## 7. Esha's Releases, Done Properly

Six weeks after the bad Thursday, the release process looked like this.

1. **Merge to main:** CI builds `1.4.2-dev.88+9f2c771` and publishes it to a snapshot area for the test environment.
2. **Decide the bump:** the release owner walks the breaking, feature, fix questions. This one is a fix, so it becomes `1.4.2`.
3. **Tag the commit:** `git tag -a v1.4.2 -m "Fix route ETA rounding"` then `git push origin v1.4.2`.
4. **Let CI publish:** the tag workflow sets the version, builds and deploys `order-service-1.4.2.jar` to the release repository.
5. **Deploy by version:** the deployment job asks for `1.4.2` by name, never for latest.
6. **Verify:** `/actuator/info` on every instance reports `1.4.2`.

A month later a bad config shipped with `1.5.0`. Esha changed one value in the deploy job back to `1.4.2`, and all six instances were on the old build in under four minutes. The two hour scramble never happened again.

> 💡 **What changed**
> 
> The code, the servers and the repository were the same. What changed was that every build now had a permanent name tied to one commit, and the repository refused to let anyone reuse that name. Rollback became a lookup instead of an investigation.

---

## 8. Common Myths

**✅ Pros**

- Reality: SemVer is a promise to consumers about compatibility, so the bump is a design decision, not a counter.
- Reality: a commit SHA is unique but not ordered, so pair it with SemVer or a build number.
- Reality: any overwritten version breaks rollback and audit trails, even for internal services.
- Reality: tools can suggest the bump from commit messages, but someone still checks that a breaking change is labelled as one.

**❌ Cons**

- Myth: the version number just counts how many releases you have done.
- Myth: the commit SHA alone is a complete version.
- Myth: overwriting a version is fine if the service is internal.
- Myth: automated version tools remove the need for human judgement.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Shipping SNAPSHOT builds to production | The same version name points to different bytes over time | Deploy only release versions from a release repository |
| Typing the version by hand in pom.xml | Forgotten bumps, duplicate versions, mismatched tags | Derive the version from the Git tag in CI |
| Sorting versions as text | 1.10.0 appears older than 1.9.0 | Use a SemVer aware sort such as sort -V |
| Shallow clone in CI | git describe fails with no names found | Set fetch-depth: 0 or fetch tags explicitly |
| Using + in a Docker tag | docker tag rejects the reference as invalid | Swap + for - when turning a version into an image tag |
| Bumping PATCH for a removed field | Consumers upgrade blindly and break | Ask the breaking question first; that is a MAJOR bump |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is semantic versioning? | MAJOR.MINOR.PATCH, what each bump promises, pre-release and build metadata |
| Why should a published version be immutable? | Rollback, audit, reproducibility, caches assume the same bytes |
| SNAPSHOT versus release in Maven? | SNAPSHOT is mutable work in progress; release repos block redeploy |
| How does CI decide the version? | Git tag as source, git describe, run number and SHA for pre-releases |
| How do you know what version is running? | Version baked into the artifact, exposed by an info endpoint or image label |

#### A weak answer and a strong one

> We use version numbers like 1.2.3 and increase them whenever we release.

> We use SemVer for anything other teams consume. The version comes from a Git tag, CI strips the v and sets it in the build, and our Nexus release repo has redeploy disabled, so 1.4.1 can never mean two things. Builds between releases get 1.4.2-dev.88 plus the SHA. Each service reports its version on an info endpoint, which made our last rollback a four minute change.

---

## 11. Try This Today

This takes about 20 minutes on any machine with Git and Bash. Nothing needs a cloud account.

- **Create a repo:** `git init demo && cd demo`, make one commit, then tag it with `git tag -a v1.0.0 -m first`.
- **Describe it:** run `git describe --tags --always --dirty`, add a commit and run it again. Edit a file without committing and watch `-dirty` appear.
- **Compute versions:** save the next-version.sh script from section 4 and run it before and after tagging `v1.0.1`.
- **Sort correctly:** run `printf '1.10.0\n1.9.0\n1.2.0\n' | sort -V` and compare it with plain `sort`.
- **Bonus:** push the repo to GitHub, add the release workflow and push a tag. Watch the Actions tab pick up the version.

---

## 12. Key Takeaways

- Every build output needs a unique, permanent version tied to one exact commit.
- SemVer tells consumers about risk; commit SHAs and run numbers tell you where a build came from.
- Pre-releases sort before their release, and build metadata after a plus sign is ignored in comparisons.
- Derive the version from a Git tag in CI, stamp it inside the artifact and expose it at runtime.
- Make release repositories block overwrites, so a published version can never change.
- Next up is **Release Packages**, which shows how a versioned build gets bundled with checksums, release notes and everything else a real release needs.
