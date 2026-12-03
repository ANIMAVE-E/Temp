# What is the difference between a DaemonSet and a Deployment

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-a-daemonset-and-a-deployment

#### **Interviewer:**

What is the actual difference between a DaemonSet and a Deployment?

#### **Himanshu:**

A Deployment runs a fixed number of Pods you choose. Not tied to how many nodes exist.

A DaemonSet runs exactly one Pod per node automatically. The count changes as nodes join or leave.

#### **Interviewer:**

Why not just set a Deployment's replica count equal to the number of nodes instead of using a separate DaemonSet concept?

#### **Himanshu:**

Because a Deployment's replicas are not tied to nodes at all. The scheduler could place several of them on the same node and none on another.

A DaemonSet specifically guarantees one Pod per node through its own dedicated scheduling behavior that a Deployment simply does not have.

#### **Interviewer:**

How does scaling differ between the two when the cluster changes size?

#### **Himanshu:**

- A Deployment stays at whatever replica count you set regardless of how many nodes exist
- A DaemonSet automatically grows when nodes are added
- A DaemonSet automatically shrinks when nodes are removed
- Neither one requires manual intervention when a Pod fails since both auto restart

#### **Interviewer:**

When would choosing a Deployment over a DaemonSet be the wrong call?

#### **Himanshu:**

Whenever the workload needs to exist on every node rather than at some independent replica count.

Using a Deployment for something like a node level log agent would mean some nodes have no agent at all while others might accidentally get more than one.

#### **Interviewer:**

Have you had to choose between a Deployment and a DaemonSet for a real workload?

#### **Himanshu:**

Yes for a node level security scanning agent that needed visibility into every single node in the cluster.

Using a Deployment would have left coverage gaps depending on scheduling. Switching it to a DaemonSet guaranteed complete coverage across every node automatically.

That switch alone closed a real compliance gap our security team had flagged during an audit.
