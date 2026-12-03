# What happens when a liveness probe fails repeatedly

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-happens-when-a-liveness-probe-fails-repeatedly

#### **Interviewer:**

What happens when a liveness probe fails repeatedly?

#### **Himanshu:**

The kubelet restarts the container after enough consecutive failures cross the configured failure threshold.

If it keeps failing after being restarted Kubernetes applies an exponential backoff delay between successive restart attempts.

#### **Interviewer:**

Why does Kubernetes apply that backoff delay rather than just restarting immediately every single time it fails?

#### **Himanshu:**

Restarting instantly and repeatedly for a container that keeps failing immediately would waste resources and clutter logs with an endless tight restart loop.

Backoff gives the system some breathing room and also makes the actual pattern of repeated failure considerably more visible and readable in status and logs.

#### **Interviewer:**

What does that backoff behavior look like from a status reporting point of view?

#### **Himanshu:**

- Kubectl get pods shows an increasing restart count for that specific Pod
- The Pod status typically shows CrashLoopBackOff once it has failed and restarted enough times in a row
- Events visible via kubectl describe pod show the actual specific timing and pattern of each restart attempt

#### **Interviewer:**

If a liveness probe keeps failing does Kubernetes ever give up entirely and stop trying to restart it?

#### **Himanshu:**

No it never permanently gives up on its own. It will keep retrying indefinitely with that same exponential backoff delay applied between each attempt.

This is exactly why CrashLoopBackOff requires an actual human to investigate the real underlying cause. Kubernetes alone cannot fix a application bug on its own no matter how long it keeps retrying.

#### **Interviewer:**

Have you had to debug a real CrashLoopBackOff situation caused specifically by a liveness probe?

#### **Himanshu:**

Yes a liveness probe was configured with a far too short timeout for an application that legitimately took a bit longer to respond under real load.

The probe kept timing out even though the application itself was working correctly the whole time.

That triggered repeated unnecessary restarts purely from the probe configuration itself rather than any actual real problem with the application.

Increasing the probe timeout to something more realistic for that application's actual response time resolved the crash loop completely.
