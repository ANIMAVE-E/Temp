# Build logs

*OpenShift › OpenShift Builds*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-build-logs

Kriti was a platform engineer at a food delivery company in Pune, looking after 40 microservices on an OpenShift 4.16 cluster. Every service was built from Git with a BuildConfig. One Tuesday the orders team pinged the channel: the `orders-api` build had failed four times in a row and the evening release was in two hours.

The developer had looked in the web console, seen a red *Failed* badge and nothing else. Someone deleted the old builds to "start clean", and with them went every log line. Kriti started a fresh build, waited 6 minutes for Maven to download half the internet, and only then saw the real error. Finding it took 90 minutes in total. The actual fix took one line. That evening Kriti wrote a short guide for the team on reading build logs properly, and this lesson follows it.

![Map of this topic. A black header node, Build logs, points to six parts. Where logs live, the build pod containers. Reading logs with oc, using logs, start-build and describe. Reading a log, from clone through assemble to push. More detail, BUILD_LOGLEVEL from 0 to 5. Keeping logs, with history limits and forwarding. Interview questions, what they really ask.](../images/openshift-build-logs/1796025868564-217863367.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Build Logs Are

> 💡 **In one line**
> 
> A build log is the console output of the pod that OpenShift starts for each build, showing every stage from cloning your Git repository to pushing the finished image, and it is the first place to look when a build fails.

When you run `oc start-build` or a Git webhook fires, OpenShift creates a **Build** object such as `orders-api-7`. That object is one run of the recipe in your **BuildConfig**. To do the work, OpenShift starts a pod named `orders-api-7-build`. Everything that pod prints to standard output becomes the build log.

This matters because the Build object only tells you the result. It says *Complete* or *Failed* and gives a short reason. The log tells you why: which dependency was missing, which test failed, which registry refused the push.

> The status tells you that the build failed. The log tells you why.

---

## 2. Where the Logs Actually Live

A build pod is a normal Kubernetes pod with a few containers that run one after another. Each container writes its own log.

![Flow from top to bottom. The BuildConfig orders-api, the recipe, creates a Build object orders-api-7, one run. That build starts a build pod named orders-api-7-build, highlighted in yellow. The pod runs init containers git-clone and manage-dockerfile, then the main container, sti-build or docker-build, also yellow. Their standard output is stored as log files on the node by the kubelet. At the bottom, you read it with oc logs or the web console.](../images/openshift-build-logs/1796025869416-816351084.png)

*A build log is simply the output of the containers inside the build pod.*

| Container | Strategy | What it does | Typical errors in its log |
|---|---|---|---|
| git-clone (init) | Source and Docker | Clones the repository at the chosen ref | Authentication failed, repository not found, wrong branch |
| manage-dockerfile (init) | Source and Docker | Prepares the Dockerfile and build inputs | Dockerfile path not found in contextDir |
| sti-build | Source (S2I) | Pulls the builder image, runs assemble, commits and pushes | Maven or npm failures, test failures, push denied |
| docker-build | Docker | Runs the Dockerfile steps with Buildah and pushes | Failed RUN step, base image pull error |

Because these are pod logs, they share the pod's lifetime. When the Build object is deleted, its pod is deleted too, and the log is gone. That is exactly what happened to Kriti's team.

---

## 3. Reading Logs With oc

Four commands cover almost every day. The outputs below are from an OpenShift 4.16 cluster; your names and timings will differ.

#### Which builds ran, and which failed?

```bash
oc get builds -n orders-dev
```

*Lists every Build object in the project with its status and duration.*

```plaintext
NAME           TYPE     FROM          STATUS                        STARTED          DURATION
orders-api-5   Source   Git@1c9d2e4   Complete                      3 days ago       4m12s
orders-api-6   Source   Git@7b3a0f1   Failed (GenericBuildFailed)   2 hours ago      5m48s
orders-api-7   Source   Git@7b3a0f1   Failed (GenericBuildFailed)   40 minutes ago   5m51s
```

#### Follow the latest build live

```bash
oc logs -f bc/orders-api -n orders-dev
```

*Pointing `oc logs` at the BuildConfig streams the log of its most recent build.*

#### Read one specific build

```bash
oc logs build/orders-api-6 -n orders-dev | tail -n 40
```

*Reads a single build's log. `tail` keeps only the end, where failures usually show up.*

#### Start a build and watch it in one step

```bash
oc start-build orders-api -n orders-dev --follow --wait
```

*`--follow` streams the log and `--wait` makes the command exit with a non zero code if the build fails, which CI jobs need.*

#### Read one init container

```bash
oc logs pod/orders-api-7-build -c git-clone -n orders-dev
```

*When the failure is before the main build, read the init container by name with `-c`.*

#### Get the short reason and events

```bash
oc describe build/orders-api-7 -n orders-dev | tail -n 12
```

```plaintext
Status:         Failed (Generic Build failure - check logs for details.)
Started:        Tue, 24 Nov 2026 16:42:10 IST
Duration:       5m51s

Build Config:   orders-api
Build Pod:      orders-api-7-build

Events:
  Type    Reason          Age   From                Message
  ----    ------          ----  ----                -------
  Normal  BuildStarted    46m   build-controller    Build orders-dev/orders-api-7 is now running
  Normal  BuildFailed     40m   build-controller    Build orders-dev/orders-api-7 failed
```

In the web console the same log sits under **Builds**, then the build name, then the **Logs** tab. It is handy for a quick look, but the CLI is easier to search with `grep` and to save into a file.

---

## 4. Reading a Build Log From Top to Bottom

Every Source to Image build prints the same stages in the same order. Once you know them, you can jump straight to the stage that failed.

![Stages of a Source to Image build log in two rows. First row, left to right: clone source, showing commit, author and message. Pull builder image, the java image from the openshift namespace. Generate Dockerfile, STEP 1/9 onwards. Second row: run assemble, with Maven, npm or pip output, highlighted in yellow. Commit image, layers written. Push to registry, ending with Push successful, in black.](../images/openshift-build-logs/1796025870056-231609208.png)

*If a log ends before a stage, that stage is where to look.*

Here is the end of Kriti's failed build, trimmed to the lines that matter:

```plaintext
Cloning "https://github.com/pantrypal-tech/orders-api.git" ...
	Commit:	7b3a0f1 (Add GST breakup to invoice)
	Author:	Rohan K
	Date:	Tue Nov 24 16:31:02 2026 +0530
Trying to pull image-registry.openshift-image-registry.svc:5000/openshift/java@sha256:3f1a...
Generating dockerfile with builder image image-registry.openshift-image-registry.svc:5000/openshift/java@sha256:3f1a...
STEP 1/9: FROM image-registry.openshift-image-registry.svc:5000/openshift/java@sha256:3f1a...
STEP 8/9: RUN /usr/libexec/s2i/assemble
INFO Performing Maven build in /tmp/src
[INFO] Building orders-api 2.4.0
[ERROR] Failed to execute goal on project orders-api: Could not resolve dependencies for project com.pantrypal:orders-api:jar:2.4.0: Could not find artifact com.pantrypal:gst-utils:jar:1.3.0 in nexus (https://nexus.internal.pantrypal.in/repository/maven-public/)
[INFO] BUILD FAILURE
error: build error: error building at STEP "RUN /usr/libexec/s2i/assemble": exit status 1
```

- **Clone lines:** confirm which commit was built. If you see an old commit, the trigger or ref is wrong, not the code.
- **Pull and STEP lines:** show the builder image digest. A changed digest explains builds that broke without a code change.
- **Assemble output:** is your language tool talking. Here Maven says the artifact `gst-utils 1.3.0` does not exist in Nexus.
- **Final error line:** says which step failed. `STEP "RUN /usr/libexec/s2i/assemble"` means the code build itself broke, not OpenShift.

The fix was a version bump the developer had forgotten to publish. One `mvn deploy` of `gst-utils` and the next build was green.

---

## 5. Turning Up the Detail With BUILD_LOGLEVEL

By default the log shows the assemble output and errors. When that is not enough, set `BUILD_LOGLEVEL` from 0 to 5. You can set it for one run or store it in the BuildConfig.

```bash
oc start-build orders-api -n orders-dev --build-loglevel=4 --follow
```

*Raises detail for this one build only. This is the safe way to debug.*

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: orders-api
  namespace: orders-dev
spec:
  source:
    type: Git
    git:
      uri: https://github.com/pantrypal-tech/orders-api.git
      ref: main
  strategy:
    type: Source
    sourceStrategy:
      from:
        kind: ImageStreamTag
        namespace: openshift
        name: java:openjdk-17-ubi8
      env:
        - name: BUILD_LOGLEVEL
          value: "2"
  output:
    to:
      kind: ImageStreamTag
      name: orders-api:latest
  successfulBuildsHistoryLimit: 5
  failedBuildsHistoryLimit: 10
```

*Stores level 2 for every build and keeps more failed builds around for debugging.*

| Level | What you get | When to use it |
|---|---|---|
| 0 | Assemble script output and errors (default) | Normal daily builds |
| 1 | Basic information about each step | A build behaves oddly but does not fail |
| 2 | Very detailed information about the process | Source not found, wrong contextDir |
| 3 and 4 | Detailed output plus a listing of archive contents | Files missing from the image |
| 5 | Everything above plus image push messages | Registry and push problems |

> 💡 **Why not keep level 5 on**
> 
> Higher levels print far more lines, which makes the real error harder to find and fills log storage faster. They can also print environment details, so check a verbose log before pasting it into a ticket. Raise the level for one run, find the problem, and go back to 0.

---

## 6. Keeping Logs After the Pod Is Gone

Build logs disappear in three common ways: someone deletes old builds, the BuildConfig prunes them, or a cluster admin runs `oc adm prune builds`. Plan for it.

- **History limits:** `successfulBuildsHistoryLimit` and `failedBuildsHistoryLimit` on the BuildConfig decide how many old builds stay. Both default to 5. Keeping 10 failed builds costs almost nothing.
- **Save the log in CI:** when a pipeline starts the build, pipe `oc logs -f` into a file and store it as a job artifact.
- **Forward to central logging:** with the Red Hat OpenShift Logging operator and a `ClusterLogForwarder`, build pod output goes to LokiStack or another store, and you can search it in the console under **Observe**, then **Logs**, long after the pod is gone.

```bash
oc set env bc/orders-api BUILD_LOGLEVEL- -n orders-dev
oc patch bc/orders-api -n orders-dev --type merge -p '{"spec":{"failedBuildsHistoryLimit":10}}'
```

*The trailing dash removes the variable. The patch keeps 10 failed builds instead of 5.*

> **Note**
> 
> Never delete failed builds to "start clean". A failed build is evidence. Cancel a running build with `oc cancel-build` if you must, and leave the history alone.

---

## 7. Kriti's Release, Replayed Properly

Here is how the same Tuesday goes with the guide in hand. The whole diagnosis takes about four minutes.

1. **See the pattern:** `oc get builds` shows builds 6 and 7 failed on the same commit `7b3a0f1`, while build 5 passed.
2. **Read the end first:** `oc logs build/orders-api-7 | tail -n 40` shows the failure is in the assemble step.
3. **Search, do not scroll:** `oc logs build/orders-api-7 | grep -n ERROR` lands on the missing `gst-utils 1.3.0` artifact.
4. **Fix the cause:** the library owner publishes version 1.3.0 to Nexus.
5. **Rebuild and watch:** `oc start-build orders-api --follow --wait` ends with *Push successful*.
6. **Stop losing evidence:** raise `failedBuildsHistoryLimit` to 10 and save every CI build log as an artifact.

Kriti also gave the team a small script for CI jobs. It starts the build, saves the log, and prints the short reason when something fails.

```bash
#!/usr/bin/env bash
set -euo pipefail

app="${1:?usage: ci-build.sh <buildconfig> [namespace]}"
ns="${2:-orders-dev}"

build=$(oc start-build "$app" -n "$ns" -o name)
echo "started ${build}"

oc logs -f "$build" -n "$ns" | tee "build-${app}.log"

phase=""
for _ in $(seq 1 30); do
  phase=$(oc get "$build" -n "$ns" -o jsonpath='{.status.phase}')
  case "$phase" in
    Complete|Failed|Error|Cancelled) break ;;
  esac
  sleep 2
done

reason=$(oc get "$build" -n "$ns" -o jsonpath='{.status.reason}')
echo "phase=${phase} reason=${reason}"

if [[ "$phase" != "Complete" ]]; then
  grep -n -E 'ERROR|error:' "build-${app}.log" | tail -n 10 || true
  exit 1
fi
```

*ci-build.sh: saves the full log as build-APP.log and fails the CI job when the build does not complete.*

```plaintext
started build.build.openshift.io/orders-api-8
Cloning "https://github.com/pantrypal-tech/orders-api.git" ...
...
Successfully pushed image-registry.openshift-image-registry.svc:5000/orders-dev/orders-api@sha256:9c4e...
Push successful
phase=Complete reason=
```

---

## 8. Common Myths

**✅ Pros**

- Reality: build logs live only as long as the Build object and its pod, unless you forward or save them.
- Reality: most failures are in your code, dependencies or Dockerfile, and the assemble or STEP output says so.
- Reality: the end of the log and a grep for ERROR find the cause in most builds.
- Reality: higher log levels help for one run, but level 0 is the right default.

**❌ Cons**

- Myth: OpenShift keeps every build log forever somewhere.
- Myth: a failed build usually means OpenShift itself is broken.
- Myth: you must read the whole log from the first line to find the error.
- Myth: setting BUILD_LOGLEVEL to 5 everywhere is good practice.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting failed builds to clean up | The only copy of the error disappears | Keep history and raise failedBuildsHistoryLimit |
| Reading only the status badge | You guess instead of knowing | Run oc logs on the build and read the end |
| Using oc logs on the pod without -c | You miss git-clone errors in init containers | Name the container with -c git-clone |
| Leaving BUILD_LOGLEVEL at 5 | Huge logs and possible sensitive details | Use --build-loglevel for one run only |
| CI step without --wait | The job passes even when the build failed | Use --follow --wait or check status.phase |

---

## 10. Interview Questions on This Topic

Build logs come up when interviewers test whether you have really run builds on OpenShift or only read about them.

| Question | What a strong answer includes |
|---|---|
| Where does a build log come from? | The build pod named BUILD-build, its init containers and the sti-build or docker-build container |
| How do you follow the latest build? | oc logs -f bc/NAME, or oc start-build NAME --follow |
| How do you get more detail? | BUILD_LOGLEVEL 0 to 5, set per run with --build-loglevel |
| Why did the build log vanish? | Build pruned by history limits, manual delete or oc adm prune builds |
| How do you keep logs long term? | Save in CI, raise history limits, forward with ClusterLogForwarder to LokiStack |

#### A weak answer and a strong one

> I open the build in the console and check the logs to see what went wrong.

> Each build runs in a pod named after the build, like orders-api-7-build, so the log is that pod's output. I start with oc get builds to see which commit failed, then read the end of oc logs build/NAME and grep for ERROR. If the clone failed I read the git-clone init container. For more detail I rerun once with --build-loglevel=4. Last month a missing Maven artifact showed up right in the assemble output, and we raised failedBuildsHistoryLimit so evidence is not lost.

The strong answer knows where the log physically lives, has a search order and ends with something real.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local on your laptop. It takes about 20 minutes.

- **Create an app:** `oc new-app nodejs~https://github.com/sclorg/nodejs-ex.git --name=hello` or any small sample repository you like.
- **Watch it:** `oc logs -f bc/hello` and spot the clone, assemble and push stages.
- **Break it:** start a build with a wrong ref: `oc start-build hello --commit=does-not-exist --follow`, then read `oc logs pod/hello-2-build -c git-clone`.
- **Turn up detail:** run `oc start-build hello --build-loglevel=5 --follow` and compare the line count with `wc -l`.

---

## 12. Key Takeaways

- A build log is the output of the build pod, named after the build with a -build suffix.
- oc logs -f bc/NAME follows the latest build; oc logs build/NAME reads a specific one.
- Read the end first, grep for ERROR, and check the git-clone container when the clone fails.
- BUILD_LOGLEVEL from 0 to 5 adds detail; raise it for one run only.
- Logs vanish with pruned builds, so raise history limits, save CI logs and forward to central logging.
- Next up is **Build troubleshooting**, which turns these logs into a step by step method for fixing the failures you will actually meet.
