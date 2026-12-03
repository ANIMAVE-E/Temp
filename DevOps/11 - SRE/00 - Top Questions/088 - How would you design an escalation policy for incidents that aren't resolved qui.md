# How would you design an escalation policy for incidents that aren't resolved quickly

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-design-an-escalation-policy-for-incidents-that-arent-resolved-quickly

#### **Interviewer:**

How would you design an escalation policy for incidents that aren't resolved quickly?

#### **Himanshu:**

Define clear time based triggers that automatically bring in additional responders or leadership as an incident drags on.

Escalation should happen based on elapsed time and severity rather than depending on someone remembering to ask for help.

#### **Interviewer:**

Why should escalation be automatic and time based rather than relying on a responder to request help themselves?

#### **Himanshu:**

- Responders deep in an investigation often underestimate how long they have already been stuck
- Asking for help can feel like admitting failure which delays escalation that should have happened sooner
- An automatic trigger removes that hesitation and ensures help arrives on a predictable schedule

#### **Interviewer:**

What time thresholds would you set for escalating a severity one incident that remains unresolved?

#### **Himanshu:**

A common pattern brings in a second senior engineer at thirty minutes and leadership visibility at one hour.

Those specific thresholds should be tuned based on the organization's own typical resolution times and risk tolerance.

#### **Interviewer:**

Would this same escalation policy apply the same way to a lower severity incident that takes longer than expected?

#### **Himanshu:**

The thresholds would typically stretch longer for lower severity incidents given the lower urgency and impact involved.

Matching escalation aggressiveness to actual severity avoids overwhelming leadership with every minor prolonged issue.

#### **Interviewer:**

Have you designed an escalation policy that caught a stuck incident before it dragged on far longer than necessary?

#### **Himanshu:**

Yes a time based trigger brought in a second engineer on a stuck incident who spotted the issue within minutes.

The original responder had been fixated on one theory and a fresh perspective was exactly what the incident needed.

That policy has since caught several similar stuck investigations before they dragged on unnecessarily long.
