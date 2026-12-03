# What is the difference between a multi provider configuration and a multi region configuration

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-a-multi-provider-configuration-and-a-multi-region-configuration

#### **Interviewer:**

What is the actual difference between a multi provider configuration and a multi region configuration?

#### **Himanshu:**

A multi provider configuration manages resources across different platforms like AWS and Azure together.

A multi region configuration manages resources within the same platform but across multiple geographic regions of that one provider.

#### **Interviewer:**

How does Terraform let you target multiple regions of the same provider within one configuration?

#### **Himanshu:**

- Through provider aliases where each alias represents a differently configured instance of the same provider
- Each resource then specifies which aliased provider instance it should use
- This is the same underlying mechanism used for multi provider setups just applied within one provider type

#### **Interviewer:**

Why would a team need multi region resources within a single configuration rather than just running separate configurations per region?

#### **Himanshu:**

Because resources across regions are sometimes interdependent. Like a global load balancer needing to reference resources created in several different regions at once.

Keeping interdependent multi region resources in one configuration lets those dependencies be expressed naturally rather than needing manual coordination between separate configurations.

#### **Interviewer:**

Does managing multiple regions within one configuration complicate state or blast radius the same way multi provider setups can?

#### **Himanshu:**

Yes similarly. A single apply touching resources across multiple regions has a broader blast radius than one scoped to just a single region.

The same tradeoffs around splitting into separate state per logical grouping apply here just as much as they would for a multi provider setup.

#### **Interviewer:**

Have you built a real multi region configuration and what made the interdependency between regions necessary?

#### **Himanshu:**

Yes we built a global content delivery setup where a primary region's resources needed to be referenced by failover configuration in a secondary region.

Keeping both regions in one configuration with provider aliases let that failover reference the primary region's actual resource attributes directly rather than needing some external coordination mechanism between two separate configurations.

It made the failover setup correct and self documenting since the dependency between regions was expressed right there in the code rather than living in someone's head or a separate runbook.
