# What is the Container Network Interface and what does it standardize

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-container-network-interface-and-what-does-it-standardize

#### **Interviewer:**

What is the Container Network Interface and what does it standardize?

#### **Himanshu:**

A specification defining how container runtimes and network plugins talk to each other to set up Pod networking.

It standardizes the interface so any CNI compliant plugin works with any CNI compliant runtime without custom integration work.

#### **Interviewer:**

What specific responsibility does a CNI plugin carry out for each Pod?

#### **Himanshu:**

- Assigning an IP address to the Pod's network namespace
- Setting up routes so that Pod can reach other Pods across the cluster
- Cleaning up that networking configuration when the Pod is deleted

#### **Interviewer:**

Why does this standardization matter for a platform team choosing networking for their cluster?

#### **Himanshu:**

Because it means switching CNI plugins does not require rewriting how Kubernetes itself schedules and manages Pods.

Calico Flannel Cilium and others all implement the same CNI interface which means the rest of the cluster does not need to know or care which one is running underneath.

#### **Interviewer:**

Does every CNI plugin provide identical networking capability or do they meaningfully differ?

#### **Himanshu:**

They differ quite a lot in practice. Some support NetworkPolicy enforcement and some do not. Some offer advanced features like encryption or observability that others lack entirely.

Choosing a CNI plugin matters beyond just basic connectivity. It directly affects what security and networking features are available to the rest of the cluster.

#### **Interviewer:**

Have you had to evaluate or switch CNI plugins for a real cluster based on a capability gap?

#### **Himanshu:**

Yes we migrated from a basic CNI plugin to Cilium specifically because we needed real NetworkPolicy enforcement that the original plugin simply did not support.

That migration was a careful process since it touched every Pod's networking. We tested it thoroughly on a staging cluster before rolling it out to production.

Once migrated we finally had the network segmentation our security team had been asking for since our original CNI choice had silently never enforced it at all.
