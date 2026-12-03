# Reusable Workflows

*CI/CD › GitHub Actions*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-reusable-workflows

Anaya was a platform engineer at a logistics company in Gurugram. The company ran 23 microservices, each in its own GitHub repository, and each repository had its own copy of a 140 line `deploy.yml`. The copies had started life identical. Two years later, no two were the same: different Node versions, different Docker tags, and three repositories that skipped tests entirely.

Then the security team asked for one change: stop using long lived AWS access keys in CI and switch to OpenID Connect roles. Anaya raised 23 pull requests. Eighteen were merged in a week. Five sat in review queues, and those five services kept long lived keys for three more weeks. When an audit found them, Anaya spent a weekend chasing owners for approvals.

The real problem was not the keys. It was 23 copies of the same logic. GitHub Actions has a feature built for exactly this, **reusable workflows**, and this lesson follows how Anaya used it to turn 23 copies into one.

![Map of this topic. A black header node reads Reusable Workflows and points to six parts. What they are, one workflow with many callers. Secrets and permissions, what crosses the boundary. The called workflow, its inputs, secrets and outputs. Versus composite actions, jobs or steps. The caller, which uses it at the job level. Interview questions, what they really ask.](../images/ci-cd-reusable-workflows/1796023455206-808747775.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Reusable Workflow Is

> 💡 **In one line**
> 
> A reusable workflow is a normal GitHub Actions workflow file with an `on: workflow_call` trigger, so other workflows can run its jobs by referencing it with `uses`, passing inputs and secrets, and reading its outputs.

Two roles matter. The **called workflow** holds the shared jobs and declares what it accepts. The **caller workflow** lives in each service repository and calls the shared file in a single job. When the shared file changes, every caller picks up the change on its next run, as long as it points to a branch or a moved tag.

A called workflow can live in the same repository, for example `./.github/workflows/build-push.yml`, or in a central repository such as `cargoline/platform-workflows` that the whole organisation calls.

> Copying a workflow feels quick on day one. On day five hundred it means 23 pull requests for one fix.

---

## 2. Writing the Called Workflow

Anaya created a repository called `platform-workflows` and added this file at `.github/workflows/build-push.yml`. It tests the service, builds the Docker image and pushes it to Amazon ECR using an OIDC role instead of stored keys.

```yaml
name: Build and push

on:
  workflow_call:
    inputs:
      service:
        description: Service name, also the ECR repository name
        required: true
        type: string
      node-version:
        required: false
        type: string
        default: "24"
    secrets:
      AWS_ROLE_ARN:
        required: true
    outputs:
      image-tag:
        description: Tag of the image that was pushed
        value: ${{ jobs.build.outputs.image-tag }}

permissions:
  contents: read
  id-token: write

jobs:
  build:
    runs-on: ubuntu-latest
    outputs:
      image-tag: ${{ steps.meta.outputs.tag }}
    steps:
      - uses: actions/checkout@v5
      - uses: actions/setup-node@v5
        with:
          node-version: ${{ inputs.node-version }}
          cache: npm
      - run: npm ci
      - run: npm test
      - id: meta
        run: echo "tag=${GITHUB_SHA::12}" >> "$GITHUB_OUTPUT"
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: ${{ secrets.AWS_ROLE_ARN }}
          aws-region: ap-south-1
      - id: ecr
        uses: aws-actions/amazon-ecr-login@v2
      - uses: docker/setup-buildx-action@v3
      - uses: docker/build-push-action@v6
        with:
          context: .
          push: true
          tags: ${{ steps.ecr.outputs.registry }}/${{ inputs.service }}:${{ steps.meta.outputs.tag }}
```

*One file holds the whole build. Callers only say which service they are and pass the role ARN.*

- **on.workflow_call:** the trigger that makes the file callable. A file can also keep other triggers like `workflow_dispatch`.
- **inputs:** typed parameters, each `string`, `number` or `boolean`, with optional defaults. Read them with the `inputs` context.
- **secrets:** named secrets the caller must pass. Read them with `secrets.AWS_ROLE_ARN`.
- **outputs:** values the caller can read later. Each one maps to a job output inside this file.
- **permissions:** the GITHUB_TOKEN scopes this workflow needs. `id-token: write` lets it request an OIDC token for AWS.

---

## 3. Calling It From a Service Repository

Each service repository now needs only a short workflow. This is the one for the tracking API.

```yaml
name: CI

on:
  push:
    branches: [main]
  pull_request:

jobs:
  build:
    permissions:
      contents: read
      id-token: write
    uses: cargoline/platform-workflows/.github/workflows/build-push.yml@v1
    with:
      service: tracking-api
    secrets:
      AWS_ROLE_ARN: ${{ secrets.AWS_ROLE_ARN }}

  report:
    needs: build
    runs-on: ubuntu-latest
    steps:
      - run: echo "Pushed image tag ${{ needs.build.outputs.image-tag }}"
```

*The build job has no runs-on and no steps. It points at the shared file with uses and fills in its inputs.*

Notice that `uses` sits at the job level, not inside `steps`. A caller job can only have a few keys: `name`, `uses`, `with`, `secrets`, `strategy`, `needs`, `if`, `permissions` and `concurrency`. Adding `runs-on` or `steps` to it is an error.

![How one call runs, in two rows. Top row from left to right: the caller job in black, with uses, with and secrets. Then workflow_call in yellow, which checks inputs and secrets. Then the called jobs, which run on their own runners with their own steps. Bottom row from left to right: workflow outputs, mapped from job outputs. Then the needs context in yellow, needs.build.outputs. Then the next caller job in black, which uses the image tag.](../images/ci-cd-reusable-workflows/1796023456042-413894738.png)

*Inputs flow down into the called workflow. Outputs flow back up through the needs context.*

After a push, `gh run view` in the service repository shows the called job nested under the caller job's name. Your IDs and times will differ.

```plaintext
✓ main CI · 19802231457
Triggered via push about 3 minutes ago

JOBS
✓ build / build in 2m48s (ID 56789012345)
✓ report in 4s (ID 56789012399)

For more information about a job, try: gh run view --job=<job-id>
```

The `report` job log then prints a line such as `Pushed image tag 3f9a1c2b7d4e`, the first 12 characters of the commit SHA.

#### Calling it once per service with a matrix

Inside a monorepo, a matrix on the caller job runs the reusable workflow several times. Here the file sits in the same repository, so a local path works.

```yaml
jobs:
  build:
    strategy:
      matrix:
        service: [tracking-api, billing-api, notify-worker]
    permissions:
      contents: read
      id-token: write
    uses: ./.github/workflows/build-push.yml
    with:
      service: ${{ matrix.service }}
    secrets: inherit
```

*secrets: inherit passes every secret the caller can see, which is convenient inside one organisation.*

---

## 4. Secrets, Permissions and Environments

A reusable workflow runs in the context of the caller. The `github` context, such as the repository and the commit SHA, belongs to the caller. Some things, though, do not cross the boundary on their own.

- **Secrets:** are not passed automatically. Pass each one under `secrets:`, or use `secrets: inherit` when caller and called workflow are in the same organisation or enterprise.
- **env variables:** set at the workflow level in the caller are not passed down. Use inputs for anything the called workflow needs.
- **Permissions:** the called workflow can keep or reduce the GITHUB_TOKEN scopes the caller grants, never raise them. That is why the caller job above also grants `id-token: write`.
- **Environments:** secrets that belong to a GitHub environment cannot be passed by the caller. Put `environment: production` on a job inside the called workflow, and that job reads the environment's secrets and waits for its required reviewers.
- **Nesting:** a reusable workflow can call another one, but GitHub caps both the nesting depth and the number of reusable workflows in a single run. Check the current limits in the GitHub docs before designing deep chains, and keep yours shallow.

> **Note**
> 
> If the called workflow asks for `id-token: write` and the caller grants only `contents: read`, the run fails before any job starts. The error names the job and the missing permission, so read it carefully instead of adding broad permissions everywhere.

---

## 5. Reusable Workflows Versus Composite Actions

Composite actions also remove duplication, so teams often mix the two up. The question is how big the shared piece is.

![Choosing what to build. A black node at the top: shared CI logic, what do you reuse? It splits into two yellow nodes. A few steps inside an existing job leads to a composite action, defined in action.yml with runs composite. Whole jobs with runners, secrets and environments leads to a reusable workflow, defined with on: workflow_call.](../images/ci-cd-reusable-workflows/1796023456874-715532430.png)

*Share steps with a composite action. Share whole jobs with a reusable workflow.*

|  | Reusable workflow | Composite action |
|---|---|---|
| Shares | One or more complete jobs | A group of steps |
| Called with | uses at the job level | uses inside steps |
| Chooses its runner | Yes, each job sets runs-on | No, runs on the caller's runner |
| Secrets | Declared and passed explicitly or inherited | Passed in as plain inputs |
| Environments and approvals | Yes, on its own jobs | No |
| Logs | Each job and step shown separately | Shown inside one step of the caller |
| Typical use | Standard build, scan and deploy pipeline | Set up a toolchain, log in to a registry |

---

## 6. Versioning and Sharing Across the Organisation

Callers choose which version of the shared file to run with the part after `@`. The choice decides how changes roll out.

| Reference | Example | When to use it |
|---|---|---|
| Branch | @main | Internal testing only; every push changes every caller |
| Major tag | @v1 | Most callers; you move v1 to each compatible release |
| Exact tag | @v1.3.0 | Teams that want to upgrade on purpose |
| Commit SHA | @a1b2c3d... (full 40 characters) | Strictest pinning, common for third party workflows |

Anaya released versions from the `platform-workflows` repository like this.

```bash
git tag -a v1.3.0 -m "Build with OIDC role and Buildx"
git push origin v1.3.0
git tag -fa v1 -m "v1 now points to v1.3.0" "v1.3.0^{}"
git push origin v1 --force
```

*Tag the release, then move the major tag so every @v1 caller picks it up on the next run.*

If the shared repository is private or internal, other repositories cannot call it until you allow it. In the shared repository go to **Settings**, then **Actions**, then **General**, and under **Access** allow repositories in the organisation to use its workflows.

---

## 7. Anaya's Rollout, Replayed Properly

1. **Extract:** Anaya compared all 23 copies and moved the common build into `build-push.yml` with two inputs and one secret.
2. **Share:** the platform repository allowed access from organisation repositories and tagged `v1.0.0` and `v1`.
3. **Migrate:** each service replaced 140 lines with an 18 line caller. Two pilot services ran for a week first.
4. **Secure:** the OIDC switch landed in `v1.1.0`. Moving the `v1` tag rolled it out to all 23 services the same day.
5. **Protect:** a CODEOWNERS file in the platform repository made the platform team review every change to shared workflows.
6. **Verify:** Anaya searched the organisation for `aws-access-key-id` in workflow files and found zero matches.

> 💡 **What changed**
> 
> The build steps were almost the same as before. What changed was that they now lived in one place, so one reviewed pull request and one tag move updated every service at once.

Three months later the security team asked for container image scanning in every pipeline. Anaya added one job to the shared file, released `v1.4.0`, moved `v1`, and all 23 services were scanning by the evening. Nobody had to chase a single review queue.

---

## 8. Common Myths

**✅ Pros**

- Reality: reusable workflows can live in the same repository and be called with a local path.
- Reality: secrets are passed explicitly or with secrets: inherit, and never leak to unrelated repositories.
- Reality: pinning to a tag or SHA lets each team upgrade on its own schedule.
- Reality: matrix, needs and if all work on a caller job.

**❌ Cons**

- Myth: reusable workflows only make sense across many repositories.
- Myth: a reusable workflow can read all of the caller's secrets automatically.
- Myth: a change to the shared file breaks every caller at once, no matter what.
- Myth: you lose matrix and job dependencies when you call a reusable workflow.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Calling a reusable workflow inside steps | The workflow fails to parse | Put uses at the job level |
| Adding runs-on to the caller job | GitHub rejects the job as invalid | Let the called workflow choose runners |
| Expecting caller env values to pass down | The called workflow sees empty values | Pass them as inputs |
| Granting fewer permissions than the called workflow needs | The run fails before any job starts | Grant the same scopes on the caller job |
| Pointing every caller at @main | One bad merge breaks every service | Release tags and move a major tag after testing |

---

## 10. Interview Questions on This Topic

Platform and senior DevOps interviews often ask how you would standardise CI across many repositories, and this is the expected answer.

| Question | What a strong answer includes |
|---|---|
| What makes a workflow reusable? | on: workflow_call with typed inputs, secrets and outputs |
| How do you call one? | uses at the job level with owner/repo/path@ref or a local path, plus with and secrets |
| How do secrets reach it? | Passed one by one or with secrets: inherit; environment secrets via environment on its jobs |
| Reusable workflow or composite action? | Whole jobs with runners and environments versus steps inside a job |
| How do you roll out changes safely? | Version tags, pilot callers, a moving major tag and CODEOWNERS review |

#### A weak answer and a strong one

> Reusable workflows let you reuse YAML so you do not repeat yourself.

> A reusable workflow uses on: workflow_call to declare typed inputs, required secrets and outputs. Service repositories call it at the job level with uses and a version tag. I built one for 23 services that tests, builds and pushes to ECR with an OIDC role. Callers grant id-token: write because the called workflow can only reduce permissions. We release with semantic tags and move v1, so the OIDC switch reached every service in a day instead of three weeks.

The strong answer covers the trigger, how callers reference it, a permissions detail most people miss, and a real rollout result.

---

## 11. Try This Today

This takes about 25 minutes and is free on a public repository.

- **Create:** a public repository with a small Node project and a `.github/workflows/test.yml` that has `on: workflow_call`, one string input for the Node version and one job that runs `npm test`.
- **Call it:** from a second workflow in the same repository with `uses: ./.github/workflows/test.yml`, once with Node 22 and once with Node 24 using a matrix.
- **Add an output:** that returns the short commit SHA, and print it from a later job using `needs`.
- **Break it:** add `runs-on` to the caller job, push, and read the error GitHub shows.

---

## 12. Key Takeaways

- A reusable workflow is a workflow with on: workflow_call that other workflows run with uses at the job level.
- It declares typed inputs, required secrets and outputs; callers fill them with with and secrets.
- Caller env values do not pass down, and the called workflow can only reduce token permissions.
- Use reusable workflows for whole jobs and composite actions for groups of steps.
- Version shared workflows with tags, test with pilot callers, and protect them with CODEOWNERS.
- Next up is **Jenkins Architecture**, which explains how the Jenkins controller, agents and executors work together to run pipelines on infrastructure you manage yourself.
