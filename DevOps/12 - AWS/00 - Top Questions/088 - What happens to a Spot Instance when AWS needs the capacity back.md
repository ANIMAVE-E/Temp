# What happens to a Spot Instance when AWS needs the capacity back

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-happens-to-a-spot-instance-when-aws-needs-the-capacity-back

#### **Interviewer:**

What happens to a Spot Instance when AWS needs the capacity back?

#### **Himanshu:**

AWS sends a termination notice giving a short warning window before reclaiming the instance for other demand.

Applications running on Spot need to handle that interruption gracefully by saving state or shifting work elsewhere in time.

#### **Interviewer:**

Why is that short warning window important for how an application should be designed to run on Spot Instances?

#### **Himanshu:**

- It gives just enough time to checkpoint progress or drain in flight work before the instance disappears
- An application not listening for that signal loses that opportunity and risks losing unsaved work
- Designing around that warning window is central to safely using Spot Instances for any real workload

#### **Interviewer:**

How would an application detect and react to this termination notice in practice?

#### **Himanshu:**

Polling the instance metadata service reveals a termination notice appearing shortly before the actual reclamation happens.

An application checking that endpoint regularly can trigger its own graceful shutdown logic in response.

#### **Interviewer:**

What would happen to a stateful application that had not been designed to handle this kind of interruption at all?

#### **Himanshu:**

It would lose whatever in memory or unsaved state existed at the moment of reclamation potentially causing real data loss.

That risk is exactly why stateful workloads without interruption handling are generally a poor fit for Spot Instances.

#### **Interviewer:**

Have you built an application that correctly handled Spot Instance termination notices to avoid losing in progress work?

#### **Himanshu:**

Yes a processing worker polled for the termination notice and would immediately checkpoint its current progress upon receiving one.

That design meant a reclamation event never lost meaningful work since progress up to that exact point was always safely saved.

It was a straightforward but essential piece of engineering that made running that workload on Spot capacity truly safe.
