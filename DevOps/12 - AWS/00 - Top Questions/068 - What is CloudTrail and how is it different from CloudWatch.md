# What is CloudTrail and how is it different from CloudWatch

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-cloudtrail-and-how-is-it-different-from-cloudwatch

#### **Interviewer:**

What is CloudTrail and how is it different from CloudWatch?

#### **Himanshu:**

CloudTrail records every API call made within your AWS account creating an audit trail of who did what and when.

CloudWatch focuses on operational metrics and logs while CloudTrail focuses specifically on account activity and API level auditing.

#### **Interviewer:**

Why does an organization need this dedicated API level audit trail beyond the operational visibility CloudWatch already provides?

#### **Himanshu:**

- Security investigations need to know exactly who made a specific change and when it happened
- Compliance requirements often mandate a complete auditable record of account activity
- CloudWatch's operational focus does not naturally capture this kind of identity and action level detail

#### **Interviewer:**

What kind of investigation would specifically rely on CloudTrail rather than CloudWatch logs?

#### **Himanshu:**

Determining who deleted a specific resource or modified a security group requires CloudTrail's API level audit record.

CloudWatch logs would show application behavior but not necessarily who made an underlying infrastructure change.

#### **Interviewer:**

Would you say CloudTrail replaces the need for CloudWatch or do they serve distinctly different purposes?

#### **Himanshu:**

They serve different purposes entirely and most mature AWS environments rely on both together rather than choosing one.

CloudTrail answers who did what while CloudWatch answers how the system is performing operationally.

#### **Interviewer:**

Have you used CloudTrail to investigate a real security incident or unexpected account change?

#### **Himanshu:**

Yes an unexpected security group change was traced back to a specific IAM user through CloudTrail's detailed API call history.

Without that audit trail identifying the source of that change would have been far harder to pin down definitively.

It was a clear example of why this dedicated audit capability matters beyond regular operational monitoring.
