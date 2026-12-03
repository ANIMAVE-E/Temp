# What is the difference between an IAM role and an instance profile

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-an-iam-role-and-an-instance-profile

#### **Interviewer:**

What is the difference between an IAM role and an instance profile?

#### **Himanshu:**

An IAM role defines the actual permissions while an instance profile is the container that attaches that role to an EC2 instance.

In practice they are tightly linked but technically the instance profile is what EC2 references directly.

#### **Interviewer:**

Why does AWS need this separate instance profile concept rather than attaching a role directly to an instance?

#### **Himanshu:**

- The instance profile acts as the specific mechanism EC2 uses to deliver temporary credentials to the instance
- Keeping the concepts separate reflects how the underlying permission delivery system was originally designed
- Most tooling today abstracts this distinction away so it rarely causes confusion in daily practice

#### **Interviewer:**

Does this distinction matter for day to day work or is it mostly a historical implementation detail?

#### **Himanshu:**

For daily console or CLI usage it rarely matters since most tools create both together automatically.

It becomes relevant mainly when working with raw infrastructure as code definitions that manage each piece explicitly.

#### **Interviewer:**

How would an EC2 instance retrieve credentials through its attached instance profile?

#### **Himanshu:**

The instance queries its local metadata service which returns temporary credentials tied to the attached role.

Those temporary credentials rotate automatically without any manual intervention needed on the instance itself.

#### **Interviewer:**

Have you run into a situation where understanding this instance profile detail mattered for troubleshooting?

#### **Himanshu:**

Yes a Terraform configuration created a role but forgot the matching instance profile resource entirely.

The instance simply had no way to assume the role until we added the missing instance profile definition.

That debugging session is exactly when this normally invisible distinction became directly relevant to the problem.
