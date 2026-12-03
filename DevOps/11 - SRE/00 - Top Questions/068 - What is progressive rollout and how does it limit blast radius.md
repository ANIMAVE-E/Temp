# What is progressive rollout and how does it limit blast radius

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-progressive-rollout-and-how-does-it-limit-blast-radius

#### **Interviewer:**

What is progressive rollout and how does it limit blast radius?

#### **Himanshu:**

Progressive rollout releases a change to increasing percentages of traffic over time rather than all at once.

It limits blast radius by ensuring only a small fraction of users are exposed to a bad change before it gets caught.

#### **Interviewer:**

Why is exposing a small fraction of users first so much safer than trusting the change works from pre production testing alone?

#### **Himanshu:**

- Pre production environments rarely replicate the full complexity of real production traffic and data
- Real user behavior often surfaces edge cases that testing environments never encounter
- A small real world exposure catches those gaps while the impact is still contained

#### **Interviewer:**

What stages would a typical progressive rollout include as it moves from initial exposure to full release?

#### **Himanshu:**

A common pattern is one percent then ten percent then fifty percent before finally reaching full traffic.

Each stage pauses long enough to observe key metrics before automatically or manually advancing to the next.

#### **Interviewer:**

How would you decide the right pace for advancing through those rollout stages?

#### **Himanshu:**

Balance speed against risk tolerance where higher risk changes move through stages more slowly than routine ones.

A rushed rollout defeats the purpose while an overly cautious one delays value delivery unnecessarily.

#### **Interviewer:**

Have you used progressive rollout to catch a bad change before it reached the majority of users?

#### **Himanshu:**

Yes a change caused elevated error rates at the one percent stage and was automatically halted before wider exposure.

Without progressive rollout that same bug would have hit every user simultaneously with far greater impact.

It remains one of the clearest examples I have of a simple deployment pattern preventing real damage.
