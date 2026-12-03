# What is a Pod's restart count and what does a high value usually indicate

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-pods-restart-count-and-what-does-a-high-value-usually-indicate

#### **Interviewer:**

What is a Pod's restart count and what does a high value usually indicate?

#### **Himanshu:**

The number of times a container within that Pod has been restarted by the kubelet since the Pod started.

A high value usually indicates the container is crashing repeatedly. Something is wrong rather than the Pod running smoothly.

#### **Interviewer:**

What are the actual common causes behind a container that keeps restarting over and over again?

#### **Himanshu:**

- An unhandled exception or bug causing the application process to crash
- The container exceeding its memory limit and being killed
- A failing liveness probe repeatedly triggering a restart
- A missing dependency like a database connection failing at startup

#### **Interviewer:**

How would you narrow down which of those specific causes is behind a given high restart count?

#### **Himanshu:**

Checking kubectl describe pod for the last termination reason is usually the fastest first step.

A reason like OOMKilled points straight at a memory limit issue while a generic error exit code points you toward checking the application's own previous logs instead.

#### **Interviewer:**

Does a high restart count always mean something is currently broken right now or could it just be historical?

#### **Himanshu:**

It could be historical. The count accumulates over the Pod's entire lifetime rather than resetting after the container stabilizes.

A Pod that restarted several times hours ago due to a since fixed issue could still show a high restart count today even though it is currently perfectly healthy.

#### **Interviewer:**

Have you used restart count as an early signal to catch a real problem before it became more serious?

#### **Himanshu:**

Yes we set up monitoring alerting on restart count trending upward for any Deployment rather than waiting for a full outage to notice something was wrong.

That alert caught a slow memory leak days before it would have caused a serious cascading failure across dependent services.

Catching it early through restart count trending gave us time to investigate and fix the leak calmly rather than scrambling during an actual incident.
