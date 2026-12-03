# What happens when a readiness probe fails

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-happens-when-a-readiness-probe-fails

#### **Interviewer:**

What happens when a readiness probe fails?

#### **Himanshu:**

The Pod gets removed from the Service's Endpoints list immediately.

Traffic stops being routed to it. The Pod itself keeps running though. It is not restarted or killed at all.

#### **Interviewer:**

Why does Kubernetes specifically avoid restarting the Pod in this case? A liveness failure behaves quite differently.

#### **Himanshu:**

Because a readiness failure often reflects a temporary condition rather than an broken container.

The container might just be busy warming up a cache. It could also be waiting on a dependency to become available or briefly overloaded.

Restarting it would not fix any of those conditions and would likely just make things worse by adding unnecessary additional disruption on top.

#### **Interviewer:**

Does the Pod get any kind of second chance to pass the readiness check again later?

#### **Himanshu:**

Yes. Readiness probes keep running continuously and periodically for as long as the Pod exists.

The moment it passes again it gets automatically added back into the Service's Endpoints and starts receiving traffic once more. No manual intervention is needed at all.

#### **Interviewer:**

Can you walk through a concrete real world scenario where this readiness failure and recovery cycle plays out?

#### **Himanshu:**

- A Pod's downstream database dependency becomes briefly unreachable
- The Pod's readiness check starts failing since it cannot verify that dependency
- Kubernetes removes it from Endpoints so no new traffic gets routed to it during that window
- Once the database becomes reachable again the readiness check passes and traffic resumes automatically

#### **Interviewer:**

Have you observed this exact readiness failure and recovery pattern happen in a real production incident?

#### **Himanshu:**

Yes during a brief database maintenance window several Pods correctly failed their readiness checks and were automatically excluded from traffic.

Once the maintenance finished and the database became reachable again those same Pods automatically passed readiness and traffic resumed without anyone needing to manually intervene at any point.

That automatic behavior meaningfully reduced what could have otherwise been a much messier manual recovery process during that maintenance window.
