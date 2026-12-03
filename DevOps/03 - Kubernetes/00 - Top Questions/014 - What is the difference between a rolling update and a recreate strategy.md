# What is the difference between a rolling update and a recreate strategy

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-a-rolling-update-and-a-recreate-strategy

#### **Interviewer:**

What is the difference between a rolling update and a recreate strategy for a Deployment?

#### **Himanshu:**

A rolling update replaces old Pods with new ones gradually while keeping some capacity available the whole time.

A recreate strategy kills every existing Pod first and only then creates the new ones.

#### **Interviewer:**

Why would anyone choose recreate over rolling update given it causes downtime?

#### **Himanshu:**

- When old and new versions cannot run side by side against the same shared resource
- When a database schema change makes running both versions simultaneously unsafe
- When simplicity matters more than availability for a low traffic internal tool

#### **Interviewer:**

How does a rolling update guarantee some capacity stays available the whole time?

#### **Himanshu:**

Through the maxSurge and maxUnavailable settings on the Deployment. They control how many new Pods can be added ahead of old ones being removed and how many can be temporarily missing.

Kubernetes uses those two numbers to bring up new Pods and wait for them to become ready before terminating old ones. Step by step until the rollout finishes.

#### **Interviewer:**

What happens if a new Pod during a rolling update fails its readiness probe partway through?

#### **Himanshu:**

The rollout pauses at that point rather than continuing to replace more old Pods with a version that appears broken.

This is one of the biggest practical benefits of rolling updates. A bad rollout naturally stalls itself instead of taking the whole service down.

#### **Interviewer:**

Have you had to choose recreate over rolling update for a real deployment?

#### **Himanshu:**

Yes for a batch processing service that held an exclusive lock on a shared file resource during startup.

Running old and new Pods simultaneously would have caused both to fight over that same lock so recreate was the safer choice despite the brief downtime.

For anything user facing though rolling update has always been the default we reach for first.
