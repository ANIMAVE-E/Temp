# CI/CD pipeline

*OpenShift › Production Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-ci-cd-pipeline

Rehan joined a logistics company in Gurugram as its first platform engineer. The company ran 22 microservices on OpenShift, but builds still happened on a single Jenkins virtual machine that someone had set up four years earlier. A normal build took 38 minutes, and on busy days 14 builds sat in the queue. When that VM ran out of disk one Monday, nobody could ship anything for half a day.

The worse problem showed up in December. A developer built a hotfix image on a laptop, pushed it straight to the production registry and rolled it out by hand. The image had a debug flag turned on and logged full customer phone numbers for six hours. Nobody could even say which commit was inside it. The CTO asked Rehan for one thing: no image reaches production unless a pipeline built it, tested it, scanned it and recorded where it came from.

![Map of this topic. A black header node, CI/CD pipeline, points to a dashed box with six parts. Pipeline stages: clone to deploy. Pipelines as Code: runs on every push. OpenShift Pipelines: Tekton on the cluster. Scan and sign: trust every image. Pipeline YAML: tasks and workspaces. Interview questions: what they really ask.](../images/openshift-ci-cd-pipeline/1796022684012-213403667.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Production CI/CD Pipeline Is

> 💡 **In one line**
> 
> A production CI/CD pipeline on OpenShift is an automated, versioned set of steps that turns every Git change into a tested, scanned and signed container image, deploys it to lower environments, and hands a pinned image digest to the production release process.

**CI**, continuous integration, means every change is built and tested automatically. **CD** can mean continuous delivery, where every passing change is ready to release, or continuous deployment, where it goes live without a human. Most regulated Indian companies, banks, insurers and logistics firms with large customers, choose delivery: automatic up to staging, one reviewed step into production.

On OpenShift the natural engine is **Red Hat OpenShift Pipelines**, the supported build of Tekton. Pipelines run as pods on the cluster itself, so there is no separate build server to patch, no disk to run out on a single VM, and capacity grows with your worker nodes.

---

## 2. The Stages of a Good Pipeline

Every stage either catches a problem early or adds proof about the image. Here is the flow Rehan built for each service.

![Pipeline flow in three rows. First row: Git push to the main branch, then Pipelines as Code starts a PipelineRun, then clone and test with git-clone and mvn test. Second row: build and push with buildah to Quay, then scan with roxctl image check, then sign with Tekton Chains. Third row: deploy to dev using the image digest, then the black final node, a pull request to the GitOps repo for prod.](../images/openshift-ci-cd-pipeline/1796022684857-589501635.png)

*Each stage either catches a problem or adds proof about the image.*

| Stage | Tool on OpenShift | What it proves | Typical time |
|---|---|---|---|
| Clone | git-clone task | Exactly which commit is being built | Under 30 seconds |
| Test | Maven, npm or pytest in a step | The code works as the team expects | 2 to 5 minutes |
| Build and push | buildah task, or s2i tasks | The image builds without root, and its digest | 2 to 4 minutes |
| Scan | Red Hat Advanced Cluster Security, roxctl | No blocked CVEs or policy violations | Under 1 minute |
| Sign | Tekton Chains with cosign | The image came from this pipeline | Seconds |
| Deploy dev | oc or a GitOps commit | The image starts and passes health checks | 1 to 2 minutes |

---

## 3. OpenShift Pipelines in Practice

Install the Red Hat OpenShift Pipelines operator from OperatorHub. It installs Tekton Pipelines, Triggers, Chains, Pipelines as Code, and a set of ready made tasks such as `git-clone`, `buildah` and `openshift-client` in the `openshift-pipelines` namespace. In current versions you reference those tasks with the **cluster resolver**; the old ClusterTask kind has been removed.

- **Task:** a list of steps, each step a container. A Task runs as one pod.
- **Pipeline:** an ordered graph of tasks, using runAfter or results to set the order.
- **Workspace:** shared storage, usually a PVC, that passes the source code between tasks.
- **PipelineRun:** one execution of a pipeline with real parameters. This is what you watch and debug.

The operator also creates a `pipeline` service account in every namespace. Its permissions decide what the pipeline can push and deploy, so treat it like a deploy key.

---

## 4. Writing the Pipeline

This is a trimmed version of the pipeline that every service in Rehan's team shares. It lives in the `shipping-ci` namespace.

```yaml
apiVersion: tekton.dev/v1
kind: Pipeline
metadata:
  name: java-service-ci
  namespace: shipping-ci
spec:
  params:
    - name: git-url
      type: string
    - name: revision
      type: string
    - name: image
      type: string
  workspaces:
    - name: source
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
          value: $(params.git-url)
        - name: REVISION
          value: $(params.revision)
      workspaces:
        - name: output
          workspace: source
    - name: unit-test
      runAfter:
        - clone
      workspaces:
        - name: source
          workspace: source
      taskSpec:
        workspaces:
          - name: source
        steps:
          - name: mvn-test
            image: registry.access.redhat.com/ubi9/openjdk-21:latest
            workingDir: $(workspaces.source.path)
            script: |
              mvn -B -q test
    - name: build
      runAfter:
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
          value: $(params.image):$(params.revision)
      workspaces:
        - name: source
          workspace: source
```

*Three tasks share one workspace. The build task returns IMAGE_DIGEST, which later tasks use instead of a tag.*

The scan and deploy tasks follow the same pattern. The deploy step always uses the digest, never a moving tag like `latest`:

```bash
oc -n shipping-dev set image deployment/orders-api orders-api="quay.io/acme-logistics/orders-api@${IMAGE_DIGEST}"
oc -n shipping-dev rollout status deployment/orders-api --timeout=180s
```

*A digest points to exactly one image, so dev runs what was scanned and signed.*

#### The Containerfile the build uses

```dockerfile
FROM registry.access.redhat.com/ubi9/openjdk-21:1.21 AS build
WORKDIR /home/default/app
COPY --chown=185 pom.xml .
COPY --chown=185 src ./src
RUN mvn -B -q package -DskipTests

FROM registry.access.redhat.com/ubi9/openjdk-21-runtime:1.21
COPY --from=build /home/default/app/target/orders-api.jar /deployments/app.jar
USER 185
EXPOSE 8080
```

*A multi stage build keeps Maven out of the final image. The UBI runtime image runs as a non root user, which OpenShift expects.*

---

## 5. Pipelines as Code: Trigger on Every Push

Instead of clicking Start, Rehan used **Pipelines as Code**. The PipelineRun lives in the app repository under a `.tekton` folder, so the pipeline is reviewed in the same pull request as the code. First register the repository once:

```yaml
apiVersion: pipelinesascode.tekton.dev/v1alpha1
kind: Repository
metadata:
  name: orders-api
  namespace: shipping-ci
spec:
  url: https://github.com/acme-logistics/orders-api
```

*This links the GitHub repo to the namespace where its pipelines run. The GitHub App for Pipelines as Code must be installed on the repo.*

```yaml
apiVersion: tekton.dev/v1
kind: PipelineRun
metadata:
  name: orders-api-on-push
  annotations:
    pipelinesascode.tekton.dev/on-event: "[push]"
    pipelinesascode.tekton.dev/on-target-branch: "[main]"
    pipelinesascode.tekton.dev/max-keep-runs: "5"
spec:
  pipelineRef:
    name: java-service-ci
  params:
    - name: git-url
      value: "{{ repo_url }}"
    - name: revision
      value: "{{ revision }}"
    - name: image
      value: quay.io/acme-logistics/orders-api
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

*The file is .tekton/push.yaml. The double brace values are filled in by Pipelines as Code from the Git event.*

A push to `main` now starts a run, and the result shows up as a check on the commit in GitHub. Watch it from the terminal with the `tkn` CLI:

```bash
tkn pipelinerun list -n shipping-ci --limit 3
tkn pipelinerun logs -n shipping-ci --last -f
```

```plaintext
NAME                       STARTED          DURATION   STATUS
orders-api-on-push-k7x2p   2 minutes ago    ---        Running
orders-api-on-push-9qm4t   41 minutes ago   8m52s      Succeeded
orders-api-on-push-c2vz8   3 hours ago      4m10s      Failed
```

*Sample output for the orders service; names and times will differ.*

---

## 6. Scan, Sign and Trust

A pipeline that only builds is not enough for production. Two more stages close the gap that hurt Rehan's company in December.

- **Scan:** Red Hat Advanced Cluster Security provides `roxctl image check`, which fails the task when an image breaks a policy, for example a fixable critical CVE. The pipeline stops, and nothing is deployed.
- **Sign:** Tekton Chains watches finished TaskRuns, signs the built image and stores provenance, a record of the commit, pipeline and inputs. Anyone can verify it later with cosign.
- **Enforce:** an admission policy in the cluster, through Advanced Cluster Security or a similar tool, rejects production images that are unsigned.

```bash
roxctl image check --image="quay.io/acme-logistics/orders-api@${IMAGE_DIGEST}" --output=table
cosign verify --key k8s://openshift-pipelines/signing-secrets "quay.io/acme-logistics/orders-api@${IMAGE_DIGEST}"
```

*roxctl needs ROX_ENDPOINT and ROX_API_TOKEN from a secret. The cosign key reference points to the secret Tekton Chains uses.*

> **Note**
> 
> Chains needs a signing key in the `signing-secrets` secret of the `openshift-pipelines` namespace. Generate it once with `cosign generate-key-pair k8s://openshift-pipelines/signing-secrets` and keep the password in your secrets manager.

---

## 7. Rehan's Pipeline in Production

Here is how the pieces fit across namespaces and repositories. Production is never touched by the pipeline directly.

![Architecture from top to bottom. The app repo, holding code and the .tekton folder, triggers the shipping-ci namespace, which holds PipelineRuns and secrets, highlighted in yellow. It pushes to the Quay registry, a signed image by digest, also yellow. From Quay, two paths: shipping-dev is updated by the pipeline, and the GitOps repo has its prod tag changed by a pull request. The GitOps repo leads to the black final node, shipping-prod, synced by Argo CD.](../images/openshift-ci-cd-pipeline/1796022685545-825775915.png)

*The pipeline owns CI and dev. Production changes go through a reviewed pull request.*

1. **Pilot one service:** orders-api moved first, with the old Jenkins job kept as a fallback for two weeks.
2. **Share one pipeline:** all 22 services used `java-service-ci` or a Node version of it, with only parameters changing.
3. **Cache dependencies:** a shared Maven mirror cut test time from 11 minutes to 3.
4. **Gate production:** the last task opens a pull request that changes only the image digest in the GitOps repo.
5. **Lock the registry:** developer accounts lost push rights to the production Quay repository.

Builds dropped from 38 minutes to about 9, and there was no queue because each run got its own pods. Two months later an auditor asked which commit was running in production. Rehan answered in a minute from the signed provenance.

> 💡 **What changed**
> 
> The pipeline became the only road to production. Because the registry, the signature and the GitOps pull request all point to the same digest, a laptop build simply cannot get there anymore.

---

## 8. Common Myths

**✅ Pros**

- Reality: pipelines run as pods on the cluster, so builds scale with your worker nodes.
- Reality: production should get a pinned digest through a reviewed step, often a GitOps pull request.
- Reality: a passing build only proves it compiled; scanning and signing prove it is safe and genuine.
- Reality: Pipelines as Code keeps the pipeline in Git next to the code it builds.

**❌ Cons**

- Myth: you need a separate Jenkins server to do CI/CD for OpenShift.
- Myth: the CI pipeline should run oc apply against production itself.
- Myth: if the build is green, the image is safe to ship.
- Myth: pipeline definitions belong in a web UI, not in the repository.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying the latest tag | Two environments run different code under one name | Deploy by image digest |
| Giving the pipeline account cluster admin | A leaked token can change anything | Grant edit only in the target namespaces |
| No limit on old PipelineRuns | Thousands of pods and PVCs pile up | Set max-keep-runs or a pruner |
| Scanning after deploy | Vulnerable images are already running | Scan before any deploy task |
| Secrets in pipeline YAML | Tokens end up in Git history | Use Secrets bound to the service account |

---

## 10. Interview Questions on This Topic

Expect these in OpenShift platform and DevOps interviews, often as a whiteboard exercise.

| Question | What a strong answer includes |
|---|---|
| How do you build CI/CD on OpenShift? | OpenShift Pipelines on Tekton, tasks, workspaces, Pipelines as Code |
| Why deploy by digest and not tag? | Tags move; a digest names exactly the scanned and signed image |
| How do you stop unscanned images reaching prod? | roxctl in the pipeline plus admission policy enforcement |
| Continuous delivery versus deployment? | Delivery keeps a human approval for prod; deployment goes live automatically |
| How do you prove where an image came from? | Tekton Chains signatures and provenance, verified with cosign |

#### A weak answer and a strong one

> We use Jenkins to build the Docker image and then run oc apply to deploy it to all environments.

> Each repo has a .tekton folder, so Pipelines as Code runs our Tekton pipeline on every push. It clones, tests, builds with buildah, scans with roxctl and Tekton Chains signs the image. Dev gets the digest directly, and production changes only through a pull request to the GitOps repo. That cut our builds from 38 to 9 minutes and made every production image traceable to a commit.

The strong answer walks through stages in order, explains why production is separate, and ends with a measurable result.

---

## 11. Try This Today

Build a small pipeline for free in about an hour.

- **Get a cluster:** use the free Developer Sandbox for Red Hat OpenShift, where OpenShift Pipelines is already installed, or Red Hat OpenShift Local on your laptop.
- **Install tkn:** download the tkn CLI from the console help menu, under Command Line Tools.
- **Create the pipeline:** apply the Pipeline from section 4 in your namespace, changing the image to the internal registry, for example `image-registry.openshift-image-registry.svc:5000/<your-namespace>/demo`.
- **Run it:** use `tkn pipeline start java-service-ci --showlog` with a public Java repo and a 1 GiB workspace volume claim template.
- **Break it:** push a failing test and watch the run stop before the build task.

---

## 12. Key Takeaways

- OpenShift Pipelines runs Tekton pipelines as pods on the cluster, so there is no build server to babysit.
- Tasks, workspaces and PipelineRuns are the building blocks; ready made tasks are referenced with the cluster resolver.
- Pipelines as Code keeps the pipeline in the repo and runs it on every push or pull request.
- Scan with roxctl and sign with Tekton Chains before anything is deployed.
- Deploy by digest, and let production change only through a reviewed step.
- Next up is **GitOps deployment**, which shows how Argo CD takes that digest from Git and keeps production exactly in sync with it.
