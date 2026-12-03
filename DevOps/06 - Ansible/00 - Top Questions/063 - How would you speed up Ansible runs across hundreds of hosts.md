# How would you speed up Ansible runs across hundreds of hosts

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-would-you-speed-up-ansible-runs-across-hundreds-of-hosts

#### **Interviewer:**

How would you speed up Ansible runs across hundreds of hosts?

#### **Himanshu:**

Increasing the number of parallel forks fact caching and enabling pipelining are the main levers worth tuning.

Each addresses a different bottleneck. Concurrency fact gathering overhead and SSH connection overhead respectively.

#### **Interviewer:**

What are the actual specific settings you would tune for each of these three levers?

#### **Himanshu:**

- Increasing the forks setting to run against more hosts truly in parallel at once
- Enabling fact caching so repeated runs do not re gather the same facts every single time
- Enabling pipelining to reduce the number of separate SSH connections needed per task

#### **Interviewer:**

Why does simply increasing forks not solve every kind of performance problem on its own?

#### **Himanshu:**

Because forks only controls parallelism. If the actual bottleneck is fact gathering overhead or SSH connection setup time more forks alone would not meaningfully help with those specific costs.

Understanding which part of your run is slow matters more than blindly tuning every lever without knowing which one is the real bottleneck.

#### **Interviewer:**

How would you go about identifying which specific part of a slow run is the real bottleneck?

#### **Himanshu:**

Using Ansible's own built in profiling callback plugins that break down exactly how much time each task and each host took.

That kind of data driven investigation beats guessing at which optimization to try first based purely on assumption.

#### **Interviewer:**

Have you diagnosed and fixed a real performance bottleneck across a large fleet using this kind of approach?

#### **Himanshu:**

Yes profiling a slow run across several hundred hosts revealed fact gathering was consuming a disproportionate share of our total run time.

Enabling fact caching specifically addressed that actual bottleneck and meaningfully reduced our overall run time far more than blindly increasing forks alone ever would have.

That data driven diagnosis before optimizing was the difference between a targeted effective fix and wasted effort tuning settings that were never the real problem.
