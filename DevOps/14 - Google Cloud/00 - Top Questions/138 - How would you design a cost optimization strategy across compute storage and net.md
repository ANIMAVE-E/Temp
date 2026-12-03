# How would you design a cost optimization strategy across compute storage and networking in GCP

*Google Cloud › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-how-would-you-design-a-cost-optimization-strategy-across-compute-storage-and-networking-in-gcp

#### **Interviewer:**

How would you design a cost optimization strategy across compute storage and networking in GCP?

#### **Himanshu:**

Start by analyzing actual usage patterns per resource category then apply the specific optimization lever that fits each one's real behavior.

Compute benefits from right sizing and committed use discounts while storage benefits from lifecycle policies and networking benefits from architecture choices reducing cross region traffic.

#### **Interviewer:**

Why does starting with usage analysis matter more than applying generic cost cutting measures uniformly across every resource category?

#### **Himanshu:**

- Generic cost cutting applied blindly risks cutting capacity a workload truly needs while missing real waste elsewhere
- Usage analysis reveals exactly where real waste exists versus where capacity is legitimately being used
- That targeted approach delivers real savings without risking a workload's actual performance or reliability

#### **Interviewer:**

What would happen if a team applied aggressive cost cutting without first analyzing real usage patterns across compute storage and networking?

#### **Himanshu:**

A workload could be under provisioned in a way that degrades performance while the team believes they achieved a clean cost win.

Usage analysis prevents that outcome by targeting real waste specifically rather than cutting resources a workload depends on.

#### **Interviewer:**

Would you apply the same optimization strategy uniformly to every project regardless of that project's specific usage pattern?

#### **Himanshu:**

No each project's real usage pattern should determine which specific optimization levers apply and deliver meaningful savings.

A one size fits all strategy risks missing real savings in one project while unnecessarily constraining another that needs its full capacity.

#### **Interviewer:**

Have you designed and implemented a real cost optimization strategy across compute storage and networking that delivered measurable savings?

#### **Himanshu:**

Yes an organization's cloud spend had grown without much active cost management across compute storage and networking together.

Analyzing real usage revealed over provisioned compute unused storage and unnecessary cross region traffic each addressed with its own targeted fix.

That targeted combination delivered substantial savings without degrading performance for any of the workloads involved.
