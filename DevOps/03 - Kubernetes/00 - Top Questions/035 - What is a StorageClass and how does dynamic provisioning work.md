# What is a StorageClass and how does dynamic provisioning work

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-storageclass-and-how-does-dynamic-provisioning-work

#### **Interviewer:**

What is a StorageClass and how does dynamic provisioning work with it?

#### **Himanshu:**

A StorageClass defines a template for how storage should be provisioned. Things like the backend type and performance tier.

When a claim references that StorageClass Kubernetes automatically creates a matching volume rather than requiring one to already exist.

#### **Interviewer:**

What kind of settings live inside a StorageClass definition?

#### **Himanshu:**

- The provisioner responsible for creating volumes such as a cloud provider's driver
- Parameters like disk type or IOPS tier specific to that provisioner
- The reclaim policy controlling what happens to a volume after its claim is deleted
- The volume binding mode controlling when provisioning happens

#### **Interviewer:**

What is the practical difference between the reclaim policies a StorageClass can set?

#### **Himanshu:**

Delete removes the underlying storage automatically once its claim is deleted.

Retain keeps the underlying storage around even after the claim is gone. Requiring manual cleanup or manual reuse later.

#### **Interviewer:**

Why would a team choose Retain over the more convenient Delete option?

#### **Himanshu:**

For anything holding important data where an accidental claim deletion should not also destroy the underlying disk.

It adds a manual safety step before data can be lost. Which is exactly the point for something like a production database volume.

#### **Interviewer:**

Have you configured a custom StorageClass for a specific workload's needs?

#### **Himanshu:**

Yes for a database workload that needed higher IOPS than the cluster's default storage tier provided.

We created a dedicated StorageClass pointing at a faster disk tier with the Retain reclaim policy set explicitly so an accidental Pod or claim deletion could never silently destroy that data.

That extra IOPS made a measurable difference in query latency once we switched the database's PersistentVolumeClaim over to it.
