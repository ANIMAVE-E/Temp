# How would you alias a provider to manage resources in two regions

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-alias-a-provider-to-manage-resources-in-two-regions

#### **Interviewer:**

How would you alias a provider to manage resources across two different regions?

#### **Himanshu:**

Declaring a second provider block with the same provider type but a different region and an alias to distinguish it from the default.

Resources then specify which aliased provider they should use through the provider argument on that specific resource block.

#### **Interviewer:**

What would go wrong if you forgot to specify which aliased provider a resource should use?

#### **Himanshu:**

- It would default to whichever provider block has no alias configured
- This could mean a resource intended for a second region silently gets created in the wrong default region instead
- This is a common source of confusion when working with aliased providers for the first time

#### **Interviewer:**

Does aliasing a provider require separate credentials for each aliased instance or can they share the same authentication?

#### **Himanshu:**

It depends entirely on what differs between them. If only the region differs the same credentials can be reused across both aliased instances.

If different accounts or different credentials are needed each aliased provider block would specify its own separately.

#### **Interviewer:**

Can modules receive an aliased provider as an input the same way they receive normal variables?

#### **Himanshu:**

Yes modules can be explicitly passed a specific provider configuration including an aliased one through a providers argument on the module block.

This lets a single reusable module be called multiple times against different aliased provider instances. Each call targeting a different region or account as needed.

#### **Interviewer:**

Have you used provider aliasing with a module to deploy the same infrastructure pattern across multiple regions?

#### **Himanshu:**

Yes we called the same application infrastructure module twice. Once passed our primary region's provider and once passed our secondary region's aliased provider.

That let us deploy an identical infrastructure pattern to both regions from one single well tested module without duplicating any of the underlying resource logic.

Forgetting to correctly specify the provider argument on one of those module calls early on did briefly cause resources to land in the wrong region. Which taught us to always double check that argument carefully whenever working with aliased providers.
