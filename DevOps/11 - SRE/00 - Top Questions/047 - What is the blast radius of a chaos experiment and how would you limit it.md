# What is the blast radius of a chaos experiment and how would you limit it

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-blast-radius-of-a-chaos-experiment-and-how-would-you-limit-it

#### **Interviewer:**

What is the blast radius of a chaos experiment and how would you limit it?

#### **Himanshu:**

Blast radius is the scope of impact a chaos experiment could have if things go worse than expected.

Limiting it means scoping the experiment to a small isolated portion of traffic or infrastructure rather than the whole system.

#### **Interviewer:**

Why is deliberately limiting scope more valuable early on than trying to prove resilience at full scale immediately?

#### **Himanshu:**

- A small scope contains any surprise within a manageable and recoverable boundary
- Early confidence built on small experiments justifies expanding scope later with less risk
- A failed large scale experiment early on can do real damage before anyone learns anything useful

#### **Interviewer:**

What techniques would you use to physically limit an experiment's blast radius during execution?

#### **Himanshu:**

Feature flags targeting a small traffic percentage or restricting the experiment to a single availability zone.

Canary style targeting lets the team observe real impact on a controlled slice before touching everything else.

#### **Interviewer:**

Would you ever expand blast radius mid experiment if things were going smoothly?

#### **Himanshu:**

Only with a predefined plan for that expansion rather than an improvised decision made in the moment.

Planning the escalation steps ahead of time keeps even an expanding experiment safe and controlled.

#### **Interviewer:**

Have you had a chaos experiment's blast radius end up larger than planned and had to react?

#### **Himanshu:**

Yes a targeted experiment accidentally affected a shared dependency wider than the intended scope due to a config mistake.

We aborted immediately and the impact stayed limited thanks to the abort mechanism we had built in advance.

That near miss taught us to double check dependency boundaries even more carefully before every future experiment.
