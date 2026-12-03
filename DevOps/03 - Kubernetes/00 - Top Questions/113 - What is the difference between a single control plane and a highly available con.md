# What is the difference between a single control plane and a highly available control plane setup

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-a-single-control-plane-and-a-highly-available-control-plane-setup

#### **Interviewer:**

What is the actual difference between a single control plane and a highly available control plane setup?

#### **Himanshu:**

A single control plane runs one instance of each control plane component with no redundancy.

A highly available setup runs multiple replicas of the API server and controller manager along with a proper etcd quorum spread across nodes.

#### **Interviewer:**

What breaks first if a single node running the entire control plane fails?

#### **Himanshu:**

Everything at once. The API server the scheduler the controller manager and etcd all disappear simultaneously since they were all on that one machine.

Existing workloads keep running briefly since the data plane is independent but nothing new can be scheduled or changed until the control plane comes back.

#### **Interviewer:**

What specifically needs to be replicated to achieve a highly available control plane?

#### **Himanshu:**

- Multiple API server replicas typically behind a load balancer
- Multiple etcd members forming a proper quorum
- Multiple scheduler and controller manager instances using leader election so only one is active at a time

#### **Interviewer:**

Why do the scheduler and controller manager use leader election rather than all running actively at once like the API server does?

#### **Himanshu:**

Because having multiple schedulers or controller managers all making decisions simultaneously could cause conflicting actions.

Leader election ensures only one instance is active making decisions at a time. The others stay ready to take over instantly if the active one fails.

#### **Interviewer:**

Have you had to set up or manage a highly available control plane for a real cluster?

#### **Himanshu:**

Yes for a self managed production cluster we ran three control plane nodes each with their own API server and etcd member behind a load balancer.

When one control plane node had a hardware issue the cluster stayed fully operational the entire time since the other two nodes kept everything running without any visible disruption.

That real world test validated the investment in HA setup was worth it well beyond just satisfying a checklist requirement.
