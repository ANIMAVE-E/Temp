# AWS Well-Architected Framework

*AWS › AWS Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-aws-well-architected-framework

Charvi was the lead SRE at a fleet tracking SaaS company in Pune. About 120 transport businesses used the product to track 18,000 trucks across India. The platform had grown fast: one big EC2 instance for the API, a single RDS PostgreSQL database in one Availability Zone, and a monthly AWS bill of around ₹6.8 lakh that nobody could fully explain.

Then a large FMCG distributor wanted to sign a ₹1.2 crore yearly contract. Their procurement team sent a 40 line questionnaire. Is the database highly available? Who can delete production? How fast can you restore from backup? What happens if one data centre fails? Charvi could answer maybe half of it honestly. The previous quarter the database disk had filled up and the app was down for 3 hours, and that story was going to come up.

A friend at AWS suggested Charvi stop guessing and run a **Well-Architected review**. That review turned a vague worry into a list of 23 specific risks, and this lesson walks through how.

![Map of this topic. A black header node, AWS Well-Architected Framework, points to a dashed group of six parts in two rows. Top row: What it is, questions, not a product. The six pillars, what each one checks. The Well-Architected Tool, console and CLI. Bottom row: The review process, risks and milestones. Charvi's big contract, 23 high risks to fix. Interview questions, what they really ask.](../images/aws-aws-well-architected-framework/1796033029590-636985514.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Framework Actually Is

> 💡 **In one line**
> 
> The AWS Well-Architected Framework is a free set of design principles and review questions, grouped into six pillars, that helps you check whether a workload on AWS is secure, reliable, efficient, cost effective and sustainable, and tells you what to fix first.

It is not a service you switch on and it does not change any resource. It is a structured way to ask good questions about an architecture. AWS solutions architects built it from thousands of customer reviews, and they publish it as a set of whitepapers that are updated from time to time.

The word **workload** matters here. You never review "our AWS account". You review one application and everything it needs: the API, the database, the queue, the pipeline that deploys it and the people who run it.

> Well-Architected does not give you an architecture. It shows you where yours is weak.

---

## 2. The Six Pillars

The framework groups its questions into six pillars. Sustainability was added in late 2021, so older blog posts still talk about five.

![A black node, Your workload, one app, one review, points to a dashed group of six pillars in two rows of three. Top row: Operational Excellence, can we run and change it, in white. Reliability, does it survive failure, in yellow. Cost Optimization, are we paying for waste, in white. Bottom row: Security, is data and access safe, in yellow. Performance Efficiency, right resources for load, in white. Sustainability, less energy per user, in white.](../images/aws-aws-well-architected-framework/1796033030624-16663467.png)

*Every review looks at one workload through all six pillars. Security and reliability are usually where the scary findings are.*

| Pillar | The core question | Typical practice | AWS services that help |
|---|---|---|---|
| Operational Excellence | Can we run, observe and safely change it? | Infrastructure as code, small frequent deploys, runbooks | CloudFormation, CloudWatch, Systems Manager |
| Security | Who can do what, and is the data protected? | Least privilege IAM, encryption, traceability | IAM, KMS, CloudTrail, GuardDuty |
| Reliability | Does it recover from failure and handle demand? | Multi AZ, tested backups, automatic recovery | RDS Multi-AZ, Auto Scaling, AWS Backup |
| Performance Efficiency | Are we using the right resources well? | Right instance types, caching, load testing | Compute Optimizer, ElastiCache, CloudFront |
| Cost Optimization | Are we paying only for value? | Rightsizing, Savings Plans, deleting idle resources | Cost Explorer, AWS Budgets, Trusted Advisor |
| Sustainability | Can we deliver the same with less energy? | Higher utilisation, Graviton, lifecycle rules | Customer Carbon Footprint Tool, S3 lifecycle |

Each pillar comes with general **design principles**. A few that show up in every review: stop guessing capacity, test systems at production scale, automate changes, apply security at every layer, and measure overall efficiency instead of guessing.

#### Pillars pull against each other

The pillars are not a checklist where everything must be perfect. A Multi-AZ database improves Reliability but roughly doubles that part of the bill, which hurts Cost Optimization. A dev environment that runs in one AZ and stops at night is a sensible trade off, while the same choice in production is a high risk. The framework wants you to make these choices on purpose and write them down, not by accident.

---

## 3. The Well-Architected Tool

The questions live in the **AWS Well-Architected Tool**, a free console service. You define a workload, pick a **lens** (the main framework, plus optional ones such as the Serverless Lens or the SaaS Lens), and answer each question by ticking the practices you actually follow. The tool then marks each question as a **high risk issue**, a **medium risk issue** or no risk.

Besides the AWS lenses, teams can write **custom lenses** with their own questions, for example an internal checklist for PCI or company rules, and apply them to workloads the same way.

You can do the same from the AWS CLI. Charvi created the workload like this.

```bash
aws wellarchitected create-workload \
  --workload-name "fleet-tracking-prod" \
  --description "Truck tracking API, PostgreSQL and web app" \
  --environment PRODUCTION \
  --aws-regions ap-south-1 \
  --review-owner "charvi@example.com" \
  --lenses wellarchitected
```

*`wellarchitected` is the alias of the main framework lens. `--environment` is PRODUCTION or PREPRODUCTION.*

```plaintext
{
    "WorkloadId": "3f9a1c7e2b8d4e6f0a1b2c3d4e5f6a7b",
    "WorkloadArn": "arn:aws:wellarchitected:ap-south-1:123456789012:workload/3f9a1c7e2b8d4e6f0a1b2c3d4e5f6a7b"
}
```

After answering the questions in the console, a single command gives the risk count per pillar. The output below is what Charvi saw after the first review; your numbers will differ.

```bash
aws wellarchitected get-lens-review \
  --workload-id 3f9a1c7e2b8d4e6f0a1b2c3d4e5f6a7b \
  --lens-alias wellarchitected \
  --query 'LensReview.PillarReviewSummaries[].[PillarName,RiskCounts.HIGH,RiskCounts.MEDIUM]' \
  --output table
```

```plaintext
-----------------------------------------
|             GetLensReview             |
+-------------------------+------+------+
|  Operational Excellence |  4   |  3   |
|  Security               |  7   |  2   |
|  Reliability            |  6   |  1   |
|  Performance Efficiency |  1   |  3   |
|  Cost Optimization      |  4   |  2   |
|  Sustainability         |  1   |  2   |
+-------------------------+------+------+
```

Twenty three high risk issues. It looked bad, but it was the first honest picture of the platform anyone had seen.

---

## 4. How a Review Runs

![Review process in two rows. First row from left to right: Define workload, name, Regions and lens. Answer questions, pillar by pillar. Then a yellow node, Risks found, high and medium. That leads to the second row: Improvement plan, fix the top risks, then a black node, Save a milestone, then review again.](../images/aws-aws-well-architected-framework/1796033031495-798841526.png)

*A review is a loop. Each milestone is a snapshot you can compare against later.*

1. **Pick one workload** and get the right people in a room for two to three hours: someone from dev, ops and security.
2. **Answer honestly.** Tick only practices that are really in place. "We plan to" counts as no.
3. **Read the improvement plan.** The tool links each risk to guidance on what good looks like.
4. **Choose the top fixes** by business impact, not by pillar order.
5. **Save a milestone** before you start fixing, so you can show progress later.
6. **Review again** every few months or after a big architecture change.

```bash
aws wellarchitected create-milestone \
  --workload-id 3f9a1c7e2b8d4e6f0a1b2c3d4e5f6a7b \
  --milestone-name "baseline-2026-09"
```

*A milestone freezes today's answers and risk counts.*

> **Note**
> 
> A review is a conversation, not an audit. Teams that treat it as an exam tick every box to look good, and then the tool cannot help them.

---

## 5. Turning Risks into Real Fixes

Charvi sorted the 23 high risks by what would hurt customers most. The first three were all about the database.

#### Reliability: survive an Availability Zone failure

```bash
aws rds modify-db-instance \
  --db-instance-identifier fleet-prod-db \
  --multi-az \
  --backup-retention-period 14 \
  --deletion-protection \
  --apply-immediately
```

*Adds a standby in another AZ, keeps 14 days of automated backups and blocks accidental deletion.*

The team then moved this into Terraform so the setting could not drift back.

```hcl
resource "aws_db_instance" "fleet" {
  identifier                  = "fleet-prod-db"
  engine                      = "postgres"
  instance_class              = "db.m7g.large"
  allocated_storage           = 200
  max_allocated_storage       = 500
  multi_az                    = true
  backup_retention_period     = 14
  deletion_protection         = true
  storage_encrypted           = true
  username                    = "fleet_admin"
  manage_master_user_password = true
}
```

*`max_allocated_storage` turns on storage autoscaling, which would have prevented the full disk outage.*

#### Cost: catch waste before the bill arrives

```json
{
  "BudgetName": "fleet-monthly",
  "BudgetLimit": { "Amount": "6000", "Unit": "USD" },
  "TimeUnit": "MONTHLY",
  "BudgetType": "COST"
}
```

*budget.json, used with `aws budgets create-budget --account-id 123456789012 --budget file://budget.json`.*

Security fixes followed: MFA on every human user, no long lived access keys on servers, CloudTrail in every Region, and GuardDuty turned on.

---

## 6. Charvi's Contract, Six Weeks Later

> 💡 **What changed for Charvi**
> 
> In six weeks the team closed 17 of the 23 high risks. The database ran Multi-AZ with storage autoscaling and tested restores, every change went through Terraform, and idle dev servers were scheduled to stop at night, which cut the bill from ₹6.8 lakh to about ₹4.9 lakh a month. Charvi answered the 40 line questionnaire with evidence and two saved milestones, and the FMCG contract was signed.

Notice that the review did not suggest one magic architecture. It pointed at specific gaps, and the business decided which ones were worth fixing now.

---

## 7. Common Myths

**✅ Pros**

- Reality: it is a free review method; the Well-Architected Tool itself has no charge.
- Reality: you trade pillars against each other on purpose, for example cost against reliability for a dev environment.
- Reality: any team can run it, with or without an AWS partner.
- Reality: it is a loop. Reviews are repeated after big changes and every few months.

**❌ Cons**

- Myth: Well-Architected is a paid certification for your account.
- Myth: a good workload must score zero risks in every pillar.
- Myth: only AWS solutions architects are allowed to do a review.
- Myth: you do one review at launch and never again.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reviewing the whole account at once | Answers become vague and nothing gets fixed | Review one workload at a time |
| Ticking practices that are only planned | The risk list looks clean but outages still happen | Tick only what is in place today |
| Fixing risks in pillar order | Low impact items get done before the scary ones | Sort by customer and business impact |
| Forgetting the Sustainability pillar | Over provisioned resources waste money and energy | Check utilisation and Graviton options |
| Not saving milestones | No way to prove progress to customers or leadership | Save a baseline before fixing anything |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Name the six pillars | Operational Excellence, Security, Reliability, Performance Efficiency, Cost Optimization, Sustainability |
| What is a high risk issue? | A question where key best practices are missing and real harm is likely |
| What is a lens? | An extra set of questions for a workload type, such as Serverless or SaaS |
| How would you improve reliability of a single EC2 and RDS app? | Multi AZ RDS, Auto Scaling group across AZs, tested backups, health checks |
| How do pillars conflict? | More reliability usually costs more; pick trade offs per environment |

#### A weak answer and a strong one

> Well-Architected is AWS best practices. It has pillars like security and cost.

> It is AWS's review method with six pillars. You define a workload in the Well-Architected Tool, answer questions per pillar, and get high and medium risk issues with an improvement plan. On a fleet tracking app our first review found 23 high risks; we fixed the database ones first with Multi-AZ, storage autoscaling and deletion protection, saved milestones, and used them as evidence for a customer security questionnaire.

The strong answer explains how a review works, what risks and milestones are, and ties it all to a real outcome with numbers.

---

## 10. Try This Today

The Well-Architected Tool is free, so this costs nothing.

- **Step 1:** open the Well-Architected Tool in the AWS console and define a workload for any project you have, even a personal one, using the main framework lens.
- **Step 2:** answer only the Reliability and Security questions honestly. Skip the rest for now.
- **Step 3:** save a milestone called `baseline` and read the improvement plan for your top three high risks.
- **Step 4:** fix one of them, such as enabling MFA on your root user, then update the answer and compare risk counts with the CLI command from section 3.

---

## 11. Key Takeaways

- The Well-Architected Framework is a free review method, not a service that changes resources.
- It has six pillars: Operational Excellence, Security, Reliability, Performance Efficiency, Cost Optimization and Sustainability.
- The Well-Architected Tool turns your answers into high and medium risk issues with an improvement plan.
- Review one workload at a time, answer honestly, fix by business impact and save milestones.
- Pillars trade off against each other, and that is fine when it is a deliberate choice.
- Next up is **AWS Pricing Models**, which explains On-Demand, Savings Plans, Reserved Instances and Spot, the tools behind the Cost Optimization pillar.
