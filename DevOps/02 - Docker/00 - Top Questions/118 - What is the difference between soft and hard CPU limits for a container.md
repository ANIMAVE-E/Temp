# What is the difference between soft and hard CPU limits for a container

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-soft-and-hard-cpu-limits-for-a-container

#### **Interviewer:**

What is the actual difference between a soft and a hard CPU limit for a container?

#### **Himanshu:**

A hard limit like --cpus is an absolute ceiling. The container cannot exceed it no matter how much idle capacity is available.

A soft limit like CPU shares is instead a relative priority weighting that only matters under real contention.

#### **Interviewer:**

Can you walk through a concrete example showing how CPU shares behave under contention versus no contention?

#### **Himanshu:**

- With no contention both containers can freely use as much CPU as they need regardless of share weighting
- Under contention the one with double the shares gets roughly double the CPU time relative to the other
- The moment contention eases both containers can freely use more CPU again

#### **Interviewer:**

Given that difference when would you prefer a hard limit over a soft one or the reverse?

#### **Himanshu:**

A hard limit is appropriate when you specifically need a predictable absolute ceiling for capacity planning.

Soft limits are better when you want efficient overall utilization letting workloads freely burst above their nominal share.

#### **Interviewer:**

Can you combine both of these together on the exact same container?

#### **Himanshu:**

Yes and that combination is quite common in practice.

CPU shares for relative fair priority during contention plus a hard cpus limit as an absolute upper ceiling that is never exceeded.

#### **Interviewer:**

Have you had to choose between these two approaches for a real workload?

#### **Himanshu:**

Yes. A batch processing workload that ran only occasionally benefited enormously from bursting so it used CPU shares specifically.

A separate latency sensitive service that needed predictable performance used a hard cpus limit instead.
