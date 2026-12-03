# How would you use Terraform to manage resources across multiple cloud providers

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-use-terraform-to-manage-resources-across-multiple-cloud-providers

#### **Interviewer:**

How would you use Terraform to manage resources across multiple cloud providers?

#### **Himanshu:**

Declaring multiple provider blocks in the same configuration. One for each cloud you need to manage resources in.

Each resource block then specifies which provider it should use if you have more than one configured for the same provider type.

#### **Interviewer:**

What are the actual practical reasons a team might need to manage multiple cloud providers within one configuration?

#### **Himanshu:**

- A multi cloud strategy for redundancy or avoiding vendor lock in
- Different teams historically choosing different providers before later needing to integrate their infrastructure
- Specific services only being available or better suited on a particular provider

#### **Interviewer:**

Does managing multiple providers in one configuration complicate the dependency graph or state management in any meaningful way?

#### **Himanshu:**

Not fundamentally. Terraform's dependency graph handles cross provider references the same way it handles references within a single provider.

The real complexity tends to come from needing separate credentials and separate authentication setups for each provider. Not from Terraform's own core mechanics handling multiple providers.

#### **Interviewer:**

Would you recommend keeping multi cloud resources in one shared configuration or splitting them by provider?

#### **Himanshu:**

It depends on how tightly coupled the resources across those providers are to each other.

If they are interdependent keeping them together makes sense. If they are largely independent splitting them into separate configurations per provider often keeps things cleaner and reduces blast radius.

#### **Interviewer:**

Have you managed a real multi cloud configuration and what made it necessary rather than just theoretically interesting?

#### **Himanshu:**

Yes we managed a configuration spanning both AWS and Cloudflare since our DNS and CDN needs were best served by Cloudflare while our core infrastructure remained on AWS.

Those two providers' resources were interdependent since our AWS load balancer's address needed to be referenced by Cloudflare's DNS records.

Keeping them in one configuration meant that dependency was expressed naturally through Terraform's own reference syntax rather than needing some manual coordination step between two entirely separate configurations.
