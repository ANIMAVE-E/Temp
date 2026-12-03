# CI pipelines

*OpenShift › CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-ci-pipelines

Esha was a DevOps engineer at a digital lending company in Pune. Around 30 developers worked on the loan API, a Node.js service on OpenShift that calculates EMIs and approves about 6,000 small loans a day. Tests ran only once a night, in a Jenkins job on a VM that someone had set up three years earlier. During the day, developers merged pull requests after a quick look, trusting that the code worked.

It often did not. The main branch broke about three times a week, and each break blocked the whole team for nearly two hours while someone hunted for the bad commit. Then an EMI rounding bug slipped all the way to staging: a ₹5 lakh loan at 10.5% over 36 months showed an EMI one rupee off, and a partner bank flagged it. The CTO asked Esha for one rule: no code reaches main unless it has been linted, tested and built first. This lesson is how Esha built that on OpenShift.

![Map of this topic. A black header node says CI pipelines and points to six parts. What CI proves: every commit, every PR. The stages: clone, lint, test and build. Writing the pipeline with Tasks and workspaces. Speed, using parallel tasks and caching. PR checks with Pipelines as Code. And interview questions, what they really ask.](../images/openshift-ci-pipelines/1796032295740-351632391.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a CI Pipeline Is

> 💡 **In one line**
> 
> A CI pipeline is an automated set of checks that runs on every pull request and every push, cloning the exact commit, linting it, testing it and building it into an image, so a change is proven good before it is merged.

CI stands for continuous integration. The idea is old and simple: integrate small changes often, and let a machine check each one. On OpenShift, the machine is **Red Hat OpenShift Pipelines**, which is Tekton running inside your cluster. Each task becomes a pod, so there is no separate build server to patch or keep alive.

A good CI pipeline has three properties. It is **fast**, ideally under 10 minutes, so developers wait for it. It is **reliable**, so a red result means a real problem. And it is **visible**, so the result shows up on the pull request where the reviewer is already looking.

---

## 2. The Stages and What Each One Proves

| Stage | Tool in Esha's pipeline | What it proves | Typical time |
|---|---|---|---|
| Clone | git-clone task | We are testing the exact commit in the PR | 10 to 20 seconds |
| Install | npm ci | Dependencies match package-lock.json | 1 minute, 20 seconds with a cache |
| Lint | npm run lint (ESLint) | Style and obvious bugs are caught early | 30 seconds |
| Unit test | npm test (Jest) | Business logic, like EMI maths, is correct | 2 to 3 minutes |
| Build image | buildah task | The app really builds into a runnable image | 2 minutes |
| Summary | finally task | Someone hears about it, pass or fail | Seconds |

Order matters. Cheap, fast checks come first, so a missing semicolon fails in one minute instead of after a two minute image build. Deploying is not on this list. That belongs to the CD pipeline, which takes the image CI produces.

---

## 3. How a Pull Request Starts a Run

Esha used **Pipelines as Code**, which ships with OpenShift Pipelines. The PipelineRun definition lives in the app repository under `.tekton/`, and the Git host sends events to the Pipelines as Code controller. The previous topic, Git integration, covered connecting the repository.

![Flow in two rows. First row: a developer opens a PR against main, then the Git host sends an event to the PaC controller, then Pipelines as Code, highlighted in yellow, reads the .tekton folder. Second row: a PipelineRun, highlighted in yellow, where tasks run as pods, then a black node: a check on the PR, green or red.](../images/openshift-ci-pipelines/1796032296489-590439671.png)

*The pipeline definition travels with the code, and the result travels back to the pull request.*

Because the pipeline is a file in the repo, a change to the pipeline itself is reviewed in a pull request like any other code.

---

## 4. Writing the CI Pipeline

Esha wrote one small reusable Task for npm, then a Pipeline that uses it three times. The Task takes its arguments as an array, so no shell script is needed:

```yaml
apiVersion: tekton.dev/v1
kind: Task
metadata:
  name: npm
  namespace: lending-ci
spec:
  params:
    - name: args
      type: array
  workspaces:
    - name: source
    - name: cache
  steps:
    - name: npm
      image: registry.access.redhat.com/ubi9/nodejs-22:1
      workingDir: $(workspaces.source.path)
      env:
        - name: npm_config_cache
          value: $(workspaces.cache.path)
      command:
        - npm
      args:
        - $(params.args[*])
```

*npm_config_cache points npm's download cache at a workspace, which matters later for speed. The UBI Node.js image runs fine under OpenShift's random user ID.*

Now the pipeline. The `git-clone` and `buildah` tasks come from the `openshift-pipelines` namespace through the cluster resolver. The old ClusterTask kind has been removed in current versions, so do not copy older blog posts that use it.

```yaml
apiVersion: tekton.dev/v1
kind: Pipeline
metadata:
  name: node-ci
  namespace: lending-ci
spec:
  params:
    - name: repo-url
      type: string
    - name: revision
      type: string
    - name: image
      type: string
  workspaces:
    - name: source
    - name: npm-cache
    - name: git-auth
      optional: true
  tasks:
    - name: clone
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
          value: $(params.repo-url)
        - name: REVISION
          value: $(params.revision)
      workspaces:
        - name: output
          workspace: source
        - name: basic-auth
          workspace: git-auth
    - name: install
      runAfter:
        - clone
      taskRef:
        name: npm
      params:
        - name: args
          value:
            - ci
            - --no-audit
            - --prefer-offline
      workspaces:
        - name: source
          workspace: source
        - name: cache
          workspace: npm-cache
    - name: lint
      runAfter:
        - install
      taskRef:
        name: npm
      params:
        - name: args
          value:
            - run
            - lint
      workspaces:
        - name: source
          workspace: source
        - name: cache
          workspace: npm-cache
    - name: unit-test
      runAfter:
        - install
      taskRef:
        name: npm
      params:
        - name: args
          value:
            - test
      workspaces:
        - name: source
          workspace: source
        - name: cache
          workspace: npm-cache
    - name: build-image
      runAfter:
        - lint
        - unit-test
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
          value: $(params.image):$(tasks.clone.results.COMMIT)
        - name: DOCKERFILE
          value: ./Containerfile
      workspaces:
        - name: source
          workspace: source
  finally:
    - name: summary
      params:
        - name: status
          value: $(tasks.status)
      taskSpec:
        params:
          - name: status
            type: string
        steps:
          - name: print
            image: registry.access.redhat.com/ubi9/ubi-minimal:latest
            env:
              - name: STATUS
                value: $(params.status)
            script: |
              #!/usr/bin/env bash
              echo "CI finished with status: ${STATUS}"
```

*The image tag comes from the COMMIT result of the clone task, so every image can be traced to one commit.*

Parameter names for the shipped tasks can change between OpenShift Pipelines versions. Check yours before writing a pipeline:

```bash
tkn task list -n openshift-pipelines
tkn task describe git-clone -n openshift-pipelines
```

#### The Containerfile the build uses

```dockerfile
FROM registry.access.redhat.com/ubi9/nodejs-22:1 AS build
WORKDIR /opt/app-root/src
COPY --chown=1001:0 package.json package-lock.json ./
RUN npm ci --omit=dev --no-audit
COPY --chown=1001:0 . .

FROM registry.access.redhat.com/ubi9/nodejs-22-minimal:1
WORKDIR /opt/app-root/src
COPY --from=build /opt/app-root/src ./
EXPOSE 8080
CMD ["node", "server.js"]
```

*A multi stage build keeps dev dependencies out of the final image. Add node_modules to .dockerignore so the copy from the workspace stays clean.*

---

## 5. Parallel Tasks and Caching

Tekton runs tasks in parallel unless `runAfter` or a result reference says otherwise. Lint and unit tests both wait for install, but not for each other, so they run side by side.

![Task graph of the pipeline from top to bottom. clone uses the git-clone task. install runs npm ci once. Then two yellow tasks run in parallel: lint with npm run lint, and unit-test with npm test. Both lead to build-image, which uses buildah and tags the image with the commit SHA. Finally a black node: the finally summary task, which runs even on failure.](../images/openshift-ci-pipelines/1796032297314-747396880.png)

*install runs once so the two parallel tasks never fight over node_modules.*

- **Install once:** if lint and test each ran `npm ci` in the same workspace at the same time, they would delete each other's node_modules. Esha learned this from a flaky first week.
- **Shared source workspace:** the per run PVC from `volumeClaimTemplate` carries the code between tasks. Tekton's affinity assistant keeps the run's pods on one node, so a ReadWriteOnce volume works.
- **Persistent npm cache:** the `npm-cache` PVC survives between runs, so `npm ci --prefer-offline` reads most packages from disk. Use a ReadWriteMany storage class, such as CephFS from OpenShift Data Foundation, because runs on different nodes mount it at the same time.
- **finally tasks:** always run, even when a task fails. `$(tasks.status)` tells them whether the run Succeeded, Failed or Completed.

---

## 6. The Pull Request Trigger and Reading Results

This file is `.tekton/pull-request.yaml` in the loan API repository:

```yaml
apiVersion: tekton.dev/v1
kind: PipelineRun
metadata:
  name: loan-api-pr
  annotations:
    pipelinesascode.tekton.dev/on-event: "[pull_request]"
    pipelinesascode.tekton.dev/on-target-branch: "[main]"
    pipelinesascode.tekton.dev/max-keep-runs: "5"
spec:
  pipelineRef:
    name: node-ci
  params:
    - name: repo-url
      value: "{{ repo_url }}"
    - name: revision
      value: "{{ revision }}"
    - name: image
      value: image-registry.openshift-image-registry.svc:5000/lending-ci/loan-api
  workspaces:
    - name: source
      volumeClaimTemplate:
        spec:
          accessModes:
            - ReadWriteOnce
          resources:
            requests:
              storage: 1Gi
    - name: npm-cache
      persistentVolumeClaim:
        claimName: npm-cache
    - name: git-auth
      secret:
        secretName: "{{ git_auth_secret }}"
```

*Pipelines as Code fills the double brace values from the event. git_auth_secret is a short lived secret it creates so the clone works on a private repo.*

When a developer opens a pull request, a check appears on it within seconds. Developers can comment `/retest` on the PR to run it again. From the terminal, Esha watched runs with `tkn`:

```bash
tkn pipelinerun list -n lending-ci --limit 3
tkn pipelinerun logs -n lending-ci --last
```

```plaintext
NAME                STARTED          DURATION   STATUS
loan-api-pr-x7k2m   4 minutes ago    4m02s      Failed
loan-api-pr-q9d4t   38 minutes ago   6m48s      Succeeded
loan-api-pr-b2n8w   2 hours ago      7m11s      Succeeded

[unit-test : npm] FAIL src/emi.test.js
[unit-test : npm]   ● emi › monthly EMI for 5 lakh at 10.5% over 36 months
[unit-test : npm]     Expected: 16251
[unit-test : npm]     Received: 16252
[summary : print] CI finished with status: Failed
```

*Sample output from the lending-ci namespace, trimmed to the important lines. Names and times will differ.*

The failure is clear in one screen: which task, which step, which test and why. The build task never ran, because it waits for the tests. The finally task still ran and reported the failure.

> **Note**
> 
> Make the check required. In the GitHub or GitLab branch protection settings for main, mark the Pipelines as Code check as a required status check. Without that, a red check is only advice.

---

## 7. Esha's Pipeline in Production

Esha rolled the pipeline out in steps rather than in one big switch:

1. **Pilot:** the loan API ran the new pipeline alongside the nightly Jenkins job for one week.
2. **Fix flakiness:** the install task was split out after the parallel npm ci clash.
3. **Add the cache:** the npm cache PVC cut install time from about 70 seconds to 20.
4. **Make it required:** branch protection now blocks merging until the check is green.
5. **Retire Jenkins:** the nightly job and its VM were switched off, saving about ₹12,000 a month.
6. **Share it:** four other Node services adopted `node-ci` by adding their own `.tekton` file.

A month later, the numbers told the story. Pipelines took about 7 minutes. The main branch had not broken once. The EMI bug's regression test caught a second rounding change in review, two days before a release. The developer who wrote it fixed it in ten minutes, without anyone else even noticing.

> 💡 **What changed**
> 
> The checks did not get smarter. They moved earlier, to the pull request, and became impossible to skip. A problem found before merge costs one developer ten minutes; found after merge, it cost thirty developers two hours.

---

## 8. Common Myths

**✅ Pros**

- Reality: Tekton tasks run as pods in the cluster, so CI scales with your worker nodes.
- Reality: a pipeline that takes 7 minutes gets used; one that takes 40 gets bypassed.
- Reality: CI builds and tests; deploying is the CD pipeline's job.
- Reality: pipeline files in .tekton are reviewed and versioned like code.

**❌ Cons**

- Myth: CI on OpenShift still needs a separate Jenkins server.
- Myth: more stages always make CI better, however slow it gets.
- Myth: a CI pipeline should also deploy straight to production.
- Myth: pipelines are clicked together in a UI and live outside Git.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running npm ci in parallel tasks | Tasks overwrite each other's node_modules and fail randomly | Install once, then run lint and tests in parallel |
| Tagging images as latest | Nobody can tell which commit an image came from | Tag with the commit SHA from the clone result |
| Copying ClusterTask examples | The kind no longer exists in current OpenShift Pipelines | Use the cluster resolver and the openshift-pipelines namespace |
| Leaving the check optional | People merge on red when they are in a hurry | Make it a required status check on main |
| Building the image before tests | Slow failures for simple mistakes | Run cheap checks first, build last |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What should a CI pipeline do? | Clone the exact commit, lint, test, build an image, and report on the PR |
| How does Tekton run tasks in parallel? | Tasks without runAfter or result dependencies run at the same time |
| How do tasks share code? | A workspace backed by a PVC, often from volumeClaimTemplate |
| How do you speed up CI? | Parallel tasks, dependency caches, cheap checks first |
| What is a finally task for? | Reporting or cleanup that must run even if the pipeline fails |

#### A weak answer and a strong one

> CI means we use Jenkins to build our code and run some tests when we push.

> CI runs on every pull request. On OpenShift we use Pipelines as Code, so the PipelineRun lives in the repo. It clones the commit, installs dependencies once, runs lint and unit tests in parallel, then builds an image tagged with the commit SHA using buildah. The check is required on main. That pipeline cut our broken main builds from three a week to zero and caught an EMI rounding regression in review.

The strong answer names the stages, explains a design choice and ends with a measured result, which gives the interviewer good follow up questions to ask.

---

## 11. Try This Today

You can build a working CI pipeline for free in about 45 minutes.

- **Get a cluster:** sign up for the free Developer Sandbox for Red Hat OpenShift, which has OpenShift Pipelines available.
- **Create the Task and Pipeline:** apply the `npm` Task and `node-ci` Pipeline from this lesson in your sandbox project, changing the namespace.
- **Start a run:** fork any small public Node.js repo that has lint and test scripts and a Containerfile, then start the pipeline as shown below.
- **Break it on purpose:** push a failing test, rerun, and find the failure with `tkn pipelinerun logs --last`.

```bash
PROJECT="$(oc project -q)"
cat > pvc.yaml <<'EOF'
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi
EOF
tkn pipeline start node-ci \
  -p repo-url=https://github.com/your-user/your-repo.git \
  -p revision=main \
  -p image="image-registry.openshift-image-registry.svc:5000/${PROJECT}/demo" \
  -w name=source,volumeClaimTemplateFile=pvc.yaml \
  -w name=npm-cache,emptyDir="" \
  --showlog
```

*git-auth is optional, so a public repo needs no secret. An emptyDir cache works, it just starts empty each time.*

---

## 12. Key Takeaways

- A CI pipeline proves each change is good before merge: clone, lint, test and build.
- OpenShift Pipelines runs every task as a pod, so there is no build server to maintain.
- Tasks run in parallel unless runAfter or results order them; install shared dependencies once.
- Tag images with the commit SHA, and make the PR check a required status check.
- finally tasks always run, so use them for reporting and cleanup.
- Next up is **CD pipelines**, which takes the image this pipeline builds and promotes it safely through dev, stage and production.
