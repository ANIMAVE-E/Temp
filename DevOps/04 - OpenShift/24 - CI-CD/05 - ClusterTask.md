# ClusterTask

*OpenShift › CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-clustertask

Charvi was the only DevOps engineer at a logistics company in Gurugram that ran its delivery apps on OpenShift. The team had 23 Tekton pipelines spread across 9 namespaces, and almost every one of them used the same building blocks: `git-clone`, `buildah` and `openshift-client`, all referenced as `kind: ClusterTask`. They had worked untouched for two years.

The OpenShift Pipelines operator was subscribed to the `latest` channel with automatic approval. One Friday night it moved to version 1.17. By Saturday morning 140 PipelineRuns had failed within seconds of starting, a hotfix for the rider app was stuck, and the delivery head in Bengaluru was asking why a release that took 12 minutes on Thursday could not even start. The pipelines had not changed. The thing they pointed at no longer existed.

![Map of this topic. A black header node labelled ClusterTask points to six parts. What it was, a Task for every namespace. Why it was removed, the v1 API and resolvers. The replacement, the cluster resolver. Migrating step by step, find, convert and test. Charvi's upgrade, 140 failed runs. And interview questions, what they really ask.](../images/openshift-clustertask/1796032350477-844674075.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a ClusterTask Was

> 💡 **In one line**
> 
> A ClusterTask was a cluster scoped Tekton Task, defined once for the whole cluster so any pipeline in any namespace could use it, and it has now been replaced by namespaced Tasks fetched through the cluster resolver.

A normal **Task** lives in one namespace. A pipeline in `dispatch-ci` cannot use a Task that lives in `payments-ci` by name. ClusterTask solved this: it had no namespace, so every team could write `taskRef: {name: buildah, kind: ClusterTask}` and get the same shared task.

For years OpenShift Pipelines installed a set of ready made ClusterTasks such as `git-clone`, `buildah`, `s2i-java`, `maven` and `openshift-client`. That is why so many older OpenShift pipelines, blog posts and courses still use them. ClusterTask was deprecated for several releases and removed in **OpenShift Pipelines 1.17**. On a current cluster you will only meet it in old YAML that needs migrating.

> Knowing ClusterTask today is mostly about recognising it in old pipelines and moving them off it safely.

---

## 2. What a ClusterTask Looked Like

The spec was exactly the same as a Task. Only the kind changed and the namespace disappeared. Here is a shared image scan that a platform team might have published for every team.

```yaml
apiVersion: tekton.dev/v1beta1
kind: ClusterTask
metadata:
  name: trivy-scan
spec:
  params:
    - name: IMAGE
      type: string
  steps:
    - name: scan
      image: docker.io/aquasec/trivy:0.57.1
      script: |
        #!/bin/sh
        trivy image --exit-code 1 --severity HIGH,CRITICAL "$(params.IMAGE)"
```

*An old style ClusterTask. It only ever existed in the `tekton.dev/v1beta1` API and was never promoted to `v1`.*

On a cluster still running OpenShift Pipelines 1.16 or older, you could list them like any other resource. The output looks like this; names and ages will differ.

```bash
oc get clustertasks
```

```plaintext
NAME              AGE
buildah           721d
git-clone         721d
maven             721d
openshift-client  721d
s2i-java          721d
trivy-scan        402d
```

On 1.17 and later the same command fails, because the resource type itself is gone.

```plaintext
error: the server doesn't have a resource type "clustertasks"
```

---

## 3. Why It Was Removed

- **Not part of the stable API:** Tekton's `v1` API, the one you should write today, never included ClusterTask. Keeping a v1beta1 only kind alive forever was not practical.
- **Resolvers do the job better:** Tekton added remote resolution. A pipeline can fetch a Task from another namespace, a Git repo, an OCI bundle or Artifact Hub at run time, so a special cluster scoped kind is no longer needed.
- **Versioning:** A ClusterTask had one global copy. Upgrading `buildah` for one team upgraded it for everyone. Namespaced Tasks and Git or bundle references can be pinned per pipeline.
- **Ownership and access:** Creating a ClusterTask needed cluster level permissions, so platform teams became a bottleneck. A shared namespace with normal RBAC is easier to own.

Red Hat now ships the default tasks as ordinary namespaced Tasks in the `openshift-pipelines` namespace, and pipelines reach them through the **cluster resolver**.

---

## 4. The Replacement: The Cluster Resolver

Here is the same pipeline before and after. The old version used `kind: ClusterTask`.

```yaml
apiVersion: tekton.dev/v1beta1
kind: Pipeline
metadata:
  name: build-and-deploy
  namespace: dispatch-ci
spec:
  params:
    - name: image
      type: string
  workspaces:
    - name: shared
  tasks:
    - name: build-image
      taskRef:
        name: buildah
        kind: ClusterTask
      params:
        - name: IMAGE
          value: $(params.image)
      workspaces:
        - name: source
          workspace: shared
```

*Before: a v1beta1 Pipeline that depends on the buildah ClusterTask.*

```yaml
apiVersion: tekton.dev/v1
kind: Pipeline
metadata:
  name: build-and-deploy
  namespace: dispatch-ci
spec:
  params:
    - name: image
      type: string
  workspaces:
    - name: shared
  tasks:
    - name: build-image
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
          workspace: shared
```

*After: a v1 Pipeline that fetches the buildah Task from the `openshift-pipelines` namespace through the cluster resolver.*

- **resolver: cluster:** tells Tekton to fetch the Task from another namespace on the same cluster.
- **kind:** `task` or `pipeline`, the type of object to fetch.
- **name:** the Task's name in that namespace.
- **namespace:** where it lives. `openshift-pipelines` for Red Hat's defaults, or your own shared namespace.

![Two rows showing how the cluster resolver works. First row, left to right: a PipelineRun whose taskRef says resolver cluster. The cluster resolver, highlighted in yellow, checks the namespace is allowed. The openshift-pipelines namespace holds the buildah Task. Second row: the Task spec is copied into the TaskRun, highlighted in yellow. The pod then runs in your own namespace, shown in black.](../images/openshift-clustertask/1796032351154-982251490.png)

*The Task is read from the shared namespace, but the pod always runs in the pipeline's own namespace.*

The resolver reads the Task with its own service account, so teams do not need read access to the shared namespace. Admins control which namespaces it may read from through the resolver's configuration, which upstream Tekton keeps in the `cluster-resolver-config` ConfigMap with keys such as `default-namespace`, `allowed-namespaces` and `blocked-namespaces`.

> **Note**
> 
> Before you switch, run `tkn task describe buildah -n openshift-pipelines` and compare its params, workspaces and results with what your pipeline passes. The namespaced versions follow newer catalog releases, so some tasks have different params from the old ClusterTask.

---

## 5. Ways to Share a Task, Compared

| Option | Where the Task lives | Status in late 2026 | Good for |
|---|---|---|---|
| ClusterTask | Cluster scoped, no namespace | Removed in OpenShift Pipelines 1.17 | Nothing new; migrate away |
| Namespaced Task by name | Same namespace as the pipeline | Fully supported | Tasks only one team uses |
| Cluster resolver | Any allowed namespace on the cluster | Fully supported, Red Hat's default path | Shared org wide tasks |
| Git resolver | A file in a Git repo at a commit or tag | Fully supported | Version pinned tasks reviewed in pull requests |
| Bundles resolver | An OCI image in a registry | Fully supported | Signed, versioned tasks across clusters |

---

## 6. Migrating Step by Step

![Migration decision from top to bottom. A black header says a pipeline uses kind ClusterTask. A yellow decision asks whether it is a Red Hat default task. If yes, point the resolver at the openshift-pipelines namespace. If no, it is your own, so convert it to a v1 Task in a shared namespace. Both paths end in a black node: test on staging, check params, then upgrade.](../images/openshift-clustertask/1796032351833-721681309.png)

*Every ClusterTask reference goes down one of two paths, and both end with a test before the upgrade.*

First, find every pipeline that still references a ClusterTask. This script lists each one with the ClusterTask names it uses.

```bash
#!/usr/bin/env bash
set -euo pipefail

oc get pipelines -A -o json \
  | jq -r '.items[]
      | [.. | objects | select(.kind? == "ClusterTask") | .name] as $refs
      | select($refs | length > 0)
      | "\(.metadata.namespace)/\(.metadata.name)  \($refs | unique | join(","))"'
```

*Save as `find-clustertasks.sh`. It needs `oc` and `jq` and read access to pipelines in all namespaces.*

On Charvi's staging cluster, still on 1.16, the output looked like this (trimmed).

```plaintext
dispatch-ci/build-and-deploy  buildah,git-clone,openshift-client
dispatch-ci/nightly-scan  git-clone,trivy-scan
rider-app-ci/build-and-deploy  buildah,git-clone,openshift-client
warehouse-ci/release  git-clone,maven,s2i-java
```

1. **Inventory:** run the script and also search your Git repos with `grep -rn "kind: ClusterTask" .`, because GitOps will put old YAML back.
2. **Red Hat defaults:** replace each reference with the cluster resolver pointing at `openshift-pipelines`, and fix any param differences.
3. **Your own ClusterTasks:** change `kind: ClusterTask` to `kind: Task`, move to `apiVersion: tekton.dev/v1`, add a namespace such as `ci-shared-tasks`, and rename step `resources` to `computeResources` if you used it.
4. **Move pipelines to v1:** while you are editing, switch Pipelines and TriggerTemplates to `tekton.dev/v1`.
5. **Test:** run every migrated pipeline on staging, then upgrade the operator.

---

## 7. Charvi's Upgrade, Done Properly

Charvi fixed production in about two hours by migrating the 4 pipelines that release apps first, then the rest on Monday. The bigger fix was making sure an operator upgrade could never surprise the team again.

```yaml
apiVersion: operators.coreos.com/v1alpha1
kind: Subscription
metadata:
  name: openshift-pipelines-operator-rh
  namespace: openshift-operators
spec:
  channel: pipelines-1.17
  name: openshift-pipelines-operator-rh
  source: redhat-operators
  sourceNamespace: openshift-marketplace
  installPlanApproval: Manual
```

*Pin the operator to a versioned channel and approve upgrades by hand, instead of following `latest` automatically.*

- **channel: pipelines-1.17:** stays on one minor version. Moving to the next one is a deliberate change in Git.
- **installPlanApproval: Manual:** the upgrade waits until someone approves the InstallPlan, after reading the release notes.
- **A staging cluster first:** every operator upgrade now runs on staging for a week with all 23 pipelines triggered at least once.

> 💡 **What changed**
> 
> The pipelines were never wrong when they were written. What was missing was a habit: read the deprecation notices, keep pipelines on the stable API, and control when operators upgrade. The next minor upgrade went through on a Tuesday with zero failed runs.

---

## 8. Common Myths

**✅ Pros**

- Reality: ClusterTask is removed from current OpenShift Pipelines, so new YAML should never use it.
- Reality: the cluster resolver lets every namespace use one shared Task without cluster scoped objects.
- Reality: the Task definition is fetched from the shared namespace, but pods always run in your namespace.
- Reality: a namespaced default Task can have different params, so check before you swap.

**❌ Cons**

- Myth: ClusterTask is just an older style that still works if you prefer it.
- Myth: without ClusterTask every team has to copy the same Task into its own namespace.
- Myth: using a Task from openshift-pipelines means the pod runs in openshift-pipelines.
- Myth: changing kind to Task and adding a resolver is always a drop in swap.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying ClusterTask YAML from old tutorials | Runs fail on any current cluster | Use the cluster resolver or a namespaced Task |
| Operator on latest with automatic approval | A minor upgrade removes features overnight | Pin a pipelines-1.x channel with Manual approval |
| Fixing the cluster but not Git | GitOps syncs the old ClusterTask YAML back | Migrate the YAML in the repo first |
| Assuming params are identical | Runs fail with missing or unknown params | Compare with tkn task describe before switching |
| Leaving shared tasks in v1beta1 | The next API cleanup breaks them again | Write shared Tasks as tekton.dev/v1 |

---

## 10. Interview Questions on This Topic

ClusterTask comes up in OpenShift interviews mostly as a test of whether your knowledge is current.

| Question | What a strong answer includes |
|---|---|
| What is a ClusterTask? | A cluster scoped Task, v1beta1 only, removed in OpenShift Pipelines 1.17 |
| How do you share a Task across namespaces now? | Cluster resolver with kind, name and namespace params |
| Where do Red Hat's default tasks live now? | As namespaced Tasks in the openshift-pipelines namespace |
| How would you migrate 50 pipelines off ClusterTask? | Inventory script, resolver swap, param check, staging test, Git first |
| How do you avoid surprise operator upgrades? | Versioned channel and Manual InstallPlan approval |

#### A weak answer and a strong one

> ClusterTask is like a Task but for the whole cluster. You use it when many namespaces need the same task.

> A ClusterTask was a cluster scoped Task in the v1beta1 API. OpenShift Pipelines removed it in 1.17, and the default tasks now live in the openshift-pipelines namespace, reached through the cluster resolver. I migrated 23 pipelines by listing ClusterTask references with oc and jq, swapping in the resolver, checking params with tkn task describe and testing on staging before upgrading.

The strong answer shows the candidate knows the current state, the replacement and a safe migration path, which is what the interviewer is really checking.

---

## 11. Try This Today

Practise the replacement pattern on any free cluster where you can create two namespaces, such as a local kind or minikube cluster with Tekton Pipelines installed from tekton.dev. Create namespaces `shared-tasks` and `team-a`, then apply this file.

```yaml
apiVersion: tekton.dev/v1
kind: Task
metadata:
  name: say-hello
  namespace: shared-tasks
spec:
  params:
    - name: who
      type: string
  steps:
    - name: hello
      image: registry.access.redhat.com/ubi9/ubi-minimal
      script: |
        #!/bin/sh
        echo "Hello $(params.who), this Task came from shared-tasks"
---
apiVersion: tekton.dev/v1
kind: PipelineRun
metadata:
  generateName: resolver-demo-
  namespace: team-a
spec:
  pipelineSpec:
    tasks:
      - name: greet
        taskRef:
          resolver: cluster
          params:
            - name: kind
              value: task
            - name: name
              value: say-hello
            - name: namespace
              value: shared-tasks
        params:
          - name: who
            value: Charvi
```

*A shared Task in one namespace and a PipelineRun in another that fetches it through the cluster resolver. Create the Task with `kubectl apply` and the run with `kubectl create`.*

- **Run it:** follow the logs with `tkn pipelinerun logs -f --last -n team-a` and confirm the greeting prints.
- **Check where it ran:** `kubectl get pods -n team-a` shows the pod in team-a, not in shared-tasks.
- **Break it:** change the namespace param to one that does not exist and read the resolution error.
- **Find old references:** run the inventory script against any cluster or repo you have access to.

---

## 12. Key Takeaways

- A ClusterTask was a cluster scoped Task that only existed in the v1beta1 API.
- OpenShift Pipelines removed ClusterTask in 1.17; default tasks now live in the openshift-pipelines namespace.
- Use the cluster resolver with kind, name and namespace params to share Tasks across namespaces.
- Migrate in Git first, check params of the new Task versions and test on staging.
- Pin the operator to a pipelines-1.x channel with Manual approval so upgrades never surprise you.
- Next up is **PipelineRun**, which shows how a Pipeline is actually executed with real params, workspaces, timeouts and clean up.
