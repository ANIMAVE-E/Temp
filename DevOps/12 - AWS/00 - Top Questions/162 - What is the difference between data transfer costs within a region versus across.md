# What is the difference between data transfer costs within a region versus across regions

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-data-transfer-costs-within-a-region-versus-across-regions

#### **Interviewer:**

What is the difference between data transfer costs within a region versus across regions?

#### **Himanshu:**

Data transfer within the same region especially within the same availability zone is often free or very low cost.

Data transfer across regions incurs meaningfully higher per gigabyte charges reflecting the greater distance and infrastructure involved.

#### **Interviewer:**

Why does this cost difference matter so much for how a team should design their architecture's data flow?

#### **Himanshu:**

- Unnecessary cross region traffic can quietly accumulate into significant unexpected cost over time
- Keeping tightly coupled components within the same region avoids that cost entirely by design
- Architectural awareness of this cost structure should influence where components are placed relative to each other

#### **Interviewer:**

What kind of architectural mistake would commonly cause unnecessary cross region data transfer costs?

#### **Himanshu:**

Placing a database in one region while its primary application traffic runs from a different region entirely.

That kind of mismatch generates constant cross region traffic for what should ideally be simple local same region communication.

#### **Interviewer:**

Would you ever accept higher cross region data transfer costs as a reasonable tradeoff for a specific architectural benefit?

#### **Himanshu:**

Yes disaster recovery replication across regions is a reasonable case where that cost is a worthwhile tradeoff for real resilience benefit.

The key is that tradeoff being a deliberate informed decision rather than an accidental byproduct of poor architectural placement.

#### **Interviewer:**

Have you identified and fixed an architecture generating unnecessary cross region data transfer cost?

#### **Himanshu:**

Yes an application server in one region was constantly querying a database that had been provisioned in a completely different region.

Moving the database into the same region as its primary application traffic eliminated that unnecessary cross region cost entirely.

That fix also improved application latency as a welcome side benefit alongside the direct cost savings it delivered.
