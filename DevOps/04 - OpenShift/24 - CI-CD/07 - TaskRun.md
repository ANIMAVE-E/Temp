# TaskRun

*OpenShift › CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-taskrun

Saanvi was a DevOps engineer at a health insurance startup in Pune that processed about 6,000 claims a day. The claims API was built on OpenShift Pipelines: clone, build, unit test, image build, deploy to dev. The whole PipelineRun took 14 minutes. One Monday the unit test Task started failing on a single flaky test, and nobody could reproduce it on a laptop.

Every attempt to debug meant pushing a commit and waiting for the full pipeline, clone and build included, just to see the test step fail again. By lunch Saanvi had done nine reruns and lost more than two hours. The project quota also complained: 3,800 old run objects had piled up in the namespace since nobody had ever cleaned them. A senior engineer looked over and said one sentence: "Why are you running the whole pipeline? Run the Task." That sentence is this lesson.

![Map of this topic. A black header node says TaskRun and points to six parts. What a TaskRun is, one run of one Task. Pod per TaskRun, one container per step. YAML and tkn, with params, workspaces and timeout. Status and results: reasons, logs and values. Debugging failures, Saanvi's 50 second loop. And interview questions, what they really ask.](../images/openshift-taskrun/1796032139464-890685591.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a TaskRun Is

> 💡 **In one line**
> 
> A TaskRun is the Tekton object that runs one Task exactly once with specific params, workspaces and a service account, by creating one pod whose containers are the Task's steps, and then records the outcome, logs and results in its status.

In the last topic you saw that a **PipelineRun** is one execution of a whole Pipeline. A **TaskRun** is the same idea one level down. The **Task** is the reusable recipe, like a function definition. The TaskRun is one call of that function with real arguments.

You meet TaskRuns in two ways. Every PipelineRun creates one TaskRun per Task in the pipeline, so they appear on their own when pipelines run. You can also create a TaskRun directly, with no pipeline at all. That second way is the one Saanvi was missing.

- **Task:** the definition: params, workspaces, results and steps. It never runs by itself.
- **TaskRun:** one execution. It fills in params, binds workspaces to real storage and picks a service account.
- **Pod:** what actually runs on a node. Tekton creates exactly one pod per TaskRun.

---

## 2. How a TaskRun Becomes a Pod

![How a TaskRun runs, in two rows. First row: the TaskRun is created with oc create or tkn, then the Tekton controller resolves the Task and params, highlighted in yellow, then it creates one pod called unit-test-run-7xk2m-pod. Second row: the steps run in order, one container per step, highlighted in yellow, then the status is written back as Succeeded plus results, shown in black.](../images/openshift-taskrun/1796032140645-410715841.png)

*The controller turns a TaskRun into one pod. Each step is a container in that pod, and they run one after another.*

When a TaskRun is created, the Tekton Pipelines controller, which the OpenShift Pipelines operator installs in the `openshift-pipelines` namespace, does four things:

1. **Resolves the Task:** finds it by `taskRef` in the same namespace, through a resolver such as the cluster or git resolver, or uses an inline `taskSpec`.
2. **Substitutes values:** replaces `$(params.x)`, `$(workspaces.source.path)` and `$(results.y.path)` in the steps.
3. **Creates the pod:** named `<taskrun-name>-pod`, with one container per step called `step-<name>`, plus small init containers that prepare scripts.
4. **Watches and records:** copies each step's exit state and any results into the TaskRun status.

Steps share the pod's workspaces and network, but they run one at a time in the order written. If a step exits non zero, the remaining steps are skipped and the TaskRun is marked Failed, unless that step sets `onError: continue`.

---

## 3. Writing a Task and a TaskRun

Here is the unit test Task from Saanvi's pipeline. It takes the Maven goals as a param, needs a `source` workspace with the code, and writes how many tests ran into a result.

```yaml
apiVersion: tekton.dev/v1
kind: Task
metadata:
  name: unit-test
spec:
  params:
    - name: maven-goals
      type: string
      default: test
  workspaces:
    - name: source
  results:
    - name: test-count
      description: Number of tests that ran
  steps:
    - name: run-tests
      image: registry.access.redhat.com/ubi9/openjdk-17:latest
      workingDir: $(workspaces.source.path)
      script: |
        #!/usr/bin/env bash
        set -euo pipefail
        mvn -B $(params.maven-goals)
    - name: count-tests
      image: registry.access.redhat.com/ubi9/ubi:latest
      workingDir: $(workspaces.source.path)
      script: |
        #!/usr/bin/env bash
        set -euo pipefail
        grep -ho 'tests="[0-9]*"' target/surefire-reports/*.xml \
          | grep -o '[0-9]*' \
          | awk '{s+=$1} END {printf "%d", s}' > "$(results.test-count.path)"
```

*Two steps, two containers. The second step adds up the test counts from the Surefire reports and writes the number to the result file.*

And here is a TaskRun that runs only that Task, against code already cloned into a PVC by an earlier run:

```yaml
apiVersion: tekton.dev/v1
kind: TaskRun
metadata:
  generateName: unit-test-run-
  namespace: claims-dev
spec:
  taskRef:
    name: unit-test
  serviceAccountName: pipeline
  timeout: 15m
  retries: 1
  params:
    - name: maven-goals
      value: "test -Dtest=ClaimServiceTest"
  workspaces:
    - name: source
      persistentVolumeClaim:
        claimName: claims-api-source
```

*taskRef points at the Task. params override the default. The workspace is bound to a real PVC.*

- **generateName:** adds a random suffix so every run gets a unique name. It works with `oc create`, not `oc apply`.
- **serviceAccountName:** the identity the pod runs as. The operator creates a `pipeline` service account in each namespace by default.
- **timeout:** how long the whole TaskRun may take. If you leave it out, the cluster default of 60 minutes applies.
- **retries:** how many times Tekton should retry a failed run before giving up.
- **workspaces:** can be bound to a `persistentVolumeClaim`, a `volumeClaimTemplate`, an `emptyDir`, a `configMap` or a `secret`.

---

## 4. Starting and Watching TaskRuns With tkn

Writing YAML is good for Git. For quick runs the `tkn` CLI is faster. This starts the same TaskRun and streams its logs:

```bash
tkn task start unit-test \
  -p maven-goals="test -Dtest=ClaimServiceTest" \
  -w name=source,claimName=claims-api-source \
  -s pipeline \
  --timeout 15m \
  --showlog
```

*-p sets a param, -w binds a workspace, -s picks the service account and --showlog follows the logs.*

On an OpenShift 4 cluster with OpenShift Pipelines installed, the output looks like this; names and numbers will differ. Each line is prefixed with the step it came from.

```plaintext
TaskRun started: unit-test-run-7xk2m
Waiting for logs to be available...
[run-tests] [INFO] Scanning for projects...
[run-tests] [INFO] Building claims-api 1.8.2
[run-tests] [INFO] Tests run: 42, Failures: 0, Errors: 0, Skipped: 0
[run-tests] [INFO] BUILD SUCCESS
[run-tests] [INFO] Total time:  41.307 s
```

To see recent runs in the namespace:

```bash
tkn taskrun list --limit 3
```

```plaintext
NAME                         STARTED          DURATION   STATUS
unit-test-run-7xk2m          2 minutes ago    52s        Succeeded
unit-test-run-q9dfp          11 minutes ago   48s        Failed
claims-ci-run-4ld8x-test     2 hours ago      1m56s      Failed
```

The last row is a TaskRun created by a PipelineRun. Its name is the PipelineRun name plus the pipeline task name. Other everyday commands:

| Command | What it does |
|---|---|
| tkn taskrun logs -f --last | Follow logs of the newest TaskRun |
| tkn taskrun describe NAME | Params, workspaces, steps and results in one view |
| tkn taskrun cancel NAME | Stops a running TaskRun; sets spec.status to TaskRunCancelled |
| tkn taskrun delete --keep 20 -f | Deletes all but the 20 newest TaskRuns |
| oc get taskrun | Same objects through the normal OpenShift CLI |

---

## 5. Status, Logs and Results

Every TaskRun has a `Succeeded` condition. Its status is True, False or Unknown, and its reason tells you what happened.

```bash
oc get taskrun
```

```plaintext
NAME                  SUCCEEDED   REASON      STARTTIME   COMPLETIONTIME
unit-test-run-7xk2m   True        Succeeded   3m          2m8s
unit-test-run-q9dfp   False       Failed      12m         11m
```

| Reason | Succeeded | Meaning |
|---|---|---|
| Pending | Unknown | Pod not running yet: scheduling, image pull or PVC binding |
| Running | Unknown | At least one step is running |
| Succeeded | True | Every step exited with code 0 |
| Failed | False | A step exited non zero |
| TaskRunTimeout | False | The timeout passed before the steps finished |
| TaskRunCancelled | False | Someone cancelled it |

The condition message usually names the failing step and even tells you the exact log command:

```bash
oc get taskrun unit-test-run-q9dfp \
  -o jsonpath='{.status.conditions[0].reason}{"\n"}{.status.conditions[0].message}{"\n"}'
```

```plaintext
Failed
"step-run-tests" exited with code 1; for logs run: kubectl -n claims-dev logs unit-test-run-q9dfp-pod -c step-run-tests
```

Results are short strings a step writes to `$(results.NAME.path)`, which is a file under `/tekton/results`. Tekton reads them into the status, and a pipeline can pass them to later tasks. Keep them small; they are meant for values like a commit ID, an image digest or a count, not whole reports.

```bash
oc get taskrun unit-test-run-7xk2m \
  -o jsonpath='{range .status.results[*]}{.name}={.value}{"\n"}{end}'
```

```plaintext
test-count=42
```

---

## 6. Debugging a Failed TaskRun, the Saanvi Way

![Decision flow for a failed TaskRun from top to bottom. Start with TaskRun shows Failed, from oc get taskrun. Then read the reason in the condition message, highlighted in yellow. If the reason is TaskRunTimeout, raise the timeout or speed up the step, in grey. If the reason is Failed, read the step logs with tkn taskrun logs, in yellow. If it is pending too long, check pod events for PVC, quota or image pull problems, in grey. From the step logs, fix and rerun the Task alone with tkn task start and showlog, shown in black.](../images/openshift-taskrun/1796032141960-665311474.png)

*Read the reason first. It tells you whether to look at logs, the clock or the pod.*

Here is how Saanvi's Monday went once the advice sank in. The full loop dropped from 14 minutes to under a minute.

1. **Find the failing run:** `tkn taskrun list` showed `claims-ci-run-4ld8x-test` as Failed.
2. **Read the reason:** the message said `step-run-tests` exited with code 1, so it was not a timeout or a scheduling issue.
3. **Read only that step:** `tkn taskrun logs claims-ci-run-4ld8x-test` showed `ClaimServiceTest.shouldRejectExpiredPolicy` failing on a date check.
4. **Reuse the workspace:** the pipeline used the PVC `claims-api-source`, so the cloned code was still there.
5. **Run the Task alone:** `tkn task start unit-test` with `-Dtest=ClaimServiceTest` finished in 52 seconds instead of 14 minutes.
6. **Fix and confirm:** the test compared against the pod clock in UTC while the fixture used IST. After the fix, three TaskRuns in a row passed, then one full PipelineRun.

> 💡 **What changed**
> 
> Saanvi stopped treating the pipeline as the smallest unit of work. A Task can run by itself as a TaskRun with the same image, params and workspace, so one failing step can be tested in isolation in seconds instead of rebuilding everything around it.

The 3,800 leftover objects were the second fix. Every TaskRun keeps its completed pod until the TaskRun is deleted, and those objects count against the project quota. Saanvi asked the cluster admin to turn on the operator's pruner in `TektonConfig`:

```yaml
apiVersion: operator.tekton.dev/v1alpha1
kind: TektonConfig
metadata:
  name: config
spec:
  pruner:
    resources:
      - taskrun
      - pipelinerun
    keep: 50
    schedule: "0 2 * * *"
```

*Every night at 2 AM, keep the newest 50 runs per namespace and delete the rest.*

> **Note**
> 
> Deleting a TaskRun also deletes its pod, and with it the logs. If you need logs for audits, ship them to your cluster logging stack or use Tekton Results before pruning.

---

## 7. TaskRun, PipelineRun and Pod Compared

|  | TaskRun | PipelineRun | Pod |
|---|---|---|---|
| Runs what | One Task | A whole Pipeline | Containers |
| Created by | You, tkn or a PipelineRun | You, tkn or a trigger | The Tekton controller |
| Pods created | Exactly one | One per TaskRun | Itself |
| Holds results | Yes, per Task | Yes, pipeline results | No, only files |
| Best for | Testing one Task fast | The real CI flow | Low level debugging |
| Timeout default | 60 minutes | 60 minutes | None by default |

---

## 8. Common Myths

**✅ Pros**

- Reality: a Task can be run directly as a TaskRun with no pipeline at all.
- Reality: all steps of a TaskRun run in one pod, so they share workspaces and the network.
- Reality: finished TaskRuns stay until something deletes them, so pruning matters.
- Reality: a TaskRun records results and conditions, which plain pod logs do not give you.

**❌ Cons**

- Myth: Tasks only run as part of a Pipeline.
- Myth: each step gets its own pod.
- Myth: Tekton cleans up old runs automatically by default.
- Myth: a TaskRun is just a pod with a different name.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Rerunning the whole pipeline to debug one step | Every attempt costs the full pipeline time | Start the single Task with tkn task start |
| Using oc apply with generateName | The command fails because there is no fixed name | Use oc create for generateName |
| Writing large output to a result | Results have a small size limit and the run fails | Store files in a workspace, keep results short |
| Forgetting the timeout | A hung step holds a pod for the full 60 minute default | Set a realistic timeout per TaskRun |
| Never pruning runs | Thousands of objects and pods eat quota | Enable the pruner or delete with --keep |

---

## 10. Interview Questions on This Topic

TaskRun questions usually come right after "explain Tekton" in OpenShift and platform engineering interviews.

| Question | What a strong answer includes |
|---|---|
| What is a TaskRun? | One execution of a Task with params, workspaces and a service account |
| How many pods does a TaskRun create? | One pod; each step is a container in it, run in order |
| How do you debug a failed TaskRun? | Condition reason and message, step logs, pod events, rerun the Task alone |
| What are results used for? | Small values like digests passed to later tasks, written to a file path |
| How do you stop runs piling up? | Operator pruner in TektonConfig, or tkn delete with --keep |

#### A weak answer and a strong one

> A TaskRun is when a task runs in Tekton. It shows if the task passed or failed.

> A TaskRun is one execution of a Task. It binds params, workspaces and a service account, and the controller creates one pod where each step is a container run in order. Its Succeeded condition gives a reason like Failed or TaskRunTimeout, and results carry small values to later tasks. When a unit test step failed in our pipeline, I reran just that Task with tkn task start against the same PVC and cut each debug loop from 14 minutes to under one.

The strong answer explains the mechanism, names real status reasons and closes with a concrete debugging story, which is what interviewers remember.

---

## 11. Try This Today

You can do this free on the Developer Sandbox for Red Hat OpenShift, which comes with OpenShift Pipelines available, in about 25 minutes.

- **Get a cluster:** sign up for the Developer Sandbox, log in with `oc login` using the token from the web console, and install the `tkn` CLI.
- **Create a Task:** write a Task with one param `name` and two steps: one that echoes a greeting, one that writes the length of the name into a result.
- **Run it twice:** once with `oc create -f` on a TaskRun YAML and once with `tkn task start --showlog`.
- **Break it:** add `exit 1` to the first step, run again, and read the reason and message with `oc get taskrun -o jsonpath`.
- **Clean up:** run `tkn taskrun delete --keep 1 -f` and confirm the pods disappeared with `oc get pods`.

---

## 12. Key Takeaways

- A TaskRun is one execution of a Task with real params, workspaces and a service account.
- Each TaskRun creates exactly one pod, and every step is a container in it that runs in order.
- The Succeeded condition and its reason tell you whether to read logs, raise a timeout or check pod events.
- Running a single Task with `tkn task start --showlog` is the fastest way to debug one failing step.
- Results carry small values to later tasks; old runs need pruning so they do not eat quota.
- Next up is **Triggers**, which shows how a Git push or any HTTP event can start these runs automatically.
