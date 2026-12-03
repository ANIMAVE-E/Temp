# Committed Use Discounts

*Google Cloud › Cost Optimization*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-committed-use-discounts

Agastya joined a payroll software company in Chennai as its first platform engineer. The product served about 3,000 companies, and on the last working day of every month, salary runs pushed traffic to five times normal. Compute ran on Google Cloud: 12 `n2-standard-8` VMs that never switched off, plus an autoscaling group that grew to 20 more VMs at month end. The compute bill was close to ₹5.4 lakh a month, and the finance head wanted it lower without slowing payroll down.

Then Agastya found something worse in the billing console. Two years earlier, a previous engineer had bought a three year commitment for 48 N1 vCPUs in `us-central1`. Six months later the team moved everything to N2 machines in Mumbai. Nothing in the project used N1 in Iowa any more, but the commitment kept billing about ₹1.1 lakh every month, with 14 months still left. It could not be cancelled. Agastya now had to buy new commitments, and could not afford to repeat that mistake.

![Map of this topic. At the top is Committed Use Discounts. Below it are six parts: what a CUD is, commit now and pay less. Two kinds, resource based and flexible. Sizing from usage, commit to the floor. Buying commitments with gcloud and Terraform. Mixing discounts, CUDs with sustained use discounts and Spot. And interview questions, what they really ask.](../images/gcp-committed-use-discounts/1796026634825-468625659.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Committed Use Discount Is

> 💡 **In one line**
> 
> A committed use discount (CUD) is a lower price you get from Google Cloud in exchange for promising to pay for a fixed amount of resources or spend every hour for one or three years, whether you use it or not.

On demand pricing is flexible: you pay by the second and stop paying when you delete a VM. Google rewards you for giving up some of that flexibility. If you promise to keep paying for, say, 64 vCPUs in Mumbai for a year, Google charges a much lower rate for those 64 vCPUs.

The promise is binding. A commitment cannot be cancelled, and it is billed every month for its full term. Deleting VMs, moving regions or switching machine families does not stop the bill. That is exactly what happened with the old N1 commitment.

> A CUD is a contract, not a coupon. Buy it for what you will certainly run, never for what you might run.

---

## 2. Two Kinds: Resource Based and Flexible

Google Cloud offers two families of commitments. Choosing the right one matters as much as choosing the amount.

|  | Resource based CUD | Flexible (spend based) CUD |
|---|---|---|
| What you commit to | vCPUs, memory, GPUs or local SSD of one machine type | A minimum hourly spend on eligible services |
| Scope | One region, one machine family | Across regions and many machine families |
| Typical discount | About 37 percent for 1 year and 55 percent for 3 years on N2; up to 70 percent on memory optimized | 28 percent for 1 year, 46 percent for 3 years on eligible Compute usage |
| Best for | A stable baseline that will stay on one family in one region | Steady spend where families or regions may change |
| How you buy it | Console, gcloud, API or Terraform | Billing console, at the Cloud Billing account level |
| Spot VMs covered | No | No |

Spend based commitments also exist for other services such as Cloud SQL and Cloud Run, each with its own rates. Google has been changing how spend based discounts appear on the bill, so read the current CUD pricing page before you buy, and treat the numbers here as typical rates, not quotes.

> **Note**
> 
> For GPUs and local SSDs, a resource based commitment must have reservations attached, so you are also guaranteed that capacity. For vCPUs and memory, a commitment is purely a billing discount and does not reserve capacity by itself.

---

## 3. How a Commitment Is Applied Each Hour

Billing for a resource based CUD works hour by hour, in one region, for one machine family.

![How a commitment is applied, from top to bottom: one hour of usage on N2 VMs in asia-south1. The commitment covers the first 64 vCPUs and 256 GB of memory. From there two paths: the committed part is billed at the CUD price, and usage above it is billed on demand. Below the committed part, any unused commitment is still billed every hour, shown in grey.](../images/gcp-committed-use-discounts/1796026635635-210471616.png)

*Usage above the commitment costs the normal price. Usage below it still costs the full commitment.*

- **Matching:** usage must be the same machine family and region as the commitment. An N2 commitment in asia-south1 does nothing for N2D or for N2 in asia-south2.
- **Across projects:** by default a commitment applies to its own project. Turn on discount sharing on the Cloud Billing account and it applies to matching usage in every project under that account.
- **Every hour counts:** if you use 40 vCPUs at night against a 64 vCPU commitment, you pay for 64 during those hours.
- **Any VM shape:** you commit to totals, not VMs. Eight n2-standard-8 VMs and four n2-standard-16 VMs both use 64 vCPUs.

---

## 4. Sizing the Commitment From Real Usage

The golden rule: commit to the **floor** of your usage, the amount you use even at 3 AM on a quiet Sunday. Never commit to the month end peak.

Agastya pulled 60 days of usage. The 12 always on VMs used 96 vCPUs, but four of them were going to be replaced by Cloud Run services next quarter. The safe floor for a full year was 64 vCPUs and 256 GB of memory. The month end burst, up to 160 extra vCPUs for two days, stayed on demand.

#### Ask the Recommender

Google's Recommender studies past usage and suggests commitments. Its output is a good second opinion, not a decision.

```bash
gcloud recommender recommendations list \
  --project=payroll-prod \
  --location=asia-south1 \
  --recommender=google.compute.commitment.UsageCommitmentRecommender \
  --format="table(description,primaryImpact.costProjection.cost.units,primaryImpact.costProjection.duration)"
```

*Lists commitment recommendations for one region with the projected cost change.*

On Agastya's project the output looked like this; your wording and numbers will differ. A negative cost means savings, in the billing account currency, over the duration shown, here 30 days.

```plaintext
DESCRIPTION                                                                 UNITS    DURATION
Purchase a 1 year commitment for 64 vCPUs and 256 GB memory in asia-south1  -118400  2592000s
```

The Recommender agreed with Agastya's own number, which is the best outcome. When they disagree, trust the usage you understand, including planned changes the Recommender cannot see.

---

## 5. Buying a Commitment With gcloud and Terraform

Resource based commitments can be bought from the command line. Read every flag twice. There is no undo.

```bash
gcloud compute commitments create n2-baseline-2026 \
  --region=asia-south1 \
  --plan=12-month \
  --type=general-purpose-n2 \
  --resources=vcpu=64,memory=256GB
```

*`--plan` is 12-month or 36-month. `--type` picks the machine family. `--resources` sets the totals.*

```plaintext
Created [https://www.googleapis.com/compute/v1/projects/payroll-prod/regions/asia-south1/commitments/n2-baseline-2026].
NAME              REGION       END_TIMESTAMP                  STATUS
n2-baseline-2026  asia-south1  2027-12-01T00:00:00.000-08:00  NOT_YET_ACTIVE
```

A new commitment starts at midnight US Pacific time on the next day, so it shows `NOT_YET_ACTIVE` first and `ACTIVE` after that. Check it later with `gcloud compute commitments list`.

#### The same commitment in Terraform

```hcl
resource "google_compute_region_commitment" "n2_baseline" {
  name   = "n2-baseline-2026"
  region = "asia-south1"
  plan   = "TWELVE_MONTH"
  type   = "GENERAL_PURPOSE_N2"

  resources {
    type   = "VCPU"
    amount = "64"
  }

  resources {
    type   = "MEMORY"
    amount = "262144"
  }
}
```

*Memory is given in MB in the API, so 256 GB is 262144.*

> **Note**
> 
> Running terraform destroy on this resource does not cancel the commitment or stop the bill. Many teams keep commitments out of Terraform for exactly this reason, or add lifecycle prevent_destroy so nobody believes it can be undone.

---

## 6. CUDs, Sustained Use Discounts and Spot Together

Google Cloud has three main ways to pay less for Compute Engine. They do not stack on the same usage, so each one should cover a different slice.

| Discount | How you get it | Typical saving | Fits |
|---|---|---|---|
| Sustained use discount (SUD) | Automatic for running most of the month | Up to 30 percent on N1, up to 20 percent on N2 and N2D | Older families only; none on E2 or most newer families |
| Resource based CUD | Buy a 1 or 3 year commitment | About 37 to 70 percent | Steady baseline in one region |
| Flexible CUD | Commit to hourly spend | 28 or 46 percent | Steady spend that may move |
| Spot VMs | Choose the Spot provisioning model | 60 to 91 percent | Work that can be interrupted |

Usage covered by a CUD does not also get a sustained use discount. Spot VMs are never covered by commitments. The art is to give each part of your fleet the discount that suits it.

![Decision path in two rows. First row: a steady baseline that runs 24x7 all year goes to a resource based CUD for one region and one family, then any usage with changing families or regions continues. Second row: that goes to a flexible CUD where you commit to hourly spend, and finally interruptible work goes to Spot VMs with the rest on demand.](../images/gcp-committed-use-discounts/1796026636565-917544920.png)

*Layer the discounts: firm baseline first, then flexible spend, then Spot, then on demand.*

---

## 7. Agastya's Plan, Done Properly

Agastya wrote the plan as a one page note for the finance head, with every number tied to a usage graph.

1. **Rescue the old commitment:** turn on discount sharing on the billing account, then move a small N1 based reporting job from another project into us-central1 so the old N1 commitment is at least partly used until it ends.
2. **Commit to the floor:** buy a 1 year resource based commitment for 64 N2 vCPUs and 256 GB of memory in asia-south1, not 3 years, because the architecture is still changing.
3. **Cover the moving parts:** add a small flexible CUD for the Cloud Run services that will replace four VMs next quarter.
4. **Use Spot for batch:** run the nightly payslip PDF generation on Spot VMs with retries.
5. **Keep the peak on demand:** the month end autoscaling burst stays on demand, because committing to two busy days would waste money for 28 days.
6. **Review every quarter:** check commitment utilisation in the billing console and only add more when usage has stayed above the floor for 60 days.

Three months later, commitment utilisation was 99 percent and compute spend had dropped from about ₹5.4 lakh to ₹3.9 lakh a month, with payroll runs as fast as before.

> 💡 **What changed**
> 
> Agastya stopped asking how much can we commit and started asking what will certainly run every hour for the next year. The commitment matched the floor, flexible discounts covered what might move, and the peak stayed on demand.

---

## 8. Common Myths

**✅ Pros**

- Reality: commitments cannot be cancelled; you can only add to them or extend them.
- Reality: a resource based CUD covers matching vCPUs and memory, whatever the VM shapes.
- Reality: it applies only to its region and family unless you choose a flexible CUD.
- Reality: a 1 year term is often wiser when your architecture is still changing.

**❌ Cons**

- Myth: you can cancel a commitment if your plans change.
- Myth: a commitment is tied to specific VMs you name.
- Myth: a CUD bought anywhere discounts all your compute.
- Myth: the 3 year term is always the better deal.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing to peak usage | You pay for idle capacity most of the month | Commit to the floor, leave peaks on demand |
| Buying in the wrong region or family | The commitment matches nothing and still bills | Check region, family and migration plans first |
| Choosing 3 years by default | Architecture changes leave you stuck | Start with 1 year until usage is stable |
| Forgetting discount sharing | Matching usage in other projects pays full price | Enable sharing on the billing account when it helps |
| Expecting terraform destroy to cancel | The resource leaves state but billing continues | Treat commitments as one way purchases |
| Committing to Spot capacity | Spot usage is never covered | Commit only to standard steady usage |

---

## 10. Interview Questions on This Topic

FinOps and cloud cost questions are common for senior DevOps and platform roles.

| Question | What a strong answer includes |
|---|---|
| What is a CUD? | Lower price for a 1 or 3 year commitment, billed whether used or not, cannot be cancelled |
| Resource based vs flexible? | Resources in one region and family versus hourly spend across regions and families |
| How do you size a commitment? | Usage floor over 30 to 60 days, planned changes, Recommender as a cross check |
| How do CUDs relate to SUDs and Spot? | No stacking on the same usage; CUD for baseline, Spot for interruptible, on demand for peaks |
| What if a commitment goes unused? | It still bills; use discount sharing or move matching workloads; learn for the next purchase |

#### A weak answer and a strong one

> CUDs give you a discount if you commit to using Google Cloud for a long time, so we bought three years to save the most.

> A CUD trades flexibility for price. I used 60 days of usage to find our floor of 64 N2 vCPUs in Mumbai and bought a 1 year resource based commitment for exactly that, because we were moving some VMs to Cloud Run. The month end peak stayed on demand and batch moved to Spot. Utilisation stayed near 99 percent and compute spend fell by about 28 percent.

The strong answer shows how the number was chosen, why the term was chosen, and what happened to the rest of the fleet.

---

## 11. Try This Today

Do this without buying anything. A real commitment is a binding purchase.

- **Open the pricing calculator:** at cloud.google.com/products/calculator, add 8 n2-standard-8 VMs in asia-south1 running 730 hours a month.
- **Compare terms:** switch the committed use option between none, 1 year and 3 years and note the monthly cost for each.
- **Find your floor:** if you have a project with VMs, open Billing, then Reports, group by SKU for 30 days, and note the lowest daily vCPU usage.
- **Write a one page plan:** with your commitment amount, term, region, family and what stays on demand or Spot, exactly as Agastya did.

---

## 12. Key Takeaways

- A CUD is a 1 or 3 year promise to pay for resources or spend, in exchange for a lower price, and it cannot be cancelled.
- Resource based CUDs cover one region and one machine family; flexible CUDs cover spend across regions and families.
- Unused commitment still bills every hour, so commit to the floor, not the peak.
- Discounts do not stack on the same usage: CUDs for the baseline, Spot for interruptible work, on demand for peaks.
- Turn on discount sharing on the billing account when other projects have matching usage.
- Next up is **Cloud Functions**, which shows how to run small pieces of code on events without managing any servers at all.
