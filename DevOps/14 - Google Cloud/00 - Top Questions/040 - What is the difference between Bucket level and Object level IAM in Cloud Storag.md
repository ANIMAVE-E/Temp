# What is the difference between Bucket level and Object level IAM in Cloud Storage

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-bucket-level-and-object-level-iam-in-cloud-storage

#### **Interviewer:**

What is the difference between Bucket level and Object level IAM in Cloud Storage?

#### **Himanshu:**

Bucket level IAM grants permissions applying uniformly to every object within the bucket.

Object level IAM using access control lists lets individual objects have their own distinct permissions separate from the bucket wide default.

#### **Interviewer:**

Why would a team ever need object level granularity rather than simply managing everything at the bucket level?

#### **Himanshu:**

- A bucket holding objects with truly different sensitivity levels might need per object access control
- Bucket level alone cannot express that kind of fine grained variation within the same bucket
- That granularity matters specifically when a uniform bucket wide policy does not fit the real data mix

#### **Interviewer:**

Why does GCP recommend uniform bucket level access over object level access control lists for most modern use cases?

#### **Himanshu:**

Uniform access simplifies auditing and reasoning about permissions since every object follows the same consistent bucket wide policy.

Object level access control lists add real complexity that most buckets do not need given their generally uniform data.

#### **Interviewer:**

Would you recommend enabling uniform bucket level access for a new bucket by default?

#### **Himanshu:**

Yes uniform access should be the default choice unless a specific real need for per object permission variation exists.

Starting with the simpler uniform model and only adding object level complexity when truly justified avoids unnecessary governance overhead.

#### **Interviewer:**

Have you migrated a bucket from object level access control lists to uniform bucket level access and simplified its permission management?

#### **Himanshu:**

Yes a bucket had accumulated inconsistent per object permissions over time that nobody could fully account for anymore.

Migrating to uniform bucket level access consolidated that sprawl into one clear consistent policy applying to every object.

That migration made auditing the bucket's access far simpler than trying to reason about years of accumulated per object exceptions.
