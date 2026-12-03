# What is the difference between EBS snapshots and AWS Backup managed backups

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-ebs-snapshots-and-aws-backup-managed-backups

#### **Interviewer:**

What is the difference between EBS snapshots and AWS Backup managed backups?

#### **Himanshu:**

A raw EBS snapshot is a manually or independently scheduled backup while AWS Backup provides centralized policy driven management across services.

AWS Backup can still create the same underlying snapshots but wraps them in consistent policy scheduling and cross service coordination.

#### **Interviewer:**

Why would centralized policy management add real value beyond what a direct EBS native snapshot schedule already provides?

#### **Himanshu:**

- Native per service scheduling means each service's backup policy is configured and tracked independently
- AWS Backup gives one consistent policy view across EBS RDS and other services simultaneously
- That unified view simplifies auditing and reduces the chance of one service being accidentally left out

#### **Interviewer:**

What would a team lose by relying purely on native EBS snapshot scheduling instead of adopting AWS Backup?

#### **Himanshu:**

They would lose the unified cross service policy view and would need separate configuration and auditing for every other backed up service.

That fragmentation becomes increasingly painful as the number of different services needing backup coverage grows.

#### **Interviewer:**

Would you recommend AWS Backup for a team using only EC2 and EBS with no other services needing backup coverage?

#### **Himanshu:**

It still provides value through consistent policy and monitoring even for a single service though the benefit is smaller than at multi service scale.

Native EBS scheduling alone might be sufficient for that narrower single service scenario without much real loss.

#### **Interviewer:**

Have you compared native EBS snapshot scheduling against AWS Backup and decided which fit a specific team's needs better?

#### **Himanshu:**

Yes a team using only EC2 and EBS reasonably stuck with native snapshot scheduling given their narrow single service footprint.

A different team spanning EBS RDS and DynamoDB adopted AWS Backup specifically for that unified cross service policy management.

Both decisions reflected the right tool for each team's actual service footprint rather than one option being universally correct.
