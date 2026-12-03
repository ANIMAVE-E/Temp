# What is the difference between automatic and rolling upgrade modes for a Scale Set

*Azure › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-automatic-and-rolling-upgrade-modes-for-a-scale-set

#### **Interviewer:**

What is the difference between automatic and rolling upgrade modes for a Scale Set?

#### **Himanshu:**

Automatic mode updates all instances simultaneously without any gradual batching or pause between them.

Rolling mode updates instances gradually in controlled batches specifically to minimize disruption during the update process.

#### **Interviewer:**

Why would a team ever choose automatic mode given rolling mode's clear safety advantage during an update?

#### **Himanshu:**

- Automatic mode completes updates faster since there is no batching or pause delaying the overall process
- Some workloads with minimal availability requirements can tolerate the brief disruption automatic mode causes
- Speed of rollout sometimes matters more than gradual caution for certain lower stakes scenarios

#### **Interviewer:**

What kind of workload would be a poor fit for automatic mode given its lack of gradual rollout protection?

#### **Himanshu:**

Any production service where availability during an update truly matters is a poor fit for automatic mode's all at once approach.

Rolling mode's gradual approach is almost always the safer default for anything with real availability requirements.

#### **Interviewer:**

Would you recommend rolling mode as the default choice for most Scale Sets unless a specific reason favors automatic?

#### **Himanshu:**

Yes rolling mode should be the default given its clear safety advantage with automatic reserved for truly low stakes scenarios.

Choosing automatic mode should be a deliberate decision rather than an accidental default for a service that truly needs protection.

#### **Interviewer:**

Have you had to explain why rolling mode is generally the safer choice to a team that had defaulted to automatic mode?

#### **Himanshu:**

Yes a team had left a Scale Set on automatic mode and experienced a brief but real disruption during a routine configuration update.

Switching to rolling mode afterward eliminated that disruption risk for every subsequent update going forward.

That incident made the safety tradeoff concrete rather than just a theoretical recommendation the team had previously overlooked.
