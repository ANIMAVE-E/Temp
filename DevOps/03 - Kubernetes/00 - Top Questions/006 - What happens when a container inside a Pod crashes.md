# What happens when a container inside a Pod crashes

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-happens-when-a-container-inside-a-pod-crashes

#### **Interviewer:**

What happens when a container inside a running Pod crashes?

#### **Himanshu:**

The kubelet on that node notices the container has exited and restarts it according to the Pod's restart policy.

The Pod itself usually stays scheduled on the same node while just that one container gets recreated.

#### **Interviewer:**

What restart policies exist and how do they change that behavior?

#### **Himanshu:**

- Always restarts the container regardless of how it exited and is the default for most workloads
- OnFailure only restarts it if it exited with a nonzero failure code
- Never leaves it stopped after any exit at all

#### **Interviewer:**

What happens if a container keeps crashing over and over again shortly after each restart?

#### **Himanshu:**

Kubernetes applies an exponential backoff between restart attempts rather than restarting instantly every single time.

The delay grows from a few seconds up toward a capped maximum the longer the crashing continues.

Eventually the Pod shows the CrashLoopBackOff status which is really just Kubernetes saying it is still trying but slowing itself down.

#### **Interviewer:**

Have you debugged a container that kept crashing in this way and what was wrong?

#### **Himanshu:**

Yes an application container kept crashing shortly after startup with no obvious error visible in kubectl get pods.

Running kubectl logs against the previous crashed instance showed it was failing to connect to a database because of a missing environment variable.

Fixing that missing variable in the Deployment spec resolved it immediately and the Pod stabilized within one more restart cycle.
