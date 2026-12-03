# What is a Committed Use Discount and how does it differ from a Sustained Use Discount

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-a-committed-use-discount-and-how-does-it-differ-from-a-sustained-use-discount

#### **Interviewer:**

What is a Committed Use Discount and how does it differ from a Sustained Use Discount?

#### **Himanshu:**

A Committed Use Discount offers a lower price in exchange for committing to a set amount of resource usage over one or three years.

A Sustained Use Discount applies automatically without any upfront commitment based simply on how much of a billing month a resource runs.

#### **Interviewer:**

Why would an organization choose to commit to a Committed Use Discount rather than relying only on automatic sustained use savings?

#### **Himanshu:**

- A Committed Use Discount offers deeper savings than sustained use discounts alone typically provide
- It suits predictable steady workloads where the organization is confident about long term resource usage
- That confidence justifies trading some flexibility for the larger guaranteed discount over the commitment period

#### **Interviewer:**

What risk does committing to a Committed Use Discount create if the organization's usage pattern later changes significantly?

#### **Himanshu:**

The organization keeps paying for the committed capacity even if actual usage drops well below what was originally committed.

That risk is why committing works best for truly stable predictable workloads rather than ones expected to shrink or shift.

#### **Interviewer:**

Would you recommend a Committed Use Discount for a new workload with an uncertain future usage pattern?

#### **Himanshu:**

No start with automatic sustained use discounts until real usage data gives enough confidence to justify a longer term commitment.

That progression avoids locking into a commitment before the workload's actual long term pattern is well understood.

#### **Interviewer:**

Have you evaluated committing an organization's workload to a Committed Use Discount based on real established usage patterns?

#### **Himanshu:**

Yes a workload had run steadily for over a year with a clearly predictable resource usage pattern across that whole period.

Committing that specific workload to a multi year discount captured real savings without meaningfully increasing the organization's risk.

That decision was grounded in real historical usage data rather than a guess about future demand.
