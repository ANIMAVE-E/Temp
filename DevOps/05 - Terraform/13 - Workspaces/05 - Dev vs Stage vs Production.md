# Dev vs Stage vs Production

*Terraform › Workspaces*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-dev-vs-stage-vs-production

Harsh ran infrastructure for an online grocery company in Ahmedabad that delivered to about 60,000 homes a day. There were three environments on paper. Dev was whatever the developers had last built. Staging was one small server and a single `db.t3.micro` database with 2 GB of test data. Production had eight servers and a Multi-AZ database holding 380 GB of real orders.

On the second evening of the Diwali sale, a release that had sailed through staging added an index to the orders table. On staging it took three seconds. On production the plain `CREATE INDEX` blocked writes to the table for 18 minutes, and about 6,500 orders failed at checkout. The same month the finance team asked why dev cost ₹1.6 lakh, more than staging, when nobody used it after 8 PM.

The environments had the same names as everyone else's. What they did not have was a clear job each, or any rule about how alike they had to be. This topic fixes both.

![Map of this topic. At the top is Dev vs Stage vs Production. Below it are six parts: what each environment is for, build, rehearse and serve. Side by side, comparing size, access and cost. Same shape, other size, one module with three tfvars files. Data per environment, fake, masked and real. Promotion, where one commit moves up. And interview questions, what they really ask.](../images/terraform-dev-vs-stage-vs-production/1796031495043-932239905.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Each Environment Is For

> 💡 **In one line**
> 
> Dev is where engineers build and break things cheaply, staging is a full dress rehearsal that has the same shape as production, and production is the only environment that serves real users and real data.

- **Dev:** fast feedback. Small, cheap, often switched off at night. It is fine for dev to break, and it is fine to rebuild it from scratch.
- **Staging:** the rehearsal. Same architecture, same versions and the same Terraform module as production, with enough data to show how changes behave at scale. Its only job is to catch what dev cannot.
- **Production:** real customers and real money. Changes arrive only through the pipeline, after staging has passed, with an approval.

Some teams add a QA or UAT environment between dev and staging, or call staging pre-prod. The names matter less than the jobs. If two environments do the same job, one of them is wasted money. If no environment does the rehearsal job, production does it for you, in front of customers.

> Staging is not a smaller production. It is production's shape at a smaller size.

---

## 2. Dev, Staging and Production Side by Side

|  | Dev | Staging | Production |
|---|---|---|---|
| Main purpose | Build and try ideas | Rehearse releases and load | Serve real users |
| Who applies Terraform | Engineers and CI | CI only | CI only, after approval |
| Data | Synthetic seed data | Masked copy or prod sized synthetic | Real customer data |
| Architecture | Same module, fewer parts | Same as prod | The reference |
| Size | Smallest that works | Smaller, same shape | Sized for peak traffic |
| Uptime goal | Office hours | Working hours, stable | 24x7 with an SLO |
| Deletion protection | Off | Off | On |
| Alerts | None or chat only | Chat channel | On call paging |

Look at the architecture row. Harsh's staging failed it. A single small database cannot rehearse what a Multi-AZ database with 380 GB will do, so staging said yes to a change that production could not survive.

---

## 3. Same Shape, Different Size

The rule that fixes most environment problems is simple: **all three environments call the same Terraform module, and only the inputs differ.** Same engine version, same instance family and CPU architecture, same Multi-AZ setting between staging and prod, same security groups. Only counts, sizes and safety switches change.

![One module, modules/shop-app, at the top. Below it, in a dashed group, are three environments. dev: t4g.small servers, 1 to 2 of them, and a single AZ database. staging: t4g.medium, 2 to 4, and a Multi-AZ database. prod, highlighted in yellow: m7g.large, 4 to 20, Multi-AZ and protected. At the bottom: same shape everywhere, only sizes and rules differ.](../images/terraform-dev-vs-stage-vs-production/1796031496486-31095680.png)

*One module, three sets of inputs. If the shape differs, staging cannot rehearse.*

All three use Graviton instances, so the same arm64 container image runs everywhere. A team that runs x86 in dev and Graviton in prod has quietly added a difference nobody tested.

---

## 4. Encoding the Differences in Terraform

The module declares exactly which things are allowed to differ. Everything else is fixed inside it.

```hcl
variable "env" {
  type = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.env)
    error_message = "env must be dev, staging or prod."
  }
}

variable "instance_type" {
  type = string
}

variable "asg" {
  type = object({
    min = number
    max = number
  })
}

variable "db" {
  type = object({
    instance_class          = string
    storage_gb              = number
    multi_az                = bool
    backup_retention_period = number
    deletion_protection     = bool
  })
}
```

*modules/shop-app/variables.tf. The validation block rejects any env name outside the three.*

```hcl
resource "aws_db_instance" "orders" {
  identifier                  = "orders-${var.env}"
  engine                      = "postgres"
  engine_version              = "16"
  instance_class              = var.db.instance_class
  allocated_storage           = var.db.storage_gb
  multi_az                    = var.db.multi_az
  backup_retention_period     = var.db.backup_retention_period
  deletion_protection         = var.db.deletion_protection
  skip_final_snapshot         = var.env != "prod"
  final_snapshot_identifier   = var.env == "prod" ? "orders-prod-final" : null
  username                    = "orders_admin"
  manage_master_user_password = true
}
```

*The engine and version are fixed in the module, so no environment can drift to another version. manage_master_user_password keeps the password in AWS Secrets Manager instead of in state.*

Each environment folder then holds only its values. This is `envs/prod/terraform.tfvars`:

```hcl
env           = "prod"
instance_type = "m7g.large"
asg           = { min = 4, max = 20 }

db = {
  instance_class          = "db.r7g.xlarge"
  storage_gb              = 500
  multi_az                = true
  backup_retention_period = 14
  deletion_protection     = true
}
```

| Input | dev | staging | prod |
|---|---|---|---|
| instance_type | t4g.small | t4g.medium | m7g.large |
| asg min to max | 1 to 2 | 2 to 4 | 4 to 20 |
| db.instance_class | db.t4g.micro | db.t4g.large | db.r7g.xlarge |
| db.storage_gb | 20 | 500 | 500 |
| db.multi_az | false | true | true |
| db.backup_retention_period | 1 | 7 | 14 |
| db.deletion_protection | false | false | true |

Staging gets the same 500 GB as production on purpose. Storage size changes how long migrations, backups and restores take, which is exactly what Harsh needed staging to show.

#### Keeping dev cheap

```hcl
resource "aws_autoscaling_schedule" "night_stop" {
  count                  = var.env == "dev" ? 1 : 0
  scheduled_action_name  = "dev-night-stop"
  autoscaling_group_name = aws_autoscaling_group.app.name
  min_size               = 0
  max_size               = 0
  desired_capacity       = 0
  recurrence             = "0 20 * * MON-FRI"
  time_zone              = "Asia/Kolkata"
}

resource "aws_autoscaling_schedule" "morning_start" {
  count                  = var.env == "dev" ? 1 : 0
  scheduled_action_name  = "dev-morning-start"
  autoscaling_group_name = aws_autoscaling_group.app.name
  min_size               = var.asg.min
  max_size               = var.asg.max
  desired_capacity       = var.asg.min
  recurrence             = "0 9 * * MON-FRI"
  time_zone              = "Asia/Kolkata"
}
```

*Dev servers run 9 AM to 8 PM on weekdays, about 55 of the 168 hours in a week. The count makes these exist only in dev.*

---

## 5. Data in Each Environment

Data is where environments differ the most, and where mistakes cost the most.

- **Dev:** synthetic seed data from a script, a few thousand rows. Safe to share with anyone on the team.
- **Staging:** either a masked copy of production, where names, phones and addresses are replaced, or synthetic data generated at production volume. Refreshed on a schedule so it does not go stale.
- **Production:** real customer data, reachable only by the app and a small set of audited roles.

Never copy raw production data into dev or staging. Under India's Digital Personal Data Protection Act, 2023, careless copies of customer data are a legal risk as well as a security one. A masked copy gives staging the same volume and shape without the personal details.

> **Note**
> 
> What staging needs from data is the size and the distribution: how many rows, how big the largest tables are, how skewed the values are. It almost never needs a real customer's name.

---

## 6. Promotion: How One Change Moves Up

A change should reach production as the **same commit** that passed dev and staging, applied by the same pipeline. Nobody runs `terraform apply` on production from a laptop.

![Promotion in two rows. First row, left to right: merge to main, one commit. Apply to dev, with smoke tests. Apply to staging, highlighted in yellow, with prod sized data and a load test. Second row: an approval gate, highlighted in yellow, with a reviewer on the prod environment. Then apply to prod with the same commit and the same module.](../images/terraform-dev-vs-stage-vs-production/1796031499435-421481551.png)

*Each environment is a gate. Only a commit that passed the one before it moves on.*

```yaml
name: infra-promote

on:
  push:
    branches: [main]
    paths: ["infra/**"]

permissions:
  id-token: write
  contents: read

jobs:
  dev:
    uses: ./.github/workflows/tf-apply.yml
    with:
      env: dev
  staging:
    needs: dev
    uses: ./.github/workflows/tf-apply.yml
    with:
      env: staging
  prod:
    needs: staging
    uses: ./.github/workflows/tf-apply.yml
    with:
      env: prod
```

*.github/workflows/infra-promote.yml. needs makes each environment wait for the one before it.*

```yaml
name: tf-apply

on:
  workflow_call:
    inputs:
      env:
        type: string
        required: true

permissions:
  id-token: write
  contents: read

jobs:
  apply:
    runs-on: ubuntu-latest
    environment: ${{ inputs.env }}
    defaults:
      run:
        working-directory: infra/envs/${{ inputs.env }}
    steps:
      - uses: actions/checkout@v4
      - uses: aws-actions/configure-aws-credentials@v4
        with:
          role-to-assume: ${{ vars.TF_ROLE_ARN }}
          aws-region: ap-south-1
      - uses: hashicorp/setup-terraform@v3
      - run: terraform init -input=false
      - run: terraform plan -input=false -out=tfplan
      - run: terraform apply -input=false tfplan
```

*.github/workflows/tf-apply.yml. Each GitHub environment holds its own TF_ROLE_ARN, and the prod environment has a required reviewer, so the prod job waits for approval.*

> 💡 **Promote, do not rebuild**
> 
> If production needs a change that staging never saw, that is not a production fix, it is an untested release. Put it through the same path, even when it is urgent; the path just needs to be fast.

---

## 7. Harsh's Environments, Done Properly

After Diwali, Harsh spent three weeks reshaping the environments.

1. **One module:** moved all app infrastructure into `modules/shop-app`, called by `envs/dev`, `envs/staging` and `envs/prod`.
2. **Staging reshaped:** Multi-AZ, the same Postgres 16 engine, 500 GB of storage and a masked copy of production refreshed every month.
3. **Dev trimmed:** night and weekend schedules, smaller instances and a single AZ database.
4. **Promotion pipeline:** one workflow applies dev, then staging, then prod after a reviewer approves.
5. **Migration rule:** every schema change runs on staging first with timings recorded, and indexes on large tables use `CREATE INDEX CONCURRENTLY`.
6. **Tags:** `default_tags` with `Environment` on every resource, so the bill splits cleanly.

Three months later a migration on staging took 14 minutes, and the team saw it before customers did. They rewrote it to run in batches and shipped it on a Tuesday with zero downtime. Dev now costs about ₹55,000 a month, roughly a third of before.

---

## 8. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: staging should match production's shape; only its size is smaller.
- Reality: dev can be switched off at night, and nobody loses anything.
- Reality: staging needs prod sized data, but masked, never raw.
- Reality: production changes arrive through the pipeline, never by hand.

**❌ Cons**

- Myth: staging is just a smaller, simpler copy that saves money.
- Myth: every environment must run 24x7 to be useful.
- Myth: copying the real production database into staging is the best test.
- Myth: a quick manual apply on prod is fine when it is urgent.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Different architecture in staging | Changes pass staging and fail in prod | Same module, same engine, same Multi-AZ setting |
| Tiny staging data | Migrations look instant until prod | Masked or synthetic data at prod volume |
| Dev running all night | Bills grow with nobody using it | Scheduled scale to zero outside office hours |
| Separate code per environment | Fixes land in one copy only | One module, values in tfvars per env |
| Deletion protection off in prod | One bad destroy deletes the database | Turn it on for prod through the module input |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why have dev, staging and prod? | Each has a job: build, rehearse, serve; staging catches what dev cannot |
| How alike should staging be to prod? | Same shape and versions, smaller size, prod sized data |
| How do you vary envs in Terraform? | One module, per env tfvars, validation on inputs |
| What data goes in staging? | Masked or synthetic at prod volume, never raw customer data |
| How does a change reach prod? | Same commit through dev and staging, then approval, via CI |

#### A weak answer and a strong one

> Dev is for developers, staging is for testing and prod is live. Staging is a smaller copy of prod.

> Dev is cheap and disposable, staging rehearses production and prod serves users. All three call one Terraform module, and only tfvars change: counts, sizes, backups and deletion protection. Staging keeps the same architecture, engine version and data volume, using a masked copy. A change moves as one commit through dev and staging, then a reviewer approves the prod job. That setup caught a 14 minute migration before it reached customers.

The strong answer gives each environment a job, explains what must match and what may differ, and shows how it is enforced in code and in the pipeline.

---

## 10. Try This Today

This exercise is free and runs on your laptop with local state and the built in `terraform_data` resource.

- **Module:** create `modules/app` with the `env` variable and its validation block from section 4, plus a `terraform_data` resource whose input is a map of size settings.
- **Three folders:** create `envs/dev`, `envs/staging` and `envs/prod`, each calling the module with its own `terraform.tfvars`.
- **Break the rule:** set `env = "qa"` in one folder and run `terraform plan` to see the validation error.
- **Compare:** apply all three and run `terraform output` in each. Write down which values differ and confirm the shape is the same.

---

## 11. Key Takeaways

- Dev builds, staging rehearses, production serves; each environment needs a clear job.
- Staging must match production's shape and versions; only its size is smaller.
- Use one module for all environments and keep only values in each env's tfvars.
- Give staging masked or synthetic data at production volume, never raw customer data.
- Promote the same commit through dev and staging to prod with an approval, and switch dev off at night.
- Next up is **Secret Management**, which shows how to keep passwords, keys and tokens out of your Terraform code and state.
