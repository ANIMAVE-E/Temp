# Build failures

*OpenShift › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-build-failures

Esha was a platform engineer at an online grocery company in Pune. Every night at 1 AM, OpenShift ran about 120 builds for 40 services so that QA could test fresh images at 9 AM. For two weeks, 10 to 15 of those builds failed every night, and never the same ones. A cart service build failed on Monday and passed on Tuesday. A payment build failed on Wednesday with a completely different message.

The developers had a routine. They came in, saw red builds, clicked *Start build* again and waited 9 minutes. Most reruns passed, so everyone called it flaky and moved on. But the QA start slipped to 11 AM every day, and the team was losing close to 2 hours of testing daily. Esha's manager asked for a real answer by Friday. Esha stopped looking at single builds and started looking at patterns. By the next Monday the nightly run was clean, and it stayed clean for the next 10 nights.

![Map of this topic. A black header node, Build failures, points to six parts. Steady or flaky: sort failures first. Evicted builds: node disk runs out. Reasons that hide: beyond the usual list. Output and context: image streams and folders. Pipeline builds: buildah in Tekton. Interview questions, what they really ask.](../images/openshift-build-failures/1796028705110-915188396.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Build Failure Really Tells You

> 💡 **In one line**
> 
> A build failure in OpenShift is a Build object that ended in the Failed or Error phase with a status reason, and fixing it well means knowing whether that reason repeats every run or changes from run to run.

The previous lesson gave you a triage order for one red build: phase, reason, then the stage in the log. That works when you are looking at one build. This lesson is about the harder case: many builds, failing on and off, with reasons that do not appear in the usual top five.

A Build object keeps its `status.phase`, `status.reason` and `status.message` even after the pod is gone, as long as the build is kept in history. That history is your evidence. Delete it, or keep too little of it, and every failure looks like a one time accident.

> One failed build is a bug. Ten failed builds with ten different stories is usually one problem underneath.

---

## 2. Steady Failures and Flaky Failures

The first question Esha asked was not "why did this build fail" but "does this build always fail the same way". The answer splits the work into two very different paths.

![Decision flow from top to bottom. A black node, builds failing at night, leads to a yellow question: same reason every run? If yes, it is a steady failure caused by config, code or a secret, so fix the BuildConfig or the source repo. If no, it is a flaky failure, highlighted yellow, caused by nodes, disk or memory, so check events and nodes for Evicted, OOM and timeouts. Both paths end at a black node: one rebuild to prove it.](../images/openshift-build-failures/1796028705821-273346825.png)

*Steady failures live in your config. Flaky failures live in the cluster around the build.*

- **Steady:** the same BuildConfig fails with the same reason every time. A wrong context folder, a missing image stream or a broken test. Rerunning never helps.
- **Flaky:** reasons change, or the same build passes on a rerun. That points to something shared: node disk, memory pressure, a slow mirror, or too many builds at once.

Esha wrote a small script that counts failures per BuildConfig and reason across the whole history, not just today.

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:?usage: build-flaky.sh <namespace>}"

oc get builds -n "$ns" \
  -o jsonpath='{range .items[*]}{.metadata.labels.openshift\.io/build-config\.name}{"\t"}{.status.phase}{"\t"}{.status.reason}{"\n"}{end}' |
  awk -F'\t' '$2 == "Failed" || $2 == "Error" { print $1 "\t" $3 }' |
  sort | uniq -c | sort -rn
```

*build-flaky.sh: every build carries the `openshift.io/build-config.name` label, so failures can be grouped by BuildConfig and reason.*

On Esha's OpenShift 4.16 cluster the output looked like this; your names and counts will differ.

```plaintext
      6 cart-web	BuildPodEvicted
      5 search-web	BuildPodEvicted
      4 offers-web	BuildPodEvicted
      3 catalog-api	InvalidOutputReference
      3 coupons-api	InvalidOutputReference
      2 checkout-ui	InvalidContextDirectory
      1 cart-web	OutOfMemoryKilled
```

Two things jumped out. `BuildPodEvicted` was the biggest group and hit different services each night, a classic flaky pattern. The other reasons repeated on the same services every time, a classic steady pattern.

---

## 3. Status Reasons That Hide Beyond the Usual List

Most teams know `FetchSourceFailed` and `GenericBuildFailed`. These less common reasons cause a lot of confusion because the build log is often empty or very short.

| Reason | What happened | Steady or flaky | Fix |
|---|---|---|---|
| BuildPodEvicted | The kubelet evicted the build pod under node pressure | Flaky | Ephemeral storage requests, clean nodes, smaller context |
| OutOfMemoryKilled | The build container hit its memory limit | Often flaky near the limit | Raise spec.resources limits, tune the build tool |
| InvalidOutputReference | The output image stream or tag cannot be resolved | Steady | Create the ImageStream or fix spec.output |
| InvalidContextDirectory | contextDir does not exist in the cloned repo | Steady | Point contextDir at the real folder |
| MissingPushSecret | Pushing to an external registry with no push secret | Steady | Create one and attach it with oc set build-secret --push |
| UnresolvableEnvironmentVariable | A build env var refers to a Secret or ConfigMap key that is missing | Steady | Create the key or fix valueFrom |
| CannotRetrieveServiceAccount | The builder service account is missing in the project | Steady | Check that the builder service account exists |

To see the reason and the message together for one build, ask for both fields directly.

```bash
oc get build catalog-api-31 -n shop-ci -o jsonpath='{.status.phase}{"\n"}{.status.reason}{"\n"}{.status.message}{"\n"}'
```

```plaintext
New
InvalidOutputReference
Output image could not be resolved.
```

Notice the phase is `New`, not `Failed`. The build never got a pod, so there is no log at all. A team that only reads logs will think the build is "stuck" forever.

---

## 4. Evicted Builds and Node Disk

Builds are heavy on disk. A Docker strategy build unpacks base image layers, copies the source, runs `npm ci` or `mvn package`, and writes a new image, all on the node's ephemeral storage. When ten builds land on the same worker at 1 AM, that disk can cross the kubelet's eviction threshold.

![Eviction flow in three rows. First row: the build pod writes layers, npm cache and context, then the node disk fills because other builds write too. Second row: the kubelet evicts pods, lowest priority first, highlighted yellow, then the build is marked Failed with reason BuildPodEvicted. Third row, in black: the fix, an ephemeral-storage request.](../images/openshift-build-failures/1796028706433-396015738.png)

*A pod with no ephemeral storage request is one of the first to be evicted when the disk fills.*

```bash
oc get events -n shop-ci --field-selector reason=Evicted -o custom-columns=POD:.involvedObject.name,MESSAGE:.message
```

*Evicted events say which resource ran out and which container used the most.*

```plaintext
POD                    MESSAGE
cart-web-58-build      The node was low on resource: ephemeral-storage. Threshold quantity: 12884901888, available: 11952184Ki. Container docker-build was using 7340032Ki, request is 0, has larger consumption of ephemeral-storage.
search-web-44-build    The node was low on resource: ephemeral-storage. Threshold quantity: 12884901888, available: 12140528Ki. Container docker-build was using 5872025Ki, request is 0, has larger consumption of ephemeral-storage.
```

The key words are `request is 0`. With no ephemeral storage request, the scheduler places build pods without thinking about disk, and the kubelet treats them as the first thing to throw away. Events are short lived, so check them soon after the failure, or ship them to your logging stack.

The fix has three parts. Request disk so builds are spread across nodes with room, keep the build context small, and clean caches inside the image build.

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: cart-web
  namespace: shop-ci
spec:
  runPolicy: Serial
  successfulBuildsHistoryLimit: 5
  failedBuildsHistoryLimit: 10
  completionDeadlineSeconds: 1500
  resources:
    requests:
      cpu: 500m
      memory: 1Gi
      ephemeral-storage: 6Gi
    limits:
      memory: 2Gi
      ephemeral-storage: 10Gi
  source:
    type: Git
    git:
      uri: https://git.shop.internal/web/storefront.git
      ref: main
    contextDir: apps/cart-web
  strategy:
    type: Docker
    dockerStrategy:
      dockerfilePath: Dockerfile
  output:
    to:
      kind: ImageStreamTag
      name: cart-web:latest
```

*Ephemeral storage request and limit, a deadline, and enough failed build history to spot patterns.*

```dockerfile
FROM registry.access.redhat.com/ubi9/nodejs-20:1 AS build
WORKDIR /opt/app-root/src
COPY --chown=1001:0 package.json package-lock.json ./
RUN npm ci --no-audit --no-fund && npm cache clean --force
COPY --chown=1001:0 . .
RUN npm run build && npm prune --omit=dev

FROM registry.access.redhat.com/ubi9/nodejs-20-minimal:1
WORKDIR /opt/app-root/src
COPY --from=build /opt/app-root/src/dist ./dist
COPY --from=build /opt/app-root/src/node_modules ./node_modules
COPY --from=build /opt/app-root/src/package.json ./
EXPOSE 8080
CMD ["node", "dist/server.js"]
```

*A multi stage build that cleans the npm cache and drops dev dependencies, so less is written to the node during the build.*

> **Note**
> 
> A `.dockerignore` file with lines such as `node_modules`, `.git` and `coverage` keeps the build context small. Esha found one service sending 1.8 GB of old test reports into every build.

---

## 5. Output, Context and Image Stream Failures

#### InvalidOutputReference

Esha traced the `catalog-api` and `coupons-api` failures to a cleanup job a week earlier. Someone had deleted unused image streams, and two of them were not unused. The BuildConfig pushed to `ImageStreamTag catalog-api:latest`, but the `catalog-api` ImageStream no longer existed.

```bash
oc get is catalog-api -n shop-ci
oc create imagestream catalog-api -n shop-ci
oc start-build catalog-api -n shop-ci --follow --wait
```

*Confirm the image stream is missing, create it, then run one build and follow it to the end.*

```plaintext
Error from server (NotFound): imagestreams.image.openshift.io "catalog-api" not found
imagestream.image.openshift.io/catalog-api created
build.build.openshift.io/catalog-api-32 started
```

#### InvalidContextDirectory

The `checkout-ui` team had moved their code from `web/checkout` to `apps/checkout-ui` in a monorepo cleanup. The BuildConfig still pointed at the old folder. Check the field and patch it.

```bash
oc get bc checkout-ui -n shop-ci -o jsonpath='{.spec.source.contextDir}{"\n"}'
oc patch bc checkout-ui -n shop-ci --type merge -p '{"spec":{"source":{"contextDir":"apps/checkout-ui"}}}'
```

```plaintext
web/checkout
buildconfig.build.openshift.io/checkout-ui patched
```

For Docker strategy builds, `dockerStrategy.dockerfilePath` is relative to `contextDir`. When a repo is restructured, both fields usually need a look.

---

## 6. Build Failures in OpenShift Pipelines

Many teams now build images with Red Hat OpenShift Pipelines, which is based on Tekton, instead of BuildConfigs. The failures are similar, but the objects and commands differ. The build step usually runs the `buildah` task, and the source lives in a workspace backed by a PersistentVolumeClaim.

```bash
tkn pipelinerun list -n shop-ci --limit 3
tkn pipelinerun logs cart-web-build-x7k2p -n shop-ci --task build-image
```

*List recent runs, then read the logs of just the failing task.*

```plaintext
NAME                    STARTED          DURATION   STATUS
cart-web-build-x7k2p    7 hours ago      6m21s      Failed
cart-web-build-q4n8d    1 day ago        8m02s      Succeeded
cart-web-build-m2c5w    2 days ago       7m48s      Succeeded

[build-image : build] STEP 4/6: RUN npm ci --no-audit --no-fund && npm cache clean --force
[build-image : build] npm ERR! code ENOSPC
[build-image : build] npm ERR! nospc ENOSPC: no space left on device, write
[build-image : build] Error: building at STEP "RUN npm ci --no-audit --no-fund && npm cache clean --force": while running runtime: exit status 1
```

`ENOSPC` here meant the 1 GiB workspace volume was too small once the repo grew. A `volumeClaimTemplate` gives each run a fresh volume of the right size, so one run cannot fill the space for the next.

```yaml
apiVersion: tekton.dev/v1
kind: PipelineRun
metadata:
  generateName: cart-web-build-
  namespace: shop-ci
spec:
  pipelineRef:
    name: cart-web-build
  taskRunTemplate:
    serviceAccountName: pipeline
  timeouts:
    pipeline: 30m
  workspaces:
    - name: source
      volumeClaimTemplate:
        spec:
          accessModes:
            - ReadWriteOnce
          resources:
            requests:
              storage: 5Gi
```

*A PipelineRun with a 5 GiB volume per run and a clear 30 minute timeout.*

| Where it fails | BuildConfig | OpenShift Pipelines |
|---|---|---|
| Status | oc get build, status.reason | tkn pipelinerun list, then tkn taskrun describe |
| Logs | oc logs build/NAME | tkn pipelinerun logs NAME --task TASK |
| Disk | Node ephemeral storage | Workspace PVC and node ephemeral storage |
| Timeout | completionDeadlineSeconds | spec.timeouts.pipeline and task timeouts |
| Credentials | oc set build-secret | Secrets linked to the pipeline service account |

> 💡 **Patterns beat single builds**
> 
> Reading one red build tells you what broke this time. Counting reasons across a week tells you what keeps breaking. Esha fixed four problems, not fifteen builds, because the counts showed that most failures shared a cause.

---

## 7. Esha's Week, Replayed Properly

1. **Raise history:** set `failedBuildsHistoryLimit: 10` on every BuildConfig so evidence is not pruned overnight.
2. **Count:** run `build-flaky.sh shop-ci` and group 24 failures into four reasons.
3. **Flaky first:** the 15 evictions all came from builds with `request is 0`. Adding ephemeral storage requests spread builds across 6 workers instead of piling onto 2.
4. **Shrink:** add `.dockerignore` files and clean the npm cache, cutting the largest build context from 1.8 GB to 40 MB.
5. **Steady next:** recreate the two deleted image streams and fix the `checkout-ui` context folder.
6. **Pipelines:** give the Tekton run a 5 GiB `volumeClaimTemplate`.
7. **Prove it:** one manual rebuild per fixed service, then watch the nightly run. Zero failures for 10 nights, and QA started at 9 AM again.

---

## 8. Common Myths

**✅ Pros**

- Reality: a build that passes on rerun still failed for a reason, usually a shared resource like disk or memory.
- Reality: some failures leave no log at all, so the reason and events matter more than the log.
- Reality: build history is evidence; keep enough failed builds to see patterns.
- Reality: Tekton builds fail for the same kinds of reasons, just with different commands to find them.

**❌ Cons**

- Myth: if a rerun passes, the failure was random and needs no fix.
- Myth: every build failure is explained somewhere in the build log.
- Myth: old builds are clutter and should be pruned as soon as possible.
- Myth: moving to OpenShift Pipelines makes build failures go away.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Calling failures flaky and rerunning | The real cause returns every night | Count reasons across all builds, then fix the top one |
| No ephemeral storage request on builds | Builds pile onto one node and get evicted | Set ephemeral-storage requests in spec.resources |
| Deleting image streams in a cleanup | Builds fail with InvalidOutputReference | Check which BuildConfigs output to a stream first |
| Changing repo layout without the BuildConfig | InvalidContextDirectory on every run | Update contextDir and dockerfilePath together |
| Sending the whole repo as build context | Slow builds and full node disks | Add a .dockerignore and use multi stage builds |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to see whether you treat failures as data or as bad luck.

| Question | What a strong answer includes |
|---|---|
| Builds fail at random. How do you start? | Count reasons per BuildConfig over history, split steady from flaky |
| What does BuildPodEvicted mean? | Kubelet evicted the pod under node pressure, often ephemeral storage, fix with requests |
| A build stays in New with no log. Why? | No pod ran: InvalidOutputReference, quota, missing service account; read status.message |
| Pipeline build fails with ENOSPC? | Workspace PVC too small or node disk full; size volumeClaimTemplate, shrink context |
| How do you stop failures repeating? | Keep failed build history, alert on reasons, fix shared causes like disk and secrets |

#### A weak answer and a strong one

> If a build fails randomly I just rerun it, and if it keeps failing I check the logs.

> I first split steady failures from flaky ones by counting status reasons per BuildConfig across the build history. Steady reasons like InvalidOutputReference or InvalidContextDirectory point at config. Flaky ones like BuildPodEvicted point at shared resources, so I read Evicted events and check for request is 0. In one cluster that turned 24 failures into four causes, and adding ephemeral storage requests removed most of them.

The strong answer shows a method, names real reasons and ends with a measured result.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. It takes about 30 minutes.

- **Create a build:** `oc new-app nodejs~https://github.com/sclorg/nodejs-ex.git --name=lab` and wait for it to finish.
- **Break the output:** `oc delete is lab`, then `oc start-build lab`, and read the phase, reason and message with the jsonpath command from section 3.
- **Break the context:** patch `spec.source.contextDir` to a folder that does not exist and start another build.
- **Count:** run the `build-flaky.sh` script from section 2 on your project and match each reason to steady or flaky.

---

## 12. Key Takeaways

- Split failures into steady and flaky before fixing anything; they have different causes.
- Count status reasons per BuildConfig across history instead of reading one build at a time.
- BuildPodEvicted usually means node disk pressure; ephemeral storage requests and smaller contexts fix it.
- InvalidOutputReference and InvalidContextDirectory leave no useful log, so read status.message.
- OpenShift Pipelines builds fail for similar reasons; use tkn and size the workspace volume.
- Next up is **Operator failures**, which shows how to find out why a cluster operator or an installed operator is Degraded, stuck or not upgrading.
