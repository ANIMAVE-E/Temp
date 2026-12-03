# What is a Shared VPC and why would multiple projects use one

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-a-shared-vpc-and-why-would-multiple-projects-use-one

#### **Interviewer:**

What is a Shared VPC and why would multiple projects use one?

#### **Himanshu:**

A Shared VPC lets multiple projects use a common network hosted in one designated host project rather than each having its own separate network.

Multiple projects would use one to enable centralized network administration while still keeping projects separated for billing and resource management.

#### **Interviewer:**

Why does centralizing network administration matter for an organization running many separate projects?

#### **Himanshu:**

- Managing firewall rules and subnets consistently across many separate networks is tedious and error prone
- A Shared VPC lets one network team manage connectivity centrally while individual project teams focus on their own resources
- That separation of concerns matches how many organizations naturally divide network administration from application development

#### **Interviewer:**

What would happen to network consistency if every project maintained its own completely separate VPC instead of using a Shared VPC?

#### **Himanshu:**

Each project's network configuration would drift independently making consistent security policy far harder to maintain across the organization.

A Shared VPC avoids that drift by centralizing the network configuration itself rather than replicating it separately per project.

#### **Interviewer:**

Would you recommend Shared VPC for every organization regardless of size or is it reserved for larger more complex environments?

#### **Himanshu:**

It suits organizations with multiple projects needing consistent centralized network administration more than a single small standalone project.

A very small organization with just one project has little practical need for the added structure a Shared VPC provides.

#### **Interviewer:**

Have you adopted a Shared VPC for an organization and seen it simplify network management across many separate projects?

#### **Himanshu:**

Yes an organization with a dozen separate projects each maintaining their own network had accumulated significant inconsistency in firewall configuration.

Adopting a Shared VPC centralized that network management and brought every project onto consistent centrally managed connectivity going forward.

That change eliminated a recurring source of network configuration drift that had existed simply because no single team owned it centrally.
