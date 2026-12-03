# Terraform in GitHub Actions

*Terraform › CI/CD Integration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-in-github-actions

Kartik was one of four platform engineers at an edtech startup in Pune that ran online exams for coaching institutes. All the AWS infrastructure lived in Terraform, which sounded mature. In practice, each engineer ran `terraform apply` from their own laptop, with long lived AWS access keys sitting in `~/.aws/credentials`. One of those keys was 400 days old.

On a Tuesday evening a teammate applied from a branch that was three weeks behind `main`. Terraform did exactly what that old code said: it removed a security group rule that a newer change had added for the exam database. For 25 minutes, 1,800 students in a live mock test saw a spinning wheel. Nobody had reviewed the plan, because nobody else ever saw it. In the postmortem Kartik wrote one action item in bold: *no more applies from laptops*. This lesson is how that action item became a working pipeline.

![Map of this topic. A black header node, Terraform in GitHub Actions, points to six parts. Plan on pull request, posted for review. OIDC to AWS, no stored access keys. Apply on merge, behind an approval. The workflow file, every line explained. Guard rails, locking and concurrency. Interview questions, what they really ask.](../images/terraform-terraform-in-github-actions/1796030956696-888770890.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Terraform in GitHub Actions Means

> 💡 **In one line**
> 
> Terraform in GitHub Actions means a workflow file in your repository runs `terraform plan` on every pull request so people can review the exact changes, and runs `terraform apply` only after the change is merged and approved, using short lived cloud credentials instead of anyone's laptop.

GitHub Actions is the CI/CD service built into GitHub. A workflow is a YAML file under `.github/workflows/`. It reacts to events such as `pull_request` and `push`, and runs jobs on a fresh virtual machine called a runner. Terraform does not care where it runs. Moving it from a laptop to a runner changes who can trigger it, which code it runs, and which credentials it uses.

The common pattern is simple: **plan on pull request, apply on merge**. Everything else in this lesson is about doing that pattern safely.

---

## 2. Why Laptop Applies Break Down in a Team

| Laptop apply | Pipeline apply |
|---|---|
| Runs whatever branch is checked out locally | Runs only the code merged into main |
| Plan is seen by one person | Plan is posted on the pull request for everyone |
| Long lived access keys on every laptop | Short lived credentials through OIDC |
| Terraform version differs per machine | One pinned version in the workflow |
| No record of who applied what | Every run is logged with commit, author and time |
| Two people can apply at the same time | Concurrency group and state lock allow one at a time |

Kartik's outage came from the first row. The fix was not more careful engineers. The fix was making the merged code the only code that ever reaches production.

---

## 3. The Shape of the Workflow

![Two rows of the Terraform workflow. Top row: a pull request is opened with a change under infra, the plan job runs fmt, validate and plan, highlighted in yellow, and the plan is posted as a comment so reviewers read the diff. An arrow goes down to the second row: the pull request is merged to main and the push event fires, the production environment asks its reviewers for approval, highlighted in yellow, and the apply job updates AWS, shown in black as the final outcome.](../images/terraform-terraform-in-github-actions/1796030957724-676812606.png)

*Plan is cheap and runs on every pull request. Apply is rare and waits for a human.*

- **Plan job:** triggered by `pull_request`. It checks formatting, validates the code, runs a plan and posts the result as a comment. It uses a role that can read infrastructure but not change it.
- **Apply job:** triggered by `push` to `main`, which is what a merge produces. It is tied to a GitHub *environment* called `production`, so it can wait for named reviewers before it starts.
- **Separate roles:** the plan role and the apply role are different AWS IAM roles. A pull request from any branch can never get write access to production.

---

## 4. Connecting to AWS With OIDC, Not Access Keys

Storing `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` as repository secrets works, but those keys never expire and can leak through logs or a compromised action. The better way is **OpenID Connect (OIDC)**. GitHub signs a short token for each job, and AWS trades it for temporary credentials.

![OIDC flow in two rows. Top row: the job asks for a token, which needs the id-token write permission. GitHub signs a JWT whose sub claim holds the repository and environment. AWS STS checks the trust policy, highlighted in yellow. Second row: STS returns temporary credentials that expire in about an hour, and Terraform runs as the assumed role, shown in black as the outcome.](../images/terraform-terraform-in-github-actions/1796030960034-363669881.png)

*No secret is stored anywhere. Each job proves who it is and gets credentials that expire.*

First, register GitHub as an identity provider in your AWS account. This is a one time setup, usually done by an admin:

```bash
aws iam create-open-id-connect-provider \
  --url https://token.actions.githubusercontent.com \
  --client-id-list sts.amazonaws.com
```

*Creates the IAM OIDC identity provider for GitHub Actions in your account.*

Then each IAM role gets a trust policy that says exactly which repository and which context may assume it. This is the trust policy for the apply role:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub": "repo:edtech-org/platform-infra:environment:production"
        }
      }
    }
  ]
}
```

*The sub condition only matches jobs that run in the production environment of this one repository.*

The `sub` claim is the important part. A job that uses `environment: production` gets a subject like `repo:edtech-org/platform-infra:environment:production`. A pull request job gets `repo:edtech-org/platform-infra:pull_request`. So the plan role trusts the pull request subject, the apply role trusts only the production environment subject, and a random branch cannot reach either one by accident.

> **Note**
> 
> Pull requests from forks do not get an OIDC token by default, so the plan job cannot reach AWS for them. For a private infrastructure repository that is usually what you want.

---

## 5. The Complete Workflow File

Kartik's team keeps Terraform code under `infra/`, with state in S3. Since Terraform 1.10 the S3 backend can lock state with a lock file in the same bucket, so a DynamoDB table is no longer needed:

```hcl
terraform {
  required_version = ">= 1.10"

  backend "s3" {
    bucket       = "edtech-tfstate-prod"
    key          = "platform/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

*infra/backend.tf. use_lockfile stops two runs from writing the state at the same time.*

Here is the whole workflow at `.github/workflows/terraform.yml`. It passes `actionlint` cleanly.

```yaml
name: terraform

on:
  pull_request:
    branches: [main]
    paths: ["infra/**"]
  push:
    branches: [main]
    paths: ["infra/**"]

permissions:
  id-token: write
  contents: read
  pull-requests: write

concurrency:
  group: terraform-prod
  cancel-in-progress: false

env:
  TF_IN_AUTOMATION: "true"
  TF_INPUT: "0"

defaults:
  run:
    working-directory: infra

jobs:
  plan:
    if: github.event_name == 'pull_request'
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: "1.17.2"
          terraform_wrapper: false
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/gha-terraform-plan
          aws-region: ap-south-1
      - run: terraform fmt -check -recursive
      - run: terraform init
      - run: terraform validate -no-color
      - name: terraform plan
        run: |
          set +e
          terraform plan -no-color -detailed-exitcode -out=tfplan > plan.txt 2>&1
          code=$?
          set -e
          cat plan.txt
          if [ "$code" -eq 1 ]; then exit 1; fi
      - name: comment the plan on the pull request
        env:
          GH_TOKEN: ${{ github.token }}
          PR: ${{ github.event.pull_request.number }}
        run: |
          {
            echo "### Terraform plan for infra"
            echo "~~~"
            tail -c 60000 plan.txt
            echo "~~~"
          } > comment.md
          gh pr comment "$PR" --body-file comment.md

  apply:
    if: github.event_name == 'push'
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: "1.17.2"
          terraform_wrapper: false
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: arn:aws:iam::123456789012:role/gha-terraform-apply
          aws-region: ap-south-1
      - run: terraform init
      - run: terraform plan -no-color -out=tfplan
      - run: terraform apply -no-color tfplan
```

*Plan on pull requests, apply on merges to main, OIDC for AWS.*

#### What each part does

- **paths:** the workflow only runs when files under `infra/` change, so a README edit does not start a plan.
- **permissions:** `id-token: write` lets the job request the OIDC token. `pull-requests: write` lets it post the comment. Everything else stays read only.
- **concurrency:** all runs share the group `terraform-prod`, so only one runs at a time. `cancel-in-progress: false` matters: cancelling an apply halfway can leave resources half created.
- **TF_IN_AUTOMATION and TF_INPUT:** the first trims hints meant for humans from the output. `TF_INPUT=0` makes Terraform fail fast instead of waiting forever for typed input.
- **terraform_wrapper: false:** setup-terraform normally wraps the binary to capture outputs. Turning it off gives plain exit codes, which our script reads.
- **-detailed-exitcode:** plan exits with 0 when nothing changes, 2 when there are changes and 1 on error. The script fails the step only on 1.
- **gh pr comment:** the GitHub CLI is preinstalled on GitHub hosted runners. The `tail -c 60000` keeps the comment under GitHub's size limit for very large plans.
- **Apply job:** runs a fresh plan on the merged code and applies that saved plan file. Applying a saved plan never prompts, so no `-auto-approve` is needed.

---

## 6. Reading a Run

This is what the plan step prints in the Actions log for a pull request that lets the app servers reach a new Redis cache. The same text lands in the pull request comment. IDs are from Kartik's account; yours will differ.

```plaintext
Initializing the backend...
Successfully configured the backend "s3"! Terraform will automatically
use this backend unless the backend configuration changes.
...
aws_security_group.app: Refreshing state... [id=sg-0a71c39e5d2b84f10]
aws_db_instance.exams: Refreshing state... [id=db-exams-prod]

Terraform will perform the following actions:

  # aws_security_group_rule.redis_from_app will be created
  + resource "aws_security_group_rule" "redis_from_app" {
      + from_port                = 6379
      + protocol                 = "tcp"
      + source_security_group_id = "sg-0a71c39e5d2b84f10"
      + to_port                  = 6379
      + type                     = "ingress"
      ...
    }

Plan: 1 to add, 0 to change, 0 to destroy.

Saved the plan to: tfplan
```

After the merge and the approval, the apply job prints this:

```plaintext
Acquiring state lock. This may take a few moments...
aws_security_group_rule.redis_from_app: Creating...
aws_security_group_rule.redis_from_app: Creation complete after 1s [id=sgrule-1938274650]
Releasing state lock. This may take a few moments...

Apply complete! Resources: 1 added, 0 changed, 0 destroyed.
```

Notice the lock lines. If someone had run Terraform against the same state at that moment, this run would have stopped with a lock error instead of corrupting the state.

---

## 7. Kartik's Outage, Replayed Properly

Three weeks after the new pipeline went live, the same kind of mistake came back. A teammate opened a pull request from an old branch to change an instance type.

1. **The pull request opens:** the plan job runs automatically in about 90 seconds.
2. **The comment shows the truth:** `Plan: 0 to add, 1 to change, 1 to destroy`. The destroy is the exam database security group rule.
3. **Review catches it:** Kartik asks why a database rule is being removed. The branch is rebased on main.
4. **New plan:** the comment now reads `0 to add, 1 to change, 0 to destroy`.
5. **Merge and approve:** the apply job waits for one reviewer in the production environment, then applies.
6. **Audit trail:** the run page records the commit, the approver and the full log.

> 💡 **What changed**
> 
> The engineer made the same mistake as before. The difference is that the plan became visible to the whole team before anything touched AWS, and the only path to production was merged, reviewed code.

---

## 8. Common Myths

**✅ Pros**

- Reality: OIDC needs no stored secret at all, and credentials expire on their own.
- Reality: plan should run on every pull request; it is the review, not a formality.
- Reality: a GitHub environment with required reviewers gives a real human gate before apply.
- Reality: GitHub hosted runners are free for public repositories and include free minutes for private ones.

**❌ Cons**

- Myth: you must store AWS access keys as GitHub secrets.
- Myth: running plan in CI is optional if people run it locally.
- Myth: automation means applies happen with nobody watching.
- Myth: you need a paid CI server to run Terraform in a pipeline.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Apply job with no branch or event condition | A feature branch push applies straight to production | Gate apply on push to main and an environment |
| One IAM role for plan and apply | Any pull request can change production | A read focused plan role and a separate apply role |
| Using cancel-in-progress: true | A new push kills an apply halfway | Keep cancel-in-progress false for Terraform |
| Not pinning the Terraform version | A new release changes behaviour overnight | Set terraform_version and required_version |
| Treating exit code 2 as failure | Every plan with changes shows a red cross | Fail only on exit code 1 with -detailed-exitcode |
| Uploading the plan file publicly | Saved plans can contain secret values | Keep plan files short lived and private |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How would you run Terraform in GitHub Actions? | Plan on pull_request with a comment, apply on push to main, environment approval |
| How does the pipeline authenticate to AWS? | OIDC, id-token write, AssumeRoleWithWebIdentity, trust policy on the sub claim |
| How do you stop two applies at once? | Concurrency group in the workflow plus state locking in the backend |
| What does -detailed-exitcode give you? | 0 no changes, 1 error, 2 changes present |
| Why re-plan in the apply job? | Main may have moved since the pull request plan; apply what was actually merged |

#### A weak answer and a strong one

> We add terraform apply -auto-approve to a GitHub Actions workflow and store the AWS keys as secrets.

> Plan runs on every pull request with a read focused IAM role through OIDC, and the plan is posted as a comment for review. Apply runs only on a push to main, inside a production environment that needs an approver, with a separate role whose trust policy matches only that environment. A concurrency group and S3 state locking make sure only one run touches state. At my last team this caught a stale branch that would have deleted a database rule.

The strong answer covers triggers, credentials, approvals and locking, and it ends with a real story the interviewer can dig into.

---

## 11. Try This Today

Build the pipeline without touching any cloud account, in about 30 minutes, using a free public repository.

- **Create:** a repository with an `infra/main.tf` that uses only the `random` provider, for example a `random_pet` resource. No credentials needed.
- **Add:** the workflow above, removing the AWS step and the backend so state stays local on the runner.
- **Open a pull request:** that changes the `length` of the random_pet and watch the plan comment appear.
- **Make an environment:** called production under Settings, Environments, add yourself as a required reviewer, merge, and approve the apply.
- **Break it on purpose:** by adding badly formatted code and confirm `terraform fmt -check` fails the job.

---

## 12. Key Takeaways

- Plan on pull request, apply on merge to main: merged code is the only code that reaches production.
- OIDC replaces stored access keys, and the trust policy's sub condition decides which jobs get which role.
- Use separate plan and apply roles, and put apply behind a GitHub environment with reviewers.
- A concurrency group with cancel-in-progress false, plus S3 state locking, keeps runs one at a time.
- -detailed-exitcode lets scripts tell no changes, changes and errors apart.
- Next up is **Terraform in Jenkins**, which builds the same plan, review and apply flow with a Jenkinsfile for teams that already run Jenkins.
