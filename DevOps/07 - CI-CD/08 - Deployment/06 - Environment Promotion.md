# Environment Promotion

*CI/CD › Deployment*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-environment-promotion

Advik was a DevOps engineer at a digital lending company in Chennai. The loans API decided and disbursed small personal loans, and on a normal weekday it handled about 9,000 applications. The pipeline looked sensible: build an image, deploy it to staging, run the end to end tests, and if everything passed, run the release job for production.

The release job built the image again. Same commit, same Dockerfile, so everyone assumed it was the same thing. One Monday the staging build ran at 11:10 AM and passed every test. The production build ran at 11:52 AM. In those 42 minutes a third party HTTP client library, listed in `requirements.txt` with only a minimum version, published a new release that changed a default timeout. Production picked it up. Calls to the credit bureau started timing out, and for 22 minutes about 600 loan applications were stuck in "processing".

Staging was green the whole time, because staging never ran that image. The incident review had one line in bold: *we tested one thing and shipped another*.

![Map of this topic. At the top is Environment Promotion. Below it are six parts. What it is, move, do not rebuild. Promotion gates, what must pass first. Rebuild vs promote, why rebuilds bite. GitOps promotion, a pull request per step. Tags and digests, pin what you tested. And interview questions, what they really ask.](../images/ci-cd-environment-promotion/1796034541489-255409933.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Environment Promotion Is

> 💡 **In one line**
> 
> Environment promotion means moving the exact same build artifact, identified by its digest, from one environment to the next only after it passes that environment's checks, instead of building it again for each environment.

You met the build once rule in the deployment pipeline topic. Promotion is how that rule works day to day. The artifact is created once. Each environment is a checkpoint. When the artifact passes the checks in development, it is **promoted** to staging; when it passes staging, it is promoted to production. Nothing about the artifact changes along the way, only where it runs and with which configuration.

For containers, the artifact is an image, and the only identity that cannot change is its **digest**, a SHA256 hash of the image manifest. Tags are labels that point to a digest, and labels can be moved.

---

## 2. Rebuild Per Environment vs Promote

|  | Rebuild for each environment | Promote one artifact |
|---|---|---|
| What production runs | A new build that nobody tested | The exact build staging tested |
| Dependency drift | New library versions can sneak in | Impossible, the image is frozen |
| Base image drift | python:3.12-slim may have moved | Impossible, layers are fixed |
| Build time per release | Paid again for every environment | Paid once |
| Audit question: what ran where? | Hard, digests differ per environment | One digest, listed per environment |
| Rollback | Rebuild the old commit and hope | Point back to the previous digest |

Pinning versions in `requirements.txt` and base images helps, and you should do it anyway. But pinning reduces drift; promotion removes it. Advik's team learned that both together are what you want.

---

## 3. Tags Move, Digests Do Not

Every image in a registry has a digest. You can read it with the AWS CLI for Amazon ECR, or with `crane`, a small open source registry tool from Google's go-containerregistry project.

```bash
aws ecr describe-images --repository-name loans-api \
  --image-ids imageTag=4e7a1c9 \
  --query 'imageDetails[0].imageDigest' --output text
```

```plaintext
sha256:62b68c66366de1155bbac2c2192a02eeb67453a0a1ae5cdeec70346fc1e60154
```

Tags are still useful for humans. A common pattern is to add a tag when an image passes an environment, without rebuilding or even pulling it. `crane tag` adds a new tag to an existing manifest inside the registry.

```bash
#!/usr/bin/env bash
set -euo pipefail

REPO="111122223333.dkr.ecr.ap-south-1.amazonaws.com/loans-api"
DIGEST="$1"

crane tag "$REPO@$DIGEST" staging-passed
crane tag "$REPO@$DIGEST" prod-2026-11-30
crane digest "$REPO:4e7a1c9"
crane digest "$REPO:prod-2026-11-30"
```

*promote-tag.sh: add readable tags to an already tested image, then prove they point to the same digest.*

The two `crane digest` lines print the same value, because both tags point to one image. On Advik's registry the output was:

```plaintext
sha256:62b68c66366de1155bbac2c2192a02eeb67453a0a1ae5cdeec70346fc1e60154
sha256:62b68c66366de1155bbac2c2192a02eeb67453a0a1ae5cdeec70346fc1e60154
```

Deploy by digest, tag for people. Kustomize supports a `digest` field directly, so the production overlay pins the image like this:

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: loans-prod
resources:
  - ../../base
images:
  - name: loans-api
    newName: 111122223333.dkr.ecr.ap-south-1.amazonaws.com/loans-api
    digest: sha256:62b68c66366de1155bbac2c2192a02eeb67453a0a1ae5cdeec70346fc1e60154
```

*k8s/overlays/production/kustomization.yaml: production pinned to one digest.*

> **Note**
> 
> If production lives in a different AWS account with its own registry, use `crane copy` or `skopeo copy` to copy the image by digest. The copy has the same digest, so it is still the same artifact. Another common choice is one shared registry in a tools account that every environment can pull from.

---

## 4. Promotion Gates: What Must Pass First

Promotion is only as good as the checks that allow it. Each environment has a gate, and the artifact cannot move on until the gate is green.

![Promotion path in two rows. First row: build once, digest sha256:62b6..., goes to development with auto deploy on merge, then a yellow gate of unit and API tests. Second row: staging runs the same digest, then a yellow gate of end to end tests and a 30 minute soak, then production with the same digest, approved.](../images/ci-cd-environment-promotion/1796034542239-748584896.png)

*The digest never changes. What changes is how much evidence it has collected.*

| Gate | Typical checks | Who or what decides |
|---|---|---|
| Into development | Unit tests, lint, image scan with no critical CVEs | The CI pipeline |
| Into staging | API tests, contract tests, migrations run cleanly | The CI pipeline |
| Into production | End to end tests, error rate and latency normal for 30 minutes, change approved | Pipeline checks plus a human approval |

The manual approval in the last gate is common enough that it has its own topic next. The important thing here is that the gate looks at the *same digest* that will be promoted, not at whatever is newest.

---

## 5. GitOps Promotion: A Pull Request per Step

In a GitOps setup, a tool such as Argo CD or Flux keeps each cluster in sync with a folder in Git. Promotion then becomes a small, reviewable change: update the production overlay to the digest staging already runs. Advik's team used this workflow, started by hand with the digest to promote.

```yaml
name: promote-to-production

on:
  workflow_dispatch:
    inputs:
      digest:
        description: Image digest that passed staging
        required: true
        type: string

permissions:
  contents: write
  pull-requests: write

jobs:
  open-pr:
    runs-on: ubuntu-24.04
    env:
      DIGEST: ${{ inputs.digest }}
      REPO: 111122223333.dkr.ecr.ap-south-1.amazonaws.com/loans-api
      GH_TOKEN: ${{ github.token }}
    steps:
      - uses: actions/checkout@v4
      - name: Refuse anything staging has not run
        run: |
          grep -q "digest: $DIGEST" k8s/overlays/staging/kustomization.yaml
      - name: Point production at the same digest
        working-directory: k8s/overlays/production
        run: kustomize edit set image "loans-api=$REPO@$DIGEST"
      - name: Open the promotion pull request
        run: |
          short="${DIGEST:7:12}"
          git switch -c "promote/$short"
          git config user.name "promotion-bot"
          git config user.email "promotion-bot@users.noreply.github.com"
          git commit -am "Promote loans-api $short to production"
          git push -u origin "promote/$short"
          gh pr create --base main \
            --title "Promote loans-api $short to production" \
            --body "Same digest that passed staging: $DIGEST"
```

*.github/workflows/promote.yml: refuse unknown digests, edit the production overlay, open a pull request.*

- **workflow_dispatch input:** the person promoting pastes the digest. It is passed through `env`, never pasted straight into the script, which avoids script injection.
- **grep on the staging overlay:** the job fails unless that exact digest is what staging runs. You cannot promote something that skipped staging.
- **kustomize edit set image:** rewrites the `images` entry in the production overlay with the new digest.
- **gh pr create:** opens a pull request, so the promotion is reviewed, approved and recorded like any code change.

For `gh pr create` to work with the built in token, the repository setting that allows GitHub Actions to create pull requests must be turned on. Once the pull request is merged, Argo CD notices the change in Git and syncs the production cluster.

![GitOps promotion in two rows. First row: the promote workflow takes the staging digest in, a yellow step checks that the digest runs in staging, then the job edits the production overlay with kustomize edit. Second row: a yellow pull request that is reviewed and merged, then Argo CD syncs loans-prod, ending with prod updated to the same digest.](../images/ci-cd-environment-promotion/1796034543004-589047957.png)

*Git is the record of what was promoted, when, and by whom.*

After the sync, one command confirms production runs exactly what staging tested. The output below is from Advik's production cluster:

```bash
kubectl -n loans-prod get deployment loans-api \
  -o jsonpath='{.spec.template.spec.containers[0].image}{"\n"}'
```

```plaintext
111122223333.dkr.ecr.ap-south-1.amazonaws.com/loans-api@sha256:62b68c66366de1155bbac2c2192a02eeb67453a0a1ae5cdeec70346fc1e60154
```

---

## 6. Advik's Promotion Flow, Done Properly

The team changed the release path over two weeks.

1. **Delete the production build:** the release job no longer runs `docker build`. Only the merge pipeline builds.
2. **Pin dependencies:** `requirements.txt` is generated with exact versions, and the base image is pinned by digest.
3. **Deploy by digest:** every overlay references `loans-api@sha256:...`, never a tag.
4. **Gate staging:** end to end tests plus a 30 minute soak with error rate under 0.5% before promotion is allowed.
5. **Promote with a pull request:** the promote workflow refuses any digest that is not running in staging.
6. **Tag for humans:** promoted images get a `prod-YYYY-MM-DD` tag so the team can read the history in ECR.

> 💡 **The guarantee you are buying**
> 
> After promotion, the bytes running in production are the same bytes that passed every test in staging. Configuration still differs, so config changes need their own review, but the code can no longer surprise you.

Six weeks later the same library shipped another release with a breaking change. This time it hit only the next merge build, which failed its API tests in development. Production kept running the promoted digest from Friday. Nobody outside the team noticed, and 9,000 applications went through that day without a single stuck loan.

---

## 7. Common Myths

**✅ Pros**

- Reality: the same commit can produce different images on different days.
- Reality: tags can be overwritten unless the registry enforces immutability; digests cannot.
- Reality: configuration differs per environment by design; only the artifact must stay identical.
- Reality: a promotion pull request takes a minute and gives you a full audit trail.

**❌ Cons**

- Myth: rebuilding from the same commit gives the same image.
- Myth: a version tag like 2.3.1 is as good as a digest.
- Myth: promotion means every setting is identical in every environment.
- Myth: GitOps promotion is slow paperwork.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Running docker build in the production job | Production gets an untested image | Build once and promote by digest |
| Promoting by moving the latest tag | Whatever was pushed last goes live | Reference the exact digest that passed |
| Promoting the newest build instead of the tested one | A build that skipped staging reaches users | Check the digest is running in staging first |
| Baking environment config into the image | You must rebuild per environment | Inject config at deploy time |
| Letting old images expire too soon | Rollback target is gone from the registry | Keep promoted digests with a lifecycle rule exception |

---

## 9. Interview Questions on This Topic

Promotion questions test whether you understand what really reaches production.

| Question | What a strong answer includes |
|---|---|
| What is environment promotion? | Same artifact moves forward through environments after passing gates |
| Why not rebuild for production? | Dependency and base image drift, untested bytes, no audit trail |
| Tag vs digest? | Tags are movable labels; a digest is a content hash and cannot change |
| How do you promote in GitOps? | Pull request updating the env overlay; Argo CD or Flux syncs |
| How do you prove prod runs what staging ran? | Compare the image digest in both Deployments |

#### A weak answer and a strong one

> We merge to a release branch and the pipeline builds and deploys it to production after staging is fine.

> We build once on merge and deploy by digest. Each environment has a gate, and promotion is a pull request that changes the production overlay to the digest staging is running, which Argo CD then syncs. We moved to this after a rebuild picked up a new library version that staging never saw and stalled loan processing for 22 minutes.

The strong answer explains the mechanism, the proof and the reason. An interviewer will likely ask how you check the digest, so be ready with the `kubectl` command.

---

## 10. Try This Today

Practise promotion for free with a local cluster and a public registry.

- **Build:** build a tiny image once and push it to GitHub Container Registry or Docker Hub.
- **Digest:** run `crane digest` or `docker buildx imagetools inspect` on it and note the digest.
- **Two environments:** create `app-staging` and `app-prod` namespaces in a kind cluster, with a Kustomize overlay for each that uses the `digest` field.
- **Promote:** deploy to staging, then run `kustomize edit set image` in the production overlay with the same digest and apply it.
- **Prove it:** print the image of both Deployments with the jsonpath command above and confirm the digests match.

---

## 11. Key Takeaways

- Promotion moves one artifact forward through environments; it never rebuilds it.
- Deploy by digest, because tags can move and the same commit can build differently tomorrow.
- Every environment has a gate, and the gate must check the same digest that will be promoted.
- In GitOps, a promotion is a pull request that changes the next environment's overlay.
- Next up is **Manual Approval**, which covers the human gate before production: who approves, what they check and how to set it up without slowing the team down.
