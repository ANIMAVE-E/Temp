# What is a DaemonSet and when would you use one

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-daemonset-and-when-would-you-use-one

#### **Interviewer:**

What is a DaemonSet and when would you use one?

#### **Himanshu:**

A workload type that ensures exactly one copy of a Pod runs on every node in the cluster.

You would use it for something that needs to exist on every single node rather than being scaled independently.

#### **Interviewer:**

What are some real world examples of workloads that belong in a DaemonSet?

#### **Himanshu:**

- Log collection agents that ship logs from every node
- Node level monitoring agents collecting metrics from the host
- Network plugins that need to run on every node to set up Pod networking
- Storage daemons that manage local volumes on each node

#### **Interviewer:**

What happens to a DaemonSet Pod if a new node joins the cluster later?

#### **Himanshu:**

Kubernetes automatically schedules a copy of that DaemonSet's Pod onto the new node as soon as it joins.

You never manually manage the count. It always tracks the current set of nodes automatically.

#### **Interviewer:**

Can you exclude specific nodes from running a DaemonSet's Pod?

#### **Himanshu:**

Yes through node selectors or through tolerations combined with taints on those specific nodes.

A common pattern is excluding a DaemonSet from nodes tainted for a special purpose unless the DaemonSet explicitly tolerates that taint.

#### **Interviewer:**

Have you deployed a DaemonSet in production and what did it manage?

#### **Himanshu:**

Yes we ran a Fluent Bit DaemonSet across every node to collect container logs and forward them to our central logging backend.

Using a DaemonSet meant we never had to think about which nodes needed the agent. Every node automatically got one the moment it joined the cluster.

When we later added a new node pool with GPU machines the DaemonSet picked those up automatically too without any extra configuration on our part.
