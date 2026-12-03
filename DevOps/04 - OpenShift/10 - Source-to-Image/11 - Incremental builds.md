# Incremental builds

*OpenShift › Source-to-Image*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-incremental-builds

Ahana ran the platform team at a logistics startup in Gurugram. Eighteen Node.js services, from shipment tracking to driver payouts, were built with Source-to-Image on an OpenShift cluster. Every merge to `main` fired a GitHub webhook and started a build, and every build spent about six of its eight minutes inside `npm install`, pulling roughly 410 packages from the npm registry again and again.

On sale days the merges piled up. At 6 PM one Friday there were 25 builds queued, the two build nodes were pinned at 100% CPU, and a hotfix for the tracking page took 47 minutes to reach production. Customers saw a blank map for most of that time. Ahana knew that S2I could reuse the previous image's dependencies. Switching it on turned out to be one line. Making it safe took a little more thought.

![Map of this topic. A black header node reads Incremental builds and points to six parts. How a build reuses: old image, new source. Switching it on: incremental: true. Measuring the gain: oc get builds. Stale caches: when reuse goes wrong. Trade offs: speed versus image size. Interview questions: what they really ask.](../images/openshift-incremental-builds/1796025787527-41518210.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Incremental Build Is

> 💡 **In one line**
> 
> An incremental build is an S2I build that, before assembling the new source, pulls the previous output image, runs its save-artifacts script to extract reusable files such as dependencies, and hands them to assemble so the build only has to fetch what changed.

A normal S2I build is a *clean* build. It starts from the builder image, copies in your source and installs everything from scratch. That is predictable, but it repeats the same downloads every time.

An incremental build keeps that predictability for your code and changes only one thing: the dependency cache from last time is offered to the new build. Your source is always fresh. What gets reused is decided entirely by the `save-artifacts` script and by how `assemble` treats `/tmp/artifacts`, which you met in the previous topic.

---

## 2. How an Incremental Build Runs

When a build starts with incremental mode on, OpenShift follows a short sequence before your assemble script even runs.

![Flow of an incremental build from top to bottom. oc start-build or a webhook fires. A yellow check asks whether the previous image exists by looking at the output tag. If no, because this is the first build, a grey node shows a full build with no cache. If yes, save-artifacts runs inside that image, in yellow. The bottom row runs left to right: the files land in /tmp/artifacts and are handed to assemble, assemble installs only the gaps, and the new image tracking-api:latest is pushed, shown in black.](../images/openshift-incremental-builds/1796025788331-970872971.png)

*The previous output image is the cache. No previous image, no cache.*

1. **Find the previous image:** the image currently behind the BuildConfig's output tag, here `tracking-api:latest`.
2. **Check it can help:** if the image does not exist yet, or the builder offers no `save-artifacts` script, the build simply runs clean.
3. **Extract:** run `save-artifacts` inside the old image and capture the tar stream it writes.
4. **Inject:** unpack that stream into `/tmp/artifacts` in the new build container.
5. **Assemble:** the assemble script restores what it trusts, installs the rest and builds the app.
6. **Push:** the new image goes to the output tag and becomes the cache for the next build.

> **Note**
> 
> Incremental mode never fails a build on its own. If anything in the extract step goes wrong, S2I falls back to a clean build. That is friendly, but it also means a broken cache can hide for weeks. Always check build durations, not just build status.

---

## 3. Switching It On

Incremental mode lives on the source strategy of the BuildConfig. Here is the tracking service after Ahana's change:

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: tracking-api
  namespace: logistics
spec:
  source:
    git:
      uri: https://github.com/example/tracking-api.git
      ref: main
  strategy:
    sourceStrategy:
      from:
        kind: ImageStreamTag
        name: nodejs:20-ubi9
        namespace: openshift
      incremental: true
  output:
    to:
      kind: ImageStreamTag
      name: tracking-api:latest
  triggers:
    - type: ImageChange
      imageChange: {}
    - type: GitHub
      github:
        secretReference:
          name: tracking-api-webhook
```

*`incremental: true` is the only new line. The ImageChange trigger rebuilds whenever the builder image tag moves, which matters in section 5.*

For eighteen services, editing YAML by hand was slow, so Ahana patched them from the terminal and then checked one:

```bash
oc patch bc/tracking-api -n logistics --type=merge -p '{"spec":{"strategy":{"sourceStrategy":{"incremental":true}}}}'
oc get bc/tracking-api -n logistics -o jsonpath='{.spec.strategy.sourceStrategy.incremental}{"\n"}'
```

```plaintext
buildconfig.build.openshift.io/tracking-api patched
true
```

You can also override the setting for a single build without touching the BuildConfig. This is the switch you reach for when a cache looks suspicious:

```bash
oc start-build tracking-api -n logistics --incremental=false --follow
```

*Runs one clean build. The next normal build goes back to the BuildConfig setting.*

| Requirement | Why it matters | How to check |
|---|---|---|
| A previous output image | It is the only source of the cache | oc get istag tracking-api:latest |
| A save-artifacts script | Without it there is nothing to extract | Read the builder image's scripts-url label |
| An assemble that restores | Unpacked files are useless if ignored | Look for a restore message in the build log |
| Pull access to the output image | The build must read the previous image | Works by default with the internal registry |
| Shell and tar in the app image | save-artifacts runs inside it | podman run the image with ls and tar |

---

## 4. Measuring the Gain

Do not trust a feeling that builds are faster. Compare durations before and after:

```bash
oc get builds -n logistics -l buildconfig=tracking-api
```

*On an OpenShift 4 cluster the output looks like this; your names and times will differ.*

```plaintext
NAME              TYPE     FROM          STATUS     STARTED          DURATION
tracking-api-87   Source   Git@1f9c3e0   Complete   2 hours ago      8m12s
tracking-api-88   Source   Git@1f9c3e0   Complete   90 minutes ago   7m58s
tracking-api-89   Source   Git@a6d2b41   Complete   20 minutes ago   2m31s
```

Builds 87 and 88 ran before the change. Build 89 is the first incremental one, and it reused build 88's image as its cache. Then read the log of a fast build to confirm the cache was actually used. The restore message comes from the builder image's assemble script, so its exact wording depends on the image:

```bash
oc logs build/tracking-api-89 -n logistics | grep -E 'Restoring|added|audited'
```

```plaintext
---> Restoring build artifacts ...
added 3 packages, and audited 412 packages in 9s
```

Three new packages instead of 412 is the whole story in one line. Across eighteen services, Ahana's queue on the next sale day never went above six builds.

---

## 5. When the Cache Goes Stale

Two weeks later a developer moved the driver payouts service from `nodejs:18-ubi9` to `nodejs:20-ubi9` by editing its BuildConfig, and started a build. It was fast, it was green, and every new pod crashed on start.

![Failure chain from top to bottom. The builder image is updated from Node 18 to Node 20. An incremental build, in yellow, restores the old node_modules. npm sees nothing to do, in yellow, so the native module is not rebuilt. Pods crash with a NODE_MODULE_VERSION error, shown in black.](../images/openshift-incremental-builds/1796025789174-767070557.png)

*Reuse is only safe when the thing being reused still matches the toolchain.*

```plaintext
Error: The module '/opt/app-root/src/node_modules/better-sqlite3/build/Release/better_sqlite3.node'
was compiled against a different Node.js version using
NODE_MODULE_VERSION 108. This version of Node.js requires
NODE_MODULE_VERSION 115.
```

Node 18 uses module version 108 and Node 20 uses 115. The cached native module had been compiled for the old runtime, and because `package-lock.json` had not changed, npm saw no reason to rebuild it. The quick fix was one clean build with `--incremental=false`. The lasting fix was an `.s2i/bin/assemble` that throws the cache away when the runtime changes, then calls the image's own assemble:

```bash
#!/bin/bash
set -euo pipefail
current="$(node --version)"
marker=/tmp/artifacts/node_modules/.built-with
if [ -d /tmp/artifacts/node_modules ] && [ "$(cat "${marker}" 2>/dev/null)" != "${current}" ]; then
  echo "---> Cached node_modules not built with ${current}, discarding"
  rm -rf /tmp/artifacts/node_modules
fi
/usr/libexec/s2i/assemble
echo "${current}" > "${HOME}/node_modules/.built-with"
```

*The marker file travels inside node_modules, so save-artifacts carries it to the next build automatically.*

> 💡 **The rule Ahana wrote on the team wiki**
> 
> A cache is only as good as its key. If the runtime, the builder image or the lock file changes in a way the cache does not notice, force a clean build. Incremental builds are for routine code changes, not for platform upgrades.

---

## 6. Trade Offs and Alternatives

Incremental S2I works because the dependencies stay inside the final application image. That is also its cost: the image carries a full dependency tree, and the cache can only be as small as the image. Compare it with other ways teams speed up builds on OpenShift:

| Approach | Where the cache lives | Good at | Watch out for |
|---|---|---|---|
| Clean S2I build | Nowhere | Predictable, reproducible output | Slow, repeats every download |
| Incremental S2I build | Inside the previous app image | Big savings with one line of YAML | Stale caches, larger images |
| Docker strategy with a dependency layer first | Image layers, if the build host still has them | Fine grained reuse per layer | Reuse depends on where the build runs |
| OpenShift Pipelines with a cache workspace | A persistent volume | Shared cache across many pipelines | You manage the volume and its cleanup |
| A local registry proxy such as Nexus | A repository manager in the cluster or network | Faster downloads for every build | Still installs everything each time |

These are not either or. Ahana's team kept the Nexus proxy for npm, so even clean builds were faster, and used incremental builds on top for the everyday merges.

---

## 7. Myth vs Reality

**✅ Pros**

- Reality: your source is always fresh; only what save-artifacts streams is reused.
- Reality: a broken cache falls back to a clean build, so watch durations, not status.
- Reality: runtime upgrades need a clean build or a cache key check in assemble.
- Reality: the first build of a new BuildConfig is always a full build.

**❌ Cons**

- Myth: incremental builds reuse old code and can ship stale features.
- Myth: if the build is green, the cache must be working.
- Myth: once switched on, incremental builds are safe forever.
- Myth: incremental mode makes every build fast, including the first one.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Turning it on and never measuring | A silent fallback means no gain at all | Compare oc get builds durations before and after |
| Reusing caches across runtime upgrades | Native modules or jars mismatch and pods crash | Run one build with --incremental=false after upgrades |
| Caching build output | Old compiled files mix with new source | Cache only downloaded dependencies |
| Ignoring image size | Every image carries the full dependency tree | Check image size and prune dev dependencies |
| Debugging a weird build forever | Hours lost chasing a poisoned cache | Rule out the cache first with a clean build |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an incremental S2I build? | Reuses artifacts from the previous image via save-artifacts |
| How do you enable it? | incremental: true under sourceStrategy, or --incremental on oc start-build |
| Why was the first incremental build slow? | The previous image did not exist or had no usable cache yet |
| A fast green build crashes at runtime. Why? | Stale cache from an older runtime; force a clean build |
| What is the cost of incremental builds? | Larger images and the risk of stale caches |

#### A weak answer and a strong one

> Incremental builds only build the parts of the code that changed, so they are faster.

> An incremental S2I build pulls the previous output image, runs its save-artifacts script and puts the result in /tmp/artifacts, so assemble can reuse things like node_modules or the Maven repository. The source is always fresh. You enable it with incremental: true on the source strategy. I cut our Node builds from eight minutes to two and a half this way, and I force a clean build with --incremental=false after runtime upgrades, because a stale native module once crashed every pod.

The weak answer is wrong in an important way: S2I never reuses your code, only cached artifacts. The strong answer gets the mechanism right, shows a measured result and shows the candidate knows the failure mode.

---

## 10. Try This Today

The free Developer Sandbox for Red Hat OpenShift gives you a project for 30 days, which is enough to see incremental builds work end to end.

- **Create a build:** `oc new-build nodejs~https://github.com/sclorg/nodejs-ex --name=demo` and wait for it to finish.
- **Turn on incremental mode:** use the `oc patch` command from section 3 on `bc/demo`.
- **Build twice more:** `oc start-build demo --follow`, then again, and note each duration.
- **Compare:** run `oc get builds` and read the logs for the restore message.
- **Force a clean build:** `oc start-build demo --incremental=false --follow` and compare that duration too.

---

## 11. Key Takeaways

- An incremental build reuses what save-artifacts extracts from the previous output image; the source is always fresh.
- Enable it with incremental: true under sourceStrategy, or per build with oc start-build --incremental.
- Failures in the reuse step fall back to a clean build, so measure durations to know it works.
- Runtime or builder upgrades can poison the cache; a clean build or a version check in assemble fixes it.
- The trade off is larger images and cache hygiene in exchange for much faster everyday builds.
- Next up is **OpenShift networking architecture**, which shows how pods, services, routes and nodes are wired together inside a cluster.
