# Environment Isolation

*CI/CD › CI/CD Best Practices*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-environment-isolation

Sara was a DevOps engineer at an edtech company in Hyderabad that ran online mock tests for engineering entrance exams. Staging and production lived in the same AWS account. They had separate Kubernetes namespaces and separate databases, so everyone felt they were separate. The two databases, however, sat on the same RDS instance, and both deploy jobs used the same IAM access key stored as a repository secret.

One Sunday at 7 PM a developer started a load test against staging with 20,000 virtual users. At the same moment 1.4 lakh students were in a live mock test on production. The shared RDS instance hit 100% CPU, production queries began timing out, and for 38 minutes students saw spinning wheels. About 11,000 attempts had to be cancelled and rescheduled, and support handled over 6,000 tickets. Nothing in staging was technically wrong. Staging was simply allowed to touch production, and that week Sara was asked to make sure it never could again.

![Map of this topic. At the top is Environment Isolation. Below it are six parts: the idea, a mistake stays where it starts. Levels of isolation, from config up to accounts. Separate accounts, with AWS Organizations and cloud projects. Scoped credentials, an OIDC role per environment. State, network and data, nothing shared with prod. And interview questions, what they really ask.](../images/ci-cd-environment-isolation/1796025590673-52461645.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Environment Isolation Means

> 💡 **In one line**
> 
> Environment isolation means dev, staging and production run on separate infrastructure with separate credentials, so a mistake, an overload or a leaked key in one environment has no technical path to affect another.

Earlier in this course you separated environments by configuration: different variables, different secrets, different URLs. That stops the wrong value reaching the wrong place. Isolation goes further and asks a harder question: *if someone in staging does the worst possible thing, can production feel it?*

At Sara's company the honest answer was yes, through a shared database server and a shared key. The goal of this lesson is to make that answer a firm no, enforced by the cloud provider itself and not by people remembering to be careful.

---

## 2. Levels of Isolation

Isolation is not one switch. It is a ladder, and each step removes another way for environments to affect each other.

| Level | What is separate | What can still leak | Typical use |
|---|---|---|---|
| Config only | Variables and secrets | Everything: compute, data, keys | Small side projects |
| Kubernetes namespace | Workloads, quotas, RBAC | Node CPU, cluster upgrades, cluster admin mistakes | dev and test on one cluster |
| Separate cluster or VPC | Compute and network | Account wide IAM, quotas and billing | Staging next to prod in one account |
| Separate cloud account | IAM, quotas, billing, network, data | Only what you deliberately connect | Production at most companies |

On Azure the same boundary is a **subscription**, usually grouped under management groups. On Google Cloud it is a **project**, grouped under folders. The idea is identical: production gets its own top level container for identity, quotas and billing.

> **Note**
> 
> Running every environment on the same RDS instance, the same cluster nodes or the same access key is still shared infrastructure, even when the names say staging and prod.

---

## 3. Separate Accounts with AWS Organizations

AWS Organizations lets one management account own several member accounts, grouped into organisational units (OUs). Service control policies (SCPs) set guardrails for a whole OU, such as blocking regions you never use. AWS Control Tower can automate this account setup if you want a ready made landing zone.

![Account layout from top to bottom. At the top is the AWS Organization with the management account and SCPs, shown in black. Below it is the Workloads OU, guardrails for every environment, in yellow. The OU contains three accounts in one row: the dev account 777788889999, the staging account 444455556666 and the prod account 111122223333. The prod account leads to its own VPC, EKS and RDS, with nothing shared with staging, shown in black.](../images/ci-cd-environment-isolation/1796025591797-576432050.png)

*Each environment is its own account. The only thing they share is the organisation above them.*

```bash
aws organizations list-accounts --query 'Accounts[].[Name,Id]' --output table
```

*Run from the management account. Member accounts cannot list the organisation.*

On Sara's organisation after the change, the output looked like this; your names and IDs will differ.

```plaintext
-----------------------------------
|          ListAccounts           |
+----------------+----------------+
|  examprep-mgmt |  123456789012  |
|  examprep-dev  |  777788889999  |
|  examprep-stg  |  444455556666  |
|  examprep-prod |  111122223333  |
+----------------+----------------+
```

Moving staging into its own account also moved its RDS instance, its VPC and its service quotas. A 20,000 user load test can now only exhaust staging's database.

---

## 4. Credentials Scoped per Environment

Separate accounts mean little if one key can reach all of them. The modern pattern is no stored keys at all. GitHub Actions requests a short lived OpenID Connect (OIDC) token, and each account has a deploy role that trusts only tokens from the matching environment.

```yaml
name: deploy

on:
  push:
    branches: [main]

permissions:
  id-token: write
  contents: read

jobs:
  staging:
    runs-on: ubuntu-24.04
    environment: staging
    steps:
      - uses: actions/checkout@v5
      - uses: aws-actions/configure-aws-credentials@v5
        with:
          role-to-assume: ${{ vars.DEPLOY_ROLE_ARN }}
          aws-region: ap-south-1
      - run: aws sts get-caller-identity
      - run: ./scripts/deploy.sh "${{ vars.CLUSTER_NAME }}"

  production:
    needs: staging
    runs-on: ubuntu-24.04
    environment: production
    steps:
      - uses: actions/checkout@v5
      - uses: aws-actions/configure-aws-credentials@v5
        with:
          role-to-assume: ${{ vars.DEPLOY_ROLE_ARN }}
          aws-region: ap-south-1
      - run: aws sts get-caller-identity
      - run: ./scripts/deploy.sh "${{ vars.CLUSTER_NAME }}"
```

*.github/workflows/deploy.yml*

- **environment:** ties each job to a GitHub environment. DEPLOY_ROLE_ARN and CLUSTER_NAME are environment variables, so the same steps get a different role and cluster in each job.
- **id-token: write:** lets the job request an OIDC token. No access key is stored anywhere.
- **Protection rules:** on the production environment, add required reviewers and allow only the main branch to deploy.

The real lock is in AWS. This trust policy on the production deploy role accepts a token only when it comes from the production environment of one repository.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::111122223333:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com",
          "token.actions.githubusercontent.com:sub": "repo:examprep/exam-portal:environment:production"
        }
      }
    }
  ]
}
```

*Trust policy of the deploy-production role in the prod account*

![Credential flow in two rows. First row: the job runs with environment staging. GitHub issues an OIDC token that names staging in its sub claim. The staging role's trust policy matches it, highlighted in yellow. Second row: the job receives short lived keys for the staging account only. If it tries the prod role, the prod role refuses with AccessDenied, shown in black.](../images/ci-cd-environment-isolation/1796025592979-771662158.png)

*The token says which environment asked. Each account's role decides whether to trust it.*

In the staging job, the identity check prints this:

```plaintext
{
    "UserId": "AROA2EXAMPLE7STAGING:GitHubActions",
    "Account": "444455556666",
    "Arn": "arn:aws:sts::444455556666:assumed-role/deploy-staging/GitHubActions"
}
```

Sara also proved the negative. From the staging job, a deliberate attempt to assume the production role failed:

```bash
aws sts assume-role --role-arn arn:aws:iam::111122223333:role/deploy-production --role-session-name isolation-test
```

```plaintext
An error occurred (AccessDenied) when calling the AssumeRole operation: User: arn:aws:sts::444455556666:assumed-role/deploy-staging/GitHubActions is not authorized to perform: sts:AssumeRole on resource: arn:aws:iam::111122223333:role/deploy-production
```

---

## 5. Separate Terraform State per Environment

If staging and production share one Terraform state file, a `terraform destroy` meant for staging can plan to delete production. Give every environment its own folder, its own state bucket in its own account and its own role.

```plaintext
infra/
  modules/
    platform/
  envs/
    staging/
      main.tf
      terraform.tfvars
    production/
      main.tf
      terraform.tfvars
```

*Shared code lives in modules. Each environment folder is a separate root with separate state.*

```hcl
terraform {
  required_version = ">= 1.10"

  backend "s3" {
    bucket       = "examprep-tfstate-staging"
    key          = "platform/terraform.tfstate"
    region       = "ap-south-1"
    use_lockfile = true
  }
}

provider "aws" {
  region = "ap-south-1"

  assume_role {
    role_arn = "arn:aws:iam::444455556666:role/terraform-staging"
  }

  default_tags {
    tags = {
      environment = "staging"
    }
  }
}
```

*envs/staging/main.tf. use_lockfile enables S3 native state locking, available from Terraform 1.10.*

```bash
terraform -chdir=infra/envs/staging init
terraform -chdir=infra/envs/staging plan -out=staging.tfplan
```

*Every command names its environment folder, so there is no workspace to forget to switch.*

---

## 6. Network and Data Isolation

Accounts separate identity. You still have to keep networks and data apart.

- **No peering into prod:** staging and prod VPCs use different CIDR ranges, such as 10.20.0.0/16 and 10.10.0.0/16, and are not peered or attached to each other through a Transit Gateway.
- **No real customer data in staging:** use synthetic or properly masked data. A staging leak of real phone numbers is still a real breach.
- **Separate DNS and certificates:** staging uses its own subdomain and its own certificates, so a staging app cannot answer for the production domain.
- **Separate observability:** staging alerts go to a staging channel, so the on call engineer is not woken by a load test.

When a small team really must share one Kubernetes cluster between dev and test, at least fence the namespaces. This pair of objects blocks traffic from other namespaces and caps what the namespace can request.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: same-namespace-only
  namespace: staging
spec:
  podSelector: {}
  policyTypes:
    - Ingress
  ingress:
    - from:
        - podSelector: {}
---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: staging-quota
  namespace: staging
spec:
  hard:
    requests.cpu: "8"
    requests.memory: 16Gi
    limits.cpu: "16"
    limits.memory: 32Gi
```

*NetworkPolicy only works when the cluster's network plugin enforces it, for example Calico, Cilium or the Amazon VPC CNI with network policy turned on.*

This is a fence, not a wall. Production should still not share a cluster with anything that a load test or a careless `kubectl delete` can reach.

---

## 7. Sara's Setup, Replayed Properly

Over three weeks Sara moved the company from one shared account to an isolated setup, one step at a time.

1. **Create the organisation:** management, dev, staging and prod accounts under a Workloads OU, with an SCP that allows only the ap-south-1 and us-east-1 regions.
2. **Move staging out:** rebuild staging's VPC, EKS cluster and RDS instance in the staging account with Terraform, using its own state bucket.
3. **Remove stored keys:** delete the shared IAM access key and add an OIDC deploy role in each account, trusting only its own GitHub environment.
4. **Protect production:** require two reviewers and the main branch on the production environment.
5. **Test the negative:** from a staging job, try to assume the production role and confirm AccessDenied.
6. **Rerun the load test:** 20,000 virtual users against staging while production serves a live mock test.

> 💡 **What changed**
> 
> The second load test pushed staging's database to 100% CPU, exactly like before. Production stayed at its usual 35% because there was no longer any shared server, network or key between the two. The mistake could still happen; it just could not travel.

The extra accounts added roughly ₹6,000 a month for a second NAT gateway and a separate small RDS instance. Compared with one cancelled mock test for 11,000 students, the finance team approved it in a day.

---

## 8. Common Myths

**✅ Pros**

- Reality: namespaces share nodes, the control plane and often the same admins, so they are a soft boundary.
- Reality: AWS Organizations and member accounts cost nothing extra; you pay for the resources inside them.
- Reality: isolation is proven by a failing test, such as an AccessDenied from staging to prod.
- Reality: staging should match production in shape, not share production's servers.

**❌ Cons**

- Myth: separate namespaces make staging and production fully isolated.
- Myth: separate accounts are only for large enterprises with big budgets.
- Myth: if the names say staging and prod, the environments are isolated.
- Myth: sharing the production database makes staging more realistic.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| One access key for every environment | A staging leak is a production leak | OIDC roles per account, trusted per environment |
| Two databases on one RDS instance | Staging load slows production | Separate instances in separate accounts |
| One Terraform state for all envs | A staging destroy plans prod deletions | One root folder and state bucket per env |
| Peering staging into the prod VPC | Staging apps can reach prod services | No network path between the two |
| Copying prod data into staging | Real customer data in a weaker environment | Synthetic or masked data |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you isolate staging from production? | Separate accounts or subscriptions, separate network, data and state, scoped credentials |
| Are Kubernetes namespaces enough? | Soft boundary only; NetworkPolicy and quotas help, production deserves its own cluster |
| How does a pipeline get credentials per environment? | OIDC, a role per account, trust policy on the environment sub claim, no stored keys |
| How do you prove isolation? | A negative test: staging identity tries prod and gets AccessDenied |
| What is the cost of full isolation? | Some duplicated infrastructure; weigh it against the blast radius of one incident |

#### A weak answer and a strong one

> We keep staging and production separate by using different namespaces and different environment variables.

> Production lives in its own AWS account under Organizations, with its own VPC, EKS cluster and RDS instance. GitHub Actions uses OIDC, and each account's deploy role trusts only its own environment, so no stored key can cross over. Terraform has a separate state bucket per account. We prove it with a test where the staging job tries to assume the prod role and gets AccessDenied. After we moved, a staging load test at 100% database CPU left production untouched.

The strong answer names concrete boundaries, explains how credentials stay scoped and shows evidence that the isolation really holds.

---

## 11. Try This Today

This exercise costs nothing and needs only a GitHub account and a free public repository.

- **Create two environments:** in your repository settings, add environments named staging and production.
- **Add variables:** give each environment a variable called TARGET with the values staging and production.
- **Protect production:** add yourself as a required reviewer on the production environment.
- **Write a workflow:** two jobs, each with `environment:` set, that run `echo "deploying to ${{ vars.TARGET }}"`, with the production job needing staging.
- **Watch the gate:** push, see staging run straight away, and see production wait for your approval with its own value of TARGET.

If you also have an AWS free tier account, add an OIDC role whose trust policy names your staging environment, and confirm the production job cannot assume it.

---

## 12. Key Takeaways

- Isolation means a mistake or overload in one environment has no technical path to another.
- Separate cloud accounts, subscriptions or projects are the strongest practical boundary for production.
- Use OIDC roles per account that trust only the matching GitHub environment, and store no long lived keys.
- Keep Terraform state, networks and data separate per environment, and never peer staging into prod.
- Prove isolation with a negative test that fails with AccessDenied.
- Next up is **Build Failures**, which opens the troubleshooting module with a calm, repeatable way to find out why a pipeline build broke.
