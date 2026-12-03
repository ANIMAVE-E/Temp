# How would you debug a Pod stuck in CrashLoopBackOff

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-would-you-debug-a-pod-stuck-in-crashloopbackoff

#### **Interviewer:**

How would you debug a Pod stuck in CrashLoopBackOff?

#### **Himanshu:**

Kubectl logs first. Specifically checking the previous container's logs since the current one may have very little output yet.

That previous log almost always shows exactly why the container crashed the last time it ran.

#### **Interviewer:**

What if the logs themselves are not immediately clear about what went wrong?

#### **Himanshu:**

- Kubectl describe pod shows recent events including the actual exit code and reason for termination
- Checking whether the exit code points at an application crash versus something like an OOM kill
- Comparing the container's actual command and configuration against what worked before if this is a regression

#### **Interviewer:**

What are the most common actual root causes behind a CrashLoopBackOff in practice?

#### **Himanshu:**

An application error causing it to exit immediately on startup. A missing required environment variable or config file.

A failing liveness probe repeatedly restarting it before it ever gets a real chance to fully start. An OOM kill from a memory limit set too low.

#### **Interviewer:**

How would you distinguish between an application crash and a liveness probe induced restart?

#### **Himanshu:**

The exit code and termination reason from kubectl describe pod usually make that distinction clear directly.

An application crash typically shows a nonzero application specific exit code. A liveness probe failure shows a termination reason explicitly referencing the probe itself rather than the application's own exit behavior.

#### **Interviewer:**

Have you debugged a real CrashLoopBackOff and what turned out to be the actual root cause?

#### **Himanshu:**

Yes a Pod was crash looping right after a deploy and the previous logs showed a missing environment variable the application required at startup.

A recent change to the Deployment manifest had accidentally removed that variable during an unrelated edit.

Adding it back resolved the crash loop immediately. It was a good reminder to always check the previous container's logs first rather than staring at an empty current log and assuming there is nothing to learn from it.
