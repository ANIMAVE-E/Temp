# Task

*OpenShift › CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-task

Kartik was a DevOps engineer at an edtech company in Hyderabad. The quiz API, used by about 2 lakh students before every exam season, was built by an OpenShift pipeline that someone had written in a hurry two years earlier. Its main Task had a single step: one 340 line bash script that installed packages, ran the linter, ran the tests, built the image and pushed it. That step used a home made toolbox image of 2.3 GB, and every run took about 19 minutes.

The real pain came during the exam week rush. Runs started failing with exit code 137 and a log of 6,000 lines. It took Kartik most of an afternoon to see that the test part was being OOMKilled at a 512 MiB memory limit, and that on fresh nodes 3 minutes went just to pulling the giant image. Nobody could reuse any part of that script either, because it was one block. The fix started with understanding what a Tekton **Task** is meant to be.

![Map of this topic. A black header node labelled Task points to six parts. What it is, steps that run in one pod. The YAML, params, workspaces and steps. How it runs, pod and containers. Running and debugging, tkn, oc logs and results. Kartik's pipeline, 19 minutes to 7. And interview questions, what they really ask.](../images/openshift-task/1796032528409-334866278.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Task Is

> 💡 **In one line**
> 
> A Task is a reusable, namespaced Tekton resource that defines an ordered list of steps, each step a container, which run one after another in a single pod and share parameters, workspaces and results.

In OpenShift Pipelines, the Task is the smallest building block you write. A **Pipeline** arranges several Tasks, and a **TaskRun** is one execution of a Task. The Task itself never runs. It is a definition, like a function signature with a body: inputs (params and workspaces), work (steps) and outputs (results).

Good Tasks do one job well: clone a repo, run unit tests, build an image, deploy. That way the same `node-ci` Task can be used by the quiz API, the payments API and the admin portal, each passing its own values.

> If you cannot describe a Task in one short sentence, it is probably three Tasks.

---

## 2. Anatomy of a Task

This is the Task Kartik wrote to replace the install, lint and test part of the old script. It uses the stable `tekton.dev/v1` API.

```yaml
apiVersion: tekton.dev/v1
kind: Task
metadata:
  name: node-ci
  namespace: quiz-ci
spec:
  description: Install, lint and test a Node.js app, then report line coverage.
  params:
    - name: node-image
      type: string
      default: registry.access.redhat.com/ubi9/nodejs-20:latest
    - name: test-args
      type: array
      default:
        - --ci
        - --coverage
        - --coverageReporters=json-summary
  workspaces:
    - name: source
      description: The cloned application source.
  results:
    - name: coverage
      description: Line coverage percentage from Jest.
  stepTemplate:
    workingDir: $(workspaces.source.path)
    computeResources:
      requests:
        cpu: 500m
        memory: 512Mi
      limits:
        memory: 1Gi
  steps:
    - name: install
      image: $(params.node-image)
      script: |
        #!/usr/bin/env bash
        set -euo pipefail
        npm ci --no-audit --no-fund
    - name: lint
      image: $(params.node-image)
      onError: continue
      command:
        - npx
      args:
        - eslint
        - src
    - name: unit-test
      image: $(params.node-image)
      command:
        - npx
      args:
        - jest
        - $(params.test-args[*])
      computeResources:
        limits:
          memory: 2Gi
    - name: coverage-result
      image: $(params.node-image)
      env:
        - name: RESULT_FILE
          value: $(results.coverage.path)
      script: |
        #!/usr/bin/env bash
        set -euo pipefail
        node -e 'const s = require("./coverage/coverage-summary.json");
          process.stdout.write(String(s.total.lines.pct))' > "$RESULT_FILE"
        echo "Coverage $(cat "$RESULT_FILE")% written to result"
```

*A Task named `node-ci` in the `quiz-ci` namespace with four focused steps.*

- **params:** inputs with a `type` of `string`, `array` or `object` and an optional `default`. `$(params.test-args[*])` expands an array into separate arguments.
- **workspaces:** named places for files. The Task only says it needs `source`; the TaskRun or Pipeline decides which PVC fills it. Steps find it at `$(workspaces.source.path)`, which is `/workspace/source`.
- **results:** small string outputs. A step writes to `$(results.coverage.path)` and later Tasks can read the value.
- **stepTemplate:** fields every step inherits, here the working directory and default CPU and memory. A step can override them, as `unit-test` does with a 2 GiB memory limit.
- **steps:** the containers. Use `script` for shell logic or `command` and `args` for one program. Each step can use a different image.
- **onError: continue:** lets the lint step fail without failing the Task. The default, `stopAndFail`, stops at the first failing step.

> **Note**
> 
> Notice that no step puts `$(params...)` or result paths straight into script text where a user value could break the shell. Values go in through `env` or `args`. Tekton substitutes params as plain text before the script runs, so a param containing quotes or semicolons could change what the script does.

---

## 3. How a Task Runs: One Pod, Many Containers

When a TaskRun starts, the Tekton controller builds one pod for it. Init containers called `prepare` and `place-scripts` set up Tekton's entrypoint binary and write your scripts into the pod. Then each step becomes a container named `step-` plus the step name.

![Two rows showing how a Task runs. First row, left to right: the Task, a reusable definition. The TaskRun, highlighted in yellow, where values are bound. The Pod, where init containers run first. Second row: step-install runs first. step-unit-test, highlighted in yellow, waits its turn. Finally the result, the coverage value, shown in black.](../images/openshift-task/1796032529645-250318330.png)

*All steps live in one pod, but Tekton's entrypoint makes each step wait until the previous one finishes.*

Kubernetes would normally start all containers in a pod together. Tekton wraps each step's command with its own entrypoint, which waits for a file written by the step before it. That is how steps run strictly in order while sharing the same node, the same workspace volume and the same `/tekton` directory. It also means every step image is pulled to the same node, which is why Kartik's 2.3 GB image hurt so much.

Step containers on OpenShift run with an arbitrary non root user ID under a security context constraint. Images built for OpenShift, such as the UBI Node.js image here, already handle this; images that expect to write to `/root` often fail.

---

## 4. Params, Workspaces and Results

These three are how a Task talks to the outside world. Get them right and the Task becomes reusable.

![How data moves through a Task, from top to bottom. Params, strings, arrays and objects, and workspaces, files on a volume, both feed into the steps, highlighted in yellow, which are containers that run in order. The steps produce results, small values of about 4 KB, and workspace files such as build output and reports. Both lead to the next task, shown in black, which reads the result or the files.](../images/openshift-task/1796032530618-179644014.png)

*Values go in through params, files go through workspaces, and small facts come out as results.*

| Variable | What it gives you | Example value |
|---|---|---|
| $(params.node-image) | A string param | registry.access.redhat.com/ubi9/nodejs-20:latest |
| $(params.test-args[*]) | Every item of an array param, as separate args | --ci --coverage --coverageReporters=json-summary |
| $(workspaces.source.path) | Where the workspace is mounted | /workspace/source |
| $(results.coverage.path) | The file a step writes a result to | /tekton/results/coverage |
| $(context.taskRun.name) | The name of the current TaskRun | node-ci-run-7dq4m |
| $(tasks.test.results.coverage) | In a Pipeline, a result of the task named test | 87.4 |

Results are meant for small values such as a commit ID, an image digest or a coverage number. By default Tekton passes them through the container termination message, so all results of a TaskRun together must fit in about 4 KB. Anything bigger, like a test report, belongs in a workspace file.

---

## 5. Running and Debugging a Task

#### Start it with tkn

```bash
oc apply -f node-ci.yaml
tkn task start node-ci -n quiz-ci \
  -w name=source,claimName=quiz-api-source \
  --use-param-defaults \
  --showlog
```

*`-w` binds the workspace to an existing PVC that already holds the cloned code. `--use-param-defaults` accepts every default without prompting.*

On an OpenShift 4.17 cluster with OpenShift Pipelines, the run looks like this (trimmed); your counts and times will differ.

```plaintext
TaskRun started: node-ci-run-7dq4m
Waiting for logs to be available...
[install] added 812 packages in 41s
[unit-test] Tests:       318 passed, 318 total
[unit-test] Time:        74.212 s
[coverage-result] Coverage 87.4% written to result
```

#### Look inside the pod

```bash
oc get pod -n quiz-ci -l tekton.dev/taskRun=node-ci-run-7dq4m -o jsonpath='{.items[0].spec.containers[*].name}'
oc logs -n quiz-ci node-ci-run-7dq4m-pod -c step-unit-test
oc get taskrun -n quiz-ci node-ci-run-7dq4m -o jsonpath='{.status.results[?(@.name=="coverage")].value}'
```

*List the step containers, read one step's logs, then read the result from the TaskRun status.*

```plaintext
step-install step-lint step-unit-test step-coverage-result
...
87.4
```

When a step is OOMKilled, `oc describe pod node-ci-run-7dq4m-pod` shows `Reason: OOMKilled` and `Exit Code: 137` under that exact `step-` container. With one giant step, Kartik could only see that "the script" died. With four steps, the container name says which part failed.

---

## 6. Kartik's Pipeline, Fixed Properly

1. **Split the work:** the 340 line script became a `git-clone` Task, the `node-ci` Task above, and a `buildah` Task for the image.
2. **Use focused images:** the 2.3 GB toolbox image was replaced by the UBI Node.js image, which nodes usually have cached after the first run.
3. **Size each step:** a 1 GiB default in `stepTemplate`, and 2 GiB only for `unit-test`, which ended the exit code 137 failures.
4. **Expose results:** the coverage result lets a later task stop the release if coverage drops below 80%.
5. **Reuse:** two other teams now use `node-ci` by passing their own workspace and test args.

A full run dropped from 19 minutes to about 7, and the next failure Kartik saw was one line long: `step-lint` had reported a warning and the Task carried on, exactly as designed.

> 💡 **What changed**
> 
> The tools were the same: Node.js, Jest, Buildah. What changed was shape. Small steps with their own images and limits, clear params and workspaces, and one small result made the work faster, easier to debug and reusable.

---

## 7. Common Myths

**✅ Pros**

- Reality: steps in one Task run in order inside one pod, so they share the node and workspace.
- Reality: each step can use its own image, so you never need one image with every tool.
- Reality: results are for small values; files go in workspaces.
- Reality: a Task is a definition; only a TaskRun actually creates a pod.

**❌ Cons**

- Myth: each step runs in its own pod, possibly on a different node.
- Myth: a Task must use a single image for all its steps.
- Myth: you can pass a whole test report between tasks as a result.
- Myth: applying a Task YAML starts running it.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One giant script step | Failures are hard to locate and nothing is reusable | One step per job, one Task per purpose |
| Huge all in one image | Minutes lost pulling it on every new node | Small, focused images per step |
| Params pasted inside scripts | Quotes or semicolons in a value can change the script | Pass params through env or args |
| Large data as results | The TaskRun fails once results pass about 4 KB | Write files to a workspace |
| No memory limits per step | Test steps get OOMKilled with exit code 137 | Set computeResources on heavy steps |
| Images that need root | Steps fail under OpenShift's random UID | Use UBI or OpenShift ready images |

---

## 9. Interview Questions on This Topic

Task questions come up in almost every OpenShift Pipelines or Tekton interview, often with a YAML snippet on screen.

| Question | What a strong answer includes |
|---|---|
| What is a Tekton Task? | Namespaced resource, ordered steps as containers in one pod, params, workspaces, results |
| How do steps share files? | Same pod, shared workspace volume and /tekton directory |
| How do steps run in order inside one pod? | Tekton's injected entrypoint waits for the previous step |
| Result vs workspace? | Results are small strings, about 4 KB total; workspaces hold files |
| A step exits with 137. What now? | OOMKilled, check the step container, raise computeResources on that step |

#### A weak answer and a strong one

> A Task is a set of commands that run in the pipeline. You put the commands in a script.

> A Task is a namespaced Tekton resource with ordered steps. Each step is a container, all steps run in one pod, and Tekton's entrypoint makes them run one after another. Inputs come in as params and workspaces and small outputs go out as results. I split a 340 line single step Task into focused steps with their own images and memory limits, which cut our build from 19 to 7 minutes.

The strong answer covers the pod model, the three interfaces and a concrete improvement, which leads naturally into follow up questions.

---

## 10. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, or any cluster with Tekton Pipelines and the `tkn` CLI. This Task needs no workspace.

```yaml
apiVersion: tekton.dev/v1
kind: Task
metadata:
  name: word-count
spec:
  params:
    - name: text
      type: string
      default: Tasks are the smallest unit of work in Tekton
  results:
    - name: words
      description: Number of words in the text.
  steps:
    - name: count
      image: registry.access.redhat.com/ubi9/ubi-minimal
      env:
        - name: TEXT
          value: $(params.text)
        - name: RESULT_FILE
          value: $(results.words.path)
      script: |
        #!/bin/sh
        set -eu
        printf '%s' "$TEXT" | wc -w | tr -d ' \n' > "$RESULT_FILE"
        echo "Counted $(cat "$RESULT_FILE") words"
```

*Save as `word-count.yaml`. The param and the result path reach the script through environment variables.*

```bash
oc apply -f word-count.yaml
tkn task start word-count --use-param-defaults --showlog
```

```plaintext
TaskRun started: word-count-run-k2v9x
Waiting for logs to be available...
[count] Counted 9 words
```

- **Read the result:** `tkn taskrun describe --last` and find the `words` result.
- **Pass your own value:** `tkn task start word-count -p text="Kartik split one step into four" --showlog`.
- **Look at the pod:** list its containers and spot `prepare`, `place-scripts` and `step-count`.
- **Add a step:** add a second step that prints the result file, and watch it wait for the first.

---

## 11. Key Takeaways

- A Task is a reusable, namespaced definition of ordered steps; a TaskRun is what actually runs it.
- All steps run in one pod, one container each, in order, sharing the workspace and node.
- Params and workspaces go in, results come out; results are small, files go in workspaces.
- Give each step a focused image and its own memory limits, and pass params through env or args.
- Debug with tkn logs, oc logs -c step-name and the TaskRun status results.
- Next up is **ClusterTask**, which explains the old cluster wide version of a Task, why OpenShift Pipelines removed it and what replaces it.
