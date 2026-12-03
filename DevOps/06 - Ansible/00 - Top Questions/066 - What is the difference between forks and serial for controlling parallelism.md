# What is the difference between forks and serial for controlling parallelism

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-forks-and-serial-for-controlling-parallelism

#### **Interviewer:**

What is the actual difference between forks and serial for controlling parallelism?

#### **Himanshu:**

Forks controls the maximum number of hosts Ansible can process simultaneously across the whole run.

Serial controls how many hosts are included in each batch for a specific play. A different kind of grouping concept.

#### **Interviewer:**

Can these two settings interact with each other within the same play?

#### **Himanshu:**

- Serial defines how many hosts are in each batch being processed
- Forks caps how many of those hosts within that batch can run truly in parallel at once
- If serial exceeds forks the batch itself still gets throttled down to the forks limit

#### **Interviewer:**

Why would you want serial set lower than forks rather than just relying on forks alone to control everything?

#### **Himanshu:**

Because serial is about limiting deployment exposure and enabling staged rollouts. Forks is about raw execution parallelism performance.

They solve fundamentally different problems even though both technically control how many hosts are being worked with at any given moment.

#### **Interviewer:**

Would you recommend setting forks very high just to maximize raw performance regardless of what serial is set to?

#### **Himanshu:**

Not necessarily. Very high forks could overwhelm your control node's own resources or the target infrastructure's own capacity to handle that many simultaneous connections.

Tuning forks to match your actual control node's capacity is more sensible than just maximizing it purely for the sake of raw speed.

#### **Interviewer:**

Have you had to tune forks specifically to avoid overwhelming your control node's own resources?

#### **Himanshu:**

Yes we initially set forks quite high assuming more parallelism was always better and our control node started struggling with memory pressure under that load.

Lowering forks to a more reasonable value that our control node could handle comfortably resolved that resource pressure while still delivering solid overall performance.

It was a good reminder that forks needs to be tuned against your actual control node's real capacity. Not just set as high as possible purely for theoretical maximum throughput.
