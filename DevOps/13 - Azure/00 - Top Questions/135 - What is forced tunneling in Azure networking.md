# What is forced tunneling in Azure networking

*Azure › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-forced-tunneling-in-azure-networking

#### **Interviewer:**

What is forced tunneling in Azure networking?

#### **Himanshu:**

Forced tunneling redirects all internet bound traffic from a VNet back through an on premises connection rather than going directly to the internet.

It is used when an organization requires all outbound traffic to pass through their own on premises security infrastructure for inspection.

#### **Interviewer:**

Why would an organization want to force all outbound traffic back through on premises infrastructure rather than routing directly from Azure?

#### **Himanshu:**

- Existing on premises security tooling like a firewall or proxy may need to inspect all outbound traffic
- Some compliance requirements mandate centralized traffic inspection regardless of where a workload runs
- Forced tunneling extends that existing on premises control to workloads now running in Azure

#### **Interviewer:**

What tradeoff comes with forced tunneling given that traffic now takes a longer path back through on premises infrastructure?

#### **Himanshu:**

Added latency since traffic travels to on premises infrastructure and back rather than going directly to the internet from Azure.

That latency tradeoff needs to be weighed against the compliance or security benefit the forced routing provides.

#### **Interviewer:**

Would you recommend forced tunneling for every organization with a hybrid Azure and on premises presence?

#### **Himanshu:**

No it should be reserved for organizations with a real compliance or security requirement mandating that centralized inspection.

Applying it without that real requirement adds unnecessary latency and complexity without a corresponding practical benefit.

#### **Interviewer:**

Have you configured forced tunneling to satisfy a real compliance requirement for an organization migrating workloads to Azure?

#### **Himanshu:**

Yes a regulated organization needed all outbound traffic inspected by their existing on premises security infrastructure regardless of workload location.

Forced tunneling extended that existing inspection requirement to their new Azure workloads without needing to rebuild that infrastructure in the cloud.

It was a practical solution that let the organization satisfy their compliance requirement while still migrating workloads to Azure.
