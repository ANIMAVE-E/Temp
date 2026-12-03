# What is a Node Pool in GKE and why would you have more than one

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-a-node-pool-in-gke-and-why-would-you-have-more-than-one

#### **Interviewer:**

What is a Node Pool in GKE and why would you have more than one?

#### **Himanshu:**

A Node Pool is a group of nodes with the same configuration within a GKE cluster sharing a common machine type and settings.

You would have more than one when different workloads need truly different node characteristics like GPU access or memory optimization.

#### **Interviewer:**

Why does having multiple node pools matter for efficiently supporting workloads with different resource requirements?

#### **Himanshu:**

- A single uniform node pool forces every workload to run on the same hardware regardless of its actual needs
- Multiple pools let each workload run on hardware matched specifically to its resource profile
- That matching avoids wasting money on oversized nodes for workloads that never need that much capacity

#### **Interviewer:**

Could you give an example of a scenario where two distinct node pools would clearly make sense within the same cluster?

#### **Himanshu:**

A general purpose pool for typical application workloads alongside a GPU enabled pool specifically for machine learning inference tasks.

Running the machine learning workload on the general purpose pool would either fail outright or waste money running GPUs everywhere.

#### **Interviewer:**

How would you decide which workloads get scheduled onto which specific node pool within a multi pool cluster?

#### **Himanshu:**

Node selectors or taints and tolerations direct Kubernetes to schedule specific workloads onto the appropriate matching node pool.

That scheduling configuration ensures workloads land on hardware truly suited to their real resource requirements.

#### **Interviewer:**

Have you designed a multi node pool GKE cluster to efficiently support workloads with truly different resource needs?

#### **Himanshu:**

Yes a cluster running both standard web services and GPU dependent machine learning jobs needed clearly separated node pools for each.

Splitting them into dedicated pools avoided the significant waste of running expensive GPU nodes for workloads that never used them.

That design decision meaningfully reduced overall infrastructure cost while still fully supporting both very different kinds of workloads.
