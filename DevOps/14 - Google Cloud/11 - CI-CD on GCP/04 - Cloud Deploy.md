# Cloud Deploy

*Google Cloud › CI/CD on GCP*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cloud-deploy

Kian was an SRE at a quick delivery logistics company in Gurugram. The `rider-api` service, which 4,200 delivery riders used to mark orders as picked up and delivered, ran on three GKE clusters: dev, staging and prod. Deploying meant running `kubectl apply` from a laptop. Every engineer had all three contexts in their kubeconfig, and the only thing between a test build and production was remembering which context was active.

On a Tuesday evening a teammate meant to deploy build 3.8.0 to staging. The active context was prod. The staging overlay went out with the staging database URL, and for 26 minutes riders across Delhi NCR could not mark a single delivery. Late delivery penalties for that window came to roughly ₹6 lakh. In the review, nobody could even say with confidence which version had been running in prod before the mistake. Kian's job for the next sprint was clear: no human should ever `kubectl apply` to prod again. The tool Kian chose was Cloud Deploy.

![Map of this topic. A black header node, Cloud Deploy, points to six parts. Pipelines and targets, dev, staging and prod. Releases and rollouts, build once and promote. Skaffold rendering, manifests per target. Approvals and rollback, gates in front of prod. Kian's fix, the wrong context deploy. And interview questions, what they really ask.](../images/gcp-cloud-deploy/1796027305908-602713100.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud Deploy Is

> 💡 **In one line**
> 
> Cloud Deploy is Google Cloud's managed continuous delivery service that takes one release of your application and promotes it through an ordered list of targets, such as dev, staging and prod, with approvals, history and one command rollbacks.

A CI system such as Cloud Build answers the question *did the code build and pass tests?* Cloud Deploy answers the next one: *where is this version running, who approved it, and how do I move it forward or back?*

It deploys to GKE clusters, Cloud Run services and jobs, GKE attached clusters and custom targets. Under the hood it uses Skaffold to render manifests and runs each render and deploy job in Cloud Build, so you do not manage any deploy servers yourself.

> CI builds the artifact. CD decides where that exact artifact goes next.

---

## 2. The Building Blocks

| Concept | What it is | Kian's example |
|---|---|---|
| Delivery pipeline | The ordered path a release follows | rider-api: dev, staging, prod |
| Target | One place to deploy, such as a GKE cluster or Cloud Run region | prod points to prod-cluster in asia-south1 |
| Release | A frozen bundle of image references and rendered manifests | rel-3-8-1 with rider-api:3.8.1 |
| Rollout | One release being deployed to one target | rel-3-8-1-to-prod-0001 |
| Promotion | Moving a release to the next target | staging to prod after tests pass |
| Approval | A human gate on a target with requireApproval | Team lead approves before prod |

The key idea is that a release is **immutable**. When it is created, the image reference and the manifests for every target are rendered and stored. Promoting to prod deploys exactly what staging got, with only the per target differences you defined.

---

## 3. Defining the Pipeline and Targets

Pipelines and targets are declared in YAML and registered with one command. The `profiles` in each stage tell Skaffold which overlay to render for that target.

```yaml
apiVersion: deploy.cloud.google.com/v1
kind: DeliveryPipeline
metadata:
  name: rider-api
description: rider-api from dev to staging to prod
serialPipeline:
  stages:
    - targetId: dev
      profiles: [dev]
    - targetId: staging
      profiles: [staging]
    - targetId: prod
      profiles: [prod]
---
apiVersion: deploy.cloud.google.com/v1
kind: Target
metadata:
  name: dev
description: Dev cluster in Mumbai
gke:
  cluster: projects/fleetgo-prod/locations/asia-south1/clusters/dev-cluster
---
apiVersion: deploy.cloud.google.com/v1
kind: Target
metadata:
  name: staging
description: Staging cluster in Mumbai
gke:
  cluster: projects/fleetgo-prod/locations/asia-south1/clusters/staging-cluster
---
apiVersion: deploy.cloud.google.com/v1
kind: Target
metadata:
  name: prod
description: Production cluster in Mumbai
requireApproval: true
gke:
  cluster: projects/fleetgo-prod/locations/asia-south1/clusters/prod-cluster
executionConfigs:
  - usages: [RENDER, DEPLOY]
    serviceAccount: deploy-runner@fleetgo-prod.iam.gserviceaccount.com
```

*clouddeploy.yaml: one pipeline and three targets. Only prod needs approval, and prod deploys run as a dedicated service account.*

```bash
gcloud deploy apply --file=clouddeploy.yaml --region=asia-south1 --project=fleetgo-prod
```

```plaintext
Waiting for the operation on resource projects/fleetgo-prod/locations/asia-south1/deliveryPipelines/rider-api...done.
Created Cloud Deploy resource: projects/fleetgo-prod/locations/asia-south1/deliveryPipelines/rider-api.
Waiting for the operation on resource projects/fleetgo-prod/locations/asia-south1/targets/dev...done.
Created Cloud Deploy resource: projects/fleetgo-prod/locations/asia-south1/targets/dev.
...
```

---

## 4. Skaffold Renders the Manifests

Cloud Deploy reads a `skaffold.yaml` from your source folder. Each profile points to a Kustomize overlay, so dev can run 1 replica with a dev database and prod can run 12 replicas with the prod database, from the same base files.

```yaml
apiVersion: skaffold/v4beta7
kind: Config
metadata:
  name: rider-api
manifests:
  kustomize:
    paths:
      - k8s/overlays/dev
deploy:
  kubectl: {}
profiles:
  - name: dev
    manifests:
      kustomize:
        paths:
          - k8s/overlays/dev
  - name: staging
    manifests:
      kustomize:
        paths:
          - k8s/overlays/staging
  - name: prod
    manifests:
      kustomize:
        paths:
          - k8s/overlays/prod
```

*skaffold.yaml: one profile per target, each rendering its own overlay.*

Keeping overlays small matters. A good prod overlay changes only what truly differs: replica count, resource limits, the ConfigMap with database and cache addresses, and perhaps a HorizontalPodAutoscaler. If the overlays start to diverge in logic, staging stops being a real test of prod and the whole pipeline loses its value.

In the base Deployment the image is just a name. Cloud Deploy swaps in the full Artifact Registry path you pass when creating the release.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: rider-api
spec:
  replicas: 3
  selector:
    matchLabels:
      app: rider-api
  template:
    metadata:
      labels:
        app: rider-api
    spec:
      containers:
        - name: rider-api
          image: rider-api
          ports:
            - containerPort: 8080
```

*k8s/base/deployment.yaml: image: rider-api is a placeholder that gets replaced at render time.*

![What happens when a release is created. Top row: a CI build with the image pushed, then a release is created with its inputs frozen, then a Skaffold render per target. The release and render steps are yellow. Bottom row: the rendered files in Cloud Storage, a deploy job in Cloud Build, and the black final node, the dev cluster with the first rollout.](../images/gcp-cloud-deploy/1796027307458-943760469.png)

*Rendering happens once per release, so every target gets manifests built from the same inputs.*

---

## 5. Releases, Promotion and Approval

In Kian's team, nobody creates releases by hand day to day. Cloud Build does it on every merge to main, as shown in section 7. The manual commands below are still worth knowing, because during an incident you will read, promote and roll back releases from a terminal.

A release is created from the folder that holds `skaffold.yaml`. By default the first rollout goes to the first target, dev.

```bash
gcloud deploy releases create rel-3-8-1 \
  --delivery-pipeline=rider-api \
  --region=asia-south1 \
  --images=rider-api=asia-south1-docker.pkg.dev/fleetgo-prod/apps/rider-api:3.8.1
```

```plaintext
Creating temporary archive of 9 file(s) totalling 6.2 KiB before compression.
Uploading tarball of [.] to [gs://fleetgo-prod_clouddeploy_asia-south1/source/1764310512.418273-5c1d.tgz]
Waiting for operation [operation-1764310514201-63a1f9]...done.
Created Cloud Deploy release rel-3-8-1.
Creating rollout projects/fleetgo-prod/locations/asia-south1/deliveryPipelines/rider-api/releases/rel-3-8-1/rollouts/rel-3-8-1-to-dev-0001 in target dev
Waiting for rollout creation operation to complete...done.
```

When dev looks healthy, promote. Promotion without `--to-target` moves the release to the next stage in the pipeline.

```bash
gcloud deploy releases promote \
  --release=rel-3-8-1 \
  --delivery-pipeline=rider-api \
  --region=asia-south1
```

Promoting from staging to prod creates a rollout that waits in `PENDING_APPROVAL`. Someone with the approver role then approves it in the console or from the command line:

```bash
gcloud deploy rollouts approve rel-3-8-1-to-prod-0001 \
  --release=rel-3-8-1 \
  --delivery-pipeline=rider-api \
  --region=asia-south1
gcloud deploy rollouts list \
  --release=rel-3-8-1 \
  --delivery-pipeline=rider-api \
  --region=asia-south1 \
  --format="table(name.basename(),targetId,state,approvalState)"
```

```plaintext
NAME                       TARGET_ID  STATE        APPROVAL_STATE
rel-3-8-1-to-dev-0001      dev        SUCCEEDED    DOES_NOT_NEED_APPROVAL
rel-3-8-1-to-staging-0001  staging    SUCCEEDED    DOES_NOT_NEED_APPROVAL
rel-3-8-1-to-prod-0001     prod       IN_PROGRESS  APPROVED
```

![Promotion path. The dev target, where the rollout starts on release, leads to the staging target, promoted after tests. Staging leads to a yellow approval gate that needs the approver role. The gate leads to the black prod target, which receives the same rendered manifest. A dotted arrow labelled bad release goes from prod to a grey node, targets rollback, which deploys the last good release again.](../images/gcp-cloud-deploy/1796027308529-2487947.png)

*Every step is recorded, so the history shows who promoted and who approved each release.*

---

## 6. Rollback, Roles and Extra Controls

If 3.8.1 misbehaves in prod, one command redeploys the last release that succeeded on that target. It creates a new rollout, so the rollback is recorded too.

```bash
gcloud deploy targets rollback prod \
  --delivery-pipeline=rider-api \
  --region=asia-south1
```

| IAM role | Who gets it |
|---|---|
| roles/clouddeploy.releaser | The CI service account that creates releases and rollouts |
| roles/clouddeploy.approver | Team leads who approve prod rollouts |
| roles/clouddeploy.viewer | Everyone who needs to see what runs where |
| roles/clouddeploy.jobRunner | The execution service account, plus container.developer on the clusters |

Beyond the basics, Cloud Deploy offers a **canary** strategy that shifts traffic in percentages, **deploy verification** that runs a test container after a rollout, **deploy hooks** for pre and post deploy jobs, **automations** that promote automatically after a wait, and **deploy policies** that block rollouts in a time window, such as during a big sale.

> 💡 **Why this ended the wrong context problem**
> 
> With Cloud Deploy, no engineer holds credentials that can write to the prod cluster. Only the execution service account can, and it only deploys a release that already passed dev and staging and was approved. There is no kubectl context left to get wrong.

> **Note**
> 
> Pricing is based on active delivery pipelines per month, plus the Cloud Build minutes and Cloud Storage the jobs use. Check the Cloud Deploy pricing page for current rates before you plan a large number of pipelines.

---

## 7. Kian's Fix, Step by Step

1. **Register the pipeline:** `gcloud deploy apply` with the rider-api pipeline and three targets.
2. **Add Skaffold:** a `skaffold.yaml` with dev, staging and prod profiles pointing to Kustomize overlays.
3. **Wire CI:** Cloud Build builds, pushes and creates a release named after the commit.
4. **Lock prod:** remove container.developer on prod-cluster from all humans; only the execution service account keeps it.
5. **Add a gate:** `requireApproval: true` on prod and the approver role for two team leads.
6. **Practise rollback:** run `gcloud deploy targets rollback` on staging once so the team trusts it.

```yaml
steps:
  - name: gcr.io/cloud-builders/docker
    args:
      - build
      - -t
      - asia-south1-docker.pkg.dev/$PROJECT_ID/apps/rider-api:$SHORT_SHA
      - .
  - name: gcr.io/cloud-builders/docker
    args:
      - push
      - asia-south1-docker.pkg.dev/$PROJECT_ID/apps/rider-api:$SHORT_SHA
  - name: gcr.io/google.com/cloudsdktool/cloud-sdk:slim
    entrypoint: gcloud
    args:
      - deploy
      - releases
      - create
      - rel-$SHORT_SHA
      - --delivery-pipeline=rider-api
      - --region=asia-south1
      - --images=rider-api=asia-south1-docker.pkg.dev/$PROJECT_ID/apps/rider-api:$SHORT_SHA
options:
  logging: CLOUD_LOGGING_ONLY
```

*cloudbuild.yaml: build, push, then hand the image to Cloud Deploy as a new release. Release names must start with a letter, hence the rel- prefix.*

Three weeks later a bad config in 3.9.0 slipped past staging. Riders saw errors for four minutes, the on call engineer ran one rollback command, and the console showed exactly which release was back in prod. Nobody touched a kubeconfig.

---

## 8. Common Myths

**✅ Pros**

- Reality: Cloud Deploy works with GKE, Cloud Run, attached clusters and custom targets.
- Reality: CI and CD are separate jobs; Cloud Build builds, Cloud Deploy promotes.
- Reality: a release is frozen, so prod gets exactly what staging tested.
- Reality: rollback is one command and creates its own recorded rollout.

**❌ Cons**

- Myth: Cloud Deploy only works with GKE.
- Myth: Cloud Build alone is a full delivery pipeline.
- Myth: promoting rebuilds the image for each environment.
- Myth: rolling back means finding the old YAML and applying it by hand.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving humans with kubectl write access to prod | Someone bypasses the pipeline in a hurry | Only the execution service account deploys to prod |
| Passing the latest tag in --images | Two releases can point to different images | Pass a version or commit SHA tag |
| Same profile for every stage | Prod runs with dev replicas or a dev database | One profile and overlay per target |
| No approval on prod | Every staging promotion goes live instantly | Set requireApproval: true on the prod target |
| Never testing rollback | Panic at 2 AM about a command nobody has run | Practise rollback on staging |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Release vs rollout? | Release is the frozen bundle; a rollout is that release on one target |
| How does Cloud Deploy know what to deploy per environment? | Skaffold profiles per stage, rendered once at release time |
| How do you add a manual gate? | requireApproval on the target and the approver role |
| How do you roll back? | gcloud deploy targets rollback, which creates a new rollout of the last good release |
| Where does the deploy run? | Jobs run in Cloud Build as the target's execution service account |

#### A weak answer and a strong one

> Cloud Deploy is a tool that deploys our app to Kubernetes automatically.

> Cloud Deploy is GCP's managed CD service. Our pipeline goes dev, staging, prod. Cloud Build creates a release with the commit SHA image, Skaffold renders a manifest per target once, and promotion moves that same release forward. Prod needs approval, only the execution service account can write to the prod cluster, and rollback is one command. That setup removed wrong context deploys completely for us.

The strong answer separates CI from CD, mentions immutability, access control and rollback, and ends with a real outcome.

---

## 11. Try This Today

Cloud Run is the cheapest way to practise because it scales to zero. Use a project with free trial credit.

- **Prepare:** create two Cloud Run targets, `run-dev` and `run-prod`, with `run: location: projects/PROJECT/locations/asia-south1` and requireApproval on prod.
- **Service file:** write a Knative style `service.yaml` using the public image `us-docker.pkg.dev/cloudrun/container/hello` and a `skaffold.yaml` with `deploy: cloudrun: {}`.
- **Run it:** `gcloud deploy apply`, create a release, promote, approve and watch both services appear.
- **Roll back:** create a second release, promote it, then roll back prod and check the history.
- **Clean up:** delete the pipeline with `gcloud deploy delete --file=clouddeploy.yaml --region=asia-south1 --force` and remove the Cloud Run services.

---

## 12. Key Takeaways

- Cloud Deploy is managed CD: pipelines of targets, frozen releases and rollouts per target.
- Skaffold renders one manifest per target at release time, so promotion never rebuilds anything.
- requireApproval and the approver role put a human gate in front of prod.
- Rollback is one command and is recorded like any other rollout.
- Removing direct human write access to prod is what makes the pipeline the only path.
- Next up is **Blue-Green Deployment**, which shows how to run the new version beside the old one and switch traffic in a single step.
