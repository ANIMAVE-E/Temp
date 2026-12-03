# Save-artifacts

*OpenShift › Source-to-Image*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-save-artifacts

Samar was the only DevOps engineer at an edtech company in Pune that ran its whole platform on an OpenShift cluster. The main backend, a Spring Boot service called `payments-api`, was built with Source-to-Image from the company's own Java builder image. Every build pulled about 380 MB of Maven dependencies from the internal Nexus server, and every build took 11 minutes. With 40 builds a day across feature branches, developers were spending more time waiting for builds than reviewing code.

Samar read that S2I can reuse dependencies from the previous image, set `incremental: true` on the BuildConfig, and started a build. It still took 11 minutes. The build log had a warning near the top, and further down Maven was downloading the same 3,100 jar files it had downloaded an hour earlier. The problem was one small script in the builder image called `save-artifacts`, and a single `echo` line inside it.

![Map of this topic. A black header node reads Save-artifacts and points to six parts. The tar contract: only a tar on stdout. Where it lives: .s2i/bin or the image. Restoring in assemble: reading /tmp/artifacts. What to save: Maven, npm and pip caches. Testing it locally: podman run and tar -tv. Interview questions: what they really ask.](../images/openshift-save-artifacts/1796025618344-803811527.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Save-artifacts Actually Is

> 💡 **In one line**
> 
> save-artifacts is an optional S2I script that runs inside the previous application image, packs reusable build inputs such as downloaded dependencies into a tar archive, and writes that archive to standard output so the next build can start with them already in place.

S2I has a small set of scripts. `assemble` builds the app, `run` starts it, `usage` prints help, and `save-artifacts` exists for one reason: speed. It is the only script that runs against the *old* image instead of the new source.

Without it, every S2I build starts from an empty dependency cache. With it, and with incremental builds switched on, a Java build skips most of the download step, a Node build can skip most of `npm install`, and a Python build reuses its pip cache.

| S2I script | Required? | Runs in | Job |
|---|---|---|---|
| assemble | Yes | The new build container | Install dependencies and build the app |
| run | Yes | The running app container | Start the application |
| save-artifacts | No | The previous app image | Stream reusable files as a tar |
| usage | No | The builder image | Print how to use the builder image |
| test/run | No | A test container | Check the builder image works |

---

## 2. The Contract: A Tar Stream on Stdout

The whole design rests on one rule. Whatever `save-artifacts` prints to standard output must be a valid tar archive and nothing else. S2I captures that stream, unpacks it and places the files under `/tmp/artifacts` in the new build container. The `assemble` script then decides what to do with them.

![Flow in two rows. Top row from left to right: the previous app image, payments-api:latest. save-artifacts runs inside that image, highlighted in yellow. A tar stream is written to stdout, also in yellow. The tar stream feeds the bottom row: the files land in /tmp/artifacts in the new build, then assemble restores them and builds, and the result is a new app image built in minutes, shown in black.](../images/openshift-save-artifacts/1796025619156-560727888.png)

*save-artifacts reads the old image. assemble reads what it produced.*

Any log line printed to stdout lands in the middle of the archive and breaks it. Progress messages belong on standard error, which S2I shows in the build log without touching the tar. This is exactly what broke Samar's builds. Here is the script that was baked into the company's Java builder image:

```bash
#!/bin/bash
set -euo pipefail
echo "---> Saving artifacts"
cd "${HOME}"
tar -cf - .m2
```

*The bug: the echo writes 22 bytes of text to stdout before the tar data starts.*

The archive that reached the new build started with the text `---> Saving artifacts`, which is not a tar header. Unpacking failed, S2I logged a warning and carried on with a clean build, which is why nothing crashed and nothing got faster.

---

## 3. Where the Script Lives and How S2I Finds It

S2I looks for each script in a fixed order and uses the first one it finds:

1. **The build configuration:** a URL set in `spec.strategy.sourceStrategy.scripts` on the BuildConfig.
2. **Your source repository:** an executable file at `.s2i/bin/save-artifacts`.
3. **The builder image:** the directory named by the image label `io.openshift.s2i.scripts-url`, for example `image:///usr/libexec/s2i`.

Most Red Hat and Software Collections builder images keep their scripts under `/usr/libexec/s2i`, but some images use a different path. Do not guess; read the label:

```bash
podman inspect --format '{{ index .Config.Labels "io.openshift.s2i.scripts-url" }}' quay.io/edtech/java-builder:21
```

*Run this on your laptop against the builder image your BuildConfig uses.*

```plaintext
image:///usr/libexec/s2i
```

One detail surprises people. Because `save-artifacts` runs inside the *previous application image*, that final image must still contain a shell, the `tar` binary and the files you want to save. Teams that strip the application image down too far break incremental builds without noticing.

---

## 4. Writing a Correct Save-artifacts for Maven

Samar replaced the broken script by adding a fixed version to the application repository at `.s2i/bin/save-artifacts`, which overrides the one in the builder image without rebuilding the image.

```bash
#!/bin/bash
set -euo pipefail
cd "${HOME}"
if [ -d .m2/repository ]; then
  echo "---> Saving Maven repository" >&2
  tar -cf - .m2/repository
fi
```

*The log message goes to stderr with >&2, so stdout carries only tar data. If there is nothing to save, the script prints nothing at all, which S2I accepts.*

Mark it executable before committing, or S2I will skip it:

```bash
chmod +x .s2i/bin/save-artifacts
git add .s2i/bin/save-artifacts
git commit -m "Fix save-artifacts stdout"
```

#### The other half: restoring in assemble

Saving is only useful if `assemble` picks the files up. Samar's custom assemble checks `/tmp/artifacts` first and moves the repository into place before Maven runs:

```bash
#!/bin/bash
set -euo pipefail
if [ -d /tmp/artifacts/.m2/repository ]; then
  echo "---> Restoring Maven repository from the previous build"
  mkdir -p "${HOME}/.m2"
  mv /tmp/artifacts/.m2/repository "${HOME}/.m2/"
fi
echo "---> Building with Maven"
cd /tmp/src
mvn -B -DskipTests -Dmaven.repo.local="${HOME}/.m2/repository" package
cp target/payments-api.jar /deployments/app.jar
```

*Paths inside the tar are relative, so .m2/repository in the archive becomes /tmp/artifacts/.m2/repository.*

> **Note**
> 
> If your builder image already has a good save-artifacts and you only want to add logging, keep it simple: write a small .s2i/bin/save-artifacts that runs the original script by its full path, such as /usr/libexec/s2i/save-artifacts, and send your own messages to stderr.

---

## 5. What to Save for Each Stack

Save things that are slow to download and safe to reuse. Leave out anything that depends on the source code you are about to build.

| Stack | Save | Typical size | Do not save |
|---|---|---|---|
| Java with Maven | ~/.m2/repository | 200 MB to 1 GB | target/, settings.xml with passwords |
| Java with Gradle | ~/.gradle/caches | 300 MB to 1.5 GB | build/, gradle.properties with tokens |
| Node.js | node_modules or the npm cache | 100 MB to 800 MB | .npmrc with an auth token |
| Python | the pip cache directory | 50 MB to 500 MB | virtualenvs built for another Python version |
| Go | the module cache under GOPATH | 100 MB to 1 GB | compiled binaries |

![Decision diagram from top to bottom. A black node asks about a folder in the old image: should it go in the tar? A yellow check asks: downloaded and safe, meaning would the next build fetch it again? If yes, save it, for example .m2, node_modules or the pip cache, in white. If no, leave it out, for example target/, secrets and logs, in grey.](../images/openshift-save-artifacts/1796025619930-748957275.png)

*If the next build would download it again anyway, save it. If it came from this source code, do not.*

A Node version of the script looks almost the same. The sclorg Node.js builder images ship one along these lines:

```bash
#!/bin/bash
set -euo pipefail
cd "${HOME}"
if [ -d node_modules ]; then
  tar -cf - node_modules
fi
```

*Saving node_modules works well when package-lock.json rarely changes. When it does change, npm still reconciles the folder against the lock file.*

---

## 6. Testing It Locally Before You Trust It

You do not need a cluster to check a save-artifacts script. Run it against the last good application image and pipe the output straight into `tar`. If tar can list it, S2I can unpack it.

```bash
podman pull image-registry.example.com/payments/payments-api:latest
podman run --rm image-registry.example.com/payments/payments-api:latest /usr/libexec/s2i/save-artifacts | tar -tvf - | head -4
```

*Pull the image from wherever your cluster pushes it. Your registry host will differ.*

With the broken script, GNU tar on a Linux laptop prints this and gives up:

```plaintext
tar: This does not look like a tar archive
tar: Skipping to next header
tar: Exiting with failure status due to previous errors
```

With the fixed script, the message goes to the terminal through stderr and the listing is clean. Your file names and dates will differ:

```plaintext
---> Saving Maven repository
drwxr-xr-x 1001/0           0 2026-11-27 10:14 .m2/repository/
drwxr-xr-x 1001/0           0 2026-11-27 10:14 .m2/repository/org/
drwxr-xr-x 1001/0           0 2026-11-27 10:15 .m2/repository/org/springframework/
```

To see how big the archive is, pipe it to `wc -c` instead. Samar's came to about 398 MB, which is 398 MB that no longer had to cross the network on every build.

---

## 7. Samar's Builds, Fixed Properly

1. **Read the warning:** the build log said saving the previous artifacts failed and a clean build would run.
2. **Reproduce it:** `podman run` plus `tar -tvf -` showed the archive started with plain text.
3. **Fix the script:** a new `.s2i/bin/save-artifacts` in the repo, with the echo sent to stderr.
4. **Restore in assemble:** move `/tmp/artifacts/.m2/repository` into `$HOME/.m2` before Maven runs.
5. **Start a build:** `oc start-build payments-api -n payments --follow` and watch for the restore message from assemble.
6. **Measure:** `oc get builds` showed the duration drop from 11 minutes to 3 minutes 40 seconds.

```bash
oc get builds -n payments
```

*On an OpenShift 4 cluster the output looks like this; your build names and times will differ.*

```plaintext
NAME             TYPE     FROM          STATUS     STARTED          DURATION
payments-api-41  Source   Git@7c1e9a2   Complete   3 hours ago      11m2s
payments-api-42  Source   Git@7c1e9a2   Complete   2 hours ago      10m58s
payments-api-43  Source   Git@b04d1f5   Complete   12 minutes ago   3m40s
```

> 💡 **What changed**
> 
> Samar did not touch Maven, Nexus or the cluster. The only change was making the save-artifacts output a clean tar and teaching assemble to use it. Forty builds a day at seven minutes saved each is more than four and a half hours of developer waiting gone every day.

The builder image owners later fixed the script in the image itself, so every team using `java-builder:21` got the speed up, and Samar deleted the override from the repository.

---

## 8. Common Myths

**✅ Pros**

- Reality: it only runs when incremental builds are switched on for that build.
- Reality: stdout must be pure tar data; logs belong on stderr.
- Reality: it reads the previous image, so the first build of a new BuildConfig is always a full build.
- Reality: it can be overridden per repository with .s2i/bin without touching the builder image.

**❌ Cons**

- Myth: adding the script is enough to make every build faster.
- Myth: any output from the script is fine because S2I filters it.
- Myth: an incremental build is fast even on its very first run.
- Myth: you must rebuild the builder image to change the script.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Printing log lines to stdout | The tar is corrupt and S2I falls back to a clean build | Send every message to stderr with >&2 |
| Forgetting chmod +x | S2I ignores the script and uses the image default | Commit the file with the executable bit set |
| Saving target/ or build/ | Stale compiled classes leak into the new build | Save only downloaded dependencies |
| Saving files with credentials | Tokens travel from image to image | Keep settings.xml and .npmrc out of the final image |
| Not restoring in assemble | The tar is unpacked but never used | Check /tmp/artifacts at the start of assemble |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does save-artifacts do? | Runs in the previous image, streams a tar of reusable files to stdout |
| Where does the new build find those files? | Unpacked under /tmp/artifacts for assemble to restore |
| How does S2I choose which script to use? | BuildConfig scripts URL, then .s2i/bin, then the image label |
| Why did an incremental build not speed up? | Script missing, corrupt tar, or assemble not restoring |
| What should never be saved? | Build output tied to old source and any secrets |

#### A weak answer and a strong one

> save-artifacts is a script that saves the artifacts of the build so they can be used later.

> save-artifacts is an optional S2I script that runs inside the previous application image during an incremental build. It must write only a tar archive to stdout, for example of ~/.m2/repository, and S2I unpacks that into /tmp/artifacts in the new build, where assemble moves it into place. I once fixed a builder image where an echo on stdout corrupted the tar, and builds dropped from 11 minutes to under 4.

The strong answer names where the script runs, the stdout contract, the /tmp/artifacts handoff and a real failure. That is the level of detail interviewers look for on S2I questions.

---

## 11. Try This Today

You can practise the whole save and restore loop on your laptop in about 20 minutes, with no cluster and no cost.

- **Get a builder image:** `podman pull registry.access.redhat.com/ubi9/nodejs-20`, which is free to pull without a login.
- **Find its scripts:** read the `io.openshift.s2i.scripts-url` label with `podman inspect` and list that folder with `podman run --rm IMAGE ls -l` plus the path.
- **Read the script:** `podman run --rm IMAGE cat` plus the path to `save-artifacts`, and check that every log line goes to stderr.
- **Break it on purpose:** write a script that echoes to stdout before `tar -cf -`, pipe it into `tar -tvf -` and read the error.
- **Fix it:** add `>&2` to the echo and confirm the listing is clean.

---

## 12. Key Takeaways

- save-artifacts runs inside the previous application image, not the new source.
- Its stdout must be a tar archive and nothing else; send messages to stderr.
- The files land in /tmp/artifacts, and assemble must move them into place.
- Save downloaded dependencies, never compiled output or credentials.
- Test it locally with podman run piped into tar -tvf - before trusting it.
- Next up is **Incremental builds**, which shows how to switch on, measure and safely reset the builds that use this script.
