# What is a startup probe and when would you need one

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-startup-probe-and-when-would-you-need-one

#### **Interviewer:**

What is a startup probe and when would you need one?

#### **Himanshu:**

It is a probe specifically checking whether a container has finished its initial startup sequence.

While it is active liveness and readiness probes are held off entirely. This gives a slow starting application real room to finish initializing without being killed prematurely.

#### **Interviewer:**

What happens without a startup probe for an application that takes a long time to start?

#### **Himanshu:**

The liveness probe starts checking immediately using its own normal steady state timeout settings.

If startup legitimately takes longer than that timeout allows the liveness probe can fail and trigger a restart before the application ever even finished starting in the first place.

That can create a restart loop purely from a slow but otherwise completely healthy startup sequence.

#### **Interviewer:**

How does a startup probe solve that specific problem?

#### **Himanshu:**

- It runs its own separate check specifically during the startup phase with its own generous timeout allowance
- Liveness and readiness probes simply do not run at all until the startup probe first succeeds
- Once startup succeeds normal liveness and readiness checking begins using their own appropriate steady state settings

#### **Interviewer:**

Could you just solve this same problem by simply setting a longer timeout directly on the liveness probe instead?

#### **Himanshu:**

You could but it comes with a real tradeoff. A longer liveness timeout also means slower detection of a real failure once the application is running normally.

A startup probe lets you keep the liveness probe itself nice and tight for fast failure detection during steady state. It still gives startup itself as much generous time as it needs.

#### **Interviewer:**

Have you had to add a startup probe to fix a real restart loop problem?

#### **Himanshu:**

Yes an application performing a heavy initial data load during startup was regularly getting killed by its liveness probe before that load ever finished.

Adding a startup probe with a generous allowance specifically for that slow initial load completely eliminated those restarts.

The regular liveness probe kept its own tight fast failure detection once the application had finished starting and reached its normal steady state.
