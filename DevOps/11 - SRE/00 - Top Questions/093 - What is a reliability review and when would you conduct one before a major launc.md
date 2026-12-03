# What is a reliability review and when would you conduct one before a major launch

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-a-reliability-review-and-when-would-you-conduct-one-before-a-major-launch

#### **Interviewer:**

What is a reliability review and when would you conduct one before a major launch?

#### **Himanshu:**

A reliability review is a structured assessment checking whether a service is ready to handle expected production load and risk.

It should happen with enough lead time before launch to fix anything the review surfaces as a real concern.

#### **Interviewer:**

Why does the timing of this review matter so much relative to the actual launch date?

#### **Himanshu:**

- A review done too close to launch leaves no time to fix serious problems it finds
- Reviewing too early might miss issues that only appear once the implementation is further along
- Finding the right window balances enough implementation maturity against enough time to react

#### **Interviewer:**

What areas would a thorough reliability review typically cover before a major launch?

#### **Himanshu:**

Capacity planning monitoring coverage failure handling and an on call plan all need to be ready before launch.

Missing any one of those areas can turn a well built feature into a painful reliability incident after launch.

#### **Interviewer:**

Who should be involved in conducting a reliability review beyond the team building the new service?

#### **Himanshu:**

An independent SRE or reliability focused reviewer outside the immediate team tends to catch blind spots the builders miss.

Fresh outside eyes often ask questions the team building the feature never thought to ask themselves.

#### **Interviewer:**

Have you conducted a reliability review that caught a serious gap before a major launch went out?

#### **Himanshu:**

Yes a review caught that a new service had no defined alerting at all just days before its planned public launch.

Fixing that gap before launch prevented what would have been a completely blind response to any early production issue.

That review is a big reason I now insist on this step for every major launch regardless of how confident the team feels.
