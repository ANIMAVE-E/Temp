# What is the maxSurge and maxUnavailable setting in a rolling update

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-maxsurge-and-maxunavailable-setting-in-a-rolling-update

#### **Interviewer:**

What do the maxSurge and maxUnavailable settings control in a rolling update?

#### **Himanshu:**

MaxSurge controls how many extra Pods above the desired count can be created temporarily during the rollout.

MaxUnavailable controls how many Pods below the desired count are allowed to be missing at once.

#### **Interviewer:**

Can you walk through a concrete example of how these two values change rollout behavior?

#### **Himanshu:**

With four replicas and maxSurge at one and maxUnavailable at zero the rollout adds one new Pod first before removing any old one.

It never drops below four available Pods the entire time since maxUnavailable is zero. It just temporarily runs at five before settling back to four.

#### **Interviewer:**

Why would a team want maxUnavailable set to zero rather than allowing some Pods to be briefly missing?

#### **Himanshu:**

- It guarantees full capacity is maintained throughout the entire rollout
- It requires enough spare cluster capacity to support the temporary surge
- It is the safer choice for anything that cannot tolerate even a brief capacity dip

#### **Interviewer:**

What would happen if maxSurge was set to zero instead while maxUnavailable allowed some Pods to be missing?

#### **Himanshu:**

Old Pods would need to be removed first to make room before any new ones could start.

That approach uses less spare cluster capacity during the rollout but does dip below full desired capacity for a period. The opposite tradeoff from a surge focused strategy.

#### **Interviewer:**

Have you tuned these values for a real workload where the default settings were not quite right?

#### **Himanshu:**

Yes for a resource constrained cluster with limited spare capacity we had to lower maxSurge from its default since the cluster simply could not fit the extra surge Pods during a rollout.

We compensated by allowing a small maxUnavailable instead which was an acceptable tradeoff for that specific non critical internal service.

For our critical production services we kept the cluster properly sized so we never had to make that same tradeoff there.
