# OpenShift Pipelines

*OpenShift › CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-openshift-pipelines

Harsh was the only DevOps engineer on the claims team of a general insurance company in Pune. The team ran 40 microservices on an OpenShift 4.18 cluster, but every build still went through one big Jenkins server on a separate VM. That VM had 16 GB of RAM, cost about ₹45,000 a month, and held a kubeconfig with far more access to the cluster than anyone liked to admit.

On the last working day of every quarter, when agents rushed to settle claims and developers rushed to ship fixes, builds waited in the Jenkins queue for up to 30 minutes. Twice in one quarter a plugin update broke every Maven job at once. After the second outage the engineering manager asked Harsh a fair question: the cluster already runs our apps, so why can it not build them too? The answer was already sitting in OperatorHub, waiting to be installed.

![Map of this topic. A black header node reads OpenShift Pipelines and points to six parts. What it is, Tekton shipped by Red Hat. Install the Operator, one Subscription and one TektonConfig. Inside the cluster, controllers and task pods. First pipeline, clone, build and deploy. Pipelines as Code, runs started from Git events. Interview questions, what they really ask.](../images/openshift-openshift-pipelines/1796032219330-238821763.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What OpenShift Pipelines Is

> 💡 **In one line**
> 
> OpenShift Pipelines is Red Hat's supported, cloud native CI/CD solution for OpenShift, built on the open source Tekton project and installed as an Operator, where every pipeline step runs as a container in a pod inside your own cluster.

Red Hat did not write a new CI engine. It took **Tekton**, an open source project under the CD Foundation, packaged it with an Operator, tested it against each OpenShift release and added things an enterprise cluster needs: a supported lifecycle, console screens, ready made tasks and security settings that fit OpenShift's rules.

The important change from Jenkins is where work happens. There is no central build server. When a pipeline runs, the cluster creates pods for its tasks, the pods do the work and then stop. When nothing runs, nothing uses CPU.

| Component | What it does | Upstream project |
|---|---|---|
| Pipelines | Runs Tasks and Pipelines as pods | Tekton Pipelines |
| Triggers | Starts PipelineRuns from webhooks | Tekton Triggers |
| Pipelines as Code | Keeps pipelines in the Git repo and reacts to pull requests | Pipelines as Code |
| Chains | Signs images and records provenance for supply chain security | Tekton Chains |
| Results | Stores run history and logs outside etcd | Tekton Results |
| tkn CLI | Starts, lists and follows runs from the terminal | Tekton CLI |

---

## 2. How It Runs Inside the Cluster

Installing the Operator sets off a short chain. The Operator reads one custom resource called `TektonConfig`, and from it creates the controllers, webhooks and default settings. Your pipelines then run in your own project, not in a shared build namespace.

![Flow from top to bottom. An Operator Subscription in the openshift-operators namespace installs the Operator. It creates a TektonConfig named config, shown in yellow, which holds the profile, pruner and defaults. That creates controllers and webhooks in the openshift-pipelines namespace. A PipelineRun in your project runs as the pipeline service account. Finally, shown in black, one pod is created per task, which runs and then finishes.](../images/openshift-openshift-pipelines/1796032220207-190955348.png)

*One TektonConfig drives everything. The actual build work happens in pods in your own project.*

- **openshift-pipelines namespace:** holds the controllers, webhooks and the ready made tasks Red Hat ships, such as `git-clone`, `buildah`, `maven`, `s2i-java` and `openshift-client`.
- **The pipeline service account:** is created by the Operator in every project. PipelineRuns use it by default, and it can push to the project's image streams and edit its deployments.
- **pipelines-scc:** a SecurityContextConstraints object the Operator adds so that tasks like buildah can build images without running a privileged pod.

---

## 3. Installing the Operator

A cluster admin installs it once, either from OperatorHub in the console or with a Subscription like this. The `latest` channel follows the newest release; named channels such as `pipelines-1.20` pin a minor version, which many banks and insurers prefer.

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

*Subscribes the cluster to the Red Hat OpenShift Pipelines Operator.*

```bash
oc apply -f pipelines-subscription.yaml
oc get csv -n openshift-operators
oc get tektonconfig config
```

*Apply the Subscription, check the installed Operator version, then check that TektonConfig reports Ready.*

On Harsh's OpenShift 4.18 cluster the output looked like this; your version numbers will differ.

```plaintext
subscription.operators.coreos.com/openshift-pipelines-operator-rh created
NAME                                      DISPLAY                       VERSION   REPLACES                                  PHASE
openshift-pipelines-operator-rh.v1.20.1   Red Hat OpenShift Pipelines   1.20.1    openshift-pipelines-operator-rh.v1.20.0   Succeeded
NAME     VERSION   READY   REASON
config   1.20.1    True
```

The Operator creates `TektonConfig` itself. You only edit it, with `oc edit tektonconfig config`. The part Harsh changed first was the pruner, because thousands of old PipelineRuns and their pods slowly fill etcd.

```yaml
apiVersion: operator.tekton.dev/v1alpha1
kind: TektonConfig
metadata:
  name: config
spec:
  profile: all
  targetNamespace: openshift-pipelines
  pruner:
    resources:
      - pipelinerun
    keep: 20
    schedule: "0 2 * * *"
```

*The relevant fields of TektonConfig. The all profile installs every component; keep 20 runs and prune nightly at 2 AM.*

```bash
oc get pods -n openshift-pipelines
```

*See the controllers the Operator created.*

```plaintext
NAME                                            READY   STATUS    RESTARTS   AGE
pipelines-as-code-controller-6f8d9c7b5d-x2kq9   1/1     Running   0          6m
tekton-chains-controller-7c9f6d8b4-lm4tr        1/1     Running   0          6m
tekton-pipelines-controller-5d7b8c9f6-qz8wn     1/1     Running   0          7m
tekton-pipelines-webhook-6b9d7f5c8-r7vjp        1/1     Running   0          7m
tekton-triggers-controller-84c6d9b7f-n5hxs      1/1     Running   0          6m
```

> **Note**
> 
> The list above is trimmed. A full install also runs webhooks for Triggers and Pipelines as Code and a few helper pods. If any pod is not Running, check `oc get tektonconfig config -o yaml` and read the conditions.

---

## 4. Your First Pipeline on OpenShift

Harsh picked one service, `claims-api`, and wrote a pipeline with three tasks: clone the repo, build and push the image, then roll out the Deployment. All three tasks come from the `openshift-pipelines` namespace and are found with the **cluster resolver**.

```yaml
apiVersion: tekton.dev/v1
kind: Pipeline
metadata:
  name: claims-api-ci
  namespace: claims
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
      runAfter: ["fetch"]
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
      workspaces:
        - name: source
          workspace: source
    - name: deploy
      runAfter: ["build"]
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
            oc set image deployment/claims-api claims-api=$(params.image)@$(tasks.build.results.IMAGE_DIGEST)
            oc rollout status deployment/claims-api --timeout=180s
```

*Three Red Hat tasks: git-clone, buildah and openshift-client. The deploy step pins the image to the exact digest buildah produced.*

- **workspaces:** the `source` workspace is a shared folder. git-clone writes the code into it and buildah reads it from there.
- **taskRef with resolver: cluster:** looks up a Task by kind, name and namespace. Old blog posts use ClusterTasks instead; those are deprecated and removed in recent releases.
- **$(tasks.build.results.IMAGE_DIGEST):** a result the buildah task writes. Using the digest means the Deployment runs exactly the image this run built, not whatever `latest` points to later.

![Flow of one run. Top row: tkn pipeline start creates a PipelineRun, shown in black. The fetch task runs git-clone into the PVC. The build task, shown in yellow, runs buildah and pushes the image. Bottom row: the deploy task runs openshift-client to roll out the change. Finally, in black, claims-api is updated and pinned to the new digest.](../images/openshift-openshift-pipelines/1796032221064-859889724.png)

*Each box in the middle is its own pod. The PVC carries the source code between them.*

#### Start it and watch it

```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: source-pvc
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi
```

*pvc.yaml: a template for a fresh 1 GiB volume per run.*

```bash
tkn pipeline start claims-api-ci -n claims \
  -p git-url=https://github.com/example-insure/claims-api.git \
  -p image=image-registry.openshift-image-registry.svc:5000/claims/claims-api \
  -w name=source,volumeClaimTemplateFile=pvc.yaml \
  --use-param-defaults
```

*Start a run. --use-param-defaults takes main for git-revision without asking.*

```plaintext
PipelineRun started: claims-api-ci-run-8q2xd

In order to track the PipelineRun progress run:
tkn pipelinerun logs claims-api-ci-run-8q2xd -f -n claims
```

```bash
tkn pipelinerun list -n claims
tkn taskrun list -n claims
```

*A few minutes later, list the run and its three TaskRuns.*

```plaintext
NAME                      STARTED         DURATION   STATUS
claims-api-ci-run-8q2xd   5 minutes ago   4m43s      Succeeded
NAME                             STARTED         DURATION   STATUS
claims-api-ci-run-8q2xd-deploy   1 minute ago    41s        Succeeded
claims-api-ci-run-8q2xd-build    4 minutes ago   2m53s      Succeeded
claims-api-ci-run-8q2xd-fetch    5 minutes ago   19s        Succeeded
```

The same runs appear in the Pipelines section of the web console, with a coloured bar per task and logs one click away. Developers who never open a terminal can still see why a build failed. You can download a `tkn` binary that matches your cluster from the Command Line Tools page in the console's help menu.

---

## 5. Pipelines as Code

Starting runs by hand is fine for a first test. For daily work Harsh wanted every pull request to build automatically and show a tick or a cross on GitHub. **Pipelines as Code** does this. You connect a Git provider once, create a `Repository` object in the project, and keep PipelineRun files in a `.tekton` folder in the repo.

```yaml
apiVersion: tekton.dev/v1
kind: PipelineRun
metadata:
  name: claims-api-on-pull-request
  annotations:
    pipelinesascode.tekton.dev/on-event: "[pull_request]"
    pipelinesascode.tekton.dev/on-target-branch: "[main]"
    pipelinesascode.tekton.dev/max-keep-runs: "5"
spec:
  pipelineRef:
    name: claims-api-ci
  params:
    - name: git-url
      value: "{{ repo_url }}"
    - name: git-revision
      value: "{{ revision }}"
    - name: image
      value: image-registry.openshift-image-registry.svc:5000/claims/claims-api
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

*.tekton/pull-request.yaml. Annotations decide which events start it; {{ repo_url }} and {{ revision }} are filled in by Pipelines as Code.*

Harsh copied the Pipeline into `.tekton/pipeline.yaml` in the same folder, so the pipeline definition is reviewed in pull requests like any other code. `tkn pac create repository` walks through creating the Repository object and the webhook. Results come back as GitHub checks, and a comment of `/retest` on the pull request runs it again.

---

## 6. OpenShift Pipelines Compared With Other CI Tools

|  | OpenShift Pipelines | Jenkins on a VM | GitHub Actions |
|---|---|---|---|
| Where builds run | Pods in your OpenShift projects | Jenkins controller and agents | GitHub hosted or self hosted runners |
| Cost when idle | Nearly zero, only controllers run | Server runs all the time | Pay per minute or keep runners up |
| Pipeline format | Kubernetes YAML: Task, Pipeline | Groovy Jenkinsfile | Workflow YAML in .github/workflows |
| Access to the cluster | Project scoped service account | Usually a stored kubeconfig | Stored token or OIDC setup |
| Plugins | Tasks are just container images | Large plugin ecosystem to maintain | Marketplace actions |
| Support | Included with an OpenShift subscription | Community or CloudBees | GitHub |

None of these is wrong. If code lives on GitHub and deploys to many places, Actions is often simpler. If the target is OpenShift and you want builds to stay inside the cluster under the same RBAC, OpenShift Pipelines fits naturally.

---

## 7. Harsh's Migration, Done Properly

Harsh moved services in batches over six weeks instead of switching everything in one night.

1. **Install and tune:** subscribe to a pinned channel, set the pruner, confirm `oc get tektonconfig config` is Ready.
2. **One service first:** build the `claims-api-ci` pipeline from Red Hat tasks and run it next to the Jenkins job for a week.
3. **Compare:** same image digest inputs, same tests, time both. The OpenShift run took under 5 minutes against 11 on Jenkins.
4. **Move triggers:** add Pipelines as Code so pull requests build automatically.
5. **Roll out:** copy the pattern to the other 39 services, 8 at a time.
6. **Remove the old access:** delete the Jenkins kubeconfig and shut down the VM.

> 💡 **What changed**
> 
> The quarter end rush no longer meant a queue. Each run got its own pods, so 40 services could build at the same time as long as the worker nodes had room. The ₹45,000 VM was switched off, and the powerful kubeconfig disappeared because each pipeline now used the pipeline account of its own project.

---

## 8. Common Myths

**✅ Pros**

- Reality: it is Tekton underneath, so upstream Tekton docs and skills apply directly.
- Reality: Red Hat supports it as part of an OpenShift subscription.
- Reality: task pods only exist while a run is active; idle cost is the controllers.
- Reality: Pipelines as Code works with GitHub, GitLab, Bitbucket and Gitea.

**❌ Cons**

- Myth: OpenShift Pipelines is a Red Hat only engine you cannot learn anywhere else.
- Myth: it is a community add on with no vendor support.
- Myth: it keeps build servers running like Jenkins does.
- Myth: it only works with repositories hosted on GitHub.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying ClusterTask examples from old blogs | The pipeline fails because the kind no longer exists | Reference tasks with the cluster resolver |
| One shared PVC for every run | Parallel runs overwrite each other's files | Use a volumeClaimTemplate per run |
| Deploying the latest tag | A later build changes what is running | Deploy the IMAGE_DIGEST result |
| Giving the pipeline account cluster-admin | One leaked token can change any project | Keep the default project scoped rights |
| Never configuring the pruner | Thousands of old runs load etcd and the console | Set keep and schedule in TektonConfig |
| Following the latest channel in production | Minor upgrades arrive without a plan | Pin a pipelines-1.x channel and upgrade on purpose |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is OpenShift Pipelines? | Red Hat's supported Tekton distribution, installed as an Operator, steps run as pods |
| How is it different from Jenkins? | No central server, Kubernetes YAML, idle cost near zero, project scoped access |
| How do you install and configure it? | Subscription in openshift-operators, TektonConfig named config, profile and pruner |
| How do you use Red Hat's tasks? | Cluster resolver with kind, name and namespace openshift-pipelines |
| How do builds start on a pull request? | Pipelines as Code: Repository object, .tekton folder, event annotations |

#### A weak answer and a strong one

> OpenShift Pipelines is the Jenkins that comes with OpenShift.

> OpenShift Pipelines is Red Hat's supported build of Tekton, installed through an Operator that manages a TektonConfig. Each task runs as a pod in the app's own project using the pipeline service account, so there is no build server to keep alive. On my last cluster I replaced a Jenkins VM with git-clone, buildah and openshift-client tasks from the cluster resolver, added Pipelines as Code for pull requests and cut build time from 11 minutes to under 5.

The weak answer is simply wrong, which interviewers notice at once. The strong one explains the architecture, the security model and a real result with numbers.

---

## 11. Try This Today

You can practise for free in about 30 minutes.

- **Get a cluster:** sign up for the free Red Hat Developer Sandbox, which comes with OpenShift Pipelines already installed.
- **Check the tools:** run `tkn version` and `oc get tasks -n openshift-pipelines` to see the ready made tasks.
- **Build something:** create the `claims-api-ci` pipeline above, pointing `git-url` at any small public repo with a Dockerfile and the image at your own project's internal registry path.
- **Watch it:** start it with `tkn pipeline start`, follow the logs, then open the run in the console and compare both views.

---

## 12. Key Takeaways

- OpenShift Pipelines is Red Hat's supported packaging of Tekton, installed and managed by an Operator.
- TektonConfig named config controls the components, defaults and the pruner.
- Every task runs as a pod in your project, so there is no build server sitting idle.
- Red Hat tasks live in the openshift-pipelines namespace and are referenced with the cluster resolver.
- Pipelines as Code keeps pipelines in Git and runs them on pull requests and pushes.
- Next up is **Tekton**, which opens up the engine underneath and shows how Tasks, steps and runs really work.
