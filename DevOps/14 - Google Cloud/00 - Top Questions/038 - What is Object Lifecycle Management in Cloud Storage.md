# What is Object Lifecycle Management in Cloud Storage

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-object-lifecycle-management-in-cloud-storage

#### **Interviewer:**

What is Object Lifecycle Management in Cloud Storage?

#### **Himanshu:**

Object Lifecycle Management automatically transitions or deletes objects based on age or other defined rules.

It is used to move data to cheaper storage classes over time or delete data automatically once it is no longer needed.

#### **Interviewer:**

Why is automating this transition process valuable compared to manually managing object lifecycle over time?

#### **Himanshu:**

- Manual management does not scale across buckets holding millions of objects
- Automation ensures the policy applies consistently without depending on someone remembering to act
- It directly controls storage cost by removing or downgrading data nobody is actively using

#### **Interviewer:**

What would a typical lifecycle rule look like for a bucket storing application logs?

#### **Himanshu:**

Transition logs to Nearline after thirty days then to Coldline after ninety and delete them after a year.

That staged approach matches storage cost to how access frequency naturally declines as logs age.

#### **Interviewer:**

Would you set a lifecycle rule on a bucket without first understanding its actual data retention requirements?

#### **Himanshu:**

No setting rules without understanding retention needs risks deleting data still required for compliance or business reasons.

Confirming retention requirements first is essential before automating any deletion behavior on real production data.

#### **Interviewer:**

Have you configured a lifecycle rule that measurably reduced storage cost for a real bucket?

#### **Himanshu:**

Yes a bucket accumulating years of unmanaged application logs had never had any lifecycle rule applied at all.

Adding a staged transition and expiration rule cut that bucket's ongoing storage cost by a significant margin.

It was a simple configuration change with an outsized impact on a cost nobody had been actively watching.
