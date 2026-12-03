# What is the difference between Azure Arc enabled servers and Arc enabled Kubernetes

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-azure-arc-enabled-servers-and-arc-enabled-kubernetes

#### **Interviewer:**

What is the difference between Azure Arc enabled servers and Arc enabled Kubernetes?

#### **Himanshu:**

Arc enabled servers brings individual VMs or physical servers outside Azure under Azure management for policy and monitoring.

Arc enabled Kubernetes brings any Kubernetes cluster including ones running outside Azure under that same consistent management plane.

#### **Interviewer:**

Why does an organization need both of these distinct Arc capabilities rather than just one general purpose Arc feature?

#### **Himanshu:**

- Servers and Kubernetes clusters have fundamentally different management concerns and operational models
- Arc enabled servers focuses on individual machine level policy and monitoring appropriate for VMs
- Arc enabled Kubernetes focuses on cluster level configuration and workload management appropriate for containers

#### **Interviewer:**

What kind of hybrid organization would specifically need both Arc enabled servers and Arc enabled Kubernetes together?

#### **Himanshu:**

An organization running both traditional VM based workloads and containerized Kubernetes workloads outside of Azure would need both.

Each Arc capability extends the right kind of management to the specific type of resource it was designed to cover.

#### **Interviewer:**

Would you recommend adopting both Arc capabilities immediately or starting with whichever matches your organization's current primary workload type?

#### **Himanshu:**

Start with whichever matches your current primary workload type and adopt the other once a real need for it emerges.

Adopting both immediately without a concrete need for each adds unnecessary complexity before it is truly justified.

#### **Interviewer:**

Have you adopted both Arc enabled servers and Arc enabled Kubernetes for an organization running a real mix of both workload types?

#### **Himanshu:**

Yes an organization running legacy VM based systems alongside newer Kubernetes workloads outside Azure adopted both Arc capabilities together.

That combination gave consistent governance across their entire hybrid footprint regardless of which workload type a given resource represented.

It was a clean example of matching each Arc capability to the specific resource type it was specifically designed to manage.
