# What if Kubernetes node crashes?

*HLD › Scalability*

Difficulty: **Medium** · Read: 9 min · Tags: kubernetes, hpa, pdb

> Pod disruption budgets, node affinity, liveness/readiness probes, horizontal pod autoscaler, and cluster autoscaler.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-k8s-node-crashes

#### **Interviewer:**

What if a Kubernetes node crashes?

#### **Himanshu:**

If a Kubernetes node crashes, then all the pods running on that node may stop working temporarily.

But Kubernetes is designed to handle such failures automatically.

The cluster detects that the node is unhealthy and tries to reschedule the affected pods onto other healthy nodes.

This helps maintain application availability even during infrastructure failures.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce application running on Kubernetes.

Suppose one worker node is running:

- payment service pods
- inventory service pods
- notification service pods

Now suddenly the node crashes because of:

- hardware failure
- memory issue
- cloud VM shutdown
- network problem

All pods running on that node become unavailable.

But Kubernetes continuously monitors node health.

Once it detects the node failure, it automatically creates replacement pods on other healthy nodes in the cluster.

So after a short recovery period, services become available again.

#### **Interviewer:**

What happens to user requests during that downtime?

#### **Himanshu:**

Some requests may fail temporarily until new pods become ready.

For example:

- APIs may return errors briefly
- latency may increase
- some in-flight requests may get lost

But because Kubernetes recovers automatically, the outage is usually temporary instead of permanent.

#### **Interviewer:**

How does Kubernetes detect node failure?

#### **Himanshu:**

Kubernetes uses heartbeats between worker nodes and the control plane.

If a node stops sending heartbeats for a certain duration, Kubernetes marks the node as unhealthy or NotReady.

After that:

- pods on that node are considered failed
- replacement pods are scheduled elsewhere

This automatic recovery is one of the biggest strengths of Kubernetes.

#### **Interviewer:**

Can data get lost if a node crashes?

#### **Himanshu:**

Yes, if applications store data only inside the node locally.

That is why production systems usually use persistent storage solutions instead of storing critical data directly inside pods.

For example:

- cloud persistent volumes
- distributed storage systems
- external databases

This ensures data survives even if pods or nodes crash.

#### **Interviewer:**

What if the cluster does not have enough healthy nodes?

#### **Himanshu:**

Then Kubernetes may not be able to reschedule all pods immediately.

Some services may remain unavailable until:

- new nodes are added
- auto-scaling creates more nodes
- resources become free

That is why capacity planning and cluster scaling are very important in production systems.

#### **Interviewer:**

Can Kubernetes prevent all downtime completely?

#### **Himanshu:**

Not completely.

Failures can still cause temporary disruption.

But Kubernetes minimizes downtime using:

- self-healing
- replication
- automatic rescheduling
- health checks

The goal is not avoiding failures completely.

The goal is recovering automatically and quickly when failures happen.

#### **Interviewer:**

Have you seen node failure situations in real projects?

#### **Himanshu:**

Yes.

I once saw a worker node become unhealthy because of resource exhaustion.

Some pods stopped responding temporarily.

Kubernetes automatically rescheduled those pods onto healthy nodes, and services recovered without manual intervention.

That incident showed how important replication and proper resource monitoring are in Kubernetes environments.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

In distributed systems, infrastructure failures are expected.

Kubernetes is designed assuming nodes can crash anytime.

So applications should always be built in a resilient way using replication, health checks, persistent storage, and auto-scaling so the system can recover automatically with minimal downtime.
