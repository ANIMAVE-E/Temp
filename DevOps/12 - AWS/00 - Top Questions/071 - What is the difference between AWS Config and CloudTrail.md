# What is the difference between AWS Config and CloudTrail

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-aws-config-and-cloudtrail

#### **Interviewer:**

What is the difference between AWS Config and CloudTrail?

#### **Himanshu:**

CloudTrail records the API calls that were made while Config records the resulting configuration state of resources over time.

CloudTrail answers what action was taken while Config answers what the resource looked like at any given moment.

#### **Interviewer:**

Why is this distinction between action and resulting state important when investigating a configuration problem?

#### **Himanshu:**

- An API call recorded in CloudTrail does not always tell you the full resulting configuration state
- Config gives a direct snapshot of state without requiring you to reconstruct it from a sequence of API calls
- Combining both gives a complete picture connecting the action to its actual resulting effect

#### **Interviewer:**

Could you give an example where relying only on CloudTrail without Config would make an investigation harder?

#### **Himanshu:**

A resource modified through many small incremental API calls is hard to fully reconstruct from CloudTrail logs alone.

Config's direct configuration snapshots skip that painstaking reconstruction and show the resulting state immediately.

#### **Interviewer:**

Would you say Config makes CloudTrail unnecessary or do they remain complementary tools?

#### **Himanshu:**

They remain complementary since Config shows resulting state while CloudTrail still uniquely identifies who took the underlying action.

Most thorough investigations benefit from using both together rather than relying on just one alone.

#### **Interviewer:**

Have you used both AWS Config and CloudTrail together to fully understand a real configuration change incident?

#### **Himanshu:**

Yes Config showed exactly how a resource's configuration had changed while CloudTrail identified the specific user who made that change.

Combining both gave a complete picture that neither tool alone would have fully provided for that investigation.

It reinforced why these two services complement rather than duplicate each other's value.
