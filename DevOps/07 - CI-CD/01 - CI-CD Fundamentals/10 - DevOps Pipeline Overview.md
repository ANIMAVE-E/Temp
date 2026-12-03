# DevOps Pipeline Overview

*CI/CD › CI/CD Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-devops-pipeline-overview

Ruhi joined a food delivery company in Hyderabad as its first platform engineer. The company was proud of its Jenkins pipeline: every merge to `main` was built, tested and packaged in 12 minutes. On paper, they had done DevOps. Yet the head of product kept asking the same question in every review: why does a small feature still take six weeks to reach customers?

In Ruhi's second week, the order service started returning errors at 8:15 PM, right in the dinner rush. Nobody noticed. There was no alert, and the first sign was a flood of angry customer tweets at about 11 PM. Nearly 3 hours of failed orders had cost the company an estimated ₹9 lakh. The next morning, Ruhi asked the developers for a new test environment to reproduce the bug and was told to raise a ticket with the operations team. The usual wait was five working days. The pipeline was fast. Everything around it was slow.

![Map of this topic. In the centre is DevOps Pipeline Overview. Around it are six parts: the eight phases, from plan to monitor. Where CI/CD sits, the automated middle. Infrastructure as code, environments on demand. Monitoring, closing the loop. Value stream, finding the slow part. And interview questions, what they really ask.](../images/ci-cd-devops-pipeline-overview/1796024326412-824351133.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the DevOps Pipeline Is

> 💡 **In one line**
> 
> The DevOps pipeline is the full end to end flow of work, from an idea in the backlog through code, build, test, release, deploy, operations and monitoring, with feedback returning to planning, and CI/CD is the automated middle part of it.

Over the last few topics, you have looked closely at CI/CD: integration, delivery, deployment and the lifecycle of a single change. This topic zooms out. A business does not care how fast Jenkins runs. It cares how long an idea takes to reach customers and how quickly problems are spotted and fixed. That full journey is the DevOps pipeline.

You will often see it drawn as the DevOps infinity loop, with development phases on the left half and operations phases on the right. The shape matters: the work never really ends, it just goes round again with better information.

---

## 2. The Eight Phases

Most diagrams use eight phases. Each phase answers one question for the team.

| Phase | Question it answers | Common tools |
|---|---|---|
| Plan | What should we build next, and why? | Jira, Linear, Azure Boards, GitHub Issues |
| Code | How do we write and review it together? | Git, GitHub, GitLab, Bitbucket |
| Build | Does it compile and package? | Maven, Gradle, npm, Docker |
| Test | Does it work and is it safe? | JUnit, pytest, Playwright, Semgrep |
| Release | Which exact version are we shipping? | Container registries, artifact repositories |
| Deploy | How does it reach each environment? | GitHub Actions, GitLab CI, Jenkins, Argo CD |
| Operate | Is the infrastructure running and scaling? | Terraform, Ansible, Kubernetes, AWS |
| Monitor | Is it healthy, and what are users doing? | Prometheus, Grafana, CloudWatch, Datadog |

Two practices do not fit in one box because they run through every phase: **infrastructure as code**, which makes environments repeatable, and **security**, which you saw shift left in the previous topic.

---

## 3. Where CI/CD Sits

Lay the phases out in order and the role of CI/CD becomes obvious.

![The DevOps pipeline in three rows. First row: plan, with backlog and tickets. Then code, with Git and pull requests. Then build and test, CI on every change, highlighted in yellow. Second row: release, a versioned artifact, in yellow. Then deploy, CD to each environment, in yellow. Then operate, covering infra, scaling and on call. Third row: monitor, with metrics, logs and alerts, shown in black. Then feedback, back into the backlog, shown in grey.](../images/ci-cd-devops-pipeline-overview/1796024327223-770751716.png)

*The yellow boxes are CI/CD. The rest of the pipeline decides whether those boxes actually help the business.*

CI/CD covers build, test, release and deploy. It is the most automated part, and usually the first part teams improve. But it is only one segment. Ruhi's company had polished that segment and left the rest manual. A fast middle cannot rescue a slow start or a blind end.

> CI/CD makes shipping fast. The DevOps pipeline makes shipping the right thing, safely, and knowing what happened next.

---

## 4. Infrastructure as Code: Environments on Demand

The five day wait for a test environment sat in the Operate phase. The fix was to describe the environment in code, so anyone could create it through a pipeline instead of a ticket. Ruhi started with a small Terraform file for the order service.

```hcl
terraform {
  required_version = ">= 1.6"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

variable "env_name" {
  type        = string
  description = "Short name of the environment, for example qa2"
}

resource "aws_ecs_cluster" "orders" {
  name = "orders-${var.env_name}"
}

resource "aws_cloudwatch_log_group" "orders" {
  name              = "/ecs/orders-${var.env_name}"
  retention_in_days = 14
}

resource "aws_sqs_queue" "order_events" {
  name                      = "order-events-${var.env_name}"
  message_retention_seconds = 345600
}

```

*main.tf creates an ECS cluster, a log group and an SQS queue, all named after the environment.*

- **required_providers:** pins the AWS provider to the 6.x series so a surprise major upgrade cannot change behaviour.
- **provider:** points at `ap-south-1`, the Mumbai region.
- **variable env_name:** lets the same file create `qa2`, `qa3` or `perf` without copying code.
- **resources:** each one is a real AWS object. The name includes the environment, so two environments never collide.

```bash
terraform init
terraform plan -no-color -var="env_name=qa2" | grep '^Plan:'
```

*Initialise providers, then preview what would be created for a qa2 environment.*

Against an AWS account with none of these resources, the summary line looks like this:

```plaintext
Plan: 3 to add, 0 to change, 0 to destroy.
```

Once the plan is reviewed in a pull request, `terraform apply` runs from the pipeline. The same file, run again with `terraform destroy`, removes the environment when testing is done, so nobody pays for forgotten servers.

---

## 5. Monitoring Closes the Loop

The dinner rush outage went unnoticed for nearly 3 hours because the Monitor phase did not exist. The order service already exposed request counts to Prometheus, so Ruhi added one alert rule.

```yaml
groups:
  - name: orders-api
    rules:
      - alert: OrdersHighErrorRate
        expr: |
          sum(rate(http_requests_total{job="orders-api",status=~"5.."}[5m]))
            /
          sum(rate(http_requests_total{job="orders-api"}[5m])) > 0.02
        for: 3m
        labels:
          severity: page
        annotations:
          summary: "orders-api 5xx rate above 2% for 3 minutes"

```

*alerts.yml fires when more than 2% of requests fail with a 5xx status for 3 minutes in a row.*

- **expr:** divides the rate of 5xx responses by the rate of all responses over 5 minutes, giving an error ratio.
- **for: 3m:** waits 3 minutes before firing, so a single blip does not wake anyone up.
- **labels:** `severity: page` tells Alertmanager to page the on call engineer rather than just post in a channel.
- **annotations:** carry the human readable message that appears in the page.

Prometheus ships a checker called `promtool`. Run it in CI so a broken rule never reaches the server.

```bash
promtool check rules alerts.yml
```

```plaintext
Checking alerts.yml
  SUCCESS: 1 rules found
```

Monitoring is also where feedback starts. Error spikes, slow pages and unused features all become new tickets in Plan, which is how the loop closes.

---

## 6. Value Stream: Finding the Slow Part

To answer the six week question, Ruhi followed one real feature, a surge fee banner, from idea to production and wrote down where the time went. This exercise is called **value stream mapping**.

![Value stream of one feature in two rows. First row: idea in backlog, 21 days waiting, in grey. Then coding and review, 6 days of work. Then waiting for a QA environment, 5 days in a ticket queue, in grey. Second row: the CI/CD pipeline, 12 minutes, highlighted in yellow. Then the release window, 10 days waiting, in grey. Then in production, shown in black, 42 days after the idea.](../images/ci-cd-devops-pipeline-overview/1796024327944-859901164.png)

*The pipeline everyone was proud of was 12 minutes out of 42 days. Grey boxes are pure waiting.*

Tickets made this easy to trace, because every commit message started with the ticket ID. Git can pull the history for one feature in a second:

```bash
git log --oneline --grep="FOOD-1423"
```

```plaintext
9f2c1ab FOOD-1423 Show surge fee banner in cart
41d7e03 FOOD-1423 Store surge multiplier per delivery zone
c08e5d2 FOOD-1423 Add surge fee to order summary API
```

| Step | Time | Work or waiting? |
|---|---|---|
| Idea sits in backlog | 21 days | Waiting |
| Coding and review | 6 days | Work |
| Waiting for QA environment | 5 days | Waiting |
| CI/CD pipeline | 12 minutes | Work |
| Waiting for fortnightly release window | 10 days | Waiting |

Only about 6 of the 42 days were actual work, a flow efficiency of roughly 14%. Making the pipeline twice as fast would have saved 6 minutes. The real gains were in the grey boxes.

---

## 7. Ruhi's Pipeline, End to End

Over the next quarter, Ruhi worked on the whole pipeline instead of the CI part alone:

1. **Plan:** a weekly prioritisation meeting so small ideas stop sitting in the backlog for weeks.
2. **Code:** every commit references a ticket, so any feature can be traced in Git.
3. **Operate:** the Terraform file becomes a pipeline job, so a QA environment takes about 20 minutes, not 5 days.
4. **Deploy:** the fortnightly release window is dropped; approved changes go out daily with a manual approval gate.
5. **Monitor:** error rate, latency and order volume alerts page the on call engineer.
6. **Feedback:** every incident review ends with tickets that go straight into planning.

Three months later, a feature of the same size reached customers in about 9 days instead of 42. When the order service misbehaved during another dinner rush, the alert fired 4 minutes after the errors began, and the rollback was done before most customers noticed.

> 💡 **What changed**
> 
> The Jenkins pipeline barely changed. What changed was that Ruhi looked at the whole flow of work, found where it was waiting, and fixed planning, environments, release timing and monitoring. CI/CD became one healthy part of a healthy pipeline instead of a fast island in a slow process.

---

## 8. Common Myths

**✅ Pros**

- Reality: CI/CD is one part; planning, operations and monitoring matter just as much.
- Reality: tools support DevOps, but the gains come from how work flows between people.
- Reality: most lead time is usually waiting, not building or testing.
- Reality: monitoring feeds planning, so the pipeline is a loop, not a line.

**❌ Cons**

- Myth: a fast Jenkins pipeline means the company does DevOps.
- Myth: buying the right tools is enough.
- Myth: speeding up builds is the best way to ship faster.
- Myth: the pipeline ends when code reaches production.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Optimising only CI speed | Lead time barely moves | Map the value stream and fix the longest wait |
| Environments created by ticket | Days lost waiting for operations | Define environments as code and create them from a pipeline |
| No alerts, only dashboards | Outages are found by customers | Alert on error rate and latency, page on call |
| Commits not linked to work | Nobody can trace a feature or a bug | Put the ticket ID in every commit and pull request |
| Fixed release windows | Finished work waits days for a slot | Release small changes often with an approval gate |

---

## 10. Interview Questions on This Topic

This question often closes the fundamentals part of an interview. It checks whether you see beyond tools.

| Question | What a strong answer includes |
|---|---|
| Explain the DevOps pipeline. | Plan, code, build, test, release, deploy, operate, monitor, with feedback to planning |
| How is it different from CI/CD? | CI/CD automates build to deploy; the DevOps pipeline also covers planning, operations and monitoring |
| Where does infrastructure as code fit? | Across Operate and Deploy, making environments repeatable and reviewable |
| Our pipeline is fast but features are slow. Why? | Waiting outside the pipeline: backlog, environments, approvals, release windows |
| How do you know the pipeline is working? | Lead time, deployment frequency, change failure rate, recovery time, plus alerts |

#### A weak answer and a strong one

> The DevOps pipeline is Jenkins. It builds, tests and deploys the code automatically.

> The DevOps pipeline is the whole flow from plan and code through build, test, release and deploy to operate and monitor, with monitoring feeding the next plan. CI/CD automates the middle. In one team I mapped a feature's journey and found the 12 minute pipeline was a tiny part of 42 days; fixing environment requests with Terraform and adding alerts brought lead time down to about 9 days.

The strong answer separates CI/CD from the wider pipeline and proves it with a value stream example.

---

## 11. Try This Today

Map a value stream for one real change in about 30 minutes. You only need a notebook and a Git repository.

- **Pick one change:** a feature or fix that recently reached production in your project or a public repository you follow.
- **Find the dates:** when the ticket or issue was created, the first commit, the pull request merge and the release.
- **Use Git:** run `git log --oneline --grep="TICKET-ID"` then `git log -1 --format=%ci` followed by a commit SHA to get its date.
- **Label each gap:** as work or waiting, and add up both totals.
- **Find the biggest grey box:** and write one sentence on how automation or a process change could shrink it.

---

## 12. Key Takeaways

- The DevOps pipeline runs from plan and code through build, test, release and deploy to operate and monitor, then loops back.
- CI/CD is the automated middle; a fast middle cannot fix a slow start or a blind end.
- Infrastructure as code turns environment requests from days of tickets into minutes of pipeline time.
- Monitoring with real alerts closes the loop and turns incidents into planned work.
- Value stream mapping shows that most lead time is usually waiting, not building.
- Next up is **Git Workflow**, which starts the next module with how teams branch, review and merge code, the first step of every pipeline.
