# How would you safely drain a node for maintenance

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-would-you-safely-drain-a-node-for-maintenance

#### **Interviewer:**

How would you safely drain a node for maintenance?

#### **Himanshu:**

With kubectl drain against that node's name which cordons it and evicts its Pods gracefully.

Cordoning first prevents any new Pods from being scheduled there while the eviction happens.

#### **Interviewer:**

What does that eviction process respect to make sure it stays safe rather than just forcefully removing everything?

#### **Himanshu:**

- Any PodDisruptionBudget configured for the workloads running on that node
- Graceful termination periods so Pods get a chance to shut down cleanly
- The drain command will pause or fail rather than violate a PodDisruptionBudget

#### **Interviewer:**

What would happen if you skipped cordoning and just deleted Pods directly on that node instead?

#### **Himanshu:**

The scheduler could immediately place new Pods right back onto that same node since nothing told it to stop.

You would end up fighting the scheduler the whole time instead of the node draining down to empty and staying that way.

#### **Interviewer:**

Does kubectl drain wait for replacement Pods to become ready elsewhere before considering itself done?

#### **Himanshu:**

Not directly. It focuses on evicting Pods from the node being drained rather than tracking readiness of their replacements elsewhere.

That is exactly why having a proper PodDisruptionBudget matters. It is what prevents draining from happening faster than new capacity can absorb the load.

#### **Interviewer:**

Have you drained a node in a real production cluster and had it go smoothly because of proper preparation?

#### **Himanshu:**

Yes for a planned hardware maintenance window we drained several nodes one at a time rather than all at once.

Because every critical workload had a proper PodDisruptionBudget configured the drains paused automatically whenever needed rather than ever risking taking down too much capacity at once.

The entire maintenance window completed with zero customer facing impact which was directly attributable to having that PodDisruptionBudget safety net already in place beforehand.
