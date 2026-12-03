# What is the difference between kubectl logs and kubectl logs --previous

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-kubectl-logs-and-kubectl-logs-previous

#### **Interviewer:**

What is the actual difference between kubectl logs and kubectl logs with the previous flag?

#### **Himanshu:**

Plain kubectl logs shows output from the currently running container instance.

Adding the previous flag shows output from the last terminated instance of that same container before its most recent restart.

#### **Interviewer:**

Why would Kubernetes even keep around logs from a container instance that no longer exists?

#### **Himanshu:**

Because the kubelet retains a limited amount of log data from the immediately prior instance specifically to support this kind of post crash debugging.

Without that retention any crash information would be permanently lost the instant a container restarted. Which would make debugging crash loops nearly impossible.

#### **Interviewer:**

What happens if you run kubectl logs with previous against a container that has never crashed or restarted?

#### **Himanshu:**

- It returns an error since there is no previous terminated instance to show logs for
- This is a useful signal on its own confirming the container really has been stable
- It is worth checking before assuming previous logs will always be available

#### **Interviewer:**

Does this previous flag work the same way for a Pod with multiple containers or do you need to specify which one?

#### **Himanshu:**

You need to specify the container name explicitly when a Pod has more than one container.

Otherwise kubectl will either default to the first container or return an error asking you to disambiguate depending on the exact version being used.

#### **Interviewer:**

Have you had to combine the previous flag with a specific container name to debug a multi container Pod?

#### **Himanshu:**

Yes a Pod running both an application container and a sidecar had the sidecar specifically crashing while the main container stayed healthy.

We had to explicitly target the sidecar's container name along with the previous flag to see its crash logs rather than the main container's unrelated ones.

Getting that container name flag right was the only way to isolate which of the two containers was the real source of the problem.
