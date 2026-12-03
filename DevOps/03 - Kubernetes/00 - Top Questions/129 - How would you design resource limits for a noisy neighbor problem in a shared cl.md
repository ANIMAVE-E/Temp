# How would you design resource limits for a noisy neighbor problem in a shared cluster

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-would-you-design-resource-limits-for-a-noisy-neighbor-problem-in-a-shared-cluster

#### **Interviewer:**

How would you design resource limits to solve a noisy neighbor problem in a shared cluster?

#### **Himanshu:**

Setting proper CPU and memory requests and limits on every workload so one Pod cannot starve others sharing the same node.

Combining that with ResourceQuotas per namespace so one team cannot consume disproportionate cluster wide capacity either.

#### **Interviewer:**

Why does setting only limits without also setting requests fail to fully solve this noisy neighbor problem?

#### **Himanshu:**

Because requests are what the scheduler uses to reserve capacity on a node in the first place.

Without proper requests a Pod could get scheduled onto an already busy node and then compete with its neighbors for resources despite having a limit capping its absolute ceiling.

#### **Interviewer:**

What specific settings matter most for controlling CPU based noisy neighbor problems specifically?

#### **Himanshu:**

- CPU requests to ensure fair scheduling based on reserved capacity
- CPU limits to cap how much a single container can burst to under contention
- QoS class awareness since Guaranteed Pods get preferential treatment under real resource pressure

#### **Interviewer:**

Are there techniques beyond basic requests and limits that help with severe noisy neighbor problems?

#### **Himanshu:**

Yes dedicating separate node pools for particularly demanding or unpredictable workloads keeps their resource usage from ever affecting other teams' nodes at all.

Taints and tolerations can enforce that kind of physical separation so a noisy workload is contained to its own dedicated capacity rather than sharing nodes with everyone else.

#### **Interviewer:**

Have you solved a real noisy neighbor incident using this kind of approach?

#### **Himanshu:**

Yes a batch processing workload with unpredictable CPU spikes was repeatedly starving other services sharing its nodes during those spikes.

Moving that specific workload to its own dedicated node pool with taints preventing anything else from being scheduled there completely eliminated the impact on other teams.

It was a simple fix once we correctly diagnosed the noisy neighbor pattern rather than continuing to just add more resource limits that were not addressing the root cause.
