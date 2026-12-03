# BuildConfig

*OpenShift › OpenShift Builds*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-buildconfig

Mira had just taken over the platform work at a B2B invoicing company in Chennai. The apps already ran on OpenShift, but every image was still built on one old Jenkins virtual machine with Docker installed. Six teams shared it. On a normal day a build waited 25 minutes in the queue before it even started, and the Friday before a GST filing deadline the queue hit 41 jobs.

Then two things happened in the same month. The Jenkins VM ran out of disk during a release and every build failed for half a day. A week later a security audit flagged that the Jenkins agent could reach the Docker socket as root, which meant any build script could take over the machine. The CTO asked Mira one question: "We already pay for an OpenShift cluster with 18 worker nodes. Why are we building images on one fragile VM?" The answer was the BuildConfig, and this lesson is how Mira moved every build onto the cluster.

![Map of this topic. At the top is BuildConfig in a black box. Below it, inside a dashed box, are six parts: what it is, a recipe for builds. Run and watch with oc start-build and logs. How a build runs, clone, build and push. Triggers and policy, webhook, image and config. Anatomy in YAML, source, strategy and output. And interview questions, what they really ask.](../images/openshift-buildconfig/1796026310709-393587551.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a BuildConfig Actually Is

> 💡 **In one line**
> 
> A BuildConfig is an OpenShift API object that describes how to turn source code into a container image: where the source is, which build strategy to use, where to push the result and what should start a new build, so that every run creates a Build object and a build pod on the cluster.

Think of the BuildConfig as a recipe and each **Build** as one time the recipe was cooked. The BuildConfig named `invoice-api` produces Builds called `invoice-api-1`, `invoice-api-2` and so on. Each Build runs in its own pod, which clones the code, builds the image with Buildah and pushes it to a registry.

BuildConfig lives in the `build.openshift.io/v1` API group and is part of OpenShift itself, not plain Kubernetes. Since OpenShift 4.14 the build system is an optional cluster capability, so a cluster installed without it will not have BuildConfigs at all. Red Hat also ships a newer system called builds for Red Hat OpenShift, based on the Shipwright project, but BuildConfig is still what most existing clusters use.

---

## 2. How a Build Runs

Here is the path from a commit to a ready image once the BuildConfig is in place.

![Build flow in two rows. Top row from left to right: Git push, a commit on main. Webhook call, from GitHub to the API server. BuildConfig, which creates a Build, highlighted in yellow. An arrow goes down to the second row: build pod, which clones and assembles. Push image, to the internal registry. Tag updated, invoice-api:latest, shown in black as the final result.](../images/openshift-buildconfig/1796026311409-266324157.png)

*No Jenkins VM, no Docker socket. The cluster does the whole build in a short lived pod.*

- **Clone:** the build pod fetches the Git repository at the commit that triggered it.
- **Assemble:** the chosen strategy builds the image. Source strategy adds your code to a builder image; Docker strategy runs your Dockerfile.
- **Push:** the result goes to the internal registry or an external one such as Quay.
- **Tag:** the output image stream tag moves to the new digest, which can trigger a Deployment rollout.

Because each build is just a pod, the scheduler spreads builds across worker nodes. Six teams no longer wait for one machine.

---

## 3. Anatomy of a BuildConfig

This is the BuildConfig Mira wrote for the invoice API, a Node.js service that lives in the `service` folder of its repository.

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: invoice-api
  namespace: billing
  labels:
    app: invoice-api
spec:
  runPolicy: Serial
  source:
    type: Git
    git:
      uri: https://github.com/example-org/invoice-api.git
      ref: main
    contextDir: service
  strategy:
    type: Source
    sourceStrategy:
      from:
        kind: ImageStreamTag
        namespace: openshift
        name: nodejs:20-ubi9
  output:
    to:
      kind: ImageStreamTag
      name: invoice-api:latest
  triggers:
    - type: GitHub
      github:
        secretReference:
          name: invoice-api-webhook
    - type: ConfigChange
    - type: ImageChange
      imageChange: {}
  resources:
    requests:
      cpu: 500m
      memory: 1Gi
    limits:
      cpu: "2"
      memory: 2Gi
  successfulBuildsHistoryLimit: 5
  failedBuildsHistoryLimit: 5
  completionDeadlineSeconds: 1800
```

*invoice-api-bc.yaml*

| Field | What it controls |
|---|---|
| `source.git.uri`, `ref` | Which repository and branch to clone |
| `source.contextDir` | The folder inside the repository to build, useful for monorepos |
| `strategy.sourceStrategy.from` | The builder image, here Node.js 20 on UBI 9 from the `openshift` project |
| `output.to` | Where the finished image goes, here an image stream tag |
| `triggers` | What starts a new build automatically |
| `runPolicy` | What happens when a new build starts while another is running |
| `resources` | CPU and memory for the build pod |
| `successfulBuildsHistoryLimit` | How many finished Build objects to keep; old ones are removed |
| `completionDeadlineSeconds` | Kill a stuck build after this many seconds, here 30 minutes |

---

## 4. Build Strategies at a Glance

The `strategy` section decides how the image is assembled. The next few topics go deep on each one.

| Strategy | What you give it | Good for | Watch out for |
|---|---|---|---|
| Source (S2I) | Source code and a builder image | Standard Node.js, Java, Python apps | Less control over the final image layers |
| Docker | A Dockerfile in the repository | Teams that already have Dockerfiles | The final image must run as a non root user |
| Custom | Your own builder image that does everything | Unusual build tools | Needs extra privileges, rarely allowed |
| JenkinsPipeline | A Jenkinsfile | Old OpenShift 3 setups | Deprecated; use OpenShift Pipelines instead |

---

## 5. Creating and Running Builds

Mira created the output image stream and a webhook secret first, then applied the BuildConfig. These commands assume you are logged in to the `billing` project with edit rights.

```bash
oc create imagestream invoice-api -n billing
oc create secret generic invoice-api-webhook -n billing \
  --from-literal=WebHookSecretKey="$(openssl rand -hex 20)"
oc apply -f invoice-api-bc.yaml
```

*The secret key must be named `WebHookSecretKey`; OpenShift reads that exact key.*

```plaintext
imagestream.image.openshift.io/invoice-api created
secret/invoice-api-webhook created
buildconfig.build.openshift.io/invoice-api created
```

Because of the `ConfigChange` trigger, creating the BuildConfig started `invoice-api-1` straight away. To start one by hand and stream its logs:

```bash
oc start-build invoice-api --follow -n billing
```

A trimmed run on an OpenShift 4.18 cluster looks like this; your commit and digests will differ.

```plaintext
build.build.openshift.io/invoice-api-2 started
Cloning "https://github.com/example-org/invoice-api.git" ...
	Commit:	3f9c2d1 (Add GST rounding fix)
	Author:	Mira Iyer <mira@example.com>
	Date:	Mon Nov 30 11:02:41 2026 +0530
...
STEP 1/9: FROM image-registry.openshift-image-registry.svc:5000/openshift/nodejs@sha256:5c8e1d...
...
Successfully pushed image-registry.openshift-image-registry.svc:5000/billing/invoice-api@sha256:9b4f27...
Push successful
```

```bash
oc get builds -n billing
```

```plaintext
NAME            TYPE     FROM          STATUS     STARTED          DURATION
invoice-api-1   Source   Git@a71be04   Complete   2 hours ago      3m58s
invoice-api-2   Source   Git@3f9c2d1   Complete   4 minutes ago    3m41s
```

#### Everyday build commands

| Command | What it does |
|---|---|
| `oc logs -f bc/invoice-api` | Follow the logs of the latest build |
| `oc start-build invoice-api --commit=3f9c2d1` | Build a specific commit |
| `oc cancel-build invoice-api-3` | Stop a running or pending build |
| `oc describe build invoice-api-2` | See the trigger cause, timing and events |
| `oc new-build https://github.com/example-org/invoice-api.git --strategy=source` | Generate a BuildConfig and image stream from a repository |

---

## 6. Triggers and Run Policy

Triggers decide when builds start. Run policy decides what happens when several start close together.

![Build triggers from top to bottom. Three sources point into the BuildConfig: a GitHub webhook for a new commit, an image change when the builder image is updated, and a manual start with oc start-build. The BuildConfig, highlighted in yellow, creates a new Build object. The runPolicy decides ordering, where Serial queues the rest. At the bottom, shown in black, the build runs with one pod per build.](../images/openshift-buildconfig/1796026312209-850949522.png)

*Every trigger creates a Build object. The run policy then decides when that build actually runs.*

- **GitHub, GitLab, Bitbucket and Generic webhooks:** the Git host calls a URL on the API server after a push.
- **ImageChange:** rebuilds when the builder image changes, so security fixes in `nodejs:20-ubi9` reach your app without anyone remembering to rebuild.
- **ConfigChange:** starts one build when the BuildConfig is first created.

To wire up GitHub, Mira read the webhook URL and the secret, then added them under the repository's Settings, Webhooks page with content type `application/json`.

```bash
oc describe bc/invoice-api -n billing | grep -A1 'Webhook GitHub'
oc get secret invoice-api-webhook -n billing -o jsonpath='{.data.WebHookSecretKey}' | base64 -d
```

```plaintext
Webhook GitHub:
	URL:	https://api.ocp.example.com:6443/apis/build.openshift.io/v1/namespaces/billing/buildconfigs/invoice-api/webhooks/<secret>/github
4be1c08f9a7d2e63b05c9e1f7a2d84c6b3e05f19
```

Replace `<secret>` in the URL with the value printed on the last line. The API server must be reachable from GitHub for this to work; for a private cluster, use a Generic webhook from an internal tool or a pipeline instead.

| runPolicy | Behaviour | When to use it |
|---|---|---|
| Serial | Builds run one at a time in the order created; this is the default | Most apps |
| SerialLatestOnly | Runs one at a time and cancels queued builds except the newest | Busy repositories with many pushes |
| Parallel | Builds run at the same time; completion order is not guaranteed | Independent builds such as different commits for testing |

---

## 7. Mira's Builds, Replayed Properly

Over two weeks Mira moved all 23 services off the Jenkins VM. The steps were the same for each one.

1. **Create the image stream** for the service's output.
2. **Pick a strategy:** Source for 17 services with standard layouts, Docker for 6 that had working Dockerfiles.
3. **Apply the BuildConfig** with resource limits and history limits set.
4. **Add the webhook** in GitHub with its own secret per BuildConfig.
5. **Use SerialLatestOnly** for the two busiest repositories, so ten quick pushes do not queue ten builds.
6. **Add an image trigger** on each Deployment so a successful build rolls out to the dev project.
7. **Switch off the Jenkins VM** after a week of parallel running.

Average time from push to running in dev dropped from 25 minutes of queueing plus 6 minutes of building to about 4 minutes in total. On the next GST deadline Friday, 63 builds ran across the worker nodes with no queue at all, and the audit finding about the Docker socket was closed.

> 💡 **Why builds belong on the cluster**
> 
> Builds on OpenShift run as normal unprivileged pods under the project's `builder` service account, with quotas, logs and RBAC like any other workload. There is no shared Docker daemon to break or misuse, and capacity grows with the cluster instead of one VM.

---

## 8. Common Myths

**✅ Pros**

- Reality: a BuildConfig is only the recipe; each run is a separate Build object with its own pod.
- Reality: OpenShift builds use Buildah inside the build pod, with no Docker daemon on the node.
- Reality: Docker strategy builds from your Dockerfile, so existing Dockerfiles keep working.
- Reality: build history limits clean up old Build objects automatically.

**❌ Cons**

- Myth: a BuildConfig is the build itself.
- Myth: OpenShift builds need Docker installed on worker nodes.
- Myth: you must rewrite every app for S2I to build on OpenShift.
- Myth: old builds pile up forever unless you delete them by hand.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No resource limits on build pods | A heavy build starves apps on the same node | Set `resources` requests and limits |
| Output image stream not created | The build finishes but the push has nowhere to go | Create the image stream before the first build |
| Webhook secret key with the wrong name | GitHub calls are rejected | Name the key `WebHookSecretKey` |
| Using Parallel for app images | An older commit can finish last and win the tag | Use Serial or SerialLatestOnly |
| No `completionDeadlineSeconds` | A hung build holds resources for hours | Set a deadline such as 1800 seconds |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| BuildConfig versus Build? | BuildConfig is the recipe; each Build is one run with its own pod and logs |
| What are the build strategies? | Source, Docker, Custom, and the deprecated JenkinsPipeline |
| How do builds start automatically? | Webhook, ImageChange and ConfigChange triggers |
| What does runPolicy do? | Serial, SerialLatestOnly or Parallel ordering of builds |
| Why build on the cluster at all? | No shared Docker daemon, RBAC and quotas, scales with nodes, triggers tie into image streams |

#### A weak answer and a strong one

> A BuildConfig is a YAML file that builds a Docker image on OpenShift.

> A BuildConfig is the recipe for building an image: Git source, a strategy such as Source or Docker, an output image stream tag and triggers. Each run creates a Build and a pod that clones, builds with Buildah and pushes. I use a GitHub webhook plus an ImageChange trigger so builder image fixes rebuild automatically, and SerialLatestOnly on busy repos. Moving our builds onto BuildConfigs cut push to dev from about 30 minutes to 4.

The strong answer names every part of the object, explains what happens at run time and closes with a real result.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. This takes about 15 minutes.

- **Generate one:** `oc new-build nodejs:20-ubi9~https://github.com/sclorg/nodejs-ex --name=demo`.
- **Read it:** `oc get bc/demo -o yaml` and find the source, strategy, output and triggers sections.
- **Run it:** `oc start-build demo --follow`, then `oc get builds`.
- **Change policy:** `oc patch bc/demo --type=merge -p '{"spec":{"runPolicy":"SerialLatestOnly"}}'`, start three builds quickly and watch which ones get cancelled.

---

## 12. Key Takeaways

- A BuildConfig is the recipe; each Build is one run in its own pod.
- The four main parts are source, strategy, output and triggers.
- Source, Docker and Custom are the build strategies; JenkinsPipeline is deprecated.
- Webhook, ImageChange and ConfigChange triggers start builds without anyone typing a command.
- runPolicy controls ordering; Serial is the default and SerialLatestOnly suits busy repositories.
- Next up is **Source-to-Image**, which shows how S2I turns plain source code into a runnable image without a Dockerfile.
