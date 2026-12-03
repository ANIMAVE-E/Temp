# What is the difference between a system assigned and a user assigned Managed Identity

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-a-system-assigned-and-a-user-assigned-managed-identity

#### **Interviewer:**

What is the difference between a system assigned and a user assigned Managed Identity?

#### **Himanshu:**

A system assigned identity is tied directly to one specific resource and is deleted automatically when that resource is deleted.

A user assigned identity exists independently and can be shared across multiple resources rather than being tied to just one.

#### **Interviewer:**

Why would a team choose a user assigned identity over the simpler system assigned option?

#### **Himanshu:**

- Multiple resources needing the exact same permissions can share one identity rather than each getting a separate one
- A user assigned identity can be created ahead of time and assigned before the resource using it even exists
- That flexibility matters for infrastructure patterns needing identity provisioning independent of resource lifecycle

#### **Interviewer:**

What would happen to a resource's access if it used a system assigned identity and the resource was recreated?

#### **Himanshu:**

The identity would be deleted along with the old resource and a brand new identity would need to be granted permissions again.

That lifecycle coupling is exactly what a user assigned identity avoids by existing independently of any single resource.

#### **Interviewer:**

Would you use a system assigned identity for a resource that needs to be recreated frequently as part of normal operations?

#### **Himanshu:**

Not ideally since each recreation would require reassigning permissions to the new identity which adds unnecessary operational friction.

A user assigned identity attached consistently across recreations avoids that repeated permission reassignment entirely.

#### **Interviewer:**

Have you chosen between system assigned and user assigned identity for a real resource based on its expected lifecycle pattern?

#### **Himanshu:**

Yes a frequently recreated Function App used a user assigned identity specifically to avoid reassigning permissions on every deployment.

A separate long lived stable resource on the same team used a simpler system assigned identity since it never needed to be recreated.

That split reflected matching identity type to each resource's actual lifecycle pattern rather than defaulting to one option universally.
