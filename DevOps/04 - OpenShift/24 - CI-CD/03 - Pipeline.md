# Pipeline

*OpenShift › CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pipeline

Vanya looked after CI for the web team of an edtech company in Chennai that sold online classes to schools. The main frontend, `learn-web`, had an OpenShift pipeline with six tasks in a straight line: fetch, lint, unit tests, security scan, image build and deploy to staging. Each task waited for the one before it. A single run took 22 minutes, and developers had started pushing less often just to avoid the wait.

Two other problems made it worse. The pipeline deployed to staging from every branch, so one Friday a half finished feature branch replaced staging in the middle of a demo for a school group with 1,800 students. And when a run failed, nobody heard about it, because the Slack message was sent by the last task in the line, which never ran after a failure. Vanya's lead asked for three things: faster runs, staging only from main, and a message on every result.

![Map of this topic. A black header node reads Pipeline and points to six parts. What a Pipeline is, tasks joined into a graph. Anatomy, params, workspaces and tasks. Order and data, runAfter and results. Conditions, when expressions. finally and timeouts, cleanup that always runs. Interview questions, what they really ask.](../images/openshift-pipeline/1796032532865-629402505.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Pipeline Is

> 💡 **In one line**
> 
> A Tekton Pipeline is a reusable Kubernetes object that joins Tasks into a directed graph, declaring which tasks run in parallel, which must wait, what data flows between them and what always runs at the end; each execution is a separate PipelineRun.

A Pipeline does not run anything by itself. It is a plan. When you start it, Tekton creates a **PipelineRun**, works out the order from the graph and creates one TaskRun, and so one pod, for each task as soon as that task is allowed to start.

The key word is *graph*. Vanya's old pipeline was written as a line only because each task had `runAfter` pointing to the previous one. Nothing in Tekton forced that. Tasks without a dependency on each other start at the same time.

---

## 2. Anatomy of a Pipeline

| Field | What it holds | Example from learn-web |
|---|---|---|
| params | Inputs given at run time, with optional defaults | git-url, git-branch, image |
| workspaces | Named storage the tasks share | source, filled by git-clone |
| tasks | The graph: each entry names a Task and wires its inputs | fetch, lint, unit-test, scan, build, deploy-staging |
| finally | Tasks that run after everything else, pass or fail | notify |
| results | Values the whole Pipeline reports when it ends | image-digest |
| description | Free text shown in the console and tkn | What the pipeline does in one line |

Here is Vanya's rebuilt Pipeline. The tasks `npm-lint`, `npm-test`, `trivy-fs-scan` and `deploy-image` are the team's own Tasks in the same namespace; `git-clone` and `buildah` come from Red Hat through the cluster resolver.

```yaml
apiVersion: tekton.dev/v1
kind: Pipeline
metadata:
  name: learn-web-ci
spec:
  description: Lint, test and scan in parallel, then build and deploy
  params:
    - name: git-url
      type: string
    - name: git-branch
      type: string
      default: main
    - name: image
      type: string
  workspaces:
    - name: source
  results:
    - name: image-digest
      value: $(tasks.build.results.IMAGE_DIGEST)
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
          value: $(params.git-branch)
      workspaces:
        - name: output
          workspace: source
    - name: lint
      runAfter: ["fetch"]
      taskRef:
        name: npm-lint
      workspaces:
        - name: source
          workspace: source
    - name: unit-test
      runAfter: ["fetch"]
      retries: 1
      taskRef:
        name: npm-test
      workspaces:
        - name: source
          workspace: source
    - name: scan
      runAfter: ["fetch"]
      taskRef:
        name: trivy-fs-scan
      workspaces:
        - name: source
          workspace: source
    - name: build
      runAfter: ["lint", "unit-test", "scan"]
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
    - name: deploy-staging
      taskRef:
        name: deploy-image
      params:
        - name: image
          value: $(params.image)@$(tasks.build.results.IMAGE_DIGEST)
```

*pipeline.yaml: three checks in parallel after fetch, then build, then deploy. The when and finally parts are added in sections 4 and 5.*

---

## 3. Ordering and Passing Data

Tekton decides the order from two signals. The first is `runAfter`, an explicit list of tasks that must finish first. The second is hidden in the parameters: if a task uses `$(tasks.build.results.IMAGE_DIGEST)`, it cannot start until `build` has finished, so no `runAfter` is needed. That is why `deploy-staging` above has none.

![Pipeline graph from top to bottom. fetch, shown in black, runs git-clone. Three tasks then start together: lint, about 3 minutes; unit-test, about 6 minutes; and scan, about 5 minutes. All three lead into build, shown in yellow, which runs buildah and produces a digest result. build leads to deploy-staging, which runs only on main. A dotted line leads to finally: notify, shown in grey, which always runs.](../images/openshift-pipeline/1796032534280-672979997.png)

*lint, unit-test and scan share one parent, so they run side by side. build waits for all three.*

| Mechanism | Carries | Syntax |
|---|---|---|
| Pipeline param | Run time input into any task | $(params.git-branch) |
| Task result | A short string from one task to later tasks | $(tasks.build.results.IMAGE_DIGEST) |
| Workspace | Files such as source code and build output | workspace: source in each task |
| Pipeline result | A value reported by the whole run | results: image-digest in the Pipeline spec |

> **Note**
> 
> When parallel tasks share a workspace backed by a ReadWriteOnce PVC, Tekton's affinity assistant places their pods on the same node so they can all mount it. Keep parallel tasks reading from the workspace, not writing over the same files.

---

## 4. Conditions with when Expressions

To stop feature branches touching staging, Vanya added a `when` block to `deploy-staging`. Each expression has an `input`, an `operator` of `in` or `notin`, and a list of `values`. If any expression is false, the task is skipped.

```yaml
    - name: deploy-staging
      when:
        - input: $(params.git-branch)
          operator: in
          values: ["main"]
      taskRef:
        name: deploy-image
      params:
        - name: image
          value: $(params.image)@$(tasks.build.results.IMAGE_DIGEST)
```

*The deploy task only runs when the git-branch param is main.*

![Decision flow from top to bottom. build succeeded and the digest is ready, shown in black. The when check, shown in yellow, asks whether git-branch is main. If main, deploy-staging runs and rolls out to staging. If any other branch, deploy-staging is skipped, shown in grey, and the run ends Completed. Both paths lead to finally: notify, shown in black, which sends tasks.status.](../images/openshift-pipeline/1796032535729-828900080.png)

*A skipped task is not a failure. The run still succeeds and finally still runs.*

- **Why a branch param:** the `REVISION` given to git-clone could be a commit SHA in some triggers, which would never equal main. A separate `git-branch` param keeps the check honest.
- **What else is skipped:** a when expression guards only its own task. A task that merely has `runAfter` on it still runs, but a task that uses its results is skipped too, because those results never exist.
- **Completed, not Succeeded:** a run where every task passed reports Succeeded. A run where some tasks were skipped reports the reason Completed, still a success.

---

## 5. finally Tasks, Retries and Timeouts

The notify problem needed a `finally` task. Tasks in `finally` run after all normal tasks have finished or been skipped, even if one of them failed. They can read `$(tasks.status)`, which is Succeeded, Failed, Completed or None, and the status of any single task with `$(tasks.unit-test.status)`.

```yaml
  finally:
    - name: notify
      params:
        - name: status
          value: $(tasks.status)
        - name: branch
          value: $(params.git-branch)
      taskSpec:
        params:
          - name: status
            type: string
          - name: branch
            type: string
        steps:
          - name: post
            image: docker.io/curlimages/curl:8.10.1
            env:
              - name: WEBHOOK_URL
                valueFrom:
                  secretKeyRef:
                    name: slack-webhook
                    key: url
            script: |
              #!/bin/sh
              set -eu
              curl -sS -X POST -H 'Content-Type: application/json' \
                -d "{\"text\":\"learn-web on $(params.branch): $(params.status)\"}" \
                "$WEBHOOK_URL"
```

*Added at the same level as tasks. The Slack webhook URL comes from a Secret named slack-webhook.*

- **retries:** `unit-test` has `retries: 1` because one browser test was known to be flaky. A retry creates a new attempt of that task only, not of the whole pipeline. Fix flaky tests later; do not hide them with high retry counts.
- **timeouts:** set on the PipelineRun. `pipeline` caps the whole run, `tasks` caps the normal tasks and `finally` caps cleanup. The default is 60 minutes for the whole run, and tasks plus finally must fit inside pipeline.

---

## 6. Running the Pipeline

```yaml
apiVersion: tekton.dev/v1
kind: PipelineRun
metadata:
  generateName: learn-web-ci-run-
spec:
  pipelineRef:
    name: learn-web-ci
  params:
    - name: git-url
      value: https://github.com/example-edtech/learn-web.git
    - name: git-branch
      value: feature/quiz-timer
    - name: image
      value: image-registry.openshift-image-registry.svc:5000/learn/learn-web
  timeouts:
    pipeline: 30m
    tasks: 25m
    finally: 5m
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

*pipelinerun.yaml: a run for a feature branch, with timeouts, the pipeline service account and a fresh 1 GiB volume.*

```bash
oc apply -f pipeline.yaml
oc create -f pipelinerun.yaml
tkn pipelinerun logs -f --last
```

*Create or update the Pipeline, start a run and follow the logs of every task.*

Twelve minutes later Vanya checked the run on the team's OpenShift 4.18 cluster. The output looked like this; your names and times will differ.

```bash
tkn pipelinerun list
tkn taskrun list
oc get pipelinerun learn-web-ci-run-p4m9t -o jsonpath='{.status.skippedTasks}{"\n"}'
```

```plaintext
NAME                     STARTED          DURATION   STATUS
learn-web-ci-run-p4m9t   12 minutes ago   11m52s     Completed
NAME                               STARTED          DURATION   STATUS
learn-web-ci-run-p4m9t-notify      40 seconds ago   9s         Succeeded
learn-web-ci-run-p4m9t-build       5 minutes ago    4m51s      Succeeded
learn-web-ci-run-p4m9t-unit-test   11 minutes ago   5m58s      Succeeded
learn-web-ci-run-p4m9t-scan        11 minutes ago   4m47s      Succeeded
learn-web-ci-run-p4m9t-lint        11 minutes ago   2m54s      Succeeded
learn-web-ci-run-p4m9t-fetch       12 minutes ago   22s        Succeeded
[{"name":"deploy-staging","reason":"When Expressions evaluated to false","whenExpressions":[{"input":"feature/quiz-timer","operator":"in","values":["main"]}]}]
```

Three things to notice. lint, unit-test and scan started in the same minute. deploy-staging has no TaskRun at all because it was skipped, and the run status is Completed for that reason. notify ran last, as finally tasks always do.

---

## 7. Vanya's Pipeline, Rebuilt

1. **Draw the real dependencies:** lint, tests and scan only need the source, so all three got `runAfter: ["fetch"]`.
2. **Make build wait for all checks:** `runAfter` lists all three, so a failed scan still blocks the image.
3. **Let data set the order:** deploy-staging uses the build digest result, so it waits for build without runAfter.
4. **Guard staging:** a when expression on `git-branch` lets only main deploy.
5. **Always report:** a finally task posts `$(tasks.status)` to Slack.
6. **Cap the run:** a 30 minute pipeline timeout stops stuck runs from holding a PVC and a node for an hour.

> 💡 **What changed**
> 
> Feature branch runs dropped from 22 minutes to about 12, and main runs, which also deploy, to about 14. Staging only changed from main, so demos stopped breaking. Every run, passing or failing, now ended with a Slack message, and the team learnt about a failing scan in minutes instead of the next morning.

---

## 8. Common Myths

**✅ Pros**

- Reality: tasks run in parallel unless runAfter or a result reference makes them wait.
- Reality: a skipped task is normal; the run can still end as a success.
- Reality: finally tasks run even when a normal task fails.
- Reality: retries repeat only the failing task, not the whole pipeline.

**❌ Cons**

- Myth: tasks run in the order they are written in the YAML.
- Myth: a skipped task always means the pipeline failed.
- Myth: the last task in the list is a safe place for notifications.
- Myth: a retry restarts the pipeline from the first task.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Chaining every task with runAfter | Independent checks wait for each other | Add runAfter only for real dependencies |
| Notifying from the last normal task | Failures never send a message | Put notifications in finally |
| Comparing a commit SHA to main in when | The deploy is always skipped | Pass a separate branch param |
| Parallel tasks writing the same files | Results depend on timing | Have parallel tasks read; let one task write |
| No timeouts on the PipelineRun | A stuck run holds pods and a PVC for an hour | Set pipeline, tasks and finally timeouts |
| High retries on flaky tests | Real failures get hidden and runs get slow | Use one retry at most and fix the test |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Pipeline versus PipelineRun? | Reusable definition versus one execution with real params and workspaces |
| How does Tekton decide task order? | runAfter plus implicit order from result references; the rest run in parallel |
| How do you run a task only on main? | A when expression with input, operator in and values |
| How do you always send a notification? | A finally task reading $(tasks.status) |
| What does Completed mean on a run? | It succeeded, but at least one task was skipped |

#### A weak answer and a strong one

> A pipeline is a list of tasks that run one by one, and if something fails the pipeline stops.

> A Tekton Pipeline is a graph of Tasks. Order comes from runAfter and from result references, so independent tasks like lint, tests and scan run in parallel. when expressions skip tasks such as a staging deploy on feature branches, and finally tasks run whatever happens, which is where notifications belong. On my last team that design took a 22 minute line of six tasks down to about 12 minutes.

The strong answer explains how ordering is decided, uses the right Tekton terms and backs it with a measured result.

---

## 11. Try This Today

Build a small graph pipeline for free in about 30 minutes.

- **Get a cluster:** use the free Red Hat Developer Sandbox, which has OpenShift Pipelines ready.
- **Write three tiny Tasks:** each with one step that runs `sleep 30` and prints its name, using `registry.access.redhat.com/ubi9/ubi-minimal`.
- **Wire a graph:** make two of them run after the first, add a when expression on a `branch` param to the third, and add a finally task that echoes `$(tasks.status)`.
- **Compare runs:** start it once with `branch=main` and once with another value, then check `tkn taskrun list` start times and the skippedTasks field.

---

## 12. Key Takeaways

- A Pipeline is a reusable graph of Tasks; each execution is a PipelineRun with its own TaskRuns.
- Order comes from runAfter and from result references. Everything else runs in parallel.
- Params feed inputs, results carry short values, workspaces carry files.
- when expressions skip tasks cleanly, and a run with skipped tasks ends as Completed.
- finally tasks always run, which makes them the right place for notifications and cleanup.
- Next up is **Task**, which goes deep into writing the steps, params, results and workspaces that every pipeline is built from.
