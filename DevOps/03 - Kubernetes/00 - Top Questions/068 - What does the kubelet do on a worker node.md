# What does the kubelet do on a worker node

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-does-the-kubelet-do-on-a-worker-node

#### **Interviewer:**

What does the kubelet do on a worker node?

#### **Himanshu:**

It is the agent running on every node that manages the containers for Pods scheduled to that node.

It talks to the API server pulling images starting containers and reporting status back continuously.

#### **Interviewer:**

How does the kubelet know which Pods it is responsible for running on its node?

#### **Himanshu:**

It watches the API server for Pod objects assigned to its specific node.

Once the scheduler assigns a Pod to a node the kubelet on that node picks it up and takes over running it.

#### **Interviewer:**

What specific responsibilities does the kubelet carry beyond just starting containers?

#### **Himanshu:**

- Running liveness and readiness probes against containers
- Reporting node and Pod status back to the API server
- Enforcing resource limits on containers through the underlying container runtime
- Mounting volumes that Pods on that node need

#### **Interviewer:**

What happens if a node's kubelet stops reporting in for some reason?

#### **Himanshu:**

The node controller on the control plane notices the missing heartbeat and eventually marks that node as unreachable.

Pods on that node are eventually rescheduled elsewhere once the node is confirmed unhealthy for long enough. Rather than instantly on the very first missed check.

#### **Interviewer:**

Have you debugged an issue that traced back to kubelet behavior specifically?

#### **Himanshu:**

Yes a node kept showing intermittent NotReady status even though the actual machine and network both looked healthy.

Checking the kubelet's own logs on that node showed it was hitting disk pressure thresholds that were silently affecting its ability to report status reliably.

Clearing up unused images and freeing disk space on that node resolved the intermittent flapping completely.
