# Deployment automation

*OpenShift › CI/CD*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-deployment-automation

Samar was a platform engineer at a health insurance company in Hyderabad. The claims API, which hospitals used to submit cashless claims, ran on OpenShift in three projects: `claims-dev`, `claims-staging` and `claims-prod`. The CI pipeline already built and pushed images. Deploying them was still a wiki page of 14 `oc` commands that someone pasted by hand, about 45 minutes per release, three releases a week.

One Friday at 6:40 PM Samar pasted the prod command with the wrong tag: `2.4.1-rc2`, a build that still pointed at the staging database. The rollout finished, the pods were green, and nobody looked further because the runbook ended there. For 22 minutes every claim submission failed, about 3,100 of them, until a hospital helpdesk called. The fix was not more care with copy and paste. The fix was to take people out of the deploy step entirely.

![Map of this topic. A black header node, Deployment automation, points to a dashed box with six parts in two rows. Top row: what gets automated, image to running pods, in yellow. Image triggers, roll out on a new tag. Promotion by tag, dev, staging and prod. Bottom row: deploy and verify task, Tekton with auto rollback, in yellow. Safety rails, probes, deadlines and least access. Interview questions, what they really ask, in grey.](../images/openshift-deployment-automation/1796032169047-508960680.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Deployment Automation Means on OpenShift

> 💡 **In one line**
> 
> Deployment automation is the practice of moving a tested image into each environment, checking that it really works, and rolling it back on failure, all by machines that follow the same steps every time, with no hand typed commands.

CI answers the question "is this build good?". Deployment automation answers "is this build running correctly where it should be?". On OpenShift you have several native pieces for that: **image streams** that track images by digest, **image triggers** that roll out a Deployment when a tag moves, **OpenShift Pipelines** (Tekton) to run the steps, and Deployment settings that make a bad rollout fail loudly instead of quietly.

The goal is boring releases. Same steps in dev, staging and prod, a clear record of which digest runs where, and a rollback that takes seconds and needs no thinking at 7 PM on a Friday.

> If a release needs a human to remember a step, that step will eventually be forgotten.

---

## 2. The Building Blocks

Each tool below solves one part of the problem. You will usually combine two or three of them.

| Building block | What it does | When it fits |
|---|---|---|
| ImageStream and ImageStreamTag | A named pointer, such as claims-api:prod, to one image digest | Every OpenShift setup that promotes images between projects |
| Image trigger annotation | Rolls out a Deployment when its ImageStreamTag points to a new digest | Simple promote by tag flows without GitOps |
| oc tag | Moves a tag to an image, copying the digest, not the moving name | Promotion and rollback |
| OpenShift Pipelines (Tekton) | Runs promote, wait, test and rollback steps as a PipelineRun | Any multi step release with checks |
| Readiness probe, progressDeadlineSeconds | Makes a broken rollout stop and report failure | Always, on every Deployment |
| OpenShift GitOps (Argo CD) | Applies whatever Git says, continuously | When Git should be the single record, covered in the next module |

---

## 3. How an Automated Release Flows

Samar's new design kept the CI pipeline exactly as it was. It only replaced the wiki page with a release flow that runs once CI has pushed an image.

![Release flow in two rows. Top row: the CI pipeline pushes 2.4.1, then oc tag moves the dev tag, in yellow, then the image trigger rolls out dev. Bottom row: verify, rollout and smoke test, in yellow, then promote the same digest onward to staging and prod, ending in the black node prod on 2.4.1 with no manual commands.](../images/openshift-deployment-automation/1796032170909-425960271.png)

*The same digest moves through every environment, and each move is checked before the next.*

Two ideas carry the whole design. First, environments are **tags**: `claims-api:dev`, `claims-api:staging` and `claims-api:prod`. Second, a Deployment in each project watches its own tag. Moving the tag is the deployment. Nothing else needs to change in the cluster.

---

## 4. Image Triggers: Roll Out When a Tag Moves

An image trigger is an annotation on a Kubernetes Deployment. OpenShift watches the named ImageStreamTag and, when it points to a new digest, writes that digest into the container's `image` field. That change starts a normal rolling update.

```bash
oc project claims-prod
oc set triggers deployment/claims-api --from-image=claims-api:prod -c claims-api
oc set triggers deployment/claims-api
```

*The first command adds the trigger for the container named `claims-api`. Running `oc set triggers` with no flags lists the triggers on the Deployment.*

On an OpenShift 4.19 cluster the listing looks like this:

```plaintext
NAME                     TYPE     VALUE                            AUTO
deployments/claims-api   config                                    true
deployments/claims-api   image    claims-api:prod (claims-api)     true
```

Here is the Deployment Samar keeps in Git. The annotation is exactly what `oc set triggers` writes, and the rest are the safety settings this lesson keeps coming back to.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: claims-api
  namespace: claims-prod
  annotations:
    image.openshift.io/triggers: '[{"from":{"kind":"ImageStreamTag","name":"claims-api:prod"},"fieldPath":"spec.template.spec.containers[?(@.name==\"claims-api\")].image"}]'
spec:
  replicas: 3
  progressDeadlineSeconds: 300
  revisionHistoryLimit: 5
  selector:
    matchLabels:
      app: claims-api
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 0
      maxSurge: 1
  template:
    metadata:
      labels:
        app: claims-api
    spec:
      containers:
        - name: claims-api
          image: claims-api:prod
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
            initialDelaySeconds: 10
            periodSeconds: 5
            failureThreshold: 3
          resources:
            requests:
              cpu: 250m
              memory: 512Mi
            limits:
              memory: 1Gi
```

*`maxUnavailable: 0` keeps all three old pods serving until new ones are ready. `progressDeadlineSeconds: 300` marks the rollout as failed if it makes no progress for 5 minutes.*

> **Note**
> 
> The readiness probe is what makes automation safe. Without it, Kubernetes treats a pod as ready the moment the container starts, so a broken image still "rolls out successfully". With it, new pods only receive traffic after `/healthz` answers, and a bad build simply never finishes rolling out.

---

## 5. Promotion by Tag, Not by Rebuild

Promotion means running the exact same bytes in the next environment. Rebuilding for prod creates a different image, even from the same commit. With image streams, promotion is one command.

```bash
oc policy add-role-to-user system:image-puller system:serviceaccount:claims-prod:default -n claims-ci
oc tag claims-ci/claims-api:2.4.1 claims-prod/claims-api:prod
oc get istag -n claims-prod
```

*The first command, run once, lets pods in `claims-prod` pull images stored in `claims-ci`. Then `oc tag` points the prod tag at the 2.4.1 image.*

```plaintext
Tag claims-api:prod set to claims-ci/claims-api@sha256:9f2c41d07b8e3a65c1f4d2e8a7b90c3d5e6f1a2b4c8d9e0f7a6b5c4d3e2f1a0b.

NAME                       IMAGE REFERENCE                                                                   UPDATED
claims-api:prod            image-registry.openshift-image-registry.svc:5000/claims-ci/claims-api@sha256:9f2c41d07b8e...   8 seconds ago
claims-api:prod-previous   image-registry.openshift-image-registry.svc:5000/claims-ci/claims-api@sha256:4be1a93c52d0...   3 days ago
```

*Sample output; digests are shortened in the table and yours will differ.*

Notice the `@sha256` digest. By default `oc tag` copies the digest at that moment, so even if someone pushes a new image as `2.4.1` later, prod does not move. That is the property Samar's Friday was missing: a tag name like `2.4.1-rc2` said nothing reliable about what was inside.

---

## 6. A Deploy and Verify Task in Tekton

Moving tags by hand is still a hand step. Samar wrapped the whole thing in one Tekton Task that every environment reuses. It saves the current tag, moves it, waits for the rollout, runs a smoke test, and puts the old tag back if anything fails.

![Decision flow from top to bottom. Save the current tag, prod is copied to prod-previous. Move the prod tag to the new digest. Then a yellow check: is the rollout done within 5 minutes? If no, a grey node rolls back by moving the prod tag to prod-previous. If yes, another yellow check: does the smoke test pass, with /healthz answering 200? If no, the same rollback. If yes, the black node release done, the pipeline goes green.](../images/openshift-deployment-automation/1796032172415-350509371.png)

*Every failure path ends in the same rollback, so nobody has to decide anything under pressure.*

```yaml
apiVersion: tekton.dev/v1
kind: Task
metadata:
  name: deploy-and-verify
  namespace: claims-ci
spec:
  params:
    - name: APP
      type: string
    - name: IMAGE_TAG
      type: string
    - name: SOURCE_NS
      type: string
      default: claims-ci
    - name: TARGET_NS
      type: string
    - name: ENV_TAG
      type: string
  steps:
    - name: promote-and-check
      image: image-registry.openshift-image-registry.svc:5000/openshift/cli:latest
      env:
        - name: APP
          value: $(params.APP)
        - name: IMAGE_TAG
          value: $(params.IMAGE_TAG)
        - name: SOURCE_NS
          value: $(params.SOURCE_NS)
        - name: TARGET_NS
          value: $(params.TARGET_NS)
        - name: ENV_TAG
          value: $(params.ENV_TAG)
      script: |
        #!/usr/bin/env bash
        set -euo pipefail
        ENV_REF="${TARGET_NS}/${APP}:${ENV_TAG}"
        if oc get istag "${APP}:${ENV_TAG}" -n "${TARGET_NS}" > /dev/null 2>&1; then
          oc tag "${ENV_REF}" "${TARGET_NS}/${APP}:${ENV_TAG}-previous"
        fi
        oc tag "${SOURCE_NS}/${APP}:${IMAGE_TAG}" "${ENV_REF}"
        rollback() {
          echo "$1, moving ${ENV_TAG} back to ${ENV_TAG}-previous"
          oc tag "${TARGET_NS}/${APP}:${ENV_TAG}-previous" "${ENV_REF}"
          exit 1
        }
        sleep 10
        oc rollout status "deployment/${APP}" -n "${TARGET_NS}" --timeout=5m || rollback "Rollout did not finish"
        HOST=$(oc get route "${APP}" -n "${TARGET_NS}" -o jsonpath='{.spec.host}')
        for attempt in 1 2 3 4 5; do
          if curl -fsS --max-time 5 "https://${HOST}/healthz" > /dev/null; then
            echo "Smoke test passed on attempt ${attempt}"
            exit 0
          fi
          sleep 6
        done
        rollback "Smoke test failed"
```

*The step uses the `cli` image that ships in the `openshift` namespace of every cluster. Params become environment variables, so the script stays plain bash.*

Three details matter. The script rolls back by **moving the tag**, not with `oc rollout undo`, because the image trigger would just apply the bad tag again. The `sleep 10` gives the trigger controller a moment to update the Deployment before `oc rollout status` starts watching. And `--timeout=5m` means the pipeline never hangs for hours.

#### The release pipeline

```yaml
apiVersion: tekton.dev/v1
kind: Pipeline
metadata:
  name: claims-release
  namespace: claims-ci
spec:
  params:
    - name: image-tag
      type: string
  tasks:
    - name: deploy-dev
      taskRef:
        name: deploy-and-verify
      params:
        - name: APP
          value: claims-api
        - name: IMAGE_TAG
          value: $(params.image-tag)
        - name: TARGET_NS
          value: claims-dev
        - name: ENV_TAG
          value: dev
    - name: deploy-staging
      runAfter:
        - deploy-dev
      taskRef:
        name: deploy-and-verify
      params:
        - name: APP
          value: claims-api
        - name: IMAGE_TAG
          value: $(params.image-tag)
        - name: TARGET_NS
          value: claims-staging
        - name: ENV_TAG
          value: staging
    - name: deploy-prod
      runAfter:
        - deploy-staging
      taskRef:
        name: deploy-and-verify
      params:
        - name: APP
          value: claims-api
        - name: IMAGE_TAG
          value: $(params.image-tag)
        - name: TARGET_NS
          value: claims-prod
        - name: ENV_TAG
          value: prod
```

*Three runs of the same Task with different params. If dev fails, staging and prod never start.*

The pipeline runs as the `pipeline` service account in `claims-ci`. It needs rights only in the projects it deploys to, so Samar granted the `edit` role in each target project and nothing cluster wide.

```bash
for ns in claims-dev claims-staging claims-prod; do
  oc policy add-role-to-user edit system:serviceaccount:claims-ci:pipeline -n "$ns"
done
tkn pipeline start claims-release -n claims-ci -p image-tag=2.4.1 --showlog
```

*In practice the CI pipeline's last task or an EventListener starts the release. `tkn` is handy for the first runs.*

A trimmed log of the prod task from Samar's cluster looks like this:

```plaintext
PipelineRun started: claims-release-run-x7k2p
Waiting for logs to be available...
[deploy-prod : promote-and-check] Tag claims-api:prod-previous set to claims-prod/claims-api@sha256:4be1a93c52d0...
[deploy-prod : promote-and-check] Tag claims-api:prod set to claims-ci/claims-api@sha256:9f2c41d07b8e...
[deploy-prod : promote-and-check] Waiting for deployment "claims-api" rollout to finish: 1 out of 3 new replicas have been updated...
[deploy-prod : promote-and-check] Waiting for deployment "claims-api" rollout to finish: 2 out of 3 new replicas have been updated...
[deploy-prod : promote-and-check] Waiting for deployment "claims-api" rollout to finish: 1 old replicas are pending termination...
[deploy-prod : promote-and-check] deployment "claims-api" successfully rolled out
[deploy-prod : promote-and-check] Smoke test passed on attempt 1
```

> 💡 **Why the smoke test is separate**
> 
> A finished rollout proves the pods started and passed their readiness probe. It does not prove the app talks to the right database through the real Route. Samar's bad build would have passed readiness and failed the smoke test, which calls the public URL the hospitals use.

---

## 7. Samar's Release, Replayed Properly

Three weeks later the team shipped claims API 2.5.0 with the new flow.

1. **CI finishes:** the build pipeline pushes `claims-api:2.5.0` to `claims-ci` and starts `claims-release` with `image-tag=2.5.0`.
2. **Dev and staging:** each task moves its tag, waits for the rollout and passes the smoke test in under 3 minutes.
3. **Prod:** the first new pod never became ready, because a config key was missing. The rollout made no progress, the 5 minute timeout fired and the task moved `prod` back to `prod-previous`.
4. **Impact:** zero failed claims, because `maxUnavailable: 0` kept the three old pods serving the whole time.
5. **Fix and rerun:** the missing key was added, CI pushed 2.5.1, and the full release took 11 minutes with nobody typing a single `oc` command.

The wiki page with 14 commands was deleted that afternoon.

---

## 8. Common Myths

**✅ Pros**

- Reality: a green rollout only means pods passed readiness; a smoke test proves the real path works.
- Reality: promotion should copy the digest; rebuilding for prod ships different bytes.
- Reality: automation is safer with a rollback built in than a person who remembers one.
- Reality: the pipeline service account needs edit only in target projects, not cluster admin.

**❌ Cons**

- Myth: if oc rollout status says success, the release worked.
- Myth: rebuilding the same commit for prod is just as good as promoting.
- Myth: automated deploys are risky, manual ones are safer.
- Myth: a deploy pipeline needs cluster admin to work.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying a moving tag like latest | Nobody can say which code runs; rollbacks are guesses | Promote with oc tag, which records the digest |
| oc rollout undo on a Deployment with an image trigger | The trigger puts the bad image back | Roll back by moving the tag to prod-previous |
| No readiness probe | Broken pods count as ready and the rollout succeeds | Add a readinessProbe on a real health endpoint |
| No timeout on rollout status | The PipelineRun hangs until its own timeout | Use --timeout and progressDeadlineSeconds |
| Mixing image triggers with Argo CD | Argo CD sees the image field change and reports OutOfSync | Pick one owner for the image field |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to check whether you have owned a release process or only clicked a deploy button.

| Question | What a strong answer includes |
|---|---|
| How do you promote an image on OpenShift? | oc tag between image streams, copies the digest, no rebuild |
| What is an image trigger? | Annotation on a Deployment, rolls out when the ImageStreamTag moves |
| How does your pipeline roll back? | Move the tag back, or revert Git; why rollout undo fights triggers |
| How do you stop a bad rollout from taking traffic? | Readiness probe, maxUnavailable 0, progressDeadlineSeconds |
| What rights does the deploy service account have? | edit in target projects only, image puller for cross project pulls |

#### A weak answer and a strong one

> Our Jenkins job runs oc set image on prod and then we check the app.

> CI pushes an image, then a Tekton release pipeline promotes the same digest with oc tag through dev, staging and prod. Each Deployment has an image trigger, a readiness probe and maxUnavailable 0. The task waits on oc rollout status with a 5 minute timeout, smoke tests the Route, and on failure moves the tag back to prod-previous. Last month that caught a missing config key with zero failed requests.

The strong answer shows promotion by digest, explains the checks and the rollback, and gives a real result with a number.

---

## 11. Try This Today

The free Developer Sandbox for Red Hat OpenShift gives you a project and OpenShift Pipelines. Try the tag based flow in about 20 minutes, replacing `PROJECT` with your project name, which ends in `-dev`.

- **Import two images:** `oc import-image web:v1 --from=registry.access.redhat.com/ubi9/httpd-24:latest --confirm` and `oc import-image web:v2 --from=registry.access.redhat.com/ubi9/nginx-124:latest --confirm`.
- **Point a tag:** `oc tag web:v1 web:live`.
- **Deploy from the tag:** `oc create deployment web --image=image-registry.openshift-image-registry.svc:5000/PROJECT/web:live` then `oc set triggers deployment/web --from-image=web:live -c web`.
- **Release by moving the tag:** `oc tag web:v2 web:live`, then `oc rollout status deployment/web` and `oc get pods` to watch new pods replace old ones.
- **Roll back the right way:** `oc tag web:v1 web:live` and check that the rollout goes back to httpd.

---

## 12. Key Takeaways

- Deployment automation moves a tested image into each environment, verifies it and rolls back on failure with no hand typed commands.
- Treat environments as image stream tags and promote with oc tag so the same digest moves forward.
- Image triggers turn a tag move into a rollout; roll back by moving the tag, not with rollout undo.
- Readiness probes, maxUnavailable 0, timeouts and a smoke test make a bad release fail safely.
- Give the pipeline service account edit rights only in the projects it deploys to.
- Next up is **OpenShift GitOps**, which makes Git the single record of what runs where and lets Argo CD keep every cluster matching it.
