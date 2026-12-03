# What is a Reserved Instance and how does it differ from a Savings Plan

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-a-reserved-instance-and-how-does-it-differ-from-a-savings-plan

#### **Interviewer:**

What is a Reserved Instance and how does it differ from a Savings Plan?

#### **Himanshu:**

A Reserved Instance commits to a specific instance type and configuration for a discount over a one or three year term.

A Savings Plan commits to a spending amount per hour offering more flexibility across instance types and even compute services.

#### **Interviewer:**

Why would a team choose the more flexible Savings Plan over the more specific Reserved Instance commitment?

#### **Himanshu:**

- A Reserved Instance commitment locks you into a specific instance type that might not match future needs
- A Savings Plan's flexibility accommodates workload changes without losing the underlying discount
- That flexibility matters especially for teams whose infrastructure needs evolve significantly over time

#### **Interviewer:**

What scenario would still favor a Reserved Instance over the more flexible Savings Plan option?

#### **Himanshu:**

A workload with a very stable predictable instance type that will not change over the commitment period fits Reserved Instances well.

In that stable scenario the specificity of a Reserved Instance provides no real disadvantage compared to a Savings Plan.

#### **Interviewer:**

How would you decide the right commitment term length when purchasing either of these discount options?

#### **Himanshu:**

Balance the deeper discount of a longer term against the risk of committing capital to infrastructure needs that might change.

A shorter term gives more flexibility while a longer term rewards real long term confidence in stable capacity needs.

#### **Interviewer:**

Have you chosen between Reserved Instances and Savings Plans for a real workload and explained that tradeoff to stakeholders?

#### **Himanshu:**

Yes a team with a rapidly evolving infrastructure needed the flexibility Savings Plans provided over a locked in Reserved Instance.

Explaining that flexibility tradeoff helped stakeholders understand why a smaller nominal discount was still the smarter choice for them.

It reinforced why the right commitment structure depends on how predictable a workload's future infrastructure needs truly are.
