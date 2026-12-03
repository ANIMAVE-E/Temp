# What is the difference between access modes ReadWriteOnce and ReadWriteMany

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-access-modes-readwriteonce-and-readwritemany

#### **Interviewer:**

What is the actual difference between ReadWriteOnce and ReadWriteMany access modes?

#### **Himanshu:**

ReadWriteOnce allows the volume to be mounted read write by a single node at a time.

ReadWriteMany allows it to be mounted read write by multiple nodes simultaneously.

#### **Interviewer:**

Why can't every storage backend support ReadWriteMany if it sounds like the more flexible option?

#### **Himanshu:**

Because supporting concurrent writes from multiple nodes at once requires the underlying storage to handle real distributed locking and consistency.

Simple block storage like a typical cloud disk is built around a single attached node. Network file systems and distributed storage systems are what support true multi node access.

#### **Interviewer:**

What kinds of workloads need ReadWriteMany rather than being fine with ReadWriteOnce?

#### **Himanshu:**

- Workloads with multiple replicas that all need to read and write the exact same shared files
- Shared media or asset storage accessed by many application instances at once
- Certain batch processing pipelines where multiple worker Pods write into the same output directory

#### **Interviewer:**

What happens if you try scaling a Deployment using a ReadWriteOnce volume to multiple replicas?

#### **Himanshu:**

New Pods that land on a different node than the one already holding that volume will fail to mount it and get stuck.

This is a common source of confusion when someone scales up a Deployment without realizing its storage was never designed for that.

#### **Interviewer:**

Have you hit a real ReadWriteOnce related scaling issue in production?

#### **Himanshu:**

Yes we tried scaling a Deployment from one replica to three without changing its storage setup at all.

Two of the three new Pods got stuck in a pending state because the ReadWriteOnce volume was already attached to the node running the first replica.

We ended up switching that workload to use an NFS backed ReadWriteMany volume specifically to support that scale out safely.
