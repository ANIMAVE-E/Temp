# Google Cloud Architecture Framework

*Google Cloud › GCP Fundamentals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-google-cloud-architecture-framework

Kartik led a three person platform team at a health tech startup in Chennai that ran video consultations between doctors and patients, about 2.2 lakh consultations a month. The product had grown fast and so had the Google Cloud setup. The monthly bill had reached ₹4.1 lakh against a budget of ₹2.5 lakh. The on call phone rang around 11 times a month. In August a routine maintenance window on the Cloud SQL instance took the consultation API down for 25 minutes in the middle of a Monday morning clinic rush.

Then the company started fundraising, and the investor's technical due diligence list had one line that worried the CTO: *"Has the architecture been reviewed against a recognised cloud framework? Share the findings."* Nobody had ever done that. Kartik had two weeks. Instead of writing a long document from memory, Kartik picked the framework Google itself publishes and used it as a checklist. It turned out to be the most useful two weeks the team had spent all year.

![Map of this topic. At the top is the Google Cloud Architecture Framework. Below it are six parts: what it is, now called the Well-Architected Framework. The five pillars, one question each. Trade offs, because the pillars pull apart. Running a review, with gaps, owners and decisions. Evidence with gcloud, from IAM, Cloud SQL and the recommender. And interview questions, what they really ask.](../images/gcp-google-cloud-architecture-framework/1796034522206-265219476.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Framework Actually Is

> 💡 **In one line**
> 
> The Google Cloud Architecture Framework, now published as the Google Cloud Well-Architected Framework, is Google's free set of design principles and recommendations, organised into pillars such as security, reliability and cost, that you use to check whether a workload on Google Cloud is designed and run well.

The framework started as the Google Cloud Architecture Framework and was renamed the **Google Cloud Well-Architected Framework** in 2024. You will hear both names at work and in interviews, and they mean the same body of guidance. It lives in the Google Cloud documentation under the architecture centre, and it is free to read and use.

It is not a product you switch on, and it is not a certificate. It is a structured list of questions, principles and recommended practices. Its value comes from forcing a team to look at the same design from several angles instead of only the angle they are comfortable with.

---

## 2. The Five Pillars

The core of the framework is five pillars. Each one asks a different question about the same workload.

![One workload, consult-api, shown in black at the top, is checked against the pillars inside a dashed box. First row: operational excellence, can we run it well. Security, privacy and compliance, is access locked down, highlighted in yellow. Reliability, does it survive failure, highlighted in yellow. Second row: cost optimization, is the spend worth it. Performance optimization, is it fast enough. And in grey, perspectives such as AI and ML and sustainability guidance that apply the pillars to special workloads.](../images/gcp-google-cloud-architecture-framework/1796034523265-375515467.png)

*Every pillar looks at the same workload. A design is only reviewed when all five have been asked; perspectives add extra questions for special workloads.*

| Pillar | Core question | Typical Google Cloud tools |
|---|---|---|
| Operational excellence | Can we deploy, observe and fix this smoothly? | Cloud Monitoring, Cloud Logging, Terraform, Cloud Deploy |
| Security, privacy and compliance | Is access least privilege and is data protected? | IAM, organisation policies, Security Command Center, Cloud KMS |
| Reliability | Does it keep working when parts fail? | SLOs, regional services, managed instance groups, backups |
| Cost optimization | Is every rupee buying real value? | Budgets, labels, Recommender, committed use discounts |
| Performance optimization | Does it meet latency and throughput needs efficiently? | Autoscaling, right sizing, Cloud CDN, Memorystore |

Beyond the pillars, Google also publishes **perspectives** that apply the same ideas to specific kinds of workloads, for example AI and ML systems, along with guidance on sustainability. Start with the five pillars; reach for a perspective when your workload matches it.

---

## 3. Trade Offs: Why the Pillars Pull Apart

You cannot max out every pillar at once. A regional Cloud SQL instance improves reliability and roughly doubles the database cost. Aggressive autoscaling down saves money and can slow the first requests after a quiet period. Strict VPC Service Controls improve security and add operational work.

The framework does not tell you to win everything. It tells you to make each trade off *on purpose* and write it down. A payments API and an internal wiki can sit in very different places on each pillar inside the same company, and both can be well designed.

> **Note**
> 
> A finding you decide not to fix is fine. A finding nobody noticed is the real risk. Recording "accepted, because" is part of doing the review well.

---

## 4. How a Review Actually Runs

![Review flow in two rows. First row: describe the design as it is today. Walk each pillar and ask its questions, highlighted in yellow. List the gaps with evidence. Second row: rank them by risk, then fix or accept, highlighted in yellow. Finally, in black, record the decisions and review again later.](../images/gcp-google-cloud-architecture-framework/1796034528639-676929778.png)

*A review is a loop, not a one time audit. Run it before launch and after big changes.*

1. **Pick one workload** and draw its current design, including every managed service it touches.
2. **Walk the pillars one by one** using the framework's recommendations as prompts.
3. **Collect evidence** from the real project with gcloud and the console, not from memory.
4. **Write each gap** with its pillar, risk level and a named owner.
5. **Decide** to fix now, fix later or accept, and record the reason for each.
6. **Repeat** before launches, after major changes and at least once a year.

---

## 5. Collecting Evidence With gcloud

Kartik's rule was simple: every finding needs proof from the live project. These are the commands the team used. Outputs are from their project; yours will differ.

#### Security: who holds the Owner role?

```bash
gcloud projects get-iam-policy medsetu-prod \
  --flatten="bindings[].members" \
  --filter="bindings.role:roles/owner" \
  --format="table(bindings.members)"
```

```plaintext
MEMBERS
user:kartik@medsetu.in
serviceAccount:ci-deployer@medsetu-prod.iam.gserviceaccount.com
```

A CI service account with Owner can delete the whole project if its credentials leak. That became the top security finding.

#### Reliability: is the database zonal or regional?

```bash
gcloud sql instances describe medsetu-db \
  --format="value(settings.availabilityType)"
```

```plaintext
ZONAL
```

A zonal instance has no standby. A regional instance keeps a standby in another zone and fails over automatically, which is what the August outage needed.

```bash
gcloud sql instances patch medsetu-db --availability-type=REGIONAL
```

*Turns on high availability. Plan it for a quiet hour, because the change restarts the instance.*

#### Cost and performance: what does Google recommend?

```bash
gcloud recommender recommendations list \
  --project=medsetu-prod \
  --location=asia-south1-a \
  --recommender=google.compute.instance.MachineTypeRecommender \
  --format="table(name.basename():label=ID, primaryImpact.category:label=IMPACT, description)"
```

*Right sizing suggestions for VMs in one zone, based on their recent CPU and memory use.*

```plaintext
ID                                    IMPACT  DESCRIPTION
1f6c0a3e-7d42-4a8e-9b1c-2a5e8f0d3c71  COST    Save cost by changing machine type from e2-standard-8 to e2-standard-4.
6b2d9e14-0c5a-4f3b-8e7d-91a4c2f6b058  COST    Save cost by changing machine type from n2-standard-4 to e2-standard-4.
```

#### Cost: a budget that warns before the bill does

```bash
gcloud billing budgets create \
  --billing-account=01A2B3-C4D5E6-F7A8B9 \
  --display-name="medsetu-prod-monthly" \
  --budget-amount=250000INR \
  --threshold-rule=percent=0.5 \
  --threshold-rule=percent=0.9 \
  --threshold-rule=percent=1.0
```

*Emails billing admins at 50%, 90% and 100% of ₹2.5 lakh. The currency must match the billing account.*

#### Recording the review

```yaml
workload: consult-api
reviewed_on: 2026-09-14
framework: Google Cloud Well-Architected Framework
reviewers:
  - Kartik
  - Priya
findings:
  - pillar: reliability
    gap: Cloud SQL instance is zonal
    risk: high
    decision: fix
    owner: Kartik
  - pillar: security
    gap: CI service account holds roles/owner
    risk: high
    decision: fix
    owner: Priya
  - pillar: cost
    gap: six VMs oversized per recommender
    risk: medium
    decision: fix
    owner: Kartik
  - pillar: operational-excellence
    gap: no SLO or alert on /healthz latency
    risk: medium
    decision: fix
    owner: Priya
  - pillar: performance
    gap: video thumbnails served without a CDN
    risk: low
    decision: accept
    reason: under 2 percent of traffic, revisit in Q1
```

*review-consult-api.yaml is the team's own format. Keep it in Git next to the Terraform code.*

---

## 6. Kartik's Review, and What It Changed

The review took four working days and produced 14 findings. The team fixed nine within a month and recorded reasons for the other five.

- **Reliability:** Cloud SQL moved to regional availability and the API moved to a regional managed instance group. The next maintenance event caused a few seconds of failover instead of 25 minutes of downtime.
- **Security:** the CI service account dropped Owner for three narrow roles, and deploys moved to Workload Identity Federation from GitHub Actions, so no JSON key exists anymore.
- **Cost:** right sizing six VMs, deleting unattached disks and a one year committed use discount brought the bill from ₹4.1 lakh to about ₹2.6 lakh, even after paying for the regional database.
- **Operational excellence:** an SLO of 99.9% on consultation start, with alerts on burn rate instead of raw CPU, cut pages from 11 a month to 3.

The investor got a four page summary with the pillar table, the findings and the decisions. The due diligence item was closed in one call.

> 💡 **What changed**
> 
> The team already had the skills. The framework gave them a fixed set of angles to look from, and the habit of proving each finding from the live project. That is why the fixes were the right ones.

---

## 7. How It Compares With Other Clouds

|  | Google Cloud | AWS | Azure |
|---|---|---|---|
| Name | Well-Architected Framework (formerly Architecture Framework) | AWS Well-Architected Framework | Azure Well-Architected Framework |
| Pillars | 5: operational excellence, security privacy and compliance, reliability, cost, performance | 6: adds sustainability as its own pillar | 5: reliability, security, cost, operational excellence, performance efficiency |
| Tooling to run reviews | Docs, Recommender, Security Command Center | Well-Architected Tool in the console | Azure Well-Architected Review assessment and Advisor |
| Interview tip | Know the rename and the five pillars | Know the sixth pillar | Know Advisor maps to the pillars |

---

## 8. Common Myths

**✅ Pros**

- Reality: it is a free set of principles and questions you apply yourself.
- Reality: trade offs are expected; record what you accept and why.
- Reality: small teams gain the most because they have the fewest experts to catch gaps.
- Reality: it needs repeating after big changes, because designs drift.

**❌ Cons**

- Myth: the framework is a certification Google awards.
- Myth: a good design scores top marks on every pillar.
- Myth: only large enterprises need an architecture review.
- Myth: one review at launch is enough forever.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Reviewing from memory | Findings are guesses and real gaps are missed | Prove each finding with gcloud or console evidence |
| Only checking the pillar you like | Security people skip cost, developers skip security | Walk all five pillars every time |
| Reviewing the whole company at once | The list becomes huge and nothing gets fixed | Review one workload at a time |
| No owner or decision per finding | The document is filed and forgotten | Name an owner and fix, defer or accept each one |
| Treating it as a one time audit | New services quietly break old assumptions | Re review before launches and after big changes |

---

## 10. Interview Questions on This Topic

Architects and senior DevOps candidates get these often, sometimes as "how would you review this design?"

| Question | What a strong answer includes |
|---|---|
| What is the Google Cloud Architecture Framework? | Google's design guidance, renamed Well-Architected Framework, organised in pillars |
| Name the pillars. | Operational excellence, security privacy and compliance, reliability, cost, performance |
| How would you run a review? | One workload, each pillar, evidence from the project, owners, decisions |
| Give an example of a pillar trade off. | Regional Cloud SQL raises reliability and cost together |
| How is it different from AWS Well-Architected? | Similar idea; AWS has a sixth pillar, sustainability, and a console tool |

#### A weak answer and a strong one

> It is a list of best practices from Google that tells you how to build things correctly on the cloud.

> It is Google's design guidance, now called the Well-Architected Framework, built on five pillars: operational excellence, security privacy and compliance, reliability, cost and performance. I use it one workload at a time, prove each gap from the project with gcloud, and record a fix or an accepted trade off. On my last review we found a zonal Cloud SQL instance and a CI account with Owner, and fixing those removed our worst outage cause.

The strong answer names the pillars, describes a method and shows a result. It also mentions the rename, which tells the interviewer the candidate reads current documentation.

---

## 11. Try This Today

This takes about an hour and costs nothing. Budgets and Recommender listings are free to use.

- **Read one pillar:** open the Google Cloud Well-Architected Framework in the docs and read the reliability pillar's principles.
- **Pick a workload:** use any small project you run, even a free tier Cloud Run service.
- **Collect evidence:** run the Owner role query and the Recommender command against your own project.
- **Set a guard:** create a small budget, for example ₹500, with 50% and 90% alerts.
- **Write the record:** copy the review YAML, fill in at least one finding per pillar and check it with `yamllint`.

---

## 12. Key Takeaways

- The Google Cloud Architecture Framework is now called the Well-Architected Framework, and it is free guidance, not a certificate.
- Its five pillars are operational excellence, security privacy and compliance, reliability, cost optimization and performance optimization.
- Pillars pull against each other, so record trade offs on purpose.
- Review one workload at a time, with evidence from gcloud, an owner and a decision for every gap.
- Repeat the review before launches and after big changes.
- Next up is **GCP Pricing Models**, which explains on demand, committed use, sustained use and Spot pricing so the cost pillar turns into real rupees saved.
