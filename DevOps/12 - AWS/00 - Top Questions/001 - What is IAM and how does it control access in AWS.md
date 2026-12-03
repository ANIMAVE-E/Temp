# What is IAM and how does it control access in AWS

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-iam-and-how-does-it-control-access-in-aws

#### **Interviewer:**

What is IAM and how does it control access in AWS?

#### **Himanshu:**

IAM is AWS's identity and access management service controlling who can do what across every AWS resource.

It works through policies attached to users groups or roles that explicitly allow or deny specific actions.

#### **Interviewer:**

Why does AWS use an explicit allow model rather than granting broad access by default?

#### **Himanshu:**

- Starting with no access forces every permission to be a deliberate conscious decision
- A default deny posture prevents accidental exposure of resources nobody meant to expose
- Explicit grants make it far easier to audit exactly who can access what across the account

#### **Interviewer:**

How would you structure IAM policies for a growing team with different responsibilities?

#### **Himanshu:**

Group users by job function and attach policies to groups rather than individually to each separate user.

That structure keeps permissions manageable as the team grows instead of tracking dozens of individual policy attachments.

#### **Interviewer:**

Would you ever grant a user direct access keys instead of relying on IAM roles?

#### **Himanshu:**

Rarely roles are almost always preferable since they avoid long lived credentials that can leak or go stale.

Direct access keys should be reserved for the few cases where a role truly cannot be used instead.

#### **Interviewer:**

Have you had to clean up an IAM setup that had grown overly permissive over time?

#### **Himanshu:**

Yes an account had accumulated dozens of overly broad policies granted for convenience during past deadlines.

Auditing and tightening those policies down to least privilege took weeks but closed serious unnecessary exposure.

That cleanup reinforced why IAM discipline needs to be maintained continuously rather than fixed once and forgotten.
