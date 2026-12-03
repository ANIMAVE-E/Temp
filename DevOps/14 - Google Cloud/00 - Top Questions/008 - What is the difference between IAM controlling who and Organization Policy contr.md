# What is the difference between IAM controlling who and Organization Policy controlling what

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-iam-controlling-who-and-organization-policy-controlling-what

#### **Interviewer:**

What is the difference between IAM controlling who and Organization Policy controlling what?

#### **Himanshu:**

IAM decides which identities are allowed to perform which actions on which resources.

Organization Policy decides what configuration states are allowed to exist regardless of which identity created them.

#### **Interviewer:**

Why is this who versus what framing a useful way to remember the distinction between these two governance layers?

#### **Himanshu:**

- IAM answers the question of whether a specific identity can take a specific action
- Organization Policy answers the question of whether a specific resource configuration is allowed at all
- Keeping those two questions separate helps clarify which layer truly needs adjusting for a given governance gap

#### **Interviewer:**

Could you give an example where a governance gap was really an Organization Policy problem mistaken for an IAM problem?

#### **Himanshu:**

A team tried tightening IAM permissions to stop public storage buckets when an Organization Policy constraint was the actual right fix.

Restricting who could create buckets did not stop those users from still creating a publicly accessible one under existing permissions.

#### **Interviewer:**

Would you say fixing a governance gap always requires choosing between IAM and Organization Policy or can both apply together?

#### **Himanshu:**

Both can and often should apply together since limiting who can act and constraining what results are allowed both add real value.

Relying on just one layer alone often leaves a gap the other layer was specifically designed to close.

#### **Interviewer:**

Have you diagnosed a real governance gap and correctly identified whether it needed an IAM fix or an Organization Policy fix?

#### **Himanshu:**

Yes a team spent time tightening IAM roles to prevent a specific misconfiguration when an Organization Policy constraint would have solved it directly.

Redirecting the fix to Organization Policy closed the gap completely regardless of which identity might attempt that configuration in the future.

That misdiagnosis reinforced why clearly understanding the who versus what distinction matters before choosing which governance layer to fix.
