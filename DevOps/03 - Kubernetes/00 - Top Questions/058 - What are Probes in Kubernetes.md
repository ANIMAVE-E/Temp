# What are Probes in Kubernetes

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-are-probes-in-kubernetes

#### **Interviewer:**

What are Probes in Kubernetes?

#### **Himanshu:**

They are health checks Kubernetes runs against a container to determine whether it is working correctly.

There are three types. Liveness. Readiness. Startup. Each answers a different question about the container's actual state.

#### **Interviewer:**

Can you walk through what each of those three probe types checks?

#### **Himanshu:**

- Liveness checks whether the container is still working at all. A failure triggers a restart
- Readiness checks whether the container is ready to receive traffic right now. A failure removes it from Service Endpoints without restarting it
- Startup checks whether the container has finished its initial startup process before liveness and readiness checks even begin

#### **Interviewer:**

Why does Kubernetes need three separate probe types rather than just one single generic health check?

#### **Himanshu:**

Because each one answers a meaningfully different question with a different consequence attached to failing it.

A container that is alive but not yet ready to serve traffic should not be restarted at all. It should just be temporarily excluded from receiving traffic until it becomes ready.

Conflating those two different states into one single check would lead to unnecessary restarts or premature traffic routing in exactly the wrong situations.

#### **Interviewer:**

Why does startup probe specifically need to exist as separate from liveness?

#### **Himanshu:**

Some applications take a long time to start up fully.

Without a startup probe a liveness probe configured with a normal steady state timeout might fail during that legitimately slow startup window and trigger an unwanted restart before the application ever even had a real chance to finish starting.

A startup probe gives the container extra time during startup specifically. It only hands off to the regular liveness checks once startup has completed.

#### **Interviewer:**

Have you had to add or fix probe configuration to solve a real problem?

#### **Himanshu:**

Yes a service with a slow startup sequence was getting killed repeatedly by its liveness probe before it ever finished initializing.

Adding a proper startup probe with enough allowed time for that slow initialization fixed the repeated restarts immediately.

The regular liveness probe then only kicked in once the application had finished starting and was ready to be monitored normally.
