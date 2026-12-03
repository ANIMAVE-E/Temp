# What happens if a Pod exceeds its memory limit

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-happens-if-a-pod-exceeds-its-memory-limit

#### **Interviewer:**

What happens if a Pod exceeds its configured memory limit?

#### **Himanshu:**

The container gets OOM killed immediately by the kernel.

Kubernetes then restarts it according to the Pod's restart policy. That typically results in a normal automatic restart rather than the Pod staying down.

#### **Interviewer:**

Why does memory specifically get this hard immediate kill treatment while CPU instead just gets throttled?

#### **Himanshu:**

CPU is a shareable resource. A process can simply be given less CPU time temporarily without anything breaking as a result.

Memory does not work that way at all. Once allocated it cannot simply be partially reclaimed while a process is actively using it.

The only real option once a hard memory boundary is crossed is to kill something to reclaim that memory immediately.

#### **Interviewer:**

How would you confirm after the fact that a Pod was killed specifically for exceeding its memory limit?

#### **Himanshu:**

- Kubectl describe pod shows OOMKilled as the specific last termination reason
- The exit code typically shows 137 which is the standard signature of a SIGKILL
- The restart count on that Pod will have incremented from this specific event

#### **Interviewer:**

If a Pod keeps getting OOM killed repeatedly what would you investigate first?

#### **Himanshu:**

Whether the configured limit is too low for what the application legitimately needs.

Or whether there is an actual real memory leak in the application itself. In that case simply raising the limit would only delay the same eventual failure rather than fixing anything.

#### **Interviewer:**

Have you had to debug a Pod that was repeatedly getting OOM killed in production?

#### **Himanshu:**

Yes a service was being OOM killed every few hours consistently.

Watching its memory usage over time showed it climbing steadily without ever plateauing. That pointed clearly at a leak rather than just a limit that had simply been set too conservatively.

Fixing the actual underlying leak in the application code resolved the repeated kills completely rather than just papering over the symptom by raising the configured limit.
