# How would you write a script to automatically rotate a Kubernetes Secret and restart dependent Pods

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-automatically-rotate-a-kubernetes-secret-and-restart-dependent-pods

#### **Interviewer:**

How would you write a script to automatically rotate a Kubernetes Secret and restart dependent Pods?

#### **Himanshu:**

Generating a new secret value updating the Secret object then triggering a rolling restart of Deployments consuming it.

That sequence ensures the new value is in place before the dependent Pods pick it up during their restart.

#### **Interviewer:**

Why would you need to explicitly trigger a restart rather than assuming Pods automatically pick up the updated Secret?

#### **Himanshu:**

- A Secret mounted as an environment variable does not automatically refresh inside an already running Pod
- Only a new Pod reads the updated Secret value at its own startup
- Without an explicit restart existing Pods would keep using the old stale secret value indefinitely

#### **Interviewer:**

How would you identify which Deployments depend on this specific Secret before triggering their restart?

#### **Himanshu:**

Searching Deployment specs for references to that Secret name rather than guessing which ones might use it.

That programmatic search avoids missing a dependent Deployment or unnecessarily restarting one that does not use it.

#### **Interviewer:**

Would you roll the restart out across every dependent Deployment simultaneously or stagger it?

#### **Himanshu:**

Staggering it across dependent Deployments limits actual blast radius if the new secret value turns out to be invalid.

A small batch first followed by the rest once confidence is established is safer than restarting everything all at once.

#### **Interviewer:**

Have you built and used this kind of automated Secret rotation and restart script for a real cluster?

#### **Himanshu:**

Yes a script rotated a shared database credential Secret and triggered rolling restarts across every dependent Deployment.

Staggering the rollout let us catch and fix a formatting issue in the new value before it affected every service.

That staged approach turned what could have been a risky mass rotation into a safe controlled rollout.
