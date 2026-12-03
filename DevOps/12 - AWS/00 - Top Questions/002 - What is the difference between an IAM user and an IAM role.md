# What is the difference between an IAM user and an IAM role

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-an-iam-user-and-an-iam-role

#### **Interviewer:**

What is the difference between an IAM user and an IAM role?

#### **Himanshu:**

An IAM user represents a specific person or application with its own long term credentials.

An IAM role is an identity anyone or anything can temporarily assume without needing permanent credentials attached.

#### **Interviewer:**

Why would temporary role based access be preferable to a permanent user for most workloads?

#### **Himanshu:**

- Temporary credentials from a role automatically expire reducing the risk if they are ever exposed
- A role can be assumed by multiple different identities without duplicating permission definitions
- Users with long lived credentials require ongoing rotation that roles avoid entirely

#### **Interviewer:**

When would creating an individual IAM user still make sense over relying purely on roles?

#### **Himanshu:**

A human who needs direct console access with their own login and multi factor authentication still needs a user.

Roles work well for workloads and cross account access but a person still needs an identity to authenticate as.

#### **Interviewer:**

How would you handle a service that needs to call AWS APIs from outside AWS itself?

#### **Himanshu:**

Use a role with a trust policy allowing external identity federation rather than embedding a user's static keys.

That approach avoids distributing long lived credentials to systems running outside AWS's own infrastructure.

#### **Interviewer:**

Have you migrated a workload away from long lived IAM user credentials toward role based access?

#### **Himanshu:**

Yes an application had static access keys hardcoded in its configuration for years without anyone questioning it.

Migrating it to assume a role through its EC2 instance profile removed that standing credential risk entirely.

That change is exactly the kind of quiet security improvement that pays off long after nobody remembers doing it.
