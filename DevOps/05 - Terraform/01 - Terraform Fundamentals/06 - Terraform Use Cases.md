# Terraform Use Cases

*Terraform › Terraform Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-terraform-use-cases

Aadhya was a platform engineer at a lending software company in Hyderabad with about 60 engineers. Every time a team wanted a new microservice, the same dance began. One ticket to create a GitHub repository with branch rules, another for an S3 bucket, another for an IAM role, one more for a DNS record in Cloudflare, and a last one for a log group. Eleven tickets across four teams, and on average six working days before a developer could deploy a hello world.

This quarter the roadmap had nine new services. That was almost two months of waiting spread across teams. On top of that, 14 developers shared a single staging environment, so testing one feature often meant breaking someone else's. Aadhya's manager asked a simple question: "We use Terraform for EC2. Can it fix any of this?" Aadhya was not sure. Most people think of Terraform as a tool for servers, and that is only the first use case.

![Map of this topic. A black header node reads Terraform Use Cases and points to six parts in a dashed box. Cloud foundations, VPCs, subnets and IAM. Pull request environments, create, test and destroy. Kubernetes clusters, EKS, AKS and GKE. Self service modules, a new service in one pull request. Beyond one cloud, DNS, GitHub and SaaS. And interview questions, what they really ask.](../images/terraform-terraform-use-cases/1796031993712-159690626.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Terraform Is Actually Used For

> 💡 **In one line**
> 
> Terraform can manage anything that has an API and a Terraform provider, so teams use the same plan and apply workflow for cloud networks, Kubernetes clusters, DNS, GitHub repositories, monitoring and many other services.

Terraform core does not know what an EC2 instance or a DNS record is. **Providers** do. A provider is a plugin that translates resource blocks into API calls for one service. The public Terraform Registry lists thousands of them, from the big clouds to tools like Cloudflare, GitHub, Datadog and PagerDuty.

![Terraform core, which handles plan, state and the dependency graph, is shown in black at the top. It connects to three groups of providers: cloud providers such as aws, azurerm and google; platform providers such as kubernetes and helm; and SaaS providers such as cloudflare, github and datadog. All three point to a yellow node: each provider calls its own API, with the same workflow for all.](../images/terraform-terraform-use-cases/1796031994562-566470983.png)

*One workflow, many providers. Learning plan and apply once pays off everywhere.*

So the real question is not "can Terraform do this?" but "should this thing be long lived, reviewed and repeatable?" If yes, it is usually a good Terraform use case.

---

## 2. Cloud Foundations: Networks, Accounts and Access

The most common use case, and where most teams start, is the base layer every app sits on: VPCs, subnets, route tables, NAT gateways, IAM roles and policies. These change rarely but matter enormously, so having them reviewed in Git is a big win.

```hcl
resource "aws_vpc" "main" {
  cidr_block           = "10.20.0.0/16"
  enable_dns_hostnames = true

  tags = {
    Name = "lending-prod"
  }
}

resource "aws_subnet" "private" {
  for_each = {
    a = { az = "ap-south-1a", cidr = "10.20.1.0/24" }
    b = { az = "ap-south-1b", cidr = "10.20.2.0/24" }
  }

  vpc_id            = aws_vpc.main.id
  availability_zone = each.value.az
  cidr_block        = each.value.cidr

  tags = {
    Name = "lending-prod-private-${each.key}"
  }
}
```

*`for_each` creates one subnet per entry in the map, so adding a third zone is one more line.*

Running `terraform plan` on a fresh account shows exactly what will be created. The summary on a real run of this file is short.

```plaintext
  # aws_subnet.private["a"] will be created
  # aws_subnet.private["b"] will be created
  # aws_vpc.main will be created

Plan: 3 to add, 0 to change, 0 to destroy.
```

The same pattern scales up to AWS Organizations accounts, Azure management groups and Google Cloud projects. Larger companies keep this foundation in its own repository with stricter review, because a mistake there affects every team.

---

## 3. Kubernetes Clusters and Where Terraform Stops

Terraform is the usual way to create managed Kubernetes clusters: Amazon EKS on AWS, AKS on Azure and GKE on Google Cloud. It creates the cluster, the node groups, the IAM roles they need and the network around them. Many teams use the community `terraform-aws-modules/eks/aws` module instead of writing every resource by hand.

Once Terraform has built an EKS cluster, you connect to it with the AWS CLI and kubectl.

```bash
aws eks update-kubeconfig --region ap-south-1 --name lending-prod
kubectl get nodes
```

```plaintext
NAME                                         STATUS   ROLES    AGE   VERSION
ip-10-20-1-84.ap-south-1.compute.internal    Ready    <none>   14m   v1.34.2-eks-3f1a8c2
ip-10-20-2-117.ap-south-1.compute.internal   Ready    <none>   14m   v1.34.2-eks-3f1a8c2
```

The node names and version on your cluster will differ. The important part is the split of responsibilities.

| Layer | Usually managed by | Why |
|---|---|---|
| VPC, subnets, IAM, the EKS cluster itself | Terraform | Long lived infrastructure that changes rarely |
| Cluster add ons like an ingress controller | Terraform with the helm provider, or GitOps | Either works; pick one and stick to it |
| Your application Deployments | Helm, Argo CD or Flux | They change many times a day and need rollouts |
| Secrets values | A secrets manager | Values in Terraform end up stored in the state file |

---

## 4. Beyond One Cloud: DNS, GitHub and SaaS Tools

This is the use case that answered Aadhya's question. The same Terraform project can manage a Cloudflare DNS record and a GitHub repository next to AWS resources.

```hcl
provider "cloudflare" {}

provider "github" {
  owner = var.github_org
}

resource "cloudflare_dns_record" "orders_api" {
  zone_id = var.zone_id
  name    = "orders-api.example.in"
  type    = "CNAME"
  content = "orders-alb-1234567890.ap-south-1.elb.amazonaws.com"
  ttl     = 1
  proxied = true
}

resource "github_repository" "orders" {
  name       = "orders-service"
  visibility = "private"
  has_issues = true
  auto_init  = true
}

resource "github_branch_protection" "orders_main" {
  repository_id = github_repository.orders.node_id
  pattern       = "main"

  required_pull_request_reviews {
    required_approving_review_count = 1
  }
}
```

*The Cloudflare provider reads its token from `CLOUDFLARE_API_TOKEN` and the GitHub provider from `GITHUB_TOKEN`, so no secret is written in the file. In Cloudflare, a `ttl` of 1 means automatic.*

Now branch protection, DNS and repository settings are reviewed like any other change. When someone asks why `main` on a repository needs one approval, the answer is in Git. Teams also manage Datadog monitors, PagerDuty schedules, Grafana dashboards and Okta groups the same way.

> **Note**
> 
> Multi cloud works the same way. Two provider blocks, such as aws and google, in one configuration are enough to manage both clouds with one workflow. Each provider still uses that cloud's own resource types, so the code is not portable between clouds.

---

## 5. Short Lived Environments per Pull Request

The shared staging problem has a common fix: give each pull request its own small copy of the stack, then delete it. Terraform **workspaces** let one configuration keep separate state for each copy, and `terraform.workspace` gives each copy unique names.

```hcl
locals {
  env = terraform.workspace
}

resource "aws_s3_bucket" "uploads" {
  bucket        = "lending-uploads-${local.env}"
  force_destroy = true

  tags = {
    Environment = local.env
  }
}
```

*`force_destroy = true` lets Terraform delete the bucket even if test files are inside. Use it only for throwaway environments.*

The CI pipeline runs these commands when a pull request opens and when it closes.

```bash
terraform workspace select -or-create pr-482
terraform apply -auto-approve

terraform destroy -auto-approve
terraform workspace select default
terraform workspace delete pr-482
```

*`-or-create` selects the workspace or creates it if it does not exist yet.*

```bash
terraform workspace list
```

```plaintext
  default
  pr-479
* pr-482
```

![Lifecycle of a pull request environment in two rows. Top row: a PR is opened for a new feature, CI picks workspace pr-482, and terraform apply builds a small stack, highlighted in yellow. Bottom row: tests and QA run on its own URL, the PR is closed and CI runs destroy, and finally the workspace is deleted with nothing left to pay, shown in black.](../images/terraform-terraform-use-cases/1796031995605-153366043.png)

*Each pull request gets its own stack for a few hours, then it disappears.*

This works well for stateless pieces like buckets, queues and small containers. Shared, expensive things like the main database usually stay single, with each environment getting its own schema or test data instead.

---

## 6. Use Cases at a Glance, and Where Terraform Is the Wrong Tool

| Job | Good fit for Terraform? | Better tool if not |
|---|---|---|
| VPCs, subnets, IAM, managed databases | Yes, the core use case | Not needed |
| EKS, AKS, GKE clusters and node groups | Yes | Not needed |
| DNS, CDN, GitHub settings, monitors | Yes, through their providers | Not needed |
| Per pull request environments | Yes, with workspaces or separate state | Not needed |
| Installing packages inside a server | No | Ansible, cloud-init or a baked image |
| Deploying app versions many times a day | No | Helm, Argo CD or your CI pipeline |
| Database schema migrations | No | Flyway, Liquibase or the app's migration tool |
| One time data fixes or restarts | No | A script or runbook |

A simple rule: Terraform is for things that should exist and keep a known shape. Things that happen, such as deploys, migrations and restarts, belong to other tools.

---

## 7. Aadhya's Onboarding, Replayed

Aadhya wrapped the eleven tickets into one module, `modules/service`, that creates a GitHub repository with branch protection, an S3 bucket, an IAM role, a CloudWatch log group and a Cloudflare DNS record. A team asking for a new service now adds one block.

```hcl
module "orders_service" {
  source = "./modules/service"

  name    = "orders"
  team    = "payments"
  domain  = "orders-api.example.in"
  zone_id = var.zone_id
  target  = "orders-alb-1234567890.ap-south-1.elb.amazonaws.com"
}
```

The plan for that pull request lists everything the eleven tickets used to cover.

```plaintext
  # module.orders_service.aws_cloudwatch_log_group.app will be created
  # module.orders_service.aws_iam_role.app will be created
  # module.orders_service.aws_s3_bucket.data will be created
  # module.orders_service.cloudflare_dns_record.api will be created
  # module.orders_service.github_branch_protection.main will be created
  # module.orders_service.github_repository.repo will be created

Plan: 6 to add, 0 to change, 0 to destroy.
```

1. **Developer opens a pull request** with the new module block.
2. **CI runs plan** and posts the six resources as a comment.
3. **The platform team reviews** one plan instead of eleven tickets.
4. **Merge applies it** in a few minutes, across AWS, Cloudflare and GitHub.
5. **The developer deploys** the same afternoon.

Over the quarter, all nine new services went live this way. Onboarding dropped from six working days to about 25 minutes, and the per pull request environments ended the fights over shared staging.

> 💡 **The real shift**
> 
> Terraform did not just create servers faster. It turned a chain of tickets across four teams into one reviewed change, because every system involved had a provider and an API.

---

## 8. Common Myths

**✅ Pros**

- Reality: Terraform manages anything with a provider, including DNS, GitHub, monitoring and identity tools.
- Reality: multi cloud is possible, but each cloud uses its own resource types, so code is not copy paste portable.
- Reality: Terraform builds clusters well, while app deployments usually belong to Helm or GitOps tools.
- Reality: workspaces and small modules make short lived environments cheap and routine.

**❌ Cons**

- Myth: Terraform is only for creating virtual machines.
- Myth: one Terraform file can deploy the same resources to any cloud unchanged.
- Myth: Terraform should manage everything, including every app release.
- Myth: test environments must be shared because creating them is too slow.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deploying app versions with Terraform | Slow, risky applies many times a day | Let Terraform build the platform and Helm or Argo CD deploy apps |
| Putting the foundation and every app in one state | Every plan is slow and one mistake can hit everything | Split state by layer, such as network, cluster and services |
| Writing API tokens into provider blocks | Secrets end up in Git | Use environment variables like CLOUDFLARE_API_TOKEN and GITHUB_TOKEN |
| Forgetting to destroy pull request environments | Dozens of forgotten stacks on the bill | Run destroy in CI when the PR closes |
| Writing scripts for a service that already has a provider | Untracked changes Terraform cannot plan | Search the Terraform Registry first |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where have you used Terraform? | Concrete layers: network, IAM, clusters, DNS, plus a measurable result |
| What is a provider? | A plugin that maps resources to one service's API; thousands exist in the Registry |
| Would you deploy apps with Terraform? | Usually no; Terraform for the platform, Helm or GitOps for releases |
| How do you build per PR environments? | Workspaces or separate state, unique names, destroy on close |
| Can Terraform do multi cloud? | Yes, with several providers, but resources are cloud specific |

#### A weak answer and a strong one

> Terraform is used to create servers on AWS and other clouds.

> We used Terraform for three layers. The foundation layer had VPCs and IAM, the platform layer built EKS, and a service module created a GitHub repository, an S3 bucket, an IAM role and a Cloudflare record for each new microservice. That cut onboarding from days of tickets to one pull request. App releases stayed in Argo CD, because they change many times a day.

The strong answer shows range, a clear boundary for where Terraform stops, and a result someone can ask about.

---

## 11. Try This Today

Try a non cloud use case for free with a GitHub account. Create a fine grained personal access token that can administer repositories, then export it with `export GITHUB_TOKEN=your_token`. Save this as `main.tf` in an empty folder and replace the owner with your username.

```hcl
terraform {
  required_providers {
    github = {
      source  = "integrations/github"
      version = "~> 6.0"
    }
  }
}

provider "github" {
  owner = "your-github-username"
}

resource "github_repository" "lab" {
  name        = "terraform-lab"
  description = "Created by Terraform"
  visibility  = "private"
  auto_init   = true
}
```

- **Create:** run `terraform init` and `terraform apply`, then open your GitHub profile and find the new private repository.
- **Change:** set `description` to something new and run `terraform plan`. It shows an in place update.
- **Drift:** change the description on github.com by hand and run `terraform plan` again to see Terraform notice.
- **Clean up:** run `terraform destroy`, which deletes the repository, then revoke the token.

---

## 12. Key Takeaways

- Terraform manages anything with an API and a provider, not only virtual machines.
- Cloud foundations such as VPCs, subnets and IAM are the most common starting point.
- Terraform builds Kubernetes clusters well, while app deployments usually belong to Helm or GitOps tools.
- Providers for Cloudflare, GitHub, Datadog and others let one pull request cover several systems.
- Workspaces make short lived pull request environments cheap, as long as CI destroys them on close.
- Next up is **Terraform Workflow**, which walks through write, init, plan and apply step by step, and what each command really does.
