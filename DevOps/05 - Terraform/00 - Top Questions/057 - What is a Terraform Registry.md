# What is a Terraform Registry

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-a-terraform-registry

#### **Interviewer:**

What is a Terraform Registry?

#### **Himanshu:**

A central place to discover and publish reusable providers and modules.

The public registry hosts community and vendor maintained providers and modules that anyone can reference directly in their configuration.

#### **Interviewer:**

How does referencing something from the registry differ from writing a module or provider from scratch yourself?

#### **Himanshu:**

- You reference it by a short registry source address rather than a full URL or local path
- Terraform automatically handles downloading the correct version during init
- Registry modules and providers benefit from versioning and documentation conventions the registry itself enforces

#### **Interviewer:**

Why would a team prefer using a well maintained registry module over writing their own from scratch?

#### **Himanshu:**

Because a popular registry module has typically already been tested against many real world edge cases by a wide community of users.

Writing your own equivalent from scratch means taking on the burden of discovering and handling all those same edge cases yourself over time.

#### **Interviewer:**

Is there a real risk of depending too heavily on a third party registry module rather than writing your own?

#### **Himanshu:**

Yes you become somewhat dependent on that module's maintainers continuing to support and update it correctly.

A poorly maintained or abandoned module can become a real liability if it stops receiving updates for newer provider versions or emerging best practices.

#### **Interviewer:**

Have you evaluated whether to use a registry module versus writing your own for a real infrastructure need?

#### **Himanshu:**

Yes for a fairly standard VPC pattern we evaluated a well established community registry module against writing our own from scratch.

The registry module was well maintained with an active community and covered edge cases we had not even considered ourselves. So we adopted it rather than reinventing something already solved well.

For something more specific to our own unique business logic though we wrote our own module since no registry option matched our particular needs.
