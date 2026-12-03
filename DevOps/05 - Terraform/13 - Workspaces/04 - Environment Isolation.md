# Environment Isolation

*Terraform › Workspaces*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-environment-isolation

Esha was the only platform engineer at a health insurance startup in Pune that processed claims for about 140 partner hospitals. The Terraform setup looked tidy: one folder, one S3 state bucket and three workspaces called `dev`, `staging` and `prod`, all in one AWS account. Switching between them took one command, and the team loved how simple it was.

On the last working day of the month, hospitals uploaded claims in a rush. At 8:40 PM the production Auto Scaling group tried to add servers and kept failing with `VcpuLimitExceeded`. A developer had started a load test in the `dev` workspace that afternoon with 60 `c5.2xlarge` instances, 480 vCPUs, and the account's On-Demand quota was 512. Production could not grow. For 25 minutes about 9,000 claims sat in a queue while hospital billing desks called the support line.

The audit the next week found more. Fourteen people with dev access could also read the prod state file, which held the database password in plain text. The workspaces had kept the state files apart. Nothing else had been kept apart at all.

![Map of this topic. At the top is Environment Isolation. Below it are six parts: what isolation means, mistakes stay put. What workspaces share, access, quotas and network. Four layers, from state up to account. Separate state, a folder per environment. Accounts and roles, pinned account IDs and OIDC. And interview questions, what they really ask.](../images/terraform-environment-isolation/1796031326398-425924743.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Environment Isolation Means

> 💡 **In one line**
> 
> Environment isolation means a mistake, a leak or a spike of load in one environment cannot reach another, because each one has its own state, its own access rules, its own network and ideally its own cloud account.

Isolation is not one switch. It is a set of walls, and each wall stops a different kind of accident. A separate state file stops one apply from overwriting another environment's records. It does nothing to stop a developer's credentials from deleting a production database, or a dev load test from eating a shared quota.

The question to ask is simple: if the worst thing happens in dev today, what in production can it touch? For Esha's team the honest answer was nearly everything except the state file.

> Isolation is measured by blast radius, not by how many folders you have.

---

## 2. What Workspaces Isolate, and What They Do Not

In the previous topic you switched workspaces and saw that only the active state changes. That is exactly the amount of isolation workspaces give you.

![One folder with two workspaces at the top, using the same code and the same backend. Below it, in a dashed group, are the dev state with its own key and the prod state with its own key, highlighted in yellow. Below that, in grey, is what is still shared: bucket access, credentials, account quotas and the network.](../images/terraform-environment-isolation/1796031327218-846738898.png)

*Workspaces split the state and nothing else. Everything below the line is still shared.*

| Thing | Separate per workspace? | What it means in practice |
|---|---|---|
| State file | Yes | dev apply cannot overwrite prod records |
| Code | No | A bug merged for dev is also in prod's next plan |
| State bucket access | No | Anyone who reads dev state can read prod state |
| Cloud credentials | No | Your shell decides the account, not the workspace |
| Service quotas | No | Quotas are per account and Region, so envs compete |
| Network | Only if your code makes separate VPCs | Nothing stops shared security groups |

HashiCorp's own documentation says CLI workspaces are not a suitable isolation mechanism when environments need separate credentials and access controls. That is the case for almost every production system.

---

## 3. The Four Layers of Isolation

Think of isolation as four layers. Each one costs a bit more effort and stops a bigger class of mistakes.

| Layer | What it stops | How you set it up with Terraform |
|---|---|---|
| State | One apply changing another env's records | Separate root folder and backend key or bucket per env |
| Access | Dev users or tools changing prod | Separate IAM roles, prod applies only from CI |
| Network | Dev traffic reaching prod databases | Separate VPCs with non overlapping CIDRs and no peering |
| Account | Shared quotas, mixed bills, wide blast radius | One AWS account per env under AWS Organizations |

Here is how the common setups compare. Esha's team was in the first column.

|  | Workspaces, one account | Folders, one account | Folders, one account per env |
|---|---|---|---|
| State kept apart | Yes | Yes | Yes |
| Who can apply to prod | Anyone with bucket access | Can be limited with IAM | Only the prod CI role |
| Quotas shared | Yes | Yes | No |
| Cost per env on the bill | Only through tags | Only through tags | One line per account |
| Setup effort | Lowest | Medium | Highest, once |

---

## 4. Separate State per Environment

The first wall is a separate root folder per environment. The shared logic moves into a module, and each folder only says which version of the world it wants.

```plaintext
infra/
  modules/
    claims-app/
      main.tf
      variables.tf
      outputs.tf
  envs/
    dev/
      backend.tf
      main.tf
    staging/
      backend.tf
      main.tf
    prod/
      backend.tf
      main.tf
```

*One module, three thin root folders. Each folder has its own backend and its own state.*

```hcl
terraform {
  backend "s3" {
    bucket       = "claims-tfstate-prod"
    key          = "claims-app/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

*envs/prod/backend.tf. The bucket lives in the prod account, so dev credentials cannot even list it.*

Because the bucket name is in the folder, there is no select step to forget. You cannot be in the wrong environment without being in the wrong folder, and the folder name is right there in your prompt.

---

## 5. Separate Credentials and Accounts

The bigger walls are access and account. Each environment gets its own AWS account under AWS Organizations, and the provider refuses to run against any other account.

![Account layout. At the top is the AWS Organization, with SCPs and a bill per account. Below it, in a dashed group, are three accounts: the dev account with its own bucket and role, the staging account with its own bucket and role, and the prod account, highlighted in yellow, where only the CI role can apply. At the bottom: a mistake in dev stops at the account boundary.](../images/terraform-environment-isolation/1796031327905-852922491.png)

*Separate accounts give each environment its own quotas, bill, roles and state.*

```hcl
provider "aws" {
  region              = "ap-south-1"
  allowed_account_ids = ["333333333333"]

  default_tags {
    tags = {
      Environment = "prod"
      ManagedBy   = "terraform"
    }
  }
}

module "claims_app" {
  source        = "../../modules/claims-app"
  env           = "prod"
  vpc_cidr      = "10.30.0.0/16"
  instance_type = "m6i.large"
  min_size      = 3
}
```

*envs/prod/main.tf. allowed_account_ids makes plan fail if the credentials belong to any other account.*

Dev uses `10.10.0.0/16` and staging `10.20.0.0/16`, so the ranges never overlap and nobody confuses one network for another in routes or logs. Production credentials do not live on laptops at all. The prod role trusts only the GitHub Actions job that runs in the protected `prod` environment, which needs a reviewer's approval.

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
          "token.actions.githubusercontent.com:sub": "repo:claims-team/infra:environment:prod"
        }
      }
    }
  ]
}
```

*Trust policy of the terraform-deploy role in the prod account. Only jobs in the prod environment of that repo can assume it.*

> **Note**
> 
> A separate account also gives production its own Service Quotas. A dev load test can hit the dev account's vCPU limit as hard as it likes, and production's limit does not move.

---

## 6. Proving the Isolation Works

Walls you never test are walls you only hope for. Esha now checks them from a dev role every quarter. The outputs below are from AWS CLI v2 on a laptop; IDs are placeholders.

```bash
aws sts get-caller-identity
```

*Who am I, and in which account?*

```plaintext
{
    "UserId": "AROAEXAMPLEDEVROLE123:esha",
    "Account": "111111111111",
    "Arn": "arn:aws:sts::111111111111:assumed-role/dev-engineer/esha"
}
```

```bash
aws s3 ls s3://claims-tfstate-prod/
```

*Try to read the prod state bucket with dev credentials.*

```plaintext
An error occurred (AccessDenied) when calling the ListObjectsV2 operation: Access Denied
```

*Good. Dev credentials cannot see prod state, so they cannot see its secrets either.*

The third check is `terraform plan` inside `envs/prod` with the same dev credentials. It should stop at `terraform init`, because the backend bucket is out of reach, and even with a copied state it would stop at the provider, because the account is not in `allowed_account_ids`.

> 💡 **Isolation as a test, not a promise**
> 
> Pick the most dangerous thing a dev role could do to production, such as reading prod state or deleting a prod bucket, and try it from a dev role. If it works, you have found your next piece of work before an incident finds it for you.

---

## 7. Esha's Setup, Done Properly

Esha rebuilt the layout over two weeks, one environment at a time, starting with dev.

1. **Accounts:** kept the old account as prod and created new dev and staging accounts under AWS Organizations, each with its own state bucket.
2. **Folders:** moved shared code into `modules/claims-app` and created `envs/dev`, `envs/staging` and `envs/prod`.
3. **State moves:** rebuilt dev and staging from code in their new accounts, and copied the prod workspace state into `envs/prod` with `terraform state pull` and `terraform state push`, adding `moved` blocks until plan showed no changes.
4. **Guards:** added `allowed_account_ids` and `default_tags` to every provider block.
5. **Access:** developers got roles in dev and read only roles in staging; prod applies run only from GitHub Actions through OIDC with a reviewer.
6. **Secrets:** the database password moved out of plain Terraform variables, with proper secret handling planned next.

At the next month end, the same developer ran an even bigger load test in dev and hit the dev account's vCPU limit. Production scaled from 3 to 11 servers without a single failed launch, and the claims queue never went above 200.

---

## 8. Common Myths

**✅ Pros**

- Reality: workspaces separate state only; access, quotas and network stay shared.
- Reality: separate AWS accounts are the strongest and clearest boundary on AWS.
- Reality: quotas are per account and Region, so envs in one account compete.
- Reality: allowed_account_ids stops a plan in the wrong account before any change.

**❌ Cons**

- Myth: dev, staging and prod workspaces are fully isolated from each other.
- Myth: a separate VPC is enough to keep production safe from dev.
- Myth: a dev load test can never affect production capacity.
- Myth: you will always notice if your shell points at the wrong account.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One state bucket for all envs | Dev access means reading prod secrets in state | Separate bucket per env, ideally per account |
| Same CIDR in every VPC | Peering or VPN later is impossible or confusing | Plan non overlapping ranges like 10.10, 10.20, 10.30 |
| Prod credentials on laptops | One stolen laptop can change production | Apply prod only from CI with OIDC and approval |
| No allowed_account_ids | Wrong profile plans against the wrong account | Pin the account ID in every provider block |
| Never testing the walls | You learn about gaps during an incident | Try prod actions from a dev role on a schedule |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Do workspaces isolate environments? | Only state; access, quotas, network and code are shared |
| How would you isolate prod? | Own folder, backend, account and role; CI only applies |
| Why separate AWS accounts? | Own quotas, bill, IAM boundary and smaller blast radius |
| How do you stop a wrong account apply? | allowed_account_ids in the provider, plus role per env |
| How do you prove isolation? | Try reading prod state or changing prod from a dev role |

#### A weak answer and a strong one

> We have dev, staging and prod workspaces, so they are isolated.

> Workspaces only separate state. For real isolation I use one root folder and backend per environment, separate AWS accounts under Organizations so quotas and IAM are apart, non overlapping VPC ranges, and allowed_account_ids in each provider. Prod applies only from CI through an OIDC role with approval. In my last team a dev load test used up a shared vCPU quota, and moving prod to its own account fixed that for good.

The strong answer separates the layers, names real controls, and ties them to a failure the candidate has seen.

---

## 11. Try This Today

You can practise the folder layout for free on your laptop with the built in `terraform_data` resource and local state.

- **Build:** create `envs/dev` and `envs/prod`, each with a `terraform_data` resource whose `input` is the env name, and a local backend with its own `path`.
- **Apply both:** run `terraform init` and `terraform apply` in each folder, then `terraform destroy` in dev only.
- **Check:** run `terraform state list` in prod and confirm its resource is still tracked.
- **Cloud bonus:** on an AWS free tier account, run `aws sts get-caller-identity` and add `allowed_account_ids` with a wrong ID to see plan refuse.

---

## 12. Key Takeaways

- Isolation means a mistake or spike in one environment cannot reach another.
- Workspaces separate state only; credentials, bucket access, quotas and network stay shared.
- Use a root folder and backend per environment, with shared logic in modules.
- Separate AWS accounts give production its own quotas, IAM boundary and bill.
- Pin allowed_account_ids, apply prod only from CI, and test the walls from a dev role.
- Next up is **Dev vs Stage vs Production**, which compares what each environment is for and how their sizes, data and rules should differ.
