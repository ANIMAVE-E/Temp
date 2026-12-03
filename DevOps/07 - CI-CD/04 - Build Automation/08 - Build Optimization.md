# Build Optimization

*CI/CD › Build Automation*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-build-optimization

Aarav was a platform engineer at a lending fintech in Gurugram. The core ledger service was a Maven project with nine modules, and about 60 engineers opened pull requests against it every day. Each pull request build took around 18 minutes on GitHub Actions. Developers had a joke for it: push the code, go make chai, come back, still waiting.

The cost was not just patience. The company paid about ₹52,000 a month for extra runner minutes, and on release days the queue of builds pushed hotfixes back by an hour. When Aarav finally opened a full build log, three things stood out. Every build compiled and tested all nine modules even when only one file in the notifications module had changed. Maven ran on one CPU core while the runner had four. And the release job compiled everything a third time inside a Docker build, so the jar in production was not even the jar that had been tested.

![Map of this topic. A black header node labelled Build Optimization points to six parts in a dashed box. Measure first, where the minutes go. Build only what changed, with the Maven flags -pl and -amd. Build once, promote one artifact. Aarav's slow pipeline, 18 minutes down to 6. Parallel builds, use every CPU core. Interview questions, what they really ask.](../images/ci-cd-build-optimization/1796034450963-586260065.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Build Optimization Actually Means

> 💡 **In one line**
> 
> Build optimization is the practice of making the build step of a pipeline faster and cheaper by measuring where time goes, then doing less work, doing work in parallel and never doing the same work twice, without changing what the build produces.

The build step is where source code becomes something you can ship: a jar, a binary, a bundle of static files or a container image. In most pipelines it is also the slowest step, because it includes compiling and running tests. A faster build means faster feedback on pull requests, shorter release queues and a smaller runner bill.

There are only a few levers, and they apply to every language: **measure**, **build once**, **run in parallel**, **build only what changed** and **trim needless work**. Caching dependencies is the other big lever, and it gets its own topic next.

---

## 2. Measure Before You Change Anything

Guessing is how teams spend a week on the wrong fix. Maven already prints a timing per module at the end of every build, in the Reactor Summary. This was Aarav's build on a 4 vCPU GitHub hosted runner; your module names and times will differ.

```bash
./mvnw -B -ntp verify
```

*`-B` is batch mode for CI logs, and `-ntp` hides the long download progress lines.*

```plaintext
[INFO] Reactor Summary for ledger-parent 1.8.0-SNAPSHOT:
[INFO]
[INFO] ledger-parent ...................................... SUCCESS [  0.412 s]
[INFO] common ............................................. SUCCESS [ 41.208 s]
[INFO] ledger-domain ...................................... SUCCESS [ 58.731 s]
[INFO] ledger-persistence ................................. SUCCESS [01:52 min]
[INFO] payments-client .................................... SUCCESS [ 47.916 s]
[INFO] kyc-client ......................................... SUCCESS [ 39.604 s]
[INFO] notifications ...................................... SUCCESS [ 51.322 s]
[INFO] ledger-api ......................................... SUCCESS [03:06 min]
[INFO] ledger-batch ....................................... SUCCESS [01:37 min]
[INFO] reports ............................................ SUCCESS [01:06 min]
[INFO] ------------------------------------------------------------------------
[INFO] BUILD SUCCESS
[INFO] ------------------------------------------------------------------------
[INFO] Total time:  11:42 min
```

*The module times add up to the total, because the build ran one module after another.*

Other tools have the same idea. Gradle has `--scan` and `--profile`, npm builds can be wrapped in `time`, and GitHub Actions shows the duration of every step in the run summary. Write the numbers down before touching anything, so you can prove each change helped.

![How to decide what to optimise, top to bottom. Measure the build per step and per module, shown in black. A highlighted question asks where the biggest slice of time is, and says to fix that one first. It splits into three options side by side: downloading, fixed by caching dependencies; compiling and testing, fixed with parallel builds and building only what changed; and the same work repeated, fixed by building once and reusing. All three lead to a highlighted step: measure again and keep only real wins.](../images/ci-cd-build-optimization/1796034451679-84461793.png)

*Fix the biggest slice first, then measure again. Every lever in this lesson fits one of these three boxes.*

---

## 3. Build Once, Promote the Same Artifact

The most expensive waste is building the same commit more than once. Aarav's pipeline built the code on the pull request, again on merge, and again inside a multi stage Dockerfile at release. That is three builds, and the third one was never tested.

The fix is a rule: **build once, deploy many**. The merge to main produces one jar and one image, tagged with the commit SHA, and every environment deploys that exact image.

![Build once and promote, in two rows. First row: a merge to main creates commit a1b2c3d. Build and test once with mvn verify, highlighted. One artifact, shown in black: a jar and an image tagged a1b2c3d. Second row: staging deploys image a1b2c3d, then production deploys the same image with no rebuild.](../images/ci-cd-build-optimization/1796034452395-243630259.png)

*The image that passed tests in staging is the image that reaches production.*

The Dockerfile then only packages the jar the pipeline already built and tested.

```dockerfile
FROM eclipse-temurin:21-jre-jammy
WORKDIR /app
COPY ledger-api/target/ledger-api.jar app.jar
USER 10001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
```

*Dockerfile. Checked with hadolint. No Maven, no compile, so the image builds in seconds. The pom sets finalName so the jar has a fixed name.*

---

## 4. Parallel Builds Inside the Build Tool

Most build tools run on one core unless you ask. Modules that do not depend on each other, such as `payments-client` and `kyc-client`, can be built at the same time.

| Tool | Parallel option | What it means |
|---|---|---|
| Maven | -T 1C | One thread per CPU core, modules built in dependency order |
| Gradle | org.gradle.parallel=true | Independent projects run at the same time |
| make | make -j"$(nproc)" | One job per core |
| Go | go build ./... | Already parallel by default |
| Turborepo and Nx | turbo run build | Runs workspace tasks in parallel from the task graph |

Maven reads default options from `.mvn/maven.config`, one option per line, so every developer and every runner gets the same flags without remembering them.

```plaintext
-B
-ntp
-T 1C
```

*.mvn/maven.config at the repository root.*

```plaintext
[INFO] Using the MultiThreadedBuilder implementation with a thread count of 4
...
[INFO] BUILD SUCCESS
[INFO] Total time:  05:07 min (Wall Clock)
```

*The same build on the same 4 vCPU runner. Maven marks the total as wall clock time because modules overlapped.*

> **Note**
> 
> Parallel builds expose hidden problems: tests that share a fixed port, a temp folder or a database name will start failing at random. Give each test its own resources instead of turning parallel builds off.

---

## 5. Build Only What Changed

A pull request that touches one module does not need all nine tested. Maven can build a chosen list of modules with `-pl` and add the modules that depend on them with `-amd` (also make dependents), so anything the change could break is still tested. There is a catch: a dependent such as `ledger-api` also needs modules that did not change, and on a fresh runner those exist nowhere yet. So the script first compiles and installs everything without tests, which is quick with parallel builds, and then runs the real build only where it matters.

```bash
#!/usr/bin/env bash
set -euo pipefail

base="${BASE_REF:-origin/main}"

modules=$(git diff --name-only "$base"...HEAD | cut -d/ -f1 | sort -u | while read -r dir; do
  if [ -f "$dir/pom.xml" ]; then
    echo "$dir"
  fi
done | paste -sd, -)

if [ -z "$modules" ]; then
  echo "No single module changed, running the full build"
  ./mvnw verify
else
  echo "Changed modules: $modules"
  ./mvnw install -DskipTests
  ./mvnw -pl "$modules" -amd verify
fi
```

*ci/build-changed.sh. Checked with shellcheck. The base reference must be fetched, which the workflow does with full history. A change to the root pom.xml or to shared files matches no module folder, so it safely falls back to the full build.*

```plaintext
Changed modules: notifications
...
[INFO] notifications ...................................... SUCCESS [ 50.913 s]
[INFO] ledger-api ......................................... SUCCESS [03:04 min]
[INFO] ledger-batch ....................................... SUCCESS [01:35 min]
[INFO] ------------------------------------------------------------------------
[INFO] BUILD SUCCESS
[INFO] ------------------------------------------------------------------------
[INFO] Total time:  03:57 min (Wall Clock)
```

*The end of the log, trimmed, for a pull request that changed only notifications. Three modules are tested instead of ten, and ledger-api and ledger-batch still run because they depend on notifications. The install step before it took about 1 minute 50 seconds.*

Monorepo tools do the same at a larger scale. Turborepo and Nx work out affected packages from the dependency graph, and Bazel caches every build action by its inputs. The principle is identical: never rebuild what the change cannot touch.

---

## 6. Trim the Work in Each Build

| Technique | Typical saving | Watch out for |
|---|---|---|
| Stop running clean in CI | Seconds to minutes on persistent runners | Fresh hosted runners start clean anyway |
| Skip javadoc and source jars on pull requests | 30 seconds to 2 minutes | Keep them in the release build |
| Split fast and slow tests | Feedback in minutes | Run the slow suite before merge |
| Skip CI for docs only changes | Whole runs | Make sure required checks still report |
| Cancel outdated runs on new pushes | Runner minutes on busy repos | Never cancel runs on main |
| Bigger runner for heavy builds | Often half the time | Costs more per minute, so measure |

Each of these is small alone. Together with parallel and changed only builds they are what turn a 20 minute pipeline into a 5 minute one.

---

## 7. Aarav's Pipeline, Rebuilt

Here is the workflow Aarav shipped. Dependency caching uses the built in option of setup-java, which the next topic explains in depth.

```yaml
name: ledger-ci

on:
  pull_request:
    paths-ignore:
      - "docs/**"
      - "**/*.md"
  push:
    branches: [main]

concurrency:
  group: ci-${{ github.ref }}
  cancel-in-progress: ${{ github.event_name == 'pull_request' }}

permissions:
  contents: read

jobs:
  build:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - uses: actions/setup-java@v4
        with:
          distribution: temurin
          java-version: "21"
          cache: maven

      - name: Build changed modules
        env:
          BASE_REF: origin/${{ github.base_ref || 'main' }}
        run: ./ci/build-changed.sh

      - uses: actions/upload-artifact@v4
        if: github.event_name == 'push'
        with:
          name: ledger-api-${{ github.sha }}
          path: ledger-api/target/ledger-api.jar
          retention-days: 14
```

*.github/workflows/ci.yml. Checked with actionlint. On main the diff is empty, so the script runs the full build and the jar is uploaded once for the release jobs.*

- **paths-ignore:** a pull request that only changes docs or Markdown does not start a build at all.
- **concurrency:** a new push to the same pull request cancels the older run, but runs on main are never cancelled.
- **fetch-depth: 0:** full history, so `git diff` can compare against the base branch.
- **upload-artifact:** the tested jar is stored once and the image and deploy jobs download it instead of rebuilding.

The steps Aarav followed, in order:

1. **Measured** one week of runs and wrote down step and module times.
2. **Moved to build once:** the Dockerfile copies the tested jar, and staging and production deploy the same image tag.
3. **Turned on parallel builds** with `-T 1C` in `.mvn/maven.config` and fixed two tests that shared a port.
4. **Built only changed modules** on pull requests with `-pl` and `-amd`, after a quick install without tests.
5. **Trimmed the rest:** docs only changes skipped, stale runs cancelled.
6. **Measured again** for a week and kept every change that showed a real gain.

```plaintext
Metric                          Before        After
Typical pull request build      18 min        6 min
Builds per release              3             1
Runner bill per month           ₹52,000       ₹19,000
```

*Numbers Aarav shared in the team channel, averaged over one week before and one week after.*

> 💡 **What changed**
> 
> The code did not get smaller and the runners did not get faster. The pipeline simply stopped repeating work: one build per commit, only the modules a change can affect, and all four cores busy instead of one.

---

## 8. Common Myths

**✅ Pros**

- Reality: measuring first usually shows one or two steps eating most of the time.
- Reality: changed only builds with -amd still test every module that depends on the change.
- Reality: building once makes releases safer, because production runs the artifact that was tested.
- Reality: a bigger runner helps only when the build is CPU bound, not when it waits on downloads.

**❌ Cons**

- Myth: every step is a little slow, so you have to optimise everything.
- Myth: building only changed modules means skipping tests that matter.
- Myth: rebuilding for each environment is safer because each build is fresh.
- Myth: paying for a larger runner always fixes a slow build.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Optimising without numbers | Days spent on a step that takes 20 seconds | Read the per step and per module times first |
| Rebuilding for every environment | Production runs code that was never tested | Build once and promote the same artifact |
| Using -pl without -amd | A dependent module breaks and nobody notices | Add -amd so dependents are tested too |
| Turning off parallel builds when tests fail | The build stays slow and the flaky tests remain | Give each test its own port, folder and data |
| Cancelling in progress runs on main | A release build is killed halfway | Cancel only pull request runs |
| Using -DskipTests to go faster | Bugs reach main | Split fast and slow tests instead |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to see whether you think in numbers or in guesses.

| Question | What a strong answer includes |
|---|---|
| Our build takes 25 minutes. Where do you start? | Measure per step and per module, then fix the biggest slice |
| What does build once, deploy many mean? | One versioned artifact per commit, promoted through every environment |
| How do you build only what changed in a monorepo? | Diff against the base branch, map files to modules, build dependents too |
| What risks come with parallel builds? | Shared ports, folders or databases between tests, and how to isolate them |
| When does a bigger runner help? | When the build is CPU or memory bound, proved by measurement |

#### A weak answer and a strong one

> I would add caching and maybe skip some tests so the build runs faster.

> First I would read the per module timings and the step durations for a week of runs. In my last team the biggest waste was building the same commit three times, so we moved to one build on merge and promoted the same image tag. Then we added -T 1C, tested only changed modules and their dependents with -pl and -amd on pull requests, and cancelled stale runs. Pull request builds went from 18 minutes to 6, and the runner bill dropped by more than half.

The strong answer starts with measurement, names exact techniques with their trade offs and ends with numbers.

---

## 11. Try This Today

You need Git, a JDK and a free GitHub account. It takes about 40 minutes.

1. Clone any open source multi module Maven project and run `./mvnw -B -ntp verify` (or `mvn` if it has no wrapper). Save the Reactor Summary.
2. Run it again with `-T 1C` and compare the wall clock total.
3. Run `./mvnw install -DskipTests`, change one file in a module and build with `-pl that-module -amd verify`. Note which modules ran.
4. Copy `build-changed.sh` from section 5 into a fork and run it on a branch with one changed module.
5. Add the workflow from section 7 to the fork and compare the step durations of two runs in the Actions tab.

---

## 12. Key Takeaways

- Measure per step and per module before changing anything, then fix the biggest slice first.
- Build each commit once and promote the same artifact to every environment.
- Turn on parallel builds such as Maven -T 1C, and fix tests that share resources.
- On pull requests, test only changed modules plus the ones that depend on them.
- Skip docs only runs, cancel stale pull request runs and keep the full build for main.
- Next up is **Dependency Caching**, which covers the other big lever: keeping Maven, npm, pip and Go downloads between runs with the right cache keys.
