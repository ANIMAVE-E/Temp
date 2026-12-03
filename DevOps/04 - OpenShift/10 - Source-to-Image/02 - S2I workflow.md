# S2I workflow

*OpenShift › Source-to-Image*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-s2i-workflow

Prisha was a backend developer at a food delivery startup in Hyderabad. The menu service ran on an OpenShift development cluster, and every change followed the same ritual. Commit to GitHub. Message the DevOps channel on Slack. Wait for someone to run a Jenkins job that built a Docker image, pushed it to Quay and edited a manifest. Then wait for the pods to restart.

On a good day that loop took 25 minutes. Prisha deployed about six times a day while testing new offers for the weekend rush, which meant two and a half hours of waiting, every day, for a team of five developers doing the same. The cluster already had a Node.js builder installed. Nobody had set up the workflow around it. This topic walks through that workflow, from the first command to a running pod.

![Map of this topic. A black header node S2I workflow points to six parts. oc new-app, one command that creates four objects. Incremental builds, reuse the last image. Starting builds, start-build and build phases. Rollout, new image and new pods. Triggers, webhook, image and config. And interview questions, what they really ask.](../images/openshift-s2i-workflow/1796026389016-973264513.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the S2I Workflow Is

> 💡 **In one line**
> 
> The S2I workflow is the chain of events from a code change to a running pod on OpenShift: a trigger starts a Build from a BuildConfig, the build pod runs the builder's scripts and pushes a new image to an ImageStreamTag, and the Deployment watching that tag rolls out fresh pods.

The previous topic covered the parts: builder image, scripts, build pod, BuildConfig. This one covers how they move. You will see which commands create the objects, how a build is started by hand or by a webhook, how to read its progress, how to make repeat builds faster, and how the new image reaches running pods.

> Architecture tells you what the parts are. Workflow tells you what happens when you press enter.

---

## 2. Step One: oc new-app With the Tilde

The fastest way into the workflow is `oc new-app`. The tilde between the builder and the repository tells OpenShift to do an S2I build of that source with that builder.

```bash
oc new-project menu-dev
oc new-app nodejs:20-ubi9~https://github.com/example-food/menu-api.git#develop --name=menu-api
```

*The part after `#` picks the branch. `--name` sets the name used for every object.*

On an OpenShift 4.16 cluster the output looks like this, trimmed; image IDs and wording vary a little between versions.

```plaintext
--> Found image 3c1f0b2 (2 weeks old) in image stream "openshift/nodejs" under tag "20-ubi9" for "nodejs:20-ubi9"

    * A source build using source code from https://github.com/example-food/menu-api.git#develop will be created
      * The resulting image will be pushed to image stream tag "menu-api:latest"
      * Use 'oc start-build' to trigger a new build

--> Creating resources ...
    imagestream.image.openshift.io "menu-api" created
    buildconfig.build.openshift.io "menu-api" created
    deployment.apps "menu-api" created
    service "menu-api" created
--> Success
    Build scheduled, use 'oc logs -f buildconfig/menu-api' to track its progress.
```

One command created four objects: an ImageStream to hold the output, a BuildConfig with the recipe, a Deployment with an image trigger pointing at `menu-api:latest`, and a Service on the port the builder exposes, 8080 for Node.js. Expose it with `oc expose service/menu-api` to get a Route.

---

## 3. Starting and Watching a Build

Every run of a BuildConfig creates a **Build** object with a number: `menu-api-1`, `menu-api-2` and so on. You can start one by hand and stream its log in the same command.

```bash
oc start-build menu-api --follow
oc get builds
```

*`--follow` streams the build log until it finishes.*

```plaintext
NAME          TYPE     FROM          STATUS     STARTED          DURATION
menu-api-1    Source   Git@4f9c2ab   Complete   2 hours ago      3m12s
menu-api-2    Source   Git@9a7d310   Failed     40 minutes ago   48s
menu-api-3    Source   Git@b51e6c2   Complete   2 minutes ago    3m05s
```

Each Build moves through a fixed set of phases. Knowing them saves time when something sticks.

![Build phases from top to bottom. New, the Build object is created. Pending, waiting for a build pod to be scheduled. Running, clone, assemble and push, highlighted in yellow. From Running there are two outcomes: Complete, image pushed, shown in black, or Failed or Error, read oc logs, shown in grey.](../images/openshift-s2i-workflow/1796026390993-258932752.png)

*A build that sits in Pending usually means the build pod cannot be scheduled. Check quotas and events.*

- **Pending for long:** run `oc get events --sort-by=.lastTimestamp`. A full project quota or a missing pull secret is the usual cause.
- **Failed:** the build ran and something inside it broke, such as a failed `npm install`. Read `oc logs build/menu-api-2`.
- **Cancelled:** someone ran `oc cancel-build`, or a newer build replaced it under the run policy.

What happens when two pushes land a few seconds apart is set by `spec.runPolicy`. The default, `Serial`, runs builds one after another in order. `SerialLatestOnly` also runs one at a time but cancels queued builds that a newer one has made pointless, which suits a busy development branch. `Parallel` lets builds run side by side, and the order they finish in is not guaranteed.

For quick experiments you can skip Git completely. A binary build uploads your local folder as the source.

```bash
oc new-build --name=menu-api-scratch --binary --image-stream=openshift/nodejs:20-ubi9
oc start-build menu-api-scratch --from-dir=. --follow
```

*The local folder is packed and sent to the build pod. Nothing is committed anywhere.*

---

## 4. Triggers: Letting Builds Start Themselves

Starting builds by hand is how Prisha's team got stuck. Triggers on the BuildConfig remove the human from the loop.

| Trigger | Starts a build when | Typical use |
|---|---|---|
| GitHub, GitLab, Bitbucket webhook | The Git host calls the BuildConfig's webhook URL after a push | Build on every push to a branch |
| Generic webhook | Any system sends a POST to the generic URL | Other CI tools or scripts |
| ImageChange | The builder ImageStreamTag points to a new image | Rebuild when the base is patched |
| ConfigChange | The BuildConfig is first created | Run the first build automatically |

Here is Prisha's BuildConfig after adding a GitHub trigger and turning on incremental builds.

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: menu-api
  namespace: menu-dev
spec:
  source:
    type: Git
    git:
      uri: https://github.com/example-food/menu-api.git
      ref: develop
  strategy:
    type: Source
    sourceStrategy:
      from:
        kind: ImageStreamTag
        namespace: openshift
        name: nodejs:20-ubi9
      incremental: true
  output:
    to:
      kind: ImageStreamTag
      name: menu-api:latest
  triggers:
    - type: GitHub
      github:
        secretReference:
          name: menu-api-gh-webhook
    - type: ImageChange
      imageChange: {}
    - type: ConfigChange
```

*The webhook secret lives in a Secret, not in the YAML.*

```bash
oc create secret generic menu-api-gh-webhook --from-literal=WebHookSecretKey="$(openssl rand -hex 20)"
oc describe bc/menu-api | grep -A1 'Webhook GitHub'
```

*The key must be called `WebHookSecretKey`. The describe command prints the URL to paste into GitHub.*

```plaintext
Webhook GitHub:
	URL:	https://api.dev.example.com:6443/apis/build.openshift.io/v1/namespaces/menu-dev/buildconfigs/menu-api/webhooks/<secret>/github
```

Replace `<secret>` with the value stored in the Secret, then add the URL in the repository's webhook settings with content type `application/json`. The GitHub servers must be able to reach the cluster's API URL.

> **Note**
> 
> On recent OpenShift versions, unauthenticated users can no longer call build webhooks by default. If GitHub gets a 403, a project admin can allow it with `oc policy add-role-to-group system:webhook system:unauthenticated -n menu-dev`, after checking the security policy of your company.

---

## 5. Incremental Builds: Faster Repeat Builds

A normal S2I build starts from the clean builder every time, so `npm install` downloads every package again. With `incremental: true`, OpenShift first runs the builder's `save-artifacts` script against the previous output image, and `assemble` restores those files before installing.

```bash
oc patch bc/menu-api --type=merge -p '{"spec":{"strategy":{"sourceStrategy":{"incremental":true}}}}'
oc start-build menu-api --follow
oc get builds -l buildconfig=menu-api
```

*Turn it on, run one normal build to create a previous image, then compare durations.*

```plaintext
NAME          TYPE     FROM          STATUS     STARTED          DURATION
menu-api-4    Source   Git@c02f9e1   Complete   9 minutes ago    3m10s
menu-api-5    Source   Git@7e44ab0   Complete   1 minute ago     1m05s
```

The exact gain depends on the builder and the app. It only works when the builder ships a `save-artifacts` script, and the cache comes from the last image, so a changed lock file still triggers a full install for the packages that changed.

---

## 6. From New Image to Running Pods

A finished build is only half the workflow. The new image must reach the pods. `oc new-app` already added an image trigger to the Deployment. If you created the Deployment yourself, add one.

```bash
oc set triggers deployment/menu-api --from-image=menu-api:latest -c menu-api
oc rollout status deployment/menu-api
```

*When `menu-api:latest` moves to a new image, OpenShift updates the container image and the Deployment rolls out.*

```plaintext
Waiting for deployment "menu-api" rollout to finish: 1 old replicas are pending termination...
deployment "menu-api" successfully rolled out
```

![The full S2I workflow in two rows. First row: git push to develop, then the GitHub webhook calls the API, then a new Build menu-api-15 starts, highlighted in yellow. Second row: the build pod clones and assembles, then pushes the image as menu-api:latest, then the Deployment rolls new pods, shown in black as the final outcome.](../images/openshift-s2i-workflow/1796026389970-876216591.png)

*One git push, no Slack message, no manual step.*

---

## 7. Prisha's Loop, Replayed Properly

Prisha set up the workflow on a Friday afternoon. These were the steps.

1. **Create the app:** `oc new-app nodejs:20-ubi9~https://github.com/example-food/menu-api.git#develop --name=menu-api`.
2. **Expose it:** `oc expose service/menu-api` gave the testers a stable URL.
3. **Add the webhook:** created the Secret, copied the URL from `oc describe bc/menu-api` into GitHub.
4. **Speed up repeats:** patched the BuildConfig with `incremental: true`.
5. **Check the trigger:** confirmed the Deployment's image trigger with `oc set triggers deployment/menu-api`.
6. **Test it:** pushed a one line change and watched `oc get builds -w` pick it up within seconds.

The loop went from 25 minutes to about three: one minute for the incremental build, a few seconds to push, and a rolling update. Six deploys a day now cost the team under 20 minutes instead of two and a half hours, and nobody had to ask the DevOps channel for a Jenkins run.

> 💡 **What changed**
> 
> The builder image was already on the cluster. The gain came from wiring the workflow end to end: a webhook to start builds, incremental builds to keep them short, and an image trigger so the Deployment follows the ImageStreamTag on its own.

---

## 8. Common Myths

**✅ Pros**

- Reality: a webhook or image trigger can start every build without anyone typing a command.
- Reality: oc new-app is a shortcut; you can write the same objects as YAML and keep them in Git.
- Reality: binary builds let you build from a local folder before you commit anything.
- Reality: a build finishing does not mean pods changed; the Deployment needs an image trigger.

**❌ Cons**

- Myth: S2I builds always need someone to run oc start-build.
- Myth: apps made with oc new-app cannot be managed with GitOps.
- Myth: S2I only works from a Git repository.
- Myth: a Complete build means the new code is already live.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pasting the webhook URL with the secret placeholder left in | GitHub calls fail and builds never start | Replace it with the WebHookSecretKey value |
| Deployment without an image trigger | Builds complete but old pods keep running | Use oc set triggers with --from-image |
| Expecting incremental to speed up every builder | No gain, because the builder has no save-artifacts | Check the builder's scripts first |
| Ignoring builds stuck in Pending | Hours lost waiting on a quota or pull secret problem | Read oc get events in the project |
| Building from main on a dev cluster | Unreviewed work and release code get mixed | Point each BuildConfig at the right branch with ref |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does oc new-app create for an S2I app? | ImageStream, BuildConfig, Deployment with an image trigger, Service |
| How do builds start automatically? | Git webhooks with a secret, ImageChange and ConfigChange triggers |
| What are the build phases? | New, Pending, Running, then Complete, Failed, Error or Cancelled |
| What is an incremental build? | save-artifacts from the previous image restored by assemble, needs builder support |
| How does a new image reach the pods? | The Deployment image trigger follows the ImageStreamTag and rolls out |

#### A weak answer and a strong one

> You run oc start-build and the app gets deployed.

> A GitHub webhook with a WebHookSecretKey starts a Build from the BuildConfig. The build pod clones the branch, runs assemble, with incremental builds restoring cached dependencies through save-artifacts, and pushes to menu-api:latest. The Deployment has an image trigger on that tag, so it rolls out new pods. In my last team this cut the commit to pod loop from 25 minutes to about 3.

The strong answer follows the change all the way to the pod and names the object that links each step to the next.

---

## 11. Try This Today

- **Get a cluster:** use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local.
- **Fork a sample:** fork `https://github.com/sclorg/nodejs-ex` to your own GitHub account.
- **Create the app:** run `oc new-app nodejs:20-ubi9~https://github.com/YOUR_USER/nodejs-ex.git --name=lab` and `oc expose service/lab`.
- **Wire a webhook:** create a Secret with `WebHookSecretKey`, add a GitHub trigger, and add the URL to your fork.
- **Push and watch:** change a line of text, push, and run `oc get builds -w` and `oc rollout status deployment/lab`.

---

## 12. Key Takeaways

- oc new-app with builder~repo creates an ImageStream, BuildConfig, Deployment and Service in one go.
- Each run of a BuildConfig is a numbered Build that moves through New, Pending, Running and an end phase.
- Webhook, ImageChange and ConfigChange triggers start builds without anyone typing a command.
- Incremental builds reuse artifacts from the previous image when the builder has a save-artifacts script.
- An image trigger on the Deployment closes the loop, which took Prisha's team from 25 minutes to about 3.
- Next up is **Builder images**, which shows what goes inside a builder and how to create and publish your own.
