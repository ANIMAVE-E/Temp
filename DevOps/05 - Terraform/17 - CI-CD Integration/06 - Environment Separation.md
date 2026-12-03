# Environment Separation

*Terraform › CI/CD Integration*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-environment-separation

Aadhya had just joined a digital lending startup in Gurugram as its second platform engineer. Dev, staging and production all lived in one AWS account. One Terraform folder used workspaces to switch between them, production sat in the `default` workspace, and every pipeline used the same IAM access key with `AdministratorAccess`.

To save money, a nightly job destroyed the dev stack at 11 PM. Its script ran `terraform workspace select dev || true`, because the select command failed on new runners until someone created the workspace. One night the dev workspace had been renamed during a cleanup. The select failed, `|| true` hid it, and `terraform destroy -auto-approve` ran against `default`. The production load balancer and ECS services went down for 47 minutes, and about 1,900 loan applications failed. Only `deletion_protection` on the database saved the customer data.

The real bug was not the shell line. It was that a dev job could touch production at all. This topic shows how to make that impossible.

![Map of this topic. At the top is Environment Separation in a black box. Below it, inside a dashed box, are six parts in two rows. Top row: layers of separation, code, state and access, in yellow. Folder layout, directories versus workspaces. State and guard rails, backends and account IDs. Bottom row: one role per environment, OIDC trust policies, in yellow. The pipeline, dev, staging and prod. And interview questions, what they really ask, in grey.](../images/terraform-environment-separation/1796031990262-666539699.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Environment Separation Means

> 💡 **In one line**
> 
> Environment separation means dev, staging and production share the same Terraform modules but have their own state, their own variables, their own credentials and ideally their own cloud accounts, so a run aimed at one environment physically cannot change another.

Most teams start with separation by convention: a folder name, a workspace name, a variable that says `env = "dev"`. Conventions fail the moment a script picks the wrong value. Real separation means the wrong combination fails on its own, because the credentials, the state and the account simply do not match.

You want the code to be the same everywhere, so staging truly tests what production will run. Everything else should be different.

---

## 2. The Layers of Separation

Think of separation as layers. Each one stops a different kind of mistake.

| Layer | Weak setup | Strong setup | Mistake it stops |
|---|---|---|---|
| Code | Copy pasted folders per env | Shared, versioned modules | Staging testing different code from prod |
| Values | Hard coded sizes in main.tf | One tfvars file per environment | Prod sized resources in dev, or the reverse |
| State | Workspaces in one backend | Own bucket or key per environment | One run reading or writing another env's state |
| Credentials | One admin key for everything | One OIDC role per environment | A dev job changing prod |
| Account | All envs in one AWS account | One account per environment | A broad policy or quota hitting every env |
| Pipeline | Anyone runs anything | GitHub environments with rules | Unreviewed changes reaching prod |

![Layout of separated environments from top to bottom. At the top in yellow are shared modules: network, ecs-service and rds. They feed three folders in a row: environments/dev with dev values, environments/staging with staging values, and environments/prod with prod values. Each folder points to its own account below: the dev account with its own state bucket, the staging account with its own state bucket, and the prod account with its own state bucket, in black.](../images/terraform-environment-separation/1796031991191-479043294.png)

*Same modules everywhere. Different values, state and account for each environment.*

---

## 3. Folder Layout: Directories vs Workspaces

The layout most teams settle on is one root folder per environment, each calling the shared modules:

```plaintext
infra/
├── .github/workflows/
│   ├── promote.yml
│   └── terraform-env.yml
├── modules/
│   ├── network/
│   ├── ecs-service/
│   └── rds/
└── environments/
    ├── dev/
    │   ├── main.tf
    │   ├── versions.tf
    │   ├── variables.tf
    │   ├── terraform.tfvars
    │   └── dev.s3.tfbackend
    ├── staging/
    │   └── same five files, staging values
    └── prod/
        └── same five files, prod values
```

*A common layout for environment separation.*

Terraform CLI workspaces look tempting because they need no extra folders. But all workspaces share the same backend and the same credentials, and the active one is invisible in the code. HashiCorp's own documentation says workspaces are not suitable when deployments need separate credentials and access controls.

|  | Directory per environment | CLI workspaces |
|---|---|---|
| Which env am I in | Visible in the path | Hidden, check with `terraform workspace show` |
| Separate credentials | Easy, one role per folder | Hard, same provider config |
| Different resources per env | Natural | Needs conditionals on `terraform.workspace` |
| Code duplication | Small root files, logic in modules | None |
| Good for | Long lived dev, staging, prod | Short lived copies, like per branch test stacks |

---

## 4. Separate State and a Provider Guard Rail

Each environment folder has the same `versions.tf`. The backend block is left empty, and its settings come from a small file per environment. The provider refuses to run in any account except the one that environment expects.

```hcl
terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {}
}

provider "aws" {
  region              = "ap-south-1"
  allowed_account_ids = [var.account_id]

  default_tags {
    tags = {
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}
```

*environments/prod/versions.tf*

```hcl
variable "environment" {
  type = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be dev, staging or prod."
  }
}

variable "account_id" {
  type = string
}

variable "instance_count" {
  type = number
}
```

*environments/prod/variables.tf*

```hcl
environment    = "prod"
account_id     = "333333333333"
instance_count = 6
```

*environments/prod/terraform.tfvars*

```hcl
bucket       = "your-org-tfstate-prod"
key          = "core/terraform.tfstate"
region       = "ap-south-1"
use_lockfile = true
encrypt      = true
```

*environments/prod/prod.s3.tfbackend*

- **backend "s3" {}:** a partial backend. `terraform init -backend-config=prod.s3.tfbackend` fills it in, so each environment points at its own bucket.
- **use_lockfile = true:** native S3 state locking, available since Terraform 1.10, so no DynamoDB table is needed.
- **allowed_account_ids:** if the credentials belong to any other account, the AWS provider stops with an error before it plans anything. This alone would have saved Aadhya's night.
- **validation:** a typo like `environment = "prd"` fails at plan time instead of tagging resources wrongly.
- **default_tags:** every resource gets an Environment tag, which helps cost reports and incident searches.

These files pass `terraform fmt -check` and `terraform validate`. Initialising the prod folder looks like this on a runner; the provider lines are trimmed:

```bash
terraform -chdir=environments/prod init -input=false -backend-config=prod.s3.tfbackend
```

*`-chdir` runs the command inside that folder, and the backend file path is relative to it.*

```plaintext
Initializing the backend...

Successfully configured the backend "s3"! Terraform will automatically
use this backend unless the backend configuration changes.

Terraform has been successfully initialized!
```

---

## 5. Credentials: One OIDC Role per Environment

Folders and state keys stop honest mistakes. Credentials stop all of them. Each AWS account gets a role that GitHub Actions can assume through OIDC, and the trust policy says exactly which GitHub environment may use it.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::333333333333:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub": "repo:your-org/infra:environment:prod"
        }
      }
    }
  ]
}
```

*Trust policy for the Terraform role in the prod account.*

When a job declares `environment: prod`, the OIDC token GitHub issues has a `sub` claim of `repo:your-org/infra:environment:prod`. A dev job's token says `environment:dev`, so STS rejects it for the prod role. And because the GitHub environment can be limited to the `main` branch and gated by reviewers, only reviewed code on `main` ever gets prod credentials.

![Credential flow from top to bottom. A job in the prod environment asks GitHub for a token. The OIDC token has a sub claim that names the environment. AWS STS, in yellow, checks whether the sub matches the trust policy. If yes, the job gets the prod role with temporary credentials, in black. If no, for example a dev job, the result is AccessDenied with no prod access at all, in grey.](../images/terraform-environment-separation/1796031992013-705142067.png)

*The environment name inside the token decides which account a job can reach.*

> **Note**
> 
> Store each role ARN as an environment variable named `AWS_ROLE_ARN` in the matching GitHub environment. The workflow then reads `vars.AWS_ROLE_ARN` and automatically gets the right one.

---

## 6. The Pipeline: One Workflow, Three Environments

A reusable workflow holds the steps once. A caller runs it for dev, then staging, then prod, each with its own environment, folder, state and role. Both files pass `actionlint`.

```yaml
name: terraform-env

on:
  workflow_call:
    inputs:
      env:
        type: string
        required: true

jobs:
  deploy:
    runs-on: ubuntu-24.04
    environment: ${{ inputs.env }}
    concurrency:
      group: terraform-${{ inputs.env }}
      cancel-in-progress: false
    defaults:
      run:
        shell: bash
        working-directory: environments/${{ inputs.env }}
    steps:
      - uses: actions/checkout@v4
      - uses: hashicorp/setup-terraform@v3
        with:
          terraform_version: 1.17.2
          terraform_wrapper: false
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: ${{ vars.AWS_ROLE_ARN }}
          aws-region: ap-south-1
      - run: terraform init -input=false -backend-config=${{ inputs.env }}.s3.tfbackend
      - run: terraform plan -input=false -lock-timeout=5m -out=tfplan
      - run: terraform apply -input=false -lock-timeout=5m tfplan
```

*.github/workflows/terraform-env.yml*

```yaml
name: promote

on:
  push:
    branches: [main]
    paths: ["environments/**", "modules/**"]

permissions:
  contents: read
  id-token: write

jobs:
  dev:
    uses: ./.github/workflows/terraform-env.yml
    with:
      env: dev
  staging:
    needs: dev
    uses: ./.github/workflows/terraform-env.yml
    with:
      env: staging
  prod:
    needs: staging
    uses: ./.github/workflows/terraform-env.yml
    with:
      env: prod
```

*.github/workflows/promote.yml*

- **needs:** staging runs only if dev succeeded, and prod only if staging succeeded, so a broken change stops early.
- **environment: ${{ inputs.env }}:** picks the GitHub environment, which picks the variables, the approval rules and the OIDC subject.
- **concurrency per env:** dev and prod runs never block each other, but two prod runs queue.
- **one job for plan and apply:** fine for dev and staging. For prod, use the separate plan job, job summary and approval gate from the last two topics.

---

## 7. Aadhya's Setup, Rebuilt

Over six weeks Aadhya moved the company to proper separation:

1. Kept production in the existing account and rebuilt dev and staging in two new accounts under AWS Organizations, each with its own state bucket.
2. Split the workspace folder into `environments/dev`, `staging` and `prod`, all calling the same modules.
3. Moved the prod state out of the `default` workspace into its own bucket with `terraform init -migrate-state`.
4. Added `allowed_account_ids` and an `environment` validation to every root module.
5. Deleted the shared admin key and created one OIDC role per account, trusted only by its matching GitHub environment.
6. Replaced the nightly destroy script with a job that has `environment: dev` and can only assume the dev role.

A month later someone copied the nightly job and changed the folder to `environments/prod` by mistake while testing. The job still ran with the dev role, so `terraform init` could not even read the prod state bucket and the run failed in 20 seconds. Nothing in production noticed.

> 💡 **What changed**
> 
> Before, separation was a word in a script. After, it was enforced by AWS itself: a dev job had no credentials for prod, so no typo could reach it. Good separation makes the dangerous mistake impossible, not just unlikely.

---

## 8. Common Myths

**✅ Pros**

- Reality: workspaces share credentials and backend, so they are weak for prod separation.
- Reality: separate state without separate credentials still lets a dev job touch prod.
- Reality: shared modules keep code identical while values stay per environment.
- Reality: separate AWS accounts are free; you pay only for what runs in them.

**❌ Cons**

- Myth: Terraform workspaces are the standard way to separate dev and prod.
- Myth: separate state files alone mean environments are isolated.
- Myth: separate folders mean duplicating all the Terraform code.
- Myth: one account per environment is expensive and only for big companies.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hiding errors with \|\| true | The wrong environment runs silently | Let failures fail; use a folder per env |
| Prod in the default workspace | Anything that forgets to select hits prod | Separate root folders and backends |
| One admin key for all pipelines | Any job can change any environment | One OIDC role per environment |
| Copy pasting resources per env | Environments drift apart over months | Shared modules, values in tfvars |
| No account check in provider | Wrong credentials apply to wrong account | Set `allowed_account_ids` |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you separate dev and prod in Terraform? | Folder per env, shared modules, own state, own role, own account |
| Workspaces or directories? | Workspaces share backend and credentials; directories for long lived envs |
| How do you stop a dev pipeline touching prod? | OIDC trust policy on environment sub claim, separate accounts |
| How do you keep envs consistent? | Same versioned modules, differences only in tfvars |
| What guard rails go in the provider? | allowed_account_ids, default tags, variable validation |

#### A weak answer and a strong one

> We use Terraform workspaces called dev, staging and prod, and select the right one in the pipeline.

> Each environment has its own root folder calling the same versioned modules, its own tfvars and its own S3 backend in its own AWS account. The provider sets allowed_account_ids. CI assumes a different OIDC role per environment, and each trust policy only accepts tokens whose sub names that GitHub environment, so a dev job cannot get prod credentials at all. We moved off workspaces after a failed workspace select ran a destroy against production.

The strong answer shows separation enforced by credentials, not by naming, and ends with a real reason.

---

## 11. Try This Today

This takes about 30 minutes and costs nothing.

- **Layout:** create `environments/dev` and `environments/prod` folders that call one local module holding a `terraform_data` resource.
- **Values:** give each folder its own `terraform.tfvars` and a validated `environment` variable. Run `terraform plan` in each and compare.
- **Break it:** set `environment = "prd"` and watch validation stop the plan.
- **Pipeline:** in a public GitHub repository, create `dev` and `prod` environments and run the two workflows above without the AWS step. Add yourself as a required reviewer on prod.

---

## 12. Key Takeaways

- Keep code the same across environments, and make state, values, credentials and accounts different.
- Prefer one root folder per long lived environment over CLI workspaces.
- Give each environment its own backend file, and set allowed_account_ids in the provider.
- Use one OIDC role per environment, trusted only by the matching GitHub environment.
- Promote changes dev to staging to prod with a reusable workflow and needs.
- Next up is **State Conflicts**, which covers what happens when two runs read or write the same state at once, and how locks and CI concurrency prevent it.
