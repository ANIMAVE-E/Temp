# Import from Git

*OpenShift › Developer Experience*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-import-from-git

Samar was the only DevOps engineer at a bike taxi startup in Hyderabad with about 60 developers and 1.2 lakh rides a day. Every new service followed the same slow path. A developer opened a ticket, Samar wrote a BuildConfig, a Deployment, a Service and a Route by hand, and the developer waited. Each ticket took about two working days, and by March nine new services were stuck in the queue, including a fare estimator the product team had promised for a city launch.

The developers were not short of skill. They simply did not know that OpenShift could build and deploy straight from a Git repository through a form in the console. Samar did the maths: nine services at two days each was nearly a month of waiting, and the city launch was in eleven days. The plan was to hand developers **Import from Git** for their dev projects, keep a few rules so the results stayed sane, and get out of the critical path.

![Map of this topic. A black header node says Import from Git and points to six parts. What it does, repo URL to running app. Strategy detection: Devfile, Dockerfile or builder image. What gets created, five resources, labelled. The CLI twin, oc new-app and oc expose. Private repos and source secrets. And interview questions, what they really ask.](../images/openshift-import-from-git/1796030993030-623196587.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Import from Git Does

> 💡 **In one line**
> 
> Import from Git is an OpenShift console flow that takes a Git repository URL, detects how to build it, and creates everything needed to build the code into an image and run it, usually an ImageStream, a BuildConfig, a Deployment, a Service and a Route, in one form.

You open it from the **+Add** page or, on newer consoles, from the plus menu in the top bar. Paste a URL such as `https://github.com/acme-rides/fare-estimator.git`, check the detected settings, press **Create**, and OpenShift clones the repository, builds an image inside the cluster, pushes it to the internal registry and rolls it out.

Nothing here is magic. The form only creates normal Kubernetes and OpenShift objects that you could write by hand. That is the most important idea in this lesson, because it means you can inspect, export and version everything the form made.

---

## 2. How the Flow Works

![Import from Git flow in two rows. First row: paste the Git URL, with branch and context directory. Detect the strategy, highlighted in yellow, by reading the repo files. Fill the form with name, port and route. Second row: objects are created, five resources. The build runs, highlighted in yellow, and the image is pushed. Finally the rollout, in black, puts the app live on a Route.](../images/openshift-import-from-git/1796030995529-344045644.png)

*One form turns a repository into a running, reachable app.*

The form has a few sections. These are the ones worth slowing down for:

- **Git:** the repository URL, and under *Show advanced Git options* the Git reference (branch, tag or commit), the context directory for a monorepo, and a source secret for private repos.
- **Import strategy:** Devfile, Dockerfile or Builder Image. The console suggests one, and you can change it.
- **General:** the application name, which becomes the `app.kubernetes.io/part-of` group in Topology, and the component name used for every resource.
- **Resource type and build option:** Deployment is the normal choice. Depending on the operators installed, you may also see Serverless Deployment, a pipeline option or Builds for Red Hat OpenShift.
- **Advanced options:** target port, the *Create a route* checkbox, health checks, build and deployment environment variables, replica count, resource limits and labels.

> **Note**
> 
> Detection calls the Git host's API to read files. Public GitHub API calls without a token are rate limited, so on a busy shared cluster you may see a warning that the repository could not be read. You can still pick the strategy and builder image by hand.

---

## 3. How OpenShift Picks a Build Strategy

The console scans the repository at the chosen reference and context directory, then suggests a strategy in this order.

![Decision flow from top to bottom. Repo files are scanned at the chosen ref. If devfile.yaml is found, use the Devfile strategy, which builds and runs from the devfile. If not, and a Dockerfile is found, use the Dockerfile strategy with a docker type BuildConfig. If not, and a language is detected from files like package.json or pom.xml, use a builder image with a Source to Image build, shown in black. If no language is detected, pick a builder by hand, shown in grey.](../images/openshift-import-from-git/1796030996778-874564063.png)

*The suggestion is only a starting point. Always confirm it before pressing Create.*

| Strategy | Picked when | How the image is built | Good fit |
|---|---|---|---|
| Devfile | devfile.yaml exists in the repo | Uses the build and run details in the devfile | Teams already using Dev Spaces or odo |
| Dockerfile | A Dockerfile exists | BuildConfig with strategy type Docker | Apps that need full control of the image |
| Builder Image | Files like package.json, pom.xml or requirements.txt | Source to Image on a Red Hat builder image | Standard web apps and APIs |

For the fare estimator, a Node.js 20 API with a `package.json` and no Dockerfile, the console suggested **Builder Image** with Node.js. Samar left that alone, set the application name to `pricing` and the target port to 8080.

---

## 4. What Actually Gets Created

After Create, list everything with the instance label the form adds. On an OpenShift 4.18 cluster the output looked like this; your names and ages will differ.

```bash
oc get is,bc,deploy,svc,route -l app.kubernetes.io/instance=fare-estimator -n pricing-dev
```

```plaintext
NAME                                            IMAGE REPOSITORY                                                               TAGS     UPDATED
imagestream.image.openshift.io/fare-estimator   image-registry.openshift-image-registry.svc:5000/pricing-dev/fare-estimator   latest   2 minutes ago

NAME                                            TYPE     FROM   LATEST
buildconfig.build.openshift.io/fare-estimator   Source   Git    1

NAME                             READY   UP-TO-DATE   AVAILABLE   AGE
deployment.apps/fare-estimator   1/1     1            1           4m

NAME                     TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)    AGE
service/fare-estimator   ClusterIP   172.30.148.21   <none>        8080/TCP   4m

NAME                                      HOST/PORT                                               PATH   SERVICES         PORT       TERMINATION     WILDCARD
route.route.openshift.io/fare-estimator   fare-estimator-pricing-dev.apps.ocp.acme-rides.in          fare-estimator   8080-tcp   edge/Redirect   None
```

| Resource | Its job |
|---|---|
| ImageStream | Tracks the built image in the internal registry and triggers rollouts when it changes |
| BuildConfig | Says where the source is, which strategy to use and where to push the image, with webhook triggers |
| Deployment | Runs the pods, with an image trigger annotation pointing at the ImageStream tag |
| Service | Gives the pods a stable internal address on the target port |
| Route | Exposes the Service outside the cluster, created only if the checkbox is ticked |

Here is the important part of the BuildConfig the form generated, exported with `oc get bc fare-estimator -o yaml` and trimmed of status and server fields.

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: fare-estimator
  namespace: pricing-dev
  labels:
    app: fare-estimator
    app.kubernetes.io/component: fare-estimator
    app.kubernetes.io/instance: fare-estimator
    app.kubernetes.io/name: fare-estimator
    app.kubernetes.io/part-of: pricing
    app.openshift.io/runtime: nodejs
spec:
  source:
    type: Git
    git:
      uri: https://github.com/acme-rides/fare-estimator.git
      ref: main
    contextDir: /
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
      name: fare-estimator:latest
  triggers:
    - type: Generic
      generic:
        secretReference:
          name: fare-estimator-generic-webhook-secret
    - type: GitHub
      github:
        secretReference:
          name: fare-estimator-github-webhook-secret
    - type: ConfigChange
```

*Source strategy on the nodejs:20-ubi9 builder, output to the app's ImageStream, with GitHub and generic webhook triggers.*

> 💡 **Treat the form as a generator**
> 
> Import from Git is a quick way to produce correct, labelled YAML. Use it to get going in a dev project, then export the objects, clean them up and commit them to Git so staging and production come from files, not clicks.

---

## 5. The CLI Twin: oc new-app

Everything the form does has a terminal equivalent. The `builder~repo` syntax tells `oc new-app` which builder image to use, and `oc expose` creates the Route.

```bash
oc new-app nodejs:20-ubi9~https://github.com/acme-rides/fare-estimator.git \
  --name=fare-estimator \
  --labels=app.kubernetes.io/part-of=pricing \
  -n pricing-dev

oc expose service/fare-estimator -n pricing-dev
oc logs -f buildconfig/fare-estimator -n pricing-dev
```

*new-app creates the ImageStream, BuildConfig, Deployment and Service. expose adds the Route.*

```plaintext
--> Found image 3c41a7e (2 weeks old) in image stream "openshift/nodejs" under tag "20-ubi9" for "nodejs:20-ubi9"

    Node.js 20
    ----------
    Node.js 20 available as container is a base platform for building and running various Node.js 20 applications and frameworks.

    Tags: builder, nodejs, nodejs20

    * A source build using source code from https://github.com/acme-rides/fare-estimator.git will be created
      * The resulting image will be pushed to image stream tag "fare-estimator:latest"
    * This image will be deployed in deployment "fare-estimator"
    * Port 8080/tcp will be load balanced by service "fare-estimator"

--> Creating resources ...
    imagestream.image.openshift.io "fare-estimator" created
    buildconfig.build.openshift.io "fare-estimator" created
    deployment.apps "fare-estimator" created
    service "fare-estimator" created
--> Success
    Build scheduled, use 'oc logs -f buildconfig/fare-estimator' to track its progress.
    Run 'oc status' to view your app.
route.route.openshift.io/fare-estimator exposed
```

Useful flags: `--context-dir=services/fare` for a monorepo, `--strategy=docker` to force a Dockerfile build, and `-e KEY=value` to set environment variables on the Deployment. Running `oc new-app ... -o yaml` prints the objects without creating them, which is a handy way to generate starter manifests.

---

## 6. Private Repositories and Source Secrets

The fare estimator was private, so the first build failed while cloning. OpenShift needs a **source secret** with read access. For GitHub, a fine grained token with read only access to contents works well.

```bash
oc create secret generic github-read \
  --from-literal=username=build-bot \
  --from-literal=password="$GITHUB_READ_TOKEN" \
  --type=kubernetes.io/basic-auth -n pricing-dev

oc patch bc/fare-estimator -n pricing-dev \
  -p '{"spec":{"source":{"sourceSecret":{"name":"github-read"}}}}'
oc start-build fare-estimator --follow -n pricing-dev
```

*Create a basic auth secret, attach it to the BuildConfig as its source secret, then rebuild.*

```plaintext
secret/github-read created
buildconfig.build.openshift.io/fare-estimator patched
build.build.openshift.io/fare-estimator-2 started
Cloning "https://github.com/acme-rides/fare-estimator.git" ...
	Commit:	9f2c4e1 (Add surge multiplier cap)
---> Installing application source ...
---> Installing all dependencies
added 214 packages in 11s
Successfully pushed image-registry.openshift-image-registry.svc:5000/pricing-dev/fare-estimator@sha256:2f70edd9d67f985649e34925c146f7e3c568c56c0aea4b10e7d2158a8a3d6757
Push successful
```

In the form, the same secret can be picked or created under *Show advanced Git options*, in the **Source Secret** field. Never paste a personal token with write access; a read only token owned by a bot account is easier to rotate and safer if it leaks.

---

## 7. Samar's Rollout, Done Properly

With eleven days to the city launch, Samar ran a one hour session and set a few rules. Developers would use Import from Git only in their own `-dev` projects, and anything going further would be committed as YAML.

1. **Prepare the repo:** app listens on `0.0.0.0` and port 8080, reads config from environment variables, and has a `/healthz` endpoint.
2. **Import:** paste the URL, confirm the strategy, set the application name to the team's group, tick Create a route.
3. **Add health checks:** in advanced options, add readiness and liveness probes on `/healthz`.
4. **Watch the build:** follow the logs from the build decorator in Topology or with `oc logs -f`.
5. **Wire the webhook:** copy the GitHub webhook URL from the BuildConfig details page into the repository settings so every push builds.
6. **Export and commit:** `oc get` the five objects as YAML, strip status fields and commit them for staging and production.

All nine queued services were running in dev within four days, and the fare estimator reached production two days before the launch. Samar's ticket queue for new services went from nine to zero, and the time from first commit to a running dev URL dropped from two days to about fifteen minutes.

---

## 8. Common Myths

**✅ Pros**

- Reality: the form only creates standard objects you can read, export and version.
- Reality: it is a fast start for dev; production still belongs in Git and pipelines.
- Reality: if a Dockerfile exists, the console can use it instead of a builder image.
- Reality: private repos work fine once a read only source secret is attached.

**❌ Cons**

- Myth: Import from Git creates hidden resources that only the console understands.
- Myth: clicking Create in the console is a complete production deployment process.
- Myth: it only works for languages that have a Red Hat builder image.
- Myth: you have to make the repository public before OpenShift can build it.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| App listens on localhost or port 3000 | Route shows Application is not available | Listen on 0.0.0.0 and the target port, usually 8080 |
| Wrong context directory in a monorepo | Detection fails or the wrong service builds | Set the context dir under advanced Git options |
| Personal token with write access as source secret | A leak exposes every repository | Use a read only bot token, rotate it |
| Skipping health checks | Broken pods receive traffic during rollouts | Add readiness and liveness probes in the form |
| Using the form for production | No review, no history, drift between clusters | Export the YAML and commit it to Git |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to see whether you understand what the console automates, not whether you can click a button.

| Question | What a strong answer includes |
|---|---|
| What does Import from Git create? | ImageStream, BuildConfig, Deployment, Service and an optional Route, all labelled |
| How is the build strategy chosen? | Devfile, then Dockerfile, then language detection for a builder image, and you can override it |
| How do you import a private repo? | A source secret with read access, attached to the BuildConfig |
| What is the CLI equivalent? | oc new-app builder~repo, then oc expose service |
| Would you use it in production? | Use it to generate YAML, then manage prod through Git and pipelines |

#### A weak answer and a strong one

> Import from Git lets you deploy an app from GitHub by giving the URL in the OpenShift console.

> Import from Git reads the repo, picks Devfile, Dockerfile or a builder image, and creates an ImageStream, a Source or Docker BuildConfig with webhook triggers, a Deployment with an image trigger, a Service and a Route. The CLI twin is oc new-app with the builder tilde syntax. At my last company we let developers use it in dev projects, then exported the YAML into Git, which cut new service setup from two days to about fifteen minutes.

The strong answer lists the real objects, knows the CLI path and shows judgement about where the form belongs.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox or OpenShift Local. It takes about 20 minutes.

- **Import a sample:** in the console choose Import from Git and paste `https://github.com/sclorg/nodejs-ex.git`. Note which strategy and builder are suggested.
- **Watch it build:** open Topology, click the build decorator and read the build log until *Push successful*.
- **Open the Route:** click the URL decorator and confirm the page loads.
- **Compare with the CLI:** in a fresh project run `oc new-app nodejs~https://github.com/sclorg/nodejs-ex.git --name=cli-ex` and `oc expose service/cli-ex`.
- **Read the YAML:** run `oc get bc,deploy -o yaml` for both apps and spot the differences in labels and triggers.

---

## 12. Key Takeaways

- Import from Git turns a repository URL into a built image and a running, labelled app in one form.
- Strategy detection checks for a devfile, then a Dockerfile, then a known language for a builder image.
- It creates normal objects: ImageStream, BuildConfig, Deployment, Service and an optional Route.
- `oc new-app builder~repo` plus `oc expose` is the terminal equivalent.
- Private repos need a read only source secret, and production YAML belongs in Git.
- Next up is **Add workloads**, which covers the other ways to put things into a project from the console, such as container images, YAML, Helm charts and catalog items.
