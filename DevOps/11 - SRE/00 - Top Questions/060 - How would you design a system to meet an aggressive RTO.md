# How would you design a system to meet an aggressive RTO

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-design-a-system-to-meet-an-aggressive-rto

#### **Interviewer:**

How would you design a system to meet an aggressive RTO?

#### **Himanshu:**

Keep a hot standby ready with automated failover rather than relying on manual recovery steps during the event.

Every manual step in the recovery path adds delay that an aggressive RTO usually cannot afford.

#### **Interviewer:**

Why does automation matter so much more for an aggressive RTO than it would for a looser recovery target?

#### **Himanshu:**

- Manual steps take time to execute correctly especially under the stress of a real disaster
- Automation removes human reaction time from the critical recovery path entirely
- A tight RTO leaves little room for the delay a manual process inevitably introduces

#### **Interviewer:**

What would you test regularly to ensure the automated recovery path stays reliable over time?

#### **Himanshu:**

Run scheduled disaster recovery drills that trigger the automated failover rather than only reviewing the plan on paper.

Regular drills catch configuration drift that would otherwise only surface during a real and costly disaster.

#### **Interviewer:**

Would you say meeting an aggressive RTO is purely a technical challenge or does process matter too?

#### **Himanshu:**

Both matter since even perfect automation still needs clear escalation and decision authority during a real event.

Process gaps can add delay just as easily as a technical gap in the automated recovery path itself.

#### **Interviewer:**

Have you built a system that successfully met an aggressive RTO during a real disaster event?

#### **Himanshu:**

Yes an automated regional failover met a fifteen minute RTO during an actual cloud provider region outage.

The automation triggered without any manual intervention and traffic shifted cleanly within the target window.

That real world validation was far more convincing than any tabletop exercise could ever have been.
