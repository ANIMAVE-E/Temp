# Build triggers

*OpenShift › OpenShift Builds*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-build-triggers

Neel was the only platform engineer at an edtech startup in Pune. Fourteen developers shipped six services to an OpenShift cluster, and every image was built the same way: a developer merged a pull request, then pinged Neel on Slack, and Neel ran `oc start-build` by hand. On a busy day that meant 25 to 30 builds, each one waiting for Neel to notice the message.

The cracks showed in two ways. Three times in one month, a release went out with an old image because someone forgot to ask for a build, and testers spent a whole afternoon chasing bugs that were already fixed in Git. Worse, when Red Hat shipped a patched Node.js builder image for a security issue, nobody rebuilt anything for nine days. The security scanner kept flagging 6 images and nobody owned the job. Neel knew OpenShift could start builds by itself. This lesson is how Neel set that up.

![Map of this topic. A black header node says Build triggers and points to six parts. What a trigger is, builds that start themselves. The four types, webhook, image, config and manual. Reading triggers with oc describe bc. Adding triggers with oc set triggers and YAML. When a trigger fires, run policy and cause. And interview questions, what they really ask.](../images/openshift-build-triggers/1796025922509-392729074.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Build Trigger Is

> 💡 **In one line**
> 
> A build trigger is a rule inside an OpenShift BuildConfig that tells the cluster to start a new build automatically when something specific happens, such as a Git push, a new builder image or the creation of the BuildConfig itself.

A **BuildConfig** is the recipe for turning source code into a container image: where the code lives, which strategy to use (Source to Image, Docker or Custom), which builder image to start from and where to push the result. Each run of that recipe is a **Build** object with a number, like `frontend-14`.

Without triggers, a build only starts when someone runs `oc start-build` or clicks *Start build* in the web console. Triggers live in the `spec.triggers` list of the BuildConfig, and each entry watches for one kind of event. A single BuildConfig usually has several triggers at once.

> **Note**
> 
> Triggers in this lesson belong to classic OpenShift Builds, the `build.openshift.io/v1` API. Red Hat also offers Builds for Red Hat OpenShift, based on Shipwright, and OpenShift Pipelines, based on Tekton. Those have their own trigger mechanisms, but BuildConfigs are still widely used and still part of OpenShift 4.

---

## 2. The Four Trigger Types

OpenShift supports three trigger types in the BuildConfig, and manual builds sit alongside them. Webhook triggers come in four flavours.

| Trigger | Fires when | Typical use |
|---|---|---|
| Webhook: GitHub, GitLab, Bitbucket | The Git host sends a push event to the BuildConfig webhook URL | Rebuild on every push to the tracked branch |
| Webhook: Generic | Any system sends an HTTP POST to the generic URL | CI tools, scripts, internal portals |
| ImageChange | The image stream tag used as the builder or base image gets a new image | Pick up patched base images automatically |
| ConfigChange | The BuildConfig is first created | Get a first image right after setup |
| Manual | Someone runs oc start-build or clicks Start build | Ad hoc rebuilds, testing local changes |

![How triggers feed a build. Three trigger sources sit side by side at the top: Webhook, from a Git push or an HTTP POST; ImageChange, when there is a new builder image; and ConfigChange, when the BuildConfig (BC) is created. All three point to the BuildConfig, highlighted in yellow, which creates a new Build object. That leads to the build pod, which runs the S2I or Docker build, and finally to the ImageStreamTag frontend:latest, shown in black, which gets the new image.](../images/openshift-build-triggers/1796025923823-477297941.png)

*Every trigger ends the same way: a new Build object from the same BuildConfig.*

One detail surprises people. The ConfigChange trigger only fires when the BuildConfig is **created**. Editing the BuildConfig later, for example changing the Git branch, does not start a build on its own. You start one yourself after the edit.

---

## 3. Reading the Triggers on a BuildConfig

Before changing anything, Neel looked at what the existing BuildConfig already had. `oc describe` shows the triggers and the full webhook URLs.

```bash
oc project learn-dev
oc describe bc/frontend
```

*Describe the BuildConfig in the learn-dev project.*

On an OpenShift 4 cluster the relevant part of the output looks like this; your cluster URL and names will differ.

```plaintext
Name:		frontend
Namespace:	learn-dev
Latest Version:	14

Strategy:	Source
URL:		https://github.com/example-edtech/frontend.git
Ref:		main
From Image:	ImageStreamTag openshift/nodejs:20-ubi9
Output to:	ImageStreamTag frontend:latest

Build Run Policy:	Serial
Triggered by:		<none>
```

*Triggered by: <none>* is the whole story of Neel's problem. Interestingly, if the team had created the app with `oc new-app https://github.com/...`, OpenShift would have added GitHub, Generic, ImageChange and ConfigChange triggers automatically. Someone had written the BuildConfig by hand months earlier and left the list empty.

---

## 4. Adding and Removing Triggers with oc set triggers

The quickest way to manage triggers is `oc set triggers`. Each flag adds one trigger, and `--remove` takes it away again.

```bash
oc set triggers bc/frontend --from-github
oc set triggers bc/frontend --from-webhook
oc set triggers bc/frontend --from-image=openshift/nodejs:20-ubi9
oc set triggers bc/frontend --from-config
oc set triggers bc/frontend --from-webhook --remove
```

*Add a GitHub webhook, a generic webhook, an image change trigger and a config change trigger, then remove the generic one again.*

- **--from-github:** adds a GitHub webhook trigger with a random secret. `--from-gitlab` and `--from-bitbucket` work the same way.
- **--from-webhook:** adds a generic webhook trigger for any HTTP caller.
- **--from-image:** adds an image change trigger on the given image stream tag, written as `namespace/name:tag`.
- **--from-config:** adds a config change trigger.
- **--remove:** removes the trigger named by the other flag. `--remove-all` clears every trigger.

Running `oc describe bc/frontend` again now shows the new list.

```plaintext
Build Run Policy:	Serial
Triggered by:		Config, ImageChange
Webhook GitHub:
	URL:	https://api.ocp.example.in:6443/apis/build.openshift.io/v1/namespaces/learn-dev/buildconfigs/frontend/webhooks/<secret>/github
```

Webhook triggers appear as their own lines with a URL. The real secret replaces `<secret>` in that URL, and the next topic covers wiring it into GitHub safely.

---

## 5. Triggers in YAML

For anything that lives in Git or is managed by Argo CD, write triggers straight into the BuildConfig. Here is the version Neel committed for the frontend service.

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: frontend-webhook
  namespace: learn-dev
type: Opaque
stringData:
  WebHookSecretKey: 7d41c9a2e8b05f36
---
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: frontend
  namespace: learn-dev
spec:
  runPolicy: SerialLatestOnly
  source:
    type: Git
    git:
      uri: https://github.com/example-edtech/frontend.git
      ref: main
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
      name: frontend:latest
  triggers:
    - type: GitHub
      github:
        secretReference:
          name: frontend-webhook
    - type: Generic
      generic:
        secretReference:
          name: frontend-webhook
    - type: ImageChange
      imageChange: {}
    - type: ConfigChange
```

*A BuildConfig with all three trigger types. The webhook secret comes from a Secret instead of plain text.*

- **secretReference:** points to a Secret whose key must be named `WebHookSecretKey`. Keeping the value in a Secret means it does not show up in plain text in the BuildConfig.
- **imageChange: {}:** with no `from` means "watch the image used in the strategy", here `openshift/nodejs:20-ubi9`. The strategy must point at an ImageStreamTag for this to work.
- **ConfigChange:** has no extra fields. It fires once, when this object is first created.
- **runPolicy:** decides what happens when triggers fire faster than builds finish. The next section explains it.

---

## 6. What Happens When a Trigger Fires

![Flow of a fired trigger in two rows. First row: trigger fires, the event hits the API. Then the run policy, highlighted in yellow, which decides to run now or queue. Then a new Build, frontend-15. Second row: the build pod clones, builds and pushes. Finally the image stream is updated with a new digest on the tag, shown in black.](../images/openshift-build-triggers/1796025925132-337963257.png)

*A trigger never runs a build directly. It asks the BuildConfig for a new Build, and the run policy decides when it runs.*

Every trigger creates a new Build object from the BuildConfig. The **run policy** then decides whether it runs now or waits.

| runPolicy | Behaviour | Good for |
|---|---|---|
| Serial (default) | Builds run one after another in the order they were created | Most apps; every commit gets its own image |
| SerialLatestOnly | Builds run one at a time, and queued builds are cancelled when a newer one arrives | Busy repos where only the newest commit matters |
| Parallel | Builds run at the same time, finishing in any order | Independent builds where order does not matter |

With 14 developers merging in bursts, Neel picked `SerialLatestOnly`. If five pushes land in two minutes, the cluster builds the first and the newest, not all five.

#### Which trigger started this build?

Every Build records its cause. This is the first thing to check when someone asks "why did a build start at 3 AM?"

```bash
oc get builds -l buildconfig=frontend
oc describe build/frontend-15 | grep -A3 'Build trigger cause'
```

```plaintext
NAME          TYPE     FROM          STATUS     STARTED          DURATION
frontend-14   Source   Git@4f2a9c1   Complete   3 hours ago      2m31s
frontend-15   Source   Git@a71d03e   Running    40 seconds ago

Build trigger cause:	GitHub WebHook
Commit:			a71d03e (Fix rounding in quiz score)
Author/Committer:	Neel Joshi / GitHub
```

For an image change build the cause reads *Image change* along with the image that changed, and a hand started build reads *Manually triggered*.

---

## 7. Neel's Setup, Done Properly

Neel rolled the change out to all six services in one afternoon, one service at a time.

1. **Audit:** run `oc describe bc` for each service and note which triggers exist.
2. **Create the webhook Secret:** one Secret per BuildConfig, with the key `WebHookSecretKey`.
3. **Add triggers in YAML:** GitHub webhook, ImageChange and ConfigChange, committed to the platform repo.
4. **Set the run policy:** `SerialLatestOnly` for busy services, `Serial` for the rest.
5. **Register the webhook:** paste the URL from `oc describe bc` into the GitHub repo settings.
6. **Verify:** push an empty commit and watch `oc get builds -w` pick it up within seconds.

> 💡 **What changed**
> 
> The next Node.js builder image update arrived on a Tuesday. By the time Neel saw the release note, all six services had already rebuilt on the patched image, and the scanner showed zero flagged images. Nobody pinged anybody on Slack. The cluster now reacts to events instead of waiting for a person.

---

## 8. Common Myths

**✅ Pros**

- Reality: ConfigChange fires only when the BuildConfig is created, not on later edits.
- Reality: an image change trigger only fires when the image stream tag actually changes.
- Reality: one BuildConfig can and usually does have several triggers at once.
- Reality: a trigger only starts a build; rolling out the new image is a separate step.

**❌ Cons**

- Myth: editing a BuildConfig always starts a new build.
- Myth: image change triggers watch Docker Hub or Quay directly.
- Myth: you have to pick one trigger type per BuildConfig.
- Myth: a successful triggered build means the new version is live.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing a BuildConfig with an empty triggers list | Builds only happen when someone remembers | Add webhook, ImageChange and ConfigChange triggers |
| Putting the webhook secret inline in YAML in Git | Anyone with repo access can trigger builds | Use secretReference with a Secret |
| Using a DockerImage builder with imageChange: {} | The image change trigger has nothing to watch | Point the strategy at an ImageStreamTag |
| Leaving runPolicy as Serial on a busy repo | A long queue of builds for old commits | Use SerialLatestOnly where only the newest commit matters |
| Assuming a config edit rebuilds the image | The old image keeps running for days | Run oc start-build after changing the BuildConfig |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What build triggers does OpenShift support? | Webhooks (GitHub, GitLab, Bitbucket, generic), ImageChange, ConfigChange, plus manual builds |
| When does ConfigChange fire? | Only when the BuildConfig is created, not on later updates |
| How does an image change trigger know what to watch? | Empty imageChange watches the strategy's ImageStreamTag; a from field names another one |
| How do you find why a build started? | oc describe build shows Build trigger cause, commit or image details |
| What does runPolicy control? | Serial, SerialLatestOnly or Parallel handling of builds that pile up |

#### A weak answer and a strong one

> Triggers start builds automatically when code changes.

> A BuildConfig has a triggers list. Git webhooks from GitHub, GitLab, Bitbucket or a generic caller start a build on push, an ImageChange trigger rebuilds when the builder image stream tag gets a new image, and ConfigChange builds once when the BuildConfig is created. I keep webhook secrets in a Secret through secretReference, use SerialLatestOnly on busy repos, and check Build trigger cause in oc describe build when a build starts unexpectedly.

The strong answer names every type, explains the ConfigChange catch and shows the candidate has operated triggers, not just read about them.

---

## 11. Try This Today

This takes about 30 minutes on the free Developer Sandbox for Red Hat OpenShift or on OpenShift Local on your laptop.

- **Create an app:** `oc new-app nodejs~https://github.com/sclorg/nodejs-ex.git --name=demo` and wait for the first build.
- **Inspect:** run `oc describe bc/demo` and note the four triggers that `oc new-app` added.
- **Remove and re add:** run `oc set triggers bc/demo --from-github --remove`, describe again, then add it back.
- **Find the cause:** run `oc describe build/demo-1` and read the Build trigger cause line.
- **Play with policy:** patch `runPolicy` to `SerialLatestOnly`, start three builds quickly with `oc start-build demo` and see which get cancelled.

---

## 12. Key Takeaways

- Build triggers live in spec.triggers of a BuildConfig and start builds without a human.
- Webhook triggers react to Git pushes or any HTTP caller; ImageChange reacts to a new builder image; ConfigChange fires once at creation.
- oc set triggers is the fast way to add or remove triggers; YAML with secretReference is the way to keep them in Git.
- runPolicy decides how builds queue when triggers fire faster than builds finish.
- oc describe build shows the trigger cause, which answers most "why did this build run?" questions.
- Next up is **Git triggers**, which wires GitHub, GitLab, Bitbucket and generic webhooks to a BuildConfig step by step and fixes the usual 403 and branch problems.
