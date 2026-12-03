# What is Compute Engine Autoscaling based on and what triggers it

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-compute-engine-autoscaling-based-on-and-what-triggers-it

#### **Interviewer:**

What is Compute Engine Autoscaling based on and what triggers it?

#### **Himanshu:**

Autoscaling can be based on CPU utilization load balancer capacity Cloud Monitoring metrics or a defined schedule.

It triggers when the selected metric crosses a defined threshold prompting the Managed Instance Group to add or remove instances accordingly.

#### **Interviewer:**

Why does having multiple possible trigger metrics matter rather than relying on just CPU utilization alone?

#### **Himanshu:**

- A memory bound or IO bound workload might show low CPU usage even while truly struggling under real load
- Custom Cloud Monitoring metrics let scaling reflect a signal that truly matters for that particular workload's real bottleneck
- Choosing the wrong trigger metric can mean scaling reacts too late or not at all during real capacity pressure

#### **Interviewer:**

What would make CPU utilization a poor autoscaling trigger for a specific type of workload?

#### **Himanshu:**

A queue processing workload might show comfortable CPU usage while its actual bottleneck is a growing unprocessed message backlog.

Scaling on CPU in that case would fail to react even as the real capacity pressure signal kept climbing unnoticed.

#### **Interviewer:**

How would you validate that a chosen autoscaling trigger is truly reflecting real capacity pressure for a specific workload?

#### **Himanshu:**

Monitor whether scaling events correlate with real periods of struggle rather than firing randomly or missing real spikes.

That validation over time confirms whether the chosen metric truly reflects the workload's real capacity pressure.

#### **Interviewer:**

Have you had to change an autoscaling trigger metric after discovering it was not reflecting real load for a workload?

#### **Himanshu:**

Yes a group scaled on CPU while the real bottleneck was queue depth on a message processing workload.

Switching the trigger to a custom Cloud Monitoring queue depth metric finally made scaling events match the workload's true pressure points.

That change resolved a pattern of the group scaling too late during real traffic spikes.
