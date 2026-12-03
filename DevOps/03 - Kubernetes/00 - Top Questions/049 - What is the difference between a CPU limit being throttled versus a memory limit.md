# What is the difference between a CPU limit being throttled versus a memory limit being OOM killed

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-a-cpu-limit-being-throttled-versus-a-memory-limit-being-oom-killed

#### **Interviewer:**

What is the actual difference between a CPU limit being throttled versus a memory limit being OOM killed?

#### **Himanshu:**

CPU throttling slows a container down. It keeps running just more slowly without being killed at all.

Memory hitting its limit results in an immediate kill of the offending process. There is no equivalent gentle slowdown option available for memory at all.

#### **Interviewer:**

Why is this fundamental difference rooted in how CPU and memory work as resources at a technical level?

#### **Himanshu:**

CPU time can be rationed and shared incrementally over time without anything breaking as a direct result.

Memory allocated to a running process cannot simply be partially taken away mid use without corrupting whatever that process was actively doing with it.

That fundamental technical difference is exactly why the two limits produce such different practical consequences when a container exceeds them.

#### **Interviewer:**

Does that mean CPU throttling is always harmless compared to a memory OOM kill?

#### **Himanshu:**

Not entirely harmless. Aggressive throttling can meaningfully degrade an application's actual real performance and responsiveness.

It just does not cause an outright hard crash the way exceeding a memory limit does.

A heavily throttled container might still fail its liveness probe simply because it has become too slow to respond within a normal expected timeout window.

#### **Interviewer:**

How would you detect that a container is being throttled by its CPU limit in a real cluster?

#### **Himanshu:**

- Container runtime metrics typically expose a specific throttling counter you can watch directly
- Kubectl top shows current CPU usage relative to the configured limit
- A consistently high CPU usage number sitting right at the configured limit is a strong practical signal something is being throttled

#### **Interviewer:**

Have you had to distinguish between throttling and an OOM kill while debugging a real performance issue?

#### **Himanshu:**

Yes a service was intermittently slow and initially it was not obvious whether that was memory or CPU related at all.

Checking restart counts and OOMKilled status ruled memory out completely. CPU metrics then confirmed it was being throttled quite heavily and consistently.

Raising the CPU limit resolved the slowness immediately. That confirmed throttling really had been the actual real root cause all along.
