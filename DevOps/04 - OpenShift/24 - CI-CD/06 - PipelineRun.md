# PipelineRun

*OpenShift › CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-pipelinerun

Aarav was a platform engineer at a health insurance company in Pune, looking after the OpenShift cluster that built 14 claims microservices. Every push to GitHub started a Tekton pipeline, and for months nobody thought about what happened after a pipeline finished. Then one Monday the developers complained that the Pipelines page in the OpenShift console took almost 40 seconds to open, and the finance team asked why the AWS storage bill for the cluster had grown by about ₹24,000 a month.

Aarav ran one command and found 3,214 old PipelineRuns sitting in the `claims-ci` namespace, each still holding its own 1 GiB volume. During an audit someone had told the pruner to skip that namespace and nobody had undone it. The same week a unit test hung on a database connection, and developers waited the full default 60 minutes before the run gave up. Both problems came from the same object, the **PipelineRun**, and from treating it as fire and forget.

![Map of this topic. A black header node labelled PipelineRun points to six parts. What it is, one execution of a Pipeline. The YAML, params, workspaces and timeouts. Starting runs, oc create and tkn. Watching and cancelling, logs, status and cancel. Pruning old runs, Aarav's 3,214 leftovers. And interview questions, what they really ask.](../images/openshift-pipelinerun/1796032153826-678470094.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a PipelineRun Is

> 💡 **In one line**
> 
> A PipelineRun is the Tekton object that runs a Pipeline once, with concrete parameter values, real storage for its workspaces, a service account and timeouts, and it records the result of that one execution.

A **Pipeline** is a template. It says fetch the code, run the tests, build the image, deploy. It does not say which branch, which image tag or which volume. A **PipelineRun** fills in those blanks and asks the Tekton controller to actually do the work. In OpenShift Pipelines, the Red Hat build of Tekton, both are custom resources in the `tekton.dev/v1` API group.

Think of the Pipeline as a recipe card and the PipelineRun as one evening of cooking. Same recipe every time, but each evening has its own ingredients, its own start time and its own result. That is why one Pipeline usually has hundreds of PipelineRuns.

> You write a Pipeline once. You create a PipelineRun every time you want something to happen.

---

## 2. Anatomy of a PipelineRun

This is the PipelineRun the claims team uses to build release 4.2. Every field here is real `tekton.dev/v1` syntax.

```yaml
apiVersion: tekton.dev/v1
kind: PipelineRun
metadata:
  generateName: build-and-deploy-
  namespace: claims-ci
  labels:
    app.kubernetes.io/part-of: claims-api
spec:
  pipelineRef:
    name: build-and-deploy
  params:
    - name: git-url
      value: https://github.com/example-insure/claims-api.git
    - name: git-revision
      value: release-4.2
    - name: image
      value: image-registry.openshift-image-registry.svc:5000/claims-ci/claims-api:4.2.0
  workspaces:
    - name: source
      volumeClaimTemplate:
        spec:
          accessModes:
            - ReadWriteOnce
          resources:
            requests:
              storage: 1Gi
    - name: maven-settings
      configMap:
        name: maven-settings
  taskRunTemplate:
    serviceAccountName: pipeline
  timeouts:
    pipeline: 30m
    tasks: 25m
    finally: 5m
```

*A PipelineRun for the `build-and-deploy` Pipeline in the `claims-ci` namespace.*

- **generateName:** Kubernetes adds a random suffix, so every run gets a unique name like `build-and-deploy-7xk2p`. You cannot reuse a PipelineRun; you create a new one.
- **pipelineRef:** points to the Pipeline by name. You can also use a resolver here, or embed the whole Pipeline under `pipelineSpec`.
- **params:** values for the parameters the Pipeline declares. Any parameter without a default must be given here, or the run fails straight away.
- **workspaces:** real storage for each workspace the Pipeline needs. `volumeClaimTemplate` creates a fresh PVC for this run only; `configMap`, `secret`, `emptyDir` and `persistentVolumeClaim` are the other choices.
- **taskRunTemplate.serviceAccountName:** the identity every TaskRun pod uses. The OpenShift Pipelines operator creates a `pipeline` service account in each namespace for this.
- **timeouts:** `pipeline` is the whole run, `tasks` is the budget for normal tasks and `finally` is the budget for clean up tasks. `tasks` plus `finally` must not exceed `pipeline`.

> **Note**
> 
> If you leave out timeouts, Tekton applies the cluster default, which is 60 minutes unless an admin changed it. That is how Aarav's team ended up waiting an hour for a test that had hung after 2 minutes.

---

## 3. What Happens After You Create One

Creating a PipelineRun is just writing an object to the API server. The Tekton controller watches for new PipelineRuns and does the rest.

![Two rows showing how a PipelineRun executes. First row, left to right: oc create writes a new run object. The controller, highlighted in yellow, resolves the Pipeline and Tasks. Workspaces, with a PVC created from the template. Second row: TaskRuns, highlighted in yellow, one per task. Pods, a container per step. Finally the run status, the final condition, shown in black.](../images/openshift-pipelinerun/1796032154739-471363908.png)

*The PipelineRun never runs containers itself. It creates TaskRuns, and each TaskRun becomes a pod.*

1. The controller fetches the Pipeline and every Task it references, and checks that params and workspaces match.
2. It creates a PVC for each `volumeClaimTemplate` workspace. The PVC is owned by the PipelineRun.
3. It creates a **TaskRun** for each task whose `runAfter` and result dependencies are satisfied, so independent tasks run in parallel.
4. Each TaskRun becomes one pod, and each step in the Task is one container in that pod.
5. Results and statuses flow back up, and the PipelineRun gets a final condition: Succeeded, Failed or Cancelled.

---

## 4. Starting a Run: oc create and tkn

#### From YAML

```bash
oc create -f pipelinerun.yaml
```

*Use `oc create`, not `oc apply`. Apply needs a fixed name and refuses objects that only have `generateName`.*

```plaintext
pipelinerun.tekton.dev/build-and-deploy-7xk2p created
```

#### From the tkn CLI

The `tkn` CLI builds the PipelineRun for you. It is handy for manual runs and for quick tests.

```bash
tkn pipeline start build-and-deploy -n claims-ci \
  -p git-revision=release-4.2 \
  -w name=source,volumeClaimTemplateFile=pvc.yaml \
  -w name=maven-settings,config=maven-settings \
  -s pipeline \
  --use-param-defaults \
  --showlog
```

*`-p` sets a param, `-w` binds a workspace, `-s` picks the service account, `--use-param-defaults` skips prompts for params that have defaults and `--showlog` streams the logs.*

You can also start a run from the console: open *Pipelines*, pick the Pipeline and choose *Start*. Behind every button the result is the same, one new PipelineRun object. In real projects most runs are created automatically by Triggers or Pipelines as Code when a Git event arrives.

---

## 5. Watching, Status and Cancelling

```bash
oc get pipelinerun -n claims-ci
tkn pipelinerun logs -f --last -n claims-ci
```

*The first command lists runs; the second follows the logs of the newest run, task by task.*

On an OpenShift 4.17 cluster with OpenShift Pipelines installed, the output looks like this; names and times will differ.

```plaintext
NAME                     SUCCEEDED   REASON      STARTTIME   COMPLETIONTIME
build-and-deploy-7xk2p   Unknown     Running     48s
build-and-deploy-q9m4t   True        Succeeded   2h          117m
build-and-deploy-b2lnw   False       Failed      3h          176m

[unit-tests : maven-test] [INFO] Tests run: 412, Failures: 0, Errors: 0, Skipped: 3
[unit-tests : maven-test] [INFO] BUILD SUCCESS
```

Each log line starts with `[task : step]`, so you always know which pod and container printed it. To see which TaskRuns belong to a run, filter by the label Tekton adds.

```bash
oc get taskrun -n claims-ci -l tekton.dev/pipelineRun=build-and-deploy-7xk2p
```

```plaintext
NAME                                  SUCCEEDED   REASON      STARTTIME   COMPLETIONTIME
build-and-deploy-7xk2p-fetch-source   True        Succeeded   61s         44s
build-and-deploy-7xk2p-unit-tests     Unknown     Running     43s
```

#### Status reasons you will see

| Reason | What it means | What you usually do |
|---|---|---|
| Running | At least one TaskRun is still going | Follow logs with tkn pipelinerun logs -f |
| Succeeded | Every task finished without error | Nothing, or promote the image |
| Completed | Finished fine, but some tasks were skipped by when conditions | Check that the skips were intended |
| Failed | A task failed; finally tasks still ran | Read the failing TaskRun logs |
| PipelineRunTimeout | A timeout in spec.timeouts was reached | Find the slow task, then fix or tune the timeout |
| Cancelled | Someone set spec.status to a cancel value | Check who cancelled and why |
| CouldntGetPipeline | The referenced Pipeline does not exist in this namespace | Fix pipelineRef or create the Pipeline |

#### Cancelling a run

```bash
tkn pipelinerun cancel build-and-deploy-7xk2p -n claims-ci
oc patch pipelinerun build-and-deploy-7xk2p -n claims-ci --type merge -p '{"spec":{"status":"CancelledRunFinally"}}'
```

*Both cancel the run. The patch with `CancelledRunFinally` stops the running tasks but still runs finally tasks, for example a Slack notification.*

The values for `spec.status` are `Cancelled` (stop everything), `CancelledRunFinally` (stop, then run finally), `StoppedRunFinally` (let running tasks finish, start nothing new, then run finally) and `PipelineRunPending` (create the run but do not start it yet).

---

## 6. Timeouts and Cleaning Up Old Runs

A finished PipelineRun does not delete itself. It stays in etcd with all its TaskRuns, and if it used a `volumeClaimTemplate`, its PVC stays too, because the PVC is only garbage collected when the PipelineRun is deleted. Multiply that by every push from 14 services and you get Aarav's 3,214 runs.

![Lifecycle of a PipelineRun from top to bottom. Pending, shown in grey, is optional and waits for a go. Running, highlighted in yellow, is when the timeout clocks are ticking. From Running there are three outcomes side by side: Succeeded, every task passed. Failed or timed out, finally tasks still run. Cancelled, you patched spec.status. All three outcomes lead to the Pruner, shown in black, which deletes runs beyond the keep count.](../images/openshift-pipelinerun/1796032155990-31285865.png)

*Every run ends in one of three states. Without a pruner, all of them stay on the cluster forever.*

OpenShift Pipelines ships a pruner that the operator configures through the cluster wide `TektonConfig` resource named `config`. This setting keeps the newest 20 PipelineRuns per namespace and runs every night at 2 AM.

```yaml
apiVersion: operator.tekton.dev/v1alpha1
kind: TektonConfig
metadata:
  name: config
spec:
  pruner:
    resources:
      - pipelinerun
    keep: 20
    schedule: "0 2 * * *"
```

*Edit with `oc edit tektonconfig config`. Deleting a PipelineRun also deletes its TaskRuns, pods and template PVCs.*

Teams can override this per namespace with annotations such as `operator.tekton.dev/prune.keep`, and `operator.tekton.dev/prune.skip` turns pruning off for that namespace. The skip annotation was exactly what had been left on `claims-ci`.

```bash
oc annotate namespace claims-ci operator.tekton.dev/prune.skip-
oc annotate namespace claims-ci operator.tekton.dev/prune.keep=20 --overwrite
tkn pipelinerun delete --keep 20 -n claims-ci -f
```

*Remove the skip annotation, set a keep count for the namespace, then do a one time clean up with tkn so you do not wait for the nightly job.*

---

## 7. Aarav's Cluster, Fixed Properly

1. **Measure:** `oc get pipelinerun -n claims-ci --no-headers | wc -l` printed 3214, and `oc get pvc -n claims-ci --no-headers | wc -l` printed almost as many.
2. **Fix the cause:** remove the `prune.skip` annotation and set `prune.keep=20` on the namespace.
3. **Clean up once:** `tkn pipelinerun delete --keep 20 -n claims-ci -f`. The PVCs went with their runs.
4. **Right size timeouts:** add `pipeline: 30m`, `tasks: 25m` and `finally: 5m` to the trigger template, so a hung test fails in minutes and the Slack task in finally still reports it.
5. **Verify:** the Pipelines page opened in about 2 seconds, and the next storage bill dropped back by roughly ₹24,000.

> 💡 **What changed**
> 
> The pipeline did not change at all. Aarav simply started treating every PipelineRun as an object with a lifecycle: it starts with clear timeouts, it ends with a clear status, and it gets deleted on a schedule.

---

## 8. Common Myths

**✅ Pros**

- Reality: a PipelineRun is a normal Kubernetes object that stays until something deletes it.
- Reality: you never edit a finished run; you create a new PipelineRun with new values.
- Reality: oc apply fails on generateName, so automation should use oc create or tkn.
- Reality: cancelling with CancelledRunFinally still lets clean up and notification tasks run.

**❌ Cons**

- Myth: finished runs clean themselves up like a CI job on a hosted service.
- Myth: to rerun a pipeline you edit the old PipelineRun and save it again.
- Myth: oc apply works the same as oc create for every YAML file.
- Myth: cancelling a run always skips the finally tasks.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No timeouts in the run | A hung step blocks for the 60 minute default | Set pipeline, tasks and finally timeouts |
| tasks plus finally larger than pipeline | The run is rejected by validation | Keep tasks + finally at or below pipeline |
| Using oc apply with generateName | The command errors out | Use oc create -f or tkn pipeline start |
| Sharing one PVC across parallel runs | Two runs overwrite each other's source | Use volumeClaimTemplate per run |
| Turning off the pruner | Thousands of runs and PVCs pile up | Keep a pruner with a sensible keep count |
| Forgetting the service account | Pushes to the registry fail with 401 or 403 | Set taskRunTemplate.serviceAccountName |

---

## 10. Interview Questions on This Topic

PipelineRun questions show up whenever an OpenShift or Tekton role mentions CI/CD.

| Question | What a strong answer includes |
|---|---|
| Pipeline vs PipelineRun? | Template vs one execution with real params, workspaces, SA and timeouts |
| How does a PipelineRun execute? | Controller creates TaskRuns, each TaskRun is a pod, steps are containers |
| How do you give a run storage? | Workspaces, volumeClaimTemplate for a fresh PVC per run |
| How do you stop a run but still notify? | Set spec.status to CancelledRunFinally |
| Runs are piling up. What do you do? | TektonConfig pruner, namespace annotations, tkn delete --keep |

#### A weak answer and a strong one

> A PipelineRun is when you run the pipeline. You can see it in the console.

> A PipelineRun is one execution of a Pipeline with real values: params, a PVC from a volumeClaimTemplate, a service account and timeouts. The controller turns it into TaskRuns and pods. In my last team runs piled up to over 3,000 because pruning was skipped, so we set the TektonConfig pruner and per namespace keep counts, and added 30 minute timeouts so hung tests failed fast.

The strong answer explains the mechanism, names the real fields and ends with an operational problem the candidate actually handled.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or any Kubernetes cluster where Tekton Pipelines is installed. This self contained PipelineRun embeds its own Pipeline and Task, so you need nothing else.

```yaml
apiVersion: tekton.dev/v1
kind: PipelineRun
metadata:
  generateName: hello-run-
spec:
  params:
    - name: who
      value: Aarav
  pipelineSpec:
    params:
      - name: who
        type: string
    tasks:
      - name: say-hello
        params:
          - name: who
            value: $(params.who)
        taskSpec:
          params:
            - name: who
              type: string
          steps:
            - name: hello
              image: registry.access.redhat.com/ubi9/ubi-minimal
              script: |
                #!/bin/sh
                echo "Hello $(params.who) from a PipelineRun"
  timeouts:
    pipeline: 5m
```

*Save as `hello-run.yaml`. `pipelineSpec` and `taskSpec` embed the definitions inside the run.*

- **Create it:** `oc create -f hello-run.yaml`, then try `oc apply -f hello-run.yaml` and read the error.
- **Watch it:** `tkn pipelinerun logs -f --last` and `oc get pipelinerun`.
- **Break it:** change the script to `sleep 600`, create a new run and watch it end with `PipelineRunTimeout` after 5 minutes.
- **Clean up:** `tkn pipelinerun delete --keep 1 -f` and confirm only one run is left.

---

## 12. Key Takeaways

- A PipelineRun runs a Pipeline once with concrete params, workspaces, a service account and timeouts.
- The controller turns it into TaskRuns, each TaskRun is a pod and each step is a container.
- Use oc create or tkn pipeline start, because generateName does not work with oc apply.
- Always set timeouts, and keep tasks plus finally within the pipeline timeout.
- Finished runs stay forever unless the TektonConfig pruner or tkn delete --keep removes them, along with their PVCs.
- Next up is **TaskRun**, which zooms into the single task execution that every PipelineRun creates, and how to debug its pod and steps.
