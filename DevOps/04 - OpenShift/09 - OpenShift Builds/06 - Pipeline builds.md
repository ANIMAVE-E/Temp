# Pipeline builds

*OpenShift › OpenShift Builds*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pipeline-builds

Rehan joined the platform team of a quick commerce startup in Hyderabad that ran 18 services on OpenShift. Every service had a BuildConfig with the `JenkinsPipeline` strategy, set up years earlier on OpenShift 3.11. Starting one of those builds woke a Jenkins server running inside the project, and Jenkins ran the Jenkinsfile that built and deployed the app.

By the time Rehan arrived, that Jenkins pod was the most hated thing in the cluster. It needed about 2 GB of memory even when idle, its plugins broke after every upgrade, and on sale days builds sat in the Jenkins queue for up to 25 minutes. The cluster had moved to OpenShift 4, and the console showed the strategy as deprecated. Rehan was asked a simple question by the CTO: what replaces pipeline builds, and how long will the move take?

![Map of this topic. A black header node reads Pipeline builds and points to six parts. What it means, many steps in one flow. OpenShift Pipelines, Tekton tasks running as pods. The old way, the JenkinsPipeline strategy. Running and watching, with tkn and oc commands. Why it changed, deprecated since OpenShift 4.3. Interview questions, what they really ask.](../images/openshift-pipeline-builds/1796026302500-917846287.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Pipeline Build Means

> 💡 **In one line**
> 
> A pipeline build runs a whole delivery flow, such as clone, test, build an image and deploy, as ordered stages, instead of producing one image from one BuildConfig; on OpenShift this was once the JenkinsPipeline build strategy and today it is done with OpenShift Pipelines, which is based on Tekton.

The Source, Docker and Custom strategies each turn source into one image. Real delivery needs more: unit tests before the image, a scan after it, a rollout to a staging project, maybe a manual approval before production. A **pipeline** strings these steps together and records whether each one passed.

OpenShift has offered two ways to do this over the years. You will meet both, because older clusters and older teams still carry the first one.

|  | JenkinsPipeline build strategy | OpenShift Pipelines |
|---|---|---|
| Status in OpenShift 4 | Deprecated since 4.3 | Supported, installed as an Operator |
| Engine | A Jenkins server running in a pod | Tekton controllers in the cluster |
| Defined in | A Jenkinsfile, linked from a BuildConfig | Pipeline and Task YAML, Kubernetes objects |
| Idle cost | Jenkins pod runs all the time | Nothing runs until a PipelineRun starts |
| Where each step runs | Jenkins agents | A separate pod per task |
| CLI | oc start-build plus Jenkins UI | tkn, oc and the Pipelines view in the console |

---

## 2. The Old Way: JenkinsPipeline BuildConfigs

Here is the kind of BuildConfig Rehan found in every project. It has no output image at all, because the pipeline itself decides what to build.

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: orders-pipeline
  namespace: shop
spec:
  source:
    type: Git
    git:
      uri: https://github.com/example-shop/orders-api.git
      ref: main
  strategy:
    type: JenkinsPipeline
    jenkinsPipelineStrategy:
      jenkinsfilePath: Jenkinsfile
```

*A legacy pipeline build. The Jenkinsfile in the repository holds the real steps.*

![Flow of a legacy pipeline build from top to bottom. A BuildConfig of type JenkinsPipeline starts work in a Jenkins pod inside the project, shown in grey, which runs all the time and uses about 2 GB. Jenkins runs the Jenkinsfile stages, build, image and deploy. Finally the build status is synced back to the OpenShift Build object, shown in black.](../images/openshift-pipeline-builds/1796026303227-269442682.png)

*The BuildConfig was only a front door. Jenkins did all the work.*

- **jenkinsfilePath:** points to the Jenkinsfile in the repository. You could also write the pipeline inline with the `jenkinsfile` field.
- **The Jenkins pod:** was created in the project automatically the first time such a BuildConfig appeared, and a sync plugin copied the status back to the Build object.
- **oc start-build orders-pipeline:** started the pipeline, and `oc get builds` showed it with the type JenkinsPipeline.

Red Hat deprecated this strategy in OpenShift 4.3 and points users to OpenShift Pipelines. Newer releases no longer ship the Jenkins images as part of the core install. If you find a JenkinsPipeline BuildConfig on a cluster today, treat it as something to migrate, not something to copy.

---

## 3. OpenShift Pipelines in Plain Words

**OpenShift Pipelines** is Red Hat's supported build of Tekton. You install it once from OperatorHub, and it adds these objects to the cluster:

- **Task:** a list of steps, each step a container. Red Hat ships ready tasks such as `git-clone`, `buildah` and `openshift-client` in the `openshift-pipelines` namespace.
- **Pipeline:** an ordered set of tasks with parameters and shared workspaces.
- **PipelineRun:** one execution of a pipeline with real values. Each task in it runs as its own pod.
- **Workspace:** storage shared between tasks, usually a PVC, so the build task sees the code that the fetch task cloned.
- **pipeline service account:** created in each project by the Operator, with rights to push to the internal registry.

```yaml
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: openshift-pipelines-operator-rh
  namespace: openshift-operators
spec:
  channel: latest
  name: openshift-pipelines-operator-rh
  source: redhat-operators
  sourceNamespace: openshift-marketplace
```

*Installing the Operator from YAML. A cluster administrator does this once; the console OperatorHub page does the same thing.*

> Jenkins was a server you looked after. Tekton is a set of objects you apply.

---

## 4. Rehan's Pipeline in YAML

Rehan rewrote the orders service flow as three tasks: fetch the code, build and push the image, then roll out the Deployment.

![OpenShift Pipelines flow in two rows. First row: a PipelineRun with params and a new PVC, shown in black, starts the fetch task, where git-clone writes the source to the PVC. Second row: the build task, highlighted in yellow, where buildah reads the PVC and pushes the image, then the deploy task, an openshift-client rollout.](../images/openshift-pipeline-builds/1796026303797-658880713.png)

*Each task runs as its own pod, and the PVC workspace carries the code between them.*

```yaml
apiVersion: tekton.dev/v1
kind: Pipeline
metadata:
  name: orders-api
  namespace: shop
spec:
  params:
    - name: git-url
      type: string
    - name: git-revision
      type: string
      default: main
    - name: image
      type: string
  workspaces:
    - name: source
  tasks:
    - name: fetch
      taskRef:
        resolver: cluster
        params:
          - name: kind
            value: task
          - name: name
            value: git-clone
          - name: namespace
            value: openshift-pipelines
      params:
        - name: URL
          value: $(params.git-url)
        - name: REVISION
          value: $(params.git-revision)
      workspaces:
        - name: output
          workspace: source
    - name: build
      runAfter:
        - fetch
      taskRef:
        resolver: cluster
        params:
          - name: kind
            value: task
          - name: name
            value: buildah
          - name: namespace
            value: openshift-pipelines
      params:
        - name: IMAGE
          value: $(params.image)
        - name: DOCKERFILE
          value: ./Dockerfile
      workspaces:
        - name: source
          workspace: source
    - name: deploy
      runAfter:
        - build
      taskRef:
        resolver: cluster
        params:
          - name: kind
            value: task
          - name: name
            value: openshift-client
          - name: namespace
            value: openshift-pipelines
      params:
        - name: SCRIPT
          value: |
            oc rollout restart deployment/orders-api
            oc rollout status deployment/orders-api --timeout=180s
```

*pipeline.yaml. It passes kubeconform and yamllint.*

- **resolver: cluster:** fetches a Task that lives in another namespace, here the tasks Red Hat ships in `openshift-pipelines`. This replaced the older ClusterTask objects.
- **runAfter:** sets the order. Tasks without runAfter between them run in parallel.
- **$(params.image):** passes the pipeline parameter into a task parameter.
- **workspaces:** maps the pipeline workspace `source` to the name each task expects, `output` for git-clone and `source` for buildah.

---

## 5. Running and Watching a PipelineRun

A PipelineRun supplies the real values and a fresh PVC for the workspace.

```yaml
apiVersion: tekton.dev/v1
kind: PipelineRun
metadata:
  generateName: orders-api-run-
  namespace: shop
spec:
  pipelineRef:
    name: orders-api
  params:
    - name: git-url
      value: https://github.com/example-shop/orders-api.git
    - name: image
      value: image-registry.openshift-image-registry.svc:5000/shop/orders-api:latest
  taskRunTemplate:
    serviceAccountName: pipeline
  workspaces:
    - name: source
      volumeClaimTemplate:
        spec:
          accessModes:
            - ReadWriteOnce
          resources:
            requests:
              storage: 1Gi
```

*run.yaml. generateName gives every run a unique name, so use oc create, not oc apply.*

```bash
oc apply -f pipeline.yaml
oc create -f run.yaml
tkn pipelinerun logs --last -f -n shop
tkn pipelinerun list -n shop
tkn taskrun list -n shop
```

*Create the pipeline, start a run, follow its logs, then list runs and task runs.*

On an OpenShift 4.17 lab cluster with OpenShift Pipelines installed, the two lists look like this; your names and times will differ.

```plaintext
NAME                   STARTED         DURATION   STATUS
orders-api-run-x7k2p   4 minutes ago   3m12s      Succeeded
orders-api-run-q9m4d   2 hours ago     1m05s      Failed

NAME                          STARTED         DURATION   STATUS
orders-api-run-x7k2p-deploy   1 minute ago    41s        Succeeded
orders-api-run-x7k2p-build    3 minutes ago   2m03s      Succeeded
orders-api-run-x7k2p-fetch    4 minutes ago   26s        Succeeded
```

Every task run is a pod, so `oc get pods` shows pods such as `orders-api-run-x7k2p-build-pod`, and the same logs appear in the Pipelines section of the web console.

> **Note**
> 
> You can keep an existing Source or Docker BuildConfig and let the pipeline call it. A task running `oc start-build orders-api --wait --follow` through openshift-client lets the BuildConfig make the image while the pipeline owns the order, tests and rollout. This is a gentle first step when migrating.

---

## 6. Starting Runs Automatically

A pipeline that only runs by hand is half a pipeline. OpenShift Pipelines includes two ways to react to Git events.

- **Pipelines as Code:** you keep PipelineRun files in a `.tekton/` folder in the repository, with annotations such as `pipelinesascode.tekton.dev/on-event: "[push]"` and `pipelinesascode.tekton.dev/on-target-branch: "[main]"`. A GitHub App or webhook tells the cluster about each push or pull request.
- **Tekton Triggers:** an EventListener receives webhooks, a TriggerBinding pulls values out of the payload, and a TriggerTemplate creates the PipelineRun.

Rehan chose Pipelines as Code, because each team could change its own pipeline in a pull request and see the result as a check on that pull request.

---

## 7. Rehan's Migration, Step by Step

1. List every legacy pipeline with `oc get bc -A | grep JenkinsPipeline`. Rehan found 18.
2. Read each Jenkinsfile and write down its stages: build, test, image, deploy, approvals.
3. Install the OpenShift Pipelines Operator once for the whole cluster.
4. Write one shared Pipeline for the common Java pattern, using git-clone, a Maven test task, buildah and openshift-client.
5. Move one low risk service first, run old and new side by side for a week and compare results.
6. Add a `.tekton/` folder per repository with Pipelines as Code, then delete the JenkinsPipeline BuildConfig and the Jenkins pod.

> 💡 **What changed for Rehan**
> 
> Within six weeks all 18 services were on OpenShift Pipelines. The Jenkins pods and their 2 GB of idle memory per project were gone, nothing queued on sale days because each task got its own pod, and the slowest build dropped from 25 minutes of waiting to about 9 minutes end to end.

---

## 8. Common Myths

**✅ Pros**

- Reality: the JenkinsPipeline strategy is deprecated, and new work belongs in OpenShift Pipelines.
- Reality: Tekton runs each task as its own pod, so nothing sits idle between runs.
- Reality: you can keep BuildConfigs and call them from a pipeline while you migrate.
- Reality: pipelines are YAML objects, so they live in Git and go through review like code.

**❌ Cons**

- Myth: pipeline builds are just another BuildConfig strategy to pick for new apps.
- Myth: OpenShift Pipelines needs a big server running all the time like Jenkins.
- Myth: moving to Tekton means throwing away every existing BuildConfig on day one.
- Myth: pipelines can only be edited by clicking in the web console.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using oc apply on a PipelineRun with generateName | The command fails because there is no fixed name | Use oc create, or tkn pipeline start |
| Forgetting the workspace | The build task finds an empty folder | Bind one PVC workspace to every task that needs the code |
| Missing runAfter | Build and fetch run in parallel and the build fails | Order dependent tasks with runAfter |
| Writing new JenkinsPipeline BuildConfigs | You build on a deprecated feature | Write a Tekton Pipeline instead |
| Keeping every PipelineRun forever | Old PVCs and pods pile up and fill storage | Turn on pruning in the TektonConfig settings |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a pipeline build in OpenShift? | Ordered stages across a whole flow; once JenkinsPipeline, now OpenShift Pipelines |
| Why was the Jenkins strategy deprecated? | Heavy always on Jenkins pod, plugin upkeep, Tekton is cloud native |
| How do tasks share files? | Workspaces, usually a PVC from a volumeClaimTemplate |
| How does a pipeline push to the internal registry? | The pipeline service account the Operator creates in each project |
| How do you trigger runs from Git? | Pipelines as Code or Tekton Triggers with an EventListener |

#### A weak answer and a strong one

> Pipeline builds use Jenkins to build the app on OpenShift.

> OpenShift once had a JenkinsPipeline build strategy where a BuildConfig ran a Jenkinsfile in a Jenkins pod. It has been deprecated since 4.3, so today I use OpenShift Pipelines: tasks like git-clone, buildah and openshift-client run as pods and share a PVC workspace, and Pipelines as Code starts runs on each push. I migrated 18 services that way and removed the idle Jenkins pods.

---

## 11. Try This Today

The free Developer Sandbox for Red Hat OpenShift comes with OpenShift Pipelines already installed, so you can practise without a cluster of your own.

- **Log in:** with the token from the Sandbox console using `oc login`, and install the `tkn` CLI from the console's command line tools page.
- **Explore:** run `tkn task list -n openshift-pipelines` to see the tasks Red Hat ships.
- **Build:** fork a small repository with a Dockerfile, change git-url in the PipelineRun above, and point image at your own project.
- **Run:** `oc apply -f pipeline.yaml`, `oc create -f run.yaml`, then follow it with `tkn pipelinerun logs --last -f`.

---

## 12. Key Takeaways

- A pipeline build runs a whole ordered flow, not just one image build.
- The JenkinsPipeline strategy has been deprecated since OpenShift 4.3; treat it as legacy.
- OpenShift Pipelines is Tekton: Tasks, Pipelines and PipelineRuns, with each task as a pod.
- Workspaces share code between tasks, and the pipeline service account pushes images.
- Pipelines as Code or Tekton Triggers start runs from Git events.
- Next up is **Binary builds**, which shows how to feed a jar or a local folder straight into an OpenShift build instead of pointing it at Git.
