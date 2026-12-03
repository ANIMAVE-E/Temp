# What is a Job and how is it different from a Deployment

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-job-and-how-is-it-different-from-a-deployment

#### **Interviewer:**

What is a Job and how is it different from a Deployment?

#### **Himanshu:**

A Job runs a Pod to completion once and considers itself done when that Pod finishes successfully.

A Deployment keeps its Pods running continuously and restarts them forever if they ever exit.

#### **Interviewer:**

What would go wrong if you ran a one time task like a database migration as a Deployment instead of a Job?

#### **Himanshu:**

A Deployment would treat the migration script exiting as a crash and keep restarting it over and over.

That could mean the migration runs many times in a row when it was only ever meant to run exactly once.

#### **Interviewer:**

How does a Job know when it has succeeded and can stop trying?

#### **Himanshu:**

- It tracks the exit code of the container the Pod runs
- A zero exit code marks that Pod as successfully completed
- The completions field controls how many successful Pod runs the Job needs before it is fully done
- The backoffLimit field caps how many times a failing Pod gets retried before the Job gives up entirely

#### **Interviewer:**

Can a Job run multiple Pods in parallel rather than just one at a time?

#### **Himanshu:**

Yes through the parallelism field which controls how many Pods run concurrently while working toward the completions target.

This is useful for something like processing a batch of independent work items faster by spreading them across several Pods at once.

#### **Interviewer:**

Have you used a Job for a real one time task in production?

#### **Himanshu:**

Yes for a data backfill script that needed to run exactly once against production data after a schema change.

Running it as a Job meant we got automatic retry on transient failure and a clean completed status we could check before considering the backfill done.

Trying to run something like that manually with kubectl run would have given us none of that retry safety or completion tracking.
