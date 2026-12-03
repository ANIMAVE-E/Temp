# Image promotion

*OpenShift › Container Images*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-image-promotion

Anvi was a DevOps engineer at an insurance company in Hyderabad. The claims API ran on OpenShift in three projects: `claims-dev`, `claims-uat` and `claims-prod`. Each project had its own BuildConfig, and each one built the image from the same Git branch. It looked tidy. Every environment got a fresh build of the same code.

Then a Tuesday release went wrong. UAT had been tested for four days and passed. The prod build ran on release night, pulled a newer patch of a JSON library through a loose version range, and started rejecting claims with large attachments. For 35 minutes about 1,200 claims were stuck. A week later an auditor asked a simple question: can you prove that production runs exactly what UAT tested? Anvi could not, because it never had. That question started the work in this topic.

![Map of this topic. A black header node reads Image promotion and points to six parts in a dashed box. Build once, promote the same digest. GitOps promotion, digest in a pull request. Inside one cluster, oc tag across projects. Pipeline gates, tests, scans and approval. Across registries, skopeo copy by digest. Anvi's audit, 1,200 claims stuck.](../images/openshift-image-promotion/1796026152987-596795423.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Image Promotion Means

> 💡 **In one line**
> 
> Image promotion is moving one already built and tested container image, identified by its digest, from one environment to the next by changing a reference to it, never by building it again.

The image that reaches production should be the same bytes that passed every earlier test. You prove that with the **digest**, the sha256 id of the image manifest. If the digest in prod matches the digest in UAT, the image is identical. If it was rebuilt, even from the same commit, the digest will almost always differ, because timestamps, base image updates and dependency resolution change the result.

Promotion itself is usually small: an `oc tag`, a `skopeo copy` or a one line change in a Git file. What makes it powerful is the rule behind it. Build once, then only move references.

> Rebuilding for each environment means production runs an image nobody has tested.

---

## 2. Build Once, Promote Many

![Promotion path in two rows. Top row: build once, highlighted in yellow, where CI pushes one digest. Then dev, with unit and API tests. Then stage, with a load test and a scan. Bottom row: approval, where the release owner signs off. Then a black prod node that runs the same sha256 8552a4 digest.](../images/openshift-image-promotion/1796026153894-834051088.png)

*Each environment checks the same digest. Only the reference to it moves forward.*

|  | Rebuild per environment | Build once and promote |
|---|---|---|
| Image in prod | A fresh build nobody tested | The exact digest that passed UAT |
| Base image drift | Each build may pull a newer base | Base is fixed at build time |
| Dependency drift | Loose ranges resolve differently | Dependencies are frozen in the image |
| Audit proof | Hard, digests never match | Compare digests across environments |
| Release time | Full build on release night | Seconds to move a tag or merge a PR |
| Rollback | Rebuild an old commit and hope | Point back to the previous digest |

Configuration that differs per environment, such as database URLs, replica counts and feature flags, lives in ConfigMaps, Secrets and overlays, not in the image. That is what makes one image usable in every environment.

---

## 3. Promotion Inside One Cluster With oc tag

When dev, UAT and prod are projects on the same cluster, image streams make promotion a single command. CI pushes the build to `claims-dev/claims-api`. Promotion tags that exact image into the next project.

```bash
oc tag claims-dev/claims-api@sha256:8552a4481141e68e522b8bfa065b8141b83974f825e547a1bb4ea7728c838c10 claims-uat/claims-api:uat
oc tag claims-uat/claims-api:uat claims-prod/claims-api:prod
```

*Promote by digest into UAT, then, after UAT passes, pin prod to whatever UAT holds at that moment.*

```plaintext
Tag claims-api:uat set to claims-dev/claims-api@sha256:8552a4481141e68e522b8bfa065b8141b83974f825e547a1bb4ea7728c838c10.
Tag claims-api:prod set to claims-uat/claims-api@sha256:8552a4481141e68e522b8bfa065b8141b83974f825e547a1bb4ea7728c838c10.
```

The prod pods pull an image whose layers live under the dev project, so the prod service accounts need permission to pull from `claims-dev`. This is done once.

```bash
oc policy add-role-to-group system:image-puller system:serviceaccounts:claims-prod -n claims-dev
```

```plaintext
clusterrole.rbac.authorization.k8s.io/system:image-puller added: "system:serviceaccounts:claims-prod"
```

Each Deployment carries an image trigger on its own environment tag, for example `oc set triggers deploy/claims-api --from-image=claims-api:prod -c claims-api -n claims-prod`. Moving the tag is the deploy.

> **Note**
> 
> Who can run oc tag into claims-prod is the real approval gate here. Give that right to the pipeline service account and a small release group, not to every developer.

---

## 4. Promotion Across Registries With skopeo

Many teams keep production in a separate cluster, or a separate Quay organisation with stricter access. Then promotion copies the image between registries. `skopeo copy` does this without a local pull.

```bash
skopeo copy --all --preserve-digests \
  docker://quay.io/suraksha-dev/claims-api@sha256:8552a4481141e68e522b8bfa065b8141b83974f825e547a1bb4ea7728c838c10 \
  docker://quay.io/suraksha/claims-api:v2.4.0
```

*`--all` copies every architecture in a multi arch image. `--preserve-digests` makes skopeo fail instead of silently changing the digest.*

From a Linux laptop or a CI runner the output looks like this; layer ids will differ.

```plaintext
Getting image source signatures
Copying blob 3b7c91d0e2a4 done
Copying blob a90f4e6b1c28 done
Copying blob 5d12e8c7f093 done
Copying config 0e44c1b9a7 done
Writing manifest to image destination
```

```bash
skopeo inspect --format '{{.Digest}}' docker://quay.io/suraksha/claims-api:v2.4.0
```

```plaintext
sha256:8552a4481141e68e522b8bfa065b8141b83974f825e547a1bb4ea7728c838c10
```

Same digest on both sides is the proof the auditor wanted. `oc image mirror` can do the same copy when you already have the oc client in a pipeline.

---

## 5. GitOps Promotion With a Digest in Git

With Red Hat OpenShift GitOps, which is built on Argo CD, the cluster follows what Git says. Promotion becomes a pull request that changes one digest in the prod overlay.

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: claims-prod
resources:
  - ../../base
images:
  - name: claims-api
    newName: quay.io/suraksha/claims-api
    digest: sha256:8552a4481141e68e522b8bfa065b8141b83974f825e547a1bb4ea7728c838c10
```

*overlays/prod/kustomization.yaml. The base Deployment says image: claims-api; Kustomize replaces it with the Quay repository at this exact digest.*

CI can open that pull request with one command, run from the overlay folder:

```bash
kustomize edit set image claims-api=quay.io/suraksha/claims-api@sha256:8552a4481141e68e522b8bfa065b8141b83974f825e547a1bb4ea7728c838c10
```

![GitOps promotion in two rows. Top row: CI build records the digest. Then a pull request changes the prod overlay digest, highlighted in yellow. Then review and merge, where the release owner approves. Bottom row: Argo CD syncs the claims-prod namespace. Then a black node, pods run the tested digest.](../images/openshift-image-promotion/1796026154753-271707300.png)

*Git history becomes the promotion log: who promoted which digest, when, and who approved it.*

#### Choosing a promotion method

| Method | Best when | Audit trail | Watch out for |
|---|---|---|---|
| oc tag between projects | All environments share one cluster | Image stream tag history | Cross project pull rights |
| skopeo copy between registries | Prod has its own registry or cluster | Registry logs and CI logs | Forgetting --all on multi arch images |
| Digest in a GitOps overlay | Argo CD manages the clusters | Git commits and PR approvals | Using a tag instead of a digest in Git |

---

## 6. Automating Promotion in OpenShift Pipelines

Anvi wrapped the copy in a Tekton Task so every promotion runs the same way. OpenShift Pipelines runs it in the `claims-cicd` project, with the Quay credentials mounted from a Secret as a workspace.

```yaml
apiVersion: tekton.dev/v1
kind: Task
metadata:
  name: promote-image
  namespace: claims-cicd
spec:
  params:
    - name: source-repo
      type: string
    - name: digest
      type: string
    - name: target-ref
      type: string
  workspaces:
    - name: dockerconfig
  steps:
    - name: copy
      image: quay.io/skopeo/stable:v1.16
      env:
        - name: SRC
          value: $(params.source-repo)@$(params.digest)
        - name: DEST
          value: $(params.target-ref)
        - name: AUTH
          value: $(workspaces.dockerconfig.path)/.dockerconfigjson
      script: |
        #!/usr/bin/env bash
        set -euo pipefail
        skopeo copy --all --preserve-digests --authfile "$AUTH" \
          "docker://${SRC}" "docker://${DEST}"
        skopeo inspect --authfile "$AUTH" --format '{{.Digest}}' "docker://${DEST}"
```

*The digest comes in as a parameter, so the Task can only promote an image that already exists. It cannot build one.*

Before this Task runs, the pipeline checks a few gates. Each one looks at the same digest.

| Gate | Checks | Fails when |
|---|---|---|
| Tests in dev | Unit and API tests against the deployed digest | Any test fails |
| Scan in stage | Known CVEs in the image layers | A fixable critical CVE is found |
| Load test in stage | p95 latency and error rate under load | p95 goes above the agreed limit |
| Approval | A named release owner approves | Nobody approves within the window |
| Digest match | skopeo inspect on the target | The digest differs from the tested one |

---

## 7. Anvi's Release, Replayed Properly

Here is the next claims API release under the new flow. Nothing is built after the first step.

1. **Build once:** CI builds commit `c47e2a19b5d0` and pushes it to the dev organisation. The log records `sha256:8552a4...`.
2. **Test in dev:** the dev tag moves to that digest and API tests pass.
3. **Promote to UAT:** the same digest is tagged into `claims-uat`. Business users test for four days, including large attachments.
4. **Scan and load test:** no fixable critical CVEs, p95 latency 180 ms at 400 requests per second.
5. **Copy to prod registry:** the Tekton Task runs `skopeo copy --preserve-digests` and prints the same digest.
6. **Merge the prod PR:** the release owner approves, Argo CD syncs, and every prod pod runs `sha256:8552a4...`.

> 💡 **What changed**
> 
> The code, the cluster and the people were the same. What changed was that production stopped getting its own build. The library version that slipped in on release night could no longer appear, because the image in prod was frozen when UAT started testing it. When the auditor came back, Anvi showed three identical digests and the merged pull request.

---

## 8. Common Myths

**✅ Pros**

- Reality: two builds of one commit usually produce different digests and can behave differently.
- Reality: per environment settings belong in ConfigMaps, Secrets and overlays, not in the image.
- Reality: promoting by tag is only safe if that tag cannot move between test and release.
- Reality: a promotion takes seconds, so releases get faster, not slower.

**❌ Cons**

- Myth: rebuilding from the same commit gives the same image.
- Myth: each environment needs its own image because settings differ.
- Myth: promoting the v2.4.0 tag is as good as promoting a digest.
- Myth: extra gates make releases slow.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| A BuildConfig in every environment | Prod runs an untested build | Build in one place, promote the digest |
| Baking env settings into the image | One image cannot serve every environment | Use ConfigMaps, Secrets and overlays |
| Promoting a moving tag | The tag changes between test and release | Promote by digest, then tag if needed |
| Missing image-puller role | Prod pods hit ImagePullBackOff | Grant system:image-puller on the source project |
| skopeo copy without --all | Only one architecture reaches prod | Use --all for multi arch images |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is image promotion? | Moving one tested digest between environments without rebuilding |
| Why not rebuild per environment? | Base and dependency drift, untested prod image, no audit proof |
| How do you promote in OpenShift? | oc tag between projects, skopeo copy between registries, or a digest in a GitOps overlay |
| How do you prove prod matches UAT? | Compare digests with skopeo inspect or oc get istag |
| Where do approvals fit? | Who may move the prod tag or merge the prod PR, plus pipeline gates |

#### A weak answer and a strong one

> We have a pipeline for each environment and it builds and deploys the code to dev, UAT and prod.

> We build once per commit and record the digest. Promotion only moves references: oc tag into the UAT project, then a Tekton Task copies the digest to the prod Quay organisation with skopeo and opens a pull request that sets that digest in the prod overlay. Argo CD syncs it. After a release night drift incident, every prod image now has a matching UAT digest we can show an auditor.

The strong answer states the rule, names the tools at each step, and shows how it is proved.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift and a free Quay.io account. It takes about 30 minutes.

- **Build once:** push any small image to `quay.io/YOUR_USER/demo:dev` and record its digest with `skopeo inspect --format '{{.Digest}}'`.
- **Promote:** run `skopeo copy --all --preserve-digests` from that digest to `quay.io/YOUR_USER/demo:prod`.
- **Prove it:** inspect both tags and confirm the digests match.
- **In the cluster:** `oc tag --source=docker quay.io/YOUR_USER/demo@sha256:... demo:prod`, then `oc get istag` and check the same digest appears.

---

## 12. Key Takeaways

- Promotion moves one tested image, identified by digest, from environment to environment without rebuilding it.
- Rebuilding per environment lets base images and dependencies drift, so prod runs something untested.
- Inside one cluster use oc tag between projects; across registries use skopeo copy with --all and --preserve-digests.
- With GitOps, promotion is a pull request that changes one digest in the prod overlay.
- Gates and approvals all check the same digest, and matching digests are your audit proof.
- Next up is **Image vulnerability scanning**, which shows how to find known CVEs in that digest before it is allowed to move forward.
