# What is an Auto Scaling Group and what triggers scaling

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-an-auto-scaling-group-and-what-triggers-scaling

#### **Interviewer:**

What is an Auto Scaling Group and what triggers scaling?

#### **Himanshu:**

An Auto Scaling Group manages a fleet of instances automatically adding or removing capacity based on defined conditions.

Scaling triggers commonly include CPU utilization request count or a custom CloudWatch metric crossing a defined threshold.

#### **Interviewer:**

Why is defining the right scaling trigger such an important design decision for an Auto Scaling Group?

#### **Himanshu:**

- The wrong trigger metric can scale too late leaving the system overwhelmed during a real spike
- It can also scale too aggressively wasting money reacting to normal short lived fluctuation
- Choosing a metric that truly reflects load is central to making the whole group behave correctly

#### **Interviewer:**

What would make CPU utilization a poor scaling trigger for a specific type of workload?

#### **Himanshu:**

A memory bound or IO bound workload might show low CPU usage even while truly struggling under real load.

Scaling on the wrong metric in that case would fail to react even as the system approaches its actual limit.

#### **Interviewer:**

How would you validate that a chosen scaling trigger is working well for a specific workload?

#### **Himanshu:**

Monitor whether scaling events correlate with real periods of struggle rather than firing randomly or missing real spikes.

That validation over time confirms whether the chosen metric truly reflects the workload's real capacity pressure.

#### **Interviewer:**

Have you had to change an Auto Scaling Group's trigger metric after discovering it was not reflecting real load?

#### **Himanshu:**

Yes a group scaled on CPU while the real bottleneck was request queue depth on a memory bound service.

Switching the trigger to a custom queue depth metric finally made scaling events match the workload's true pressure points.

That change resolved a pattern of the group scaling too late during real traffic spikes.
