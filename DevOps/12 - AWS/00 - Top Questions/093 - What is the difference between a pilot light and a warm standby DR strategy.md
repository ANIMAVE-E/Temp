# What is the difference between a pilot light and a warm standby DR strategy

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-a-pilot-light-and-a-warm-standby-dr-strategy

#### **Interviewer:**

What is the difference between a pilot light and a warm standby DR strategy?

#### **Himanshu:**

Pilot light keeps only core critical components like a database replica running in the DR region while everything else stays dormant.

Warm standby keeps a scaled down but fully functional version of the application actively running in the DR region at all times.

#### **Interviewer:**

Why would a team choose pilot light's lower cost over warm standby's faster recovery capability?

#### **Himanshu:**

- Pilot light significantly reduces ongoing infrastructure cost by keeping most components dormant
- Warm standby's faster recovery comes at the cost of running duplicate infrastructure continuously
- That tradeoff depends on how tightly the business's RTO requirement constrains acceptable recovery time

#### **Interviewer:**

How would recovery time differ in practice between these two strategies during a real disaster?

#### **Himanshu:**

Pilot light needs time to scale up dormant components while warm standby only needs to scale an already running system upward.

That difference in recovery time is exactly what determines which strategy fits a given RTO requirement.

#### **Interviewer:**

Would you recommend pilot light for every workload given its lower ongoing cost?

#### **Himanshu:**

No workloads with a strict RTO requirement need warm standby's faster recovery despite the higher ongoing cost it carries.

The right choice depends entirely on matching the strategy to the specific business requirement rather than defaulting to the cheaper option.

#### **Interviewer:**

Have you chosen between pilot light and warm standby for a real workload based on its specific RTO requirement?

#### **Himanshu:**

Yes a critical payments service needed warm standby given its strict recovery time requirement despite the added ongoing cost.

A less critical internal tool on the same team used pilot light since its looser RTO tolerance did not justify the extra expense.

That split reflected two truly different business requirements rather than one strategy being universally better than the other.
