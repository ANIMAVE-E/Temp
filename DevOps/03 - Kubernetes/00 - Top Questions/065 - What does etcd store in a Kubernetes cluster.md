# What does etcd store in a Kubernetes cluster

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-does-etcd-store-in-a-kubernetes-cluster

#### **Interviewer:**

What does etcd store in a Kubernetes cluster?

#### **Himanshu:**

The entire cluster's state. Every object's desired configuration and current status.

Deployments Services Secrets ConfigMaps and everything else Kubernetes tracks all live there.

#### **Interviewer:**

Why did Kubernetes choose etcd specifically rather than a more familiar database for this?

#### **Himanshu:**

Because etcd is a distributed key value store built specifically around strong consistency through the Raft consensus algorithm.

Kubernetes needs every component reading cluster state to see a consistent view. Not eventual consistency that could show stale or conflicting data.

#### **Interviewer:**

What happens if etcd becomes unavailable while the rest of the cluster is running?

#### **Himanshu:**

- The API server can no longer read or write cluster state
- New objects cannot be created and existing ones cannot be updated
- Already running Pods keep working since the kubelet manages them independently of etcd

#### **Interviewer:**

Why does etcd availability matter so much more than losing any single other control plane component?

#### **Himanshu:**

Because it is the single source of truth for the whole cluster. Every other component ultimately depends on it being reachable and consistent.

Losing etcd data entirely without a backup would mean losing the record of what the cluster is even supposed to look like.

#### **Interviewer:**

Have you had to think carefully about etcd's reliability for a real cluster you managed?

#### **Himanshu:**

Yes for a self managed cluster we ran etcd across three dedicated nodes specifically for quorum resilience against a single node failure.

We also set up regular etcd snapshots so a full cluster state restore was possible if something catastrophic happened.

On managed cloud Kubernetes offerings that operational burden is handled for you which is honestly one of the biggest practical reasons teams choose a managed control plane.
