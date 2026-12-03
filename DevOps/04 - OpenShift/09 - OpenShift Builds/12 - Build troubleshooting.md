# Build troubleshooting

*OpenShift › OpenShift Builds*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-build-troubleshooting

Ved was an SRE at an insurance tech company in Hyderabad. The team was moving 25 services from an old Jenkins box to OpenShift BuildConfigs, and the plan said one week. By Wednesday, 9 of the 25 builds were red. Each build took about 7 minutes, and the developers handled every failure the same way: click *Start build* again and hope.

By Thursday evening the team had burned more than 60 build runs, roughly 7 hours of cluster time, and nobody could say how many different problems there were. Ved's manager asked a simple question in the stand up: "Is this one problem or nine?" Nobody knew. That night Ved wrote a triage checklist on the team wiki. By Friday lunch all 9 builds were green, and it turned out there were only four distinct causes. This lesson is that checklist.

![Map of this topic. A black header node, Build troubleshooting, points to six parts. A triage order: phase, reason, stage. Stuck builds: quota and scheduling. Source and push: secrets and registries. Assemble failures: dependencies, proxy and memory. Ved's migration: 9 broken builds fixed. Interview questions, what they really ask.](../images/openshift-build-troubleshooting/1796026027787-769703041.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Build Troubleshooting Really Means

> 💡 **In one line**
> 
> Build troubleshooting is finding, in a fixed order, the phase, the status reason and the stage where an OpenShift build stopped, fixing that one cause, and only then running the build again.

The previous lesson showed how to read build logs. Troubleshooting is what you do with them. The key idea is that a failed build almost never needs guessing. OpenShift already records three facts for you: the **phase** (New, Pending, Running, Complete, Failed, Error or Cancelled), the **reason** (a short code such as `FetchSourceFailed`) and the **log**, which shows the stage that broke.

Rebuilding without reading those three facts is the most expensive habit in this area. Every blind rebuild costs minutes of CPU and tells you nothing new.

> A rebuild is a test of a fix. If you have not changed anything, it is not a test.

---

## 2. A Triage Order That Always Works

Ved's checklist starts the same way for every red build, whatever the language or strategy.

![Decision flow from top to bottom. A black node, build is not green, leads to a yellow question: what is the phase? If New or Pending, the pod is not running, so describe the build and read events. If Failed or Error, read status.reason with oc get build -o yaml, highlighted yellow, then find the stage by reading the end of oc logs and grepping for ERROR. Both paths end at a black node: fix one cause, then rebuild once.](../images/openshift-build-troubleshooting/1796026028423-521881467.png)

*Phase first, then reason, then the stage in the log.*

```bash
oc get builds -n claims-dev -o custom-columns=NAME:.metadata.name,PHASE:.status.phase,REASON:.status.reason,DURATION:.status.duration
```

*One view of every build with its phase and reason. Run it before touching anything.*

```plaintext
NAME             PHASE    REASON                      DURATION
claims-api-4     Failed   FetchSourceFailed           18000000000
policy-api-6     Failed   GenericBuildFailed          392000000000
quote-svc-3      Failed   OutOfMemoryKilled           245000000000
notify-svc-2     Failed   PushImageToRegistryFailed   301000000000
reports-api-1    New      CannotCreateBuildPod        <none>
```

Durations are in nanoseconds in the raw object, so 18000000000 is 18 seconds. A build that fails in 18 seconds never reached the compile step, which already points at the clone. That is the kind of clue the table gives for free.

---

## 3. Status Reasons and Where to Look First

Each reason maps to one stage of the build. Learn this table and most failures become a lookup.

![Build stages with the failure reason for each, in three rows of two. First row: schedule pod, CannotCreateBuildPod, then clone source, FetchSourceFailed. Second row: pull builder, PullBuilderImageFailed, then assemble or RUN, GenericBuildFailed or out of memory, highlighted yellow. Third row: post commit hook, PostCommitHookFailed, then push image, PushImageToRegistryFailed, in black.](../images/openshift-build-troubleshooting/1796026029082-320182450.png)

*The reason tells you which stage broke, so you know which part of the log to read.*

| Reason | What it means | First thing to check |
|---|---|---|
| CannotCreateBuildPod | The build pod could not be created | Quota and LimitRange events in oc describe build |
| FetchSourceFailed | Cloning the Git repository failed | git-clone container log, source secret, ref name |
| PullBuilderImageFailed | The builder or base image could not be pulled | Image stream tag exists, pull secret for the registry |
| GenericBuildFailed or DockerBuildFailed | Assemble or a Dockerfile RUN step failed | End of the log: compiler, tests, dependency errors |
| OutOfMemoryKilled | The build pod hit its memory limit | spec.resources on the BuildConfig, build tool memory |
| PostCommitHookFailed | The test command in spec.postCommit failed | Test output near the end of the log |
| PushImageToRegistryFailed | The finished image could not be pushed | Push secret, registry URL, repository permissions |

---

## 4. Builds Stuck in New or Pending

A build that never starts has no log to read, because no pod ran. The answer is in the build's message and in events. The output below is from an OpenShift 4.16 cluster; your numbers will differ.

```bash
oc describe build/reports-api-1 -n claims-dev | grep -A2 -E '^Status|Message'
oc get events -n claims-dev --field-selector involvedObject.name=reports-api-1
```

*The build message and events explain why the pod was never created.*

```plaintext
Status:   New (CannotCreateBuildPod)
Message:  Failed to create pod for build: pods "reports-api-1-build" is forbidden: exceeded quota: compute-resources, requested: limits.memory=2Gi, used: limits.memory=7Gi, limited: limits.memory=8Gi
```

- **Quota exceeded:** the project's ResourceQuota is full. Finish or scale down other pods, lower the build's memory limit, or ask for a bigger quota.
- **Pending with FailedScheduling:** no node has room for the requested CPU or memory, or a node selector on the build matches no node.
- **Too many builds at once:** a webhook storm can start dozens of builds. Use `runPolicy: Serial` on the BuildConfig so builds queue instead of competing.

---

## 5. Source, Builder Image and Push Failures

#### Private Git repository

The most common first week failure. The git-clone log says it plainly:

```plaintext
Cloning "https://gitlab.claims.internal/platform/claims-api.git" ...
error: failed to fetch requested repository "https://gitlab.claims.internal/platform/claims-api.git" with provided credentials
```

```bash
oc create secret generic gitlab-token -n claims-dev \
  --type=kubernetes.io/basic-auth \
  --from-literal=username=ved-bot \
  --from-literal=password="$GITLAB_TOKEN"
oc set build-secret --source bc/claims-api gitlab-token -n claims-dev
```

*Create a basic auth secret with a read only access token, then attach it to the BuildConfig as its source secret.*

Also check the obvious: the branch in `spec.source.git.ref` exists, and `contextDir` points to the folder that really holds the code.

#### Builder image cannot be pulled

```bash
oc get istag java:openjdk-17-ubi8 -n openshift
oc set build-secret --pull bc/policy-api rh-registry -n claims-dev
```

*Confirm the image stream tag exists, and attach a pull secret when the base image comes from a registry that needs login.*

#### Push to an external registry fails

```bash
oc create secret docker-registry quay-push -n claims-dev \
  --docker-server=quay.io \
  --docker-username="claims+builder" \
  --docker-password="$QUAY_TOKEN"
oc set build-secret --push bc/notify-svc quay-push -n claims-dev
```

*Builds that push to the internal registry with an ImageStreamTag need no secret. Builds that push a DockerImage to Quay, Docker Hub or ECR need a push secret.*

---

## 6. Assemble, Dockerfile and Memory Failures

When the reason is `GenericBuildFailed` or `DockerBuildFailed`, OpenShift did its job. Your build tool failed inside the pod. Read the last 40 lines and look for the first real error, not the last one.

- **Dependency not found:** Maven, npm or pip cannot reach the artifact. Check the version exists and that the build can reach your mirror. Red Hat Java builder images read `MAVEN_MIRROR_URL` to use an internal Nexus or Artifactory.
- **Works on my laptop:** the laptop has internet, the cluster may only have a proxy. A cluster admin can set a default proxy for all builds in `build.config.openshift.io/cluster`.
- **Tests fail only in the build:** the build pod has no database or network access your laptop had. Move integration tests to a later pipeline stage.
- **Out of memory:** Java and Node builds often need more than the default limit. Set `spec.resources` on the BuildConfig.

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: quote-svc
  namespace: claims-dev
spec:
  runPolicy: Serial
  completionDeadlineSeconds: 1200
  resources:
    requests:
      cpu: 500m
      memory: 1Gi
    limits:
      memory: 3Gi
  source:
    type: Git
    git:
      uri: https://gitlab.claims.internal/platform/quote-svc.git
      ref: main
    sourceSecret:
      name: gitlab-token
  strategy:
    type: Source
    sourceStrategy:
      from:
        kind: ImageStreamTag
        namespace: openshift
        name: java:openjdk-17-ubi8
      env:
        - name: MAVEN_MIRROR_URL
          value: https://nexus.claims.internal/repository/maven-public/
  output:
    to:
      kind: ImageStreamTag
      name: quote-svc:latest
```

*Serial builds, a 20 minute deadline, a 3 GiB memory limit, a source secret and an internal Maven mirror in one BuildConfig.*

```yaml
apiVersion: config.openshift.io/v1
kind: Build
metadata:
  name: cluster
spec:
  buildDefaults:
    defaultProxy:
      httpProxy: http://proxy.claims.internal:3128
      httpsProxy: http://proxy.claims.internal:3128
      noProxy: .cluster.local,.svc,.claims.internal
```

*Cluster wide build defaults, set by a cluster admin. Every build then gets the proxy without each team copying it.*

> 💡 **One cause at a time**
> 
> When a build has several errors, the first one is usually the real one and the rest are side effects. Fix the first error, rebuild once and read again. Changing three things at once means you never learn which one mattered, and the next team hits the same wall.

---

## 7. Ved's Migration, Replayed Properly

With the checklist, Friday looked very different from Wednesday.

1. **One view:** the custom columns command listed all 9 red builds with their reasons in one screen.
2. **Group by reason:** 4 were `FetchSourceFailed`, 3 were `GenericBuildFailed`, 1 was `OutOfMemoryKilled` and 1 was `PushImageToRegistryFailed`.
3. **Source:** the 4 clone failures all used the private GitLab. One token secret, attached with `oc set build-secret --source`, fixed all of them.
4. **Assemble:** the 3 Maven failures could not reach Maven Central through the proxy. Setting `MAVEN_MIRROR_URL` to the internal Nexus fixed them.
5. **Memory:** `quote-svc` got a 3 GiB limit and passed in 4 minutes.
6. **Push:** `notify-svc` pushed to Quay with no push secret. Adding one fixed it.
7. **Prove it:** one rebuild per service with `--follow --wait`, 9 runs instead of 60.

Ved saved the first step as a small script so anyone on the team could run the triage.

```bash
#!/usr/bin/env bash
set -euo pipefail

ns="${1:?usage: build-triage.sh <namespace>}"

oc get builds -n "$ns" \
  -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.phase}{"\t"}{.status.reason}{"\n"}{end}' |
  awk -F'\t' '$2 != "Complete" && $2 != "Running" { print $3 }' |
  sort | uniq -c | sort -rn
```

*build-triage.sh: counts unfinished builds by reason, so you see how many distinct problems there are.*

```plaintext
      4 FetchSourceFailed
      3 GenericBuildFailed
      1 PushImageToRegistryFailed
      1 OutOfMemoryKilled
```

---

## 8. Common Myths

**✅ Pros**

- Reality: the phase and reason point to the broken stage before you read a single log line.
- Reality: most build failures are code, dependency, credential or quota problems, not platform bugs.
- Reality: one rebuild after one fix is a test; ten blind rebuilds are just cost.
- Reality: a stuck build has no log because no pod ran, so events are where to look.

**❌ Cons**

- Myth: you have to read the full log every time to know what broke.
- Myth: when a build fails on OpenShift, the cluster is usually at fault.
- Myth: flaky builds are fixed by pressing Start build again.
- Myth: if oc logs shows nothing, there is nothing to find.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rebuilding without a change | Minutes of CPU wasted, nothing learned | Read phase, reason and log, change one thing |
| Putting a Git password in the URL | The secret shows up in logs and the BuildConfig | Use a source secret with a token |
| Fixing the last error in the log | It is usually a side effect of an earlier one | Find the first real error and fix that |
| Raising memory with no limit | One build can starve other pods on the node | Set a sensible limit in spec.resources |
| Copying proxy settings into every BuildConfig | Drift and missed services | Use cluster build defaults for the proxy |

---

## 10. Interview Questions on This Topic

Interviewers like this topic because it shows whether you have a method or just luck.

| Question | What a strong answer includes |
|---|---|
| A build is red. What do you do first? | Check phase and status.reason, then the end of the log, before any rebuild |
| A build stays in New. Why? | No pod was created: quota, LimitRange or scheduling; read events |
| FetchSourceFailed on a private repo? | Source secret with a token, oc set build-secret --source, check ref and contextDir |
| The build gets OOMKilled. Fix? | spec.resources limits on the BuildConfig, tune the build tool memory |
| Build works locally but not on the cluster? | Proxy or mirror access, missing services for tests, different base image |

#### A weak answer and a strong one

> I check the logs, and if it looks like a random failure I run the build again.

> I start with the phase and status.reason, because they tell me the stage. New means no pod, so I read events for quota or scheduling. FetchSourceFailed means the git-clone container, usually a missing source secret. GenericBuildFailed means my build tool, so I read the first real error at the end of the log. In a migration last year, nine failures turned out to be four causes once we grouped them by reason.

The strong answer has an order, links reasons to stages and shows a real result.

---

## 11. Try This Today

Break builds on purpose in the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. It takes about 30 minutes.

- **Start clean:** `oc new-app nodejs~https://github.com/sclorg/nodejs-ex.git --name=lab` and wait for a green build.
- **Break the source:** `oc patch bc/lab --type merge -p '{"spec":{"source":{"git":{"ref":"no-such-branch"}}}}'`, start a build and read the reason.
- **Break the memory:** set `spec.resources.limits.memory` to `64Mi`, rebuild and watch for `OutOfMemoryKilled`.
- **Run the triage:** use the custom columns command from section 2 and match each reason to its stage.

---

## 12. Key Takeaways

- Every red build has a phase, a status reason and a log; read all three before rebuilding.
- New or Pending means no pod ran, so look at events for quota and scheduling.
- Each reason maps to one stage: clone, builder pull, assemble, post commit or push.
- Source, pull and push secrets are attached with oc set build-secret.
- Fix the first real error, change one thing, and rebuild once.
- Next up is **Build strategies**, which compares Source, Docker, Custom and pipeline based builds and helps you choose the right one for each service.
