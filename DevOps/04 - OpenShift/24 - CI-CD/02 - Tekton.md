# Tekton

*OpenShift › CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-tekton

Samar worked on the platform team of a logistics software company in Gurugram. The team had moved CI to OpenShift Pipelines six months earlier, and the `orders-api` pipeline had five tasks: fetch the code, download Maven dependencies, run unit tests, package the jar and build the image. It worked, but every run took 14 minutes, and developers pushed about 30 times a day.

Samar opened the logs and saw something odd. The dependency task downloaded 1.2 GB from Maven Central. Then the test task downloaded the same 1.2 GB again. Then the package task did it a third time. The task called *download dependencies* was not saving anything for anyone. Samar realised the problem was not Maven. It was not knowing how Tekton actually runs things, so Samar went back to the engine itself.

![Map of this topic. A black header node reads Tekton and points to six parts. What Tekton is, CI/CD as Kubernetes objects. Building blocks, steps, tasks and runs. Resolvers, finding tasks in Git. TaskRun to pod, what the controller does. Steps versus tasks, what shares a filesystem. Interview questions, what they really ask.](../images/openshift-tekton/1796032373965-319012828.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Tekton Is

> 💡 **In one line**
> 
> Tekton is an open source, Kubernetes native framework for CI/CD in which builds, tests and deployments are described as Kubernetes custom resources such as Task and Pipeline, and every step runs as a container in a pod.

Tekton started at Google in 2018 as part of Knative Build and became a founding project of the **CD Foundation**, part of the Linux Foundation, in 2019. It is a framework more than a product. It gives you the building blocks and leaves the user interface, the Git integration and the support to products built on top, such as OpenShift Pipelines.

Because Tekton objects are normal Kubernetes resources, you create them with `kubectl apply` or `oc apply`, store them in Git, protect them with RBAC and watch them like any other object. The stable API group is `tekton.dev/v1`.

| Tekton project | What it adds | Needed on day one? |
|---|---|---|
| Pipelines | Task, Pipeline, TaskRun, PipelineRun and the controller | Yes, this is the core |
| CLI (tkn) | Start runs, follow logs, list history | Yes, it saves a lot of typing |
| Triggers | EventListeners that turn webhooks into runs | When you automate on Git events |
| Dashboard | A web UI for runs and logs | Optional; OpenShift has its own console view |
| Chains | Signs images and writes provenance | When supply chain security matters |
| Results | Long term storage of run history | When etcd should not hold old runs |

---

## 2. The Building Blocks

Every Tekton conversation uses the same handful of words. Get these right and the rest follows.

| Object | What it is | Think of it as |
|---|---|---|
| Step | One container that runs one command or script | A single line in a recipe |
| Task | An ordered list of steps that runs in one pod | A recipe |
| TaskRun | One execution of a Task with real inputs | Cooking the recipe once |
| Pipeline | Tasks joined into a graph with order and data flow | A full menu |
| PipelineRun | One execution of a Pipeline | Serving the menu on a given night |
| Workspace | Shared storage that tasks mount, such as a PVC | The kitchen counter |
| Param and Result | Small string values going in and coming out | The order slip and the bill |

The split between definition and run matters. A Task or Pipeline never runs by itself. Every run is a new object, so history stays visible: you can open last Tuesday's TaskRun and see exactly which parameters it used and why it failed.

---

## 3. How a TaskRun Becomes a Pod

When you create a TaskRun, a small chain of events turns YAML into running containers.

![Flow in two rows. Top row: kubectl create makes a new TaskRun, shown in black. The webhook validates it and adds defaults. The controller, shown in yellow, resolves the Task and builds the pod. Bottom row: init containers copy the entrypoint binary. The steps run in order, test then package. Finally, in black, the TaskRun status shows Succeeded and the results.](../images/openshift-tekton/1796032374673-389949881.png)

*The controller turns one TaskRun into one pod and then reports back on the TaskRun.*

- **The webhook:** rejects bad YAML before anything runs, such as a step without an image or a misspelt field.
- **The controller:** fetches the Task, fills in params, mounts workspaces and creates a pod with one container per step, named `step-test`, `step-package` and so on.
- **Ordering steps:** Kubernetes starts all containers in a pod together, so Tekton injects its own *entrypoint* binary. Each step waits for a file written by the previous step before it starts its real command.
- **Results:** a step writes a small value to a file such as `$(results.jar-name.path)`, and Tekton copies it into the TaskRun status. Keep results small, a few KB at most.

---

## 4. Writing a Task and a TaskRun

This is the Task Samar wrote to replace three of the old ones. It has two params, two workspaces, one result and two steps.

```yaml
apiVersion: tekton.dev/v1
kind: Task
metadata:
  name: test-and-package
spec:
  description: Run unit tests, then build the jar
  params:
    - name: maven-image
      type: string
      default: docker.io/library/maven:3.9-eclipse-temurin-21
  workspaces:
    - name: source
    - name: maven-repo
  results:
    - name: jar-name
      description: File name of the packaged jar
  steps:
    - name: test
      image: $(params.maven-image)
      workingDir: $(workspaces.source.path)
      script: |
        #!/usr/bin/env bash
        set -euo pipefail
        mvn -B -Dmaven.repo.local=$(workspaces.maven-repo.path) test
    - name: package
      image: $(params.maven-image)
      workingDir: $(workspaces.source.path)
      script: |
        #!/usr/bin/env bash
        set -euo pipefail
        mvn -B -DskipTests -Dmaven.repo.local=$(workspaces.maven-repo.path) package
        basename target/orders-api-*.jar | tr -d '\n' > $(results.jar-name.path)
```

*task.yaml: tests and packaging run as two steps in one pod, and the Maven repository lives on a workspace.*

- **$(workspaces.source.path):** is replaced with the mount path, by default `/workspace/source`.
- **-Dmaven.repo.local:** points Maven at the `maven-repo` workspace instead of the home folder inside the container, which disappears when the pod ends.
- **script:** runs as a file inside the step container, so you can write normal bash with `set -euo pipefail`.

```yaml
apiVersion: tekton.dev/v1
kind: TaskRun
metadata:
  generateName: test-and-package-run-
spec:
  taskRef:
    name: test-and-package
  workspaces:
    - name: source
      persistentVolumeClaim:
        claimName: orders-source
    - name: maven-repo
      persistentVolumeClaim:
        claimName: maven-cache
```

*taskrun.yaml: runs the Task once with two existing PVCs. generateName gives each run a unique name.*

```bash
kubectl apply -f task.yaml
kubectl create -f taskrun.yaml
tkn taskrun logs -f --last
```

*Create the Task, start a run and follow its logs. generateName only works with create, not apply.*

On Samar's OpenShift 4.18 cluster the trimmed output looked like this; your names and numbers will differ.

```plaintext
task.tekton.dev/test-and-package created
taskrun.tekton.dev/test-and-package-run-7xk2m created
[test] [INFO] Tests run: 148, Failures: 0, Errors: 0, Skipped: 0
[test] [INFO] BUILD SUCCESS
[package] [INFO] Building jar: /workspace/source/target/orders-api-1.4.2.jar
[package] [INFO] BUILD SUCCESS
```

```bash
kubectl get taskrun
kubectl get pod test-and-package-run-7xk2m-pod -o jsonpath='{.spec.containers[*].name}{"\n"}'
kubectl get taskrun test-and-package-run-7xk2m -o jsonpath='{.status.results[0].value}{"\n"}'
```

*Check the run, see one container per step and read the result.*

```plaintext
NAME                         SUCCEEDED   REASON      STARTTIME   COMPLETIONTIME
test-and-package-run-7xk2m   True        Succeeded   3m10s       12s
step-test step-package
orders-api-1.4.2.jar
```

---

## 5. Steps Share a Pod, Tasks Do Not

This was the root of Samar's 14 minutes. Each Task runs in its **own pod** with its own fresh filesystem. When the old dependency task finished, its pod ended and the downloaded jars went with it. The next task started empty and downloaded everything again.

Steps inside one Task are different. They are containers in the same pod and share the `/workspace` area, so the package step finds `target/` exactly where the test step left it. Anything that must survive from one Task to the next has to go through a workspace backed by real storage, or through a result if it is a short string.

![Flow in two rows. Top row: the Task test-and-package, shown in black, runs as one pod. Its step-test runs mvn test, then step-package finds target right there in the same filesystem. Bottom row: the maven-repo workspace, shown in yellow, is a PVC kept between runs. The Task build-image, shown in black, starts a new pod and mounts the same workspace.](../images/openshift-tekton/1796032375315-519536938.png)

*Inside a Task, steps share files for free. Between Tasks, only workspaces and results carry data.*

| To pass | Between steps in one Task | Between Tasks |
|---|---|---|
| Source code and build output | Just write files, the pod is shared | A workspace on a PVC |
| A short value like a digest or version | A file or a step result | A task result |
| A cache that should outlive the run | Not possible inside the pod alone | A workspace on a long lived PVC |

> **Note**
> 
> A volumeClaimTemplate gives each run a fresh PVC that is deleted with the run, which is right for source code. A cache needs the opposite: a named PVC such as `maven-cache` that you create once and reuse.

---

## 6. Finding Tasks with Resolvers

A `taskRef` can point at a Task in the same namespace by name, or use a **resolver** to fetch it from somewhere else at run time. That lets a platform team keep shared tasks in one Git repo with versions.

```yaml
taskRef:
  resolver: git
  params:
    - name: url
      value: https://github.com/example-logistics/tekton-tasks.git
    - name: revision
      value: v1.3.0
    - name: pathInRepo
      value: tasks/test-and-package.yaml
```

*Fetch a Task from a tagged commit in a Git repo. Changing the tag is a reviewed, deliberate upgrade.*

| Resolver | Fetches from | Typical use |
|---|---|---|
| git | A file in a Git repository at a branch, tag or commit | Shared tasks owned by a platform team |
| cluster | A Task or Pipeline in another namespace | Red Hat tasks in openshift-pipelines |
| bundles | A Tekton bundle stored as an OCI image | Signed, versioned task sets in a registry |
| http | A plain HTTPS URL | Quick tests, raw files |
| hub | A public catalog such as Artifact Hub | Community tasks like git-clone |

---

## 7. Samar's Pipeline, Fixed

1. **Read the pods:** `oc get pods` showed five task pods per run, each starting with an empty home folder.
2. **Merge what belongs together:** dependencies, tests and packaging became steps of one Task, `test-and-package`.
3. **Add a real cache:** a 5 GiB PVC named `maven-cache`, mounted as the `maven-repo` workspace in every run.
4. **Keep source per run:** the `source` workspace stayed a volumeClaimTemplate so runs never mix files.
5. **Pass small values as results:** the jar name and image digest now travel as results, not as files read by guesswork.
6. **Version shared tasks:** the new Task moved to the team's tasks repo and is loaded with the git resolver at a tag.

> 💡 **What changed**
> 
> The first run after the change still downloaded 1.2 GB, once. Every run after that read the cache and the pipeline dropped from 14 minutes to about 5. At 30 runs a day that gave developers back roughly four and a half hours of waiting every day, and Samar could now explain exactly why.

---

## 8. Common Myths

**✅ Pros**

- Reality: Tekton is vendor neutral and runs on any conformant Kubernetes cluster.
- Reality: each Task gets a fresh pod; only workspaces and results carry data across.
- Reality: steps run one after another, ordered by Tekton's injected entrypoint.
- Reality: Tekton is a framework; products add the UI, Git integration and support.

**❌ Cons**

- Myth: Tekton only works on OpenShift.
- Myth: files written in one Task are automatically there in the next Task.
- Myth: all steps in a Task run at the same time because they are in one pod.
- Myth: Tekton is a complete CI product like Jenkins out of the box.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Splitting every command into its own Task | Extra pods, slow starts, files lost between them | Group tightly linked commands as steps of one Task |
| Caching in the container home folder | The cache vanishes when the pod ends | Mount a long lived PVC as a workspace |
| Using kubectl apply with generateName | The command fails because no name is set | Use kubectl create or tkn task start |
| Passing big data through results | The run fails once results get too large | Write files to a workspace and pass only a path or digest |
| Referencing shared tasks from a moving branch | A change in Git breaks every pipeline at once | Pin the git resolver to a tag or commit |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Tekton? | Kubernetes native CI/CD framework, CRDs, CD Foundation project, steps as containers |
| Task versus TaskRun? | Definition versus one execution with real params and workspaces |
| How do steps run in order inside one pod? | Tekton's injected entrypoint waits for the previous step |
| How do tasks share data? | Workspaces for files, results for small values, each task is its own pod |
| What is a resolver? | Fetches tasks at run time from git, cluster, bundles, http or a hub |

#### A weak answer and a strong one

> Tekton is a pipeline tool for Kubernetes where you write YAML.

> Tekton is a Kubernetes native CI/CD framework from the CD Foundation. A Task is a list of steps that run as containers in one pod, ordered by an entrypoint Tekton injects, and a TaskRun is one execution of it. Each Task gets its own pod, so files move between tasks through workspaces and small values through results. I used that to merge three Maven tasks into one and add a PVC cache, which cut a pipeline from 14 minutes to 5.

The strong answer shows the candidate understands the pod model, which is exactly what interviewers probe with follow ups about caching and data sharing.

---

## 11. Try This Today

Run real Tekton for free in about 30 minutes.

- **Option one:** use the free Red Hat Developer Sandbox, where OpenShift Pipelines, and so Tekton, is already installed.
- **Option two:** create a local cluster with `kind create cluster` and install Tekton Pipelines with the release YAML linked from the installation page at tekton.dev.
- **Write a Task:** two steps that share a file: the first writes the output of `date` to `/workspace/out.txt`, the second prints it. Both see it because steps share the pod.
- **Inspect it:** after a run, list the pod's containers with the jsonpath command above and confirm one `step-` container per step.

---

## 12. Key Takeaways

- Tekton describes CI/CD as Kubernetes objects: Task, Pipeline, TaskRun and PipelineRun.
- A Task runs as one pod; each step is a container, started in order by Tekton's entrypoint.
- Steps share a filesystem, Tasks do not. Workspaces and results carry data between Tasks.
- Caches belong on long lived PVC workspaces; per run source belongs on a volumeClaimTemplate.
- Resolvers fetch tasks from Git, the cluster, bundles, HTTP or a hub, ideally pinned to a version.
- Next up is **Pipeline**, which shows how to join Tasks into a graph with ordering, conditions and finally tasks.
