# How would you view logs from a previous crashed container in a Pod

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-would-you-view-logs-from-a-previous-crashed-container-in-a-pod

#### **Interviewer:**

How would you view logs from a previous crashed container in a Pod?

#### **Himanshu:**

With kubectl logs against that Pod using the previous flag.

It returns logs from the last terminated instance of that container rather than the currently running replacement.

#### **Interviewer:**

Why does that previous flag matter? Wouldn't the currently running container show the same crash information?

#### **Himanshu:**

No. Once a crashed container restarts a fresh new container instance starts logging from scratch.

The crash information you need to debug what went wrong only exists in that previous now terminated instance's logs.

#### **Interviewer:**

What happens if you try to check previous logs but the container has already restarted several times since the crash you care about?

#### **Himanshu:**

- Kubectl logs with previous only shows the immediately prior instance
- Anything further back than that is generally not retained by the kubelet
- This is where shipping logs to a persistent external backend matters for anything beyond the most recent crash

#### **Interviewer:**

Why would a container restart itself repeatedly rather than staying crashed for someone to investigate?

#### **Himanshu:**

Because the default restart policy automatically restarts it according to the Pod's configuration.

That automatic restart is useful for resilience but it also means the crash evidence is time sensitive if you have not shipped logs somewhere persistent.

#### **Interviewer:**

Have you used the previous logs flag to solve a real crash investigation?

#### **Himanshu:**

Yes an application container kept crashing every few minutes with no obvious cause visible from its current running state.

Running kubectl logs with previous against it showed a clear out of memory error right at the end of the log output that the currently running instance's fresh logs had no trace of at all.

That one piece of evidence pointed us straight at a memory leak in a recent code change rather than us needing to guess blindly.
