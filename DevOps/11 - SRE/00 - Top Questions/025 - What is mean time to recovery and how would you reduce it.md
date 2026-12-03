# What is mean time to recovery and how would you reduce it

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-mean-time-to-recovery-and-how-would-you-reduce-it

#### **Interviewer:**

What is mean time to recovery and how would you reduce it?

#### **Himanshu:**

Mean time to recovery measures the average time between detecting a problem and fully restoring the service.

Reducing it means investing in faster diagnosis tools clear runbooks and quick reliable rollback mechanisms.

#### **Interviewer:**

Why do runbooks specifically make such a large difference in reducing recovery time?

#### **Himanshu:**

- A runbook removes the need to reinvent the diagnosis process under pressure during an incident
- It captures institutional knowledge so any responder can act quickly even without deep prior context
- Following a tested runbook is far faster than improvising a fix live during a stressful incident

#### **Interviewer:**

What role does a fast rollback mechanism play in reducing recovery time for a bad deployment?

#### **Himanshu:**

A one command rollback turns a bad deploy from a long investigation into a quick reversal within minutes.

Without that mechanism teams often spend far longer trying to forward fix instead of simply reverting.

#### **Interviewer:**

Would you prioritize reducing detection time or recovery time first if you could only pick one?

#### **Himanshu:**

It depends on which is currently worse but usually recovery gives a faster and more visible improvement.

Fixing recovery first also tends to build momentum and buy in for the harder detection improvements later.

#### **Interviewer:**

Have you reduced mean time to recovery for a service and measured the difference it made?

#### **Himanshu:**

Yes building a tested rollback pipeline cut our average recovery time from around forty minutes to under five.

That single change turned what used to be stressful multi person incidents into quiet routine reversals.

Seeing that shift is what convinced me recovery tooling deserves just as much attention as detection tooling.
