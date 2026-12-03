# What is a Sole Tenant Node in Compute Engine and why would you use one

*Google Cloud › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-a-sole-tenant-node-in-compute-engine-and-why-would-you-use-one

#### **Interviewer:**

What is a Sole Tenant Node in Compute Engine and why would you use one?

#### **Himanshu:**

A Sole Tenant Node dedicates a physical server entirely to a single customer's VMs rather than sharing that hardware with other customers.

You would use one for compliance requirements demanding physical isolation or for licensing terms tied to dedicated physical hardware.

#### **Interviewer:**

Why would a compliance requirement specifically demand physical hardware isolation rather than accepting standard multi tenant infrastructure?

#### **Himanshu:**

- Certain regulatory frameworks require demonstrable physical separation from other customers' workloads
- A Sole Tenant Node provides that physical isolation satisfying the specific compliance requirement
- Standard multi tenant infrastructure cannot demonstrate that same level of physical separation regardless of logical isolation controls

#### **Interviewer:**

What licensing scenario would specifically require a Sole Tenant Node rather than standard shared Compute Engine infrastructure?

#### **Himanshu:**

Software licensed per physical core or socket often requires dedicated hardware to comply with the licensing agreement's terms.

A Sole Tenant Node satisfies that requirement by guaranteeing the underlying physical hardware is not shared with any other customer.

#### **Interviewer:**

Would you use a Sole Tenant Node for a workload with no compliance or licensing requirement demanding physical isolation?

#### **Himanshu:**

No standard shared infrastructure is more cost effective and perfectly sufficient without a specific requirement demanding physical isolation.

Reserve Sole Tenant Nodes specifically for workloads where a real compliance or licensing need justifies the added cost.

#### **Interviewer:**

Have you deployed a Sole Tenant Node to satisfy a real compliance or licensing requirement on a project?

#### **Himanshu:**

Yes a workload's software license specifically required dedicated physical hardware to remain compliant with its licensing terms.

Deploying that workload on a Sole Tenant Node satisfied the licensing requirement without needing an entirely separate infrastructure approach.

That decision was directly driven by the specific licensing constraint rather than a general preference for dedicated hardware.
