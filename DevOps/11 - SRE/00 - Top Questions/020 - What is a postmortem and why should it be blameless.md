# What is a postmortem and why should it be blameless

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-a-postmortem-and-why-should-it-be-blameless

#### **Interviewer:**

What is a postmortem and why should it be blameless?

#### **Himanshu:**

A postmortem is a written review of an incident covering what happened why it happened and what will change.

It should be blameless because assigning blame makes people hide details instead of sharing the full honest picture.

#### **Interviewer:**

Why does blame specifically push people toward hiding details rather than being open about mistakes?

#### **Himanshu:**

- Fear of punishment naturally makes people protect themselves before protecting the truth
- A blame focused culture teaches engineers that honesty about mistakes carries real personal risk
- Withheld details mean the true root cause often stays hidden and the same failure repeats later

#### **Interviewer:**

Does blameless mean nobody is ever held accountable when a mistake causes an incident?

#### **Himanshu:**

No accountability still exists but it focuses on fixing the system rather than punishing the individual involved.

The goal is asking why the system allowed the mistake to happen rather than who happened to make it.

#### **Interviewer:**

How would you introduce a blameless postmortem culture to a team that has never practiced it before?

#### **Himanshu:**

Start by modeling it yourself in the first few postmortems and explicitly naming the norm out loud each time.

Trust builds slowly so leaders need to consistently protect people who share hard truths early on.

#### **Interviewer:**

Have you seen a blameless postmortem uncover something that a blame focused one would have hidden?

#### **Himanshu:**

Yes an engineer admitted they had skipped a review step only because the process felt truly safe to disclose.

That honesty revealed a gap in our review process itself which we then fixed for every future deployment.

If blame had been on the table that detail likely never would have surfaced at all.
