# How would you ensure postmortem action items actually get prioritized against feature work

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-ensure-postmortem-action-items-actually-get-prioritized-against-feature-work

#### **Interviewer:**

How would you ensure postmortem action items get properly prioritized against feature work?

#### **Himanshu:**

Track every action item in the same system used for feature work so it competes visibly rather than living in a separate forgotten list.

Assign a clear owner and due date and review open items on a recurring cadence rather than only at postmortem time.

#### **Interviewer:**

Why does tracking action items in a separate system from feature work tend to guarantee they eventually get forgotten?

#### **Himanshu:**

- Out of sight items rarely compete fairly against visible feature deadlines in day to day planning
- A separate list has no natural forcing function pulling attention back to it regularly
- Visibility in the same system where prioritization decisions already happen keeps items from disappearing

#### **Interviewer:**

What would you do if a specific corrective action kept losing out to feature work sprint after sprint?

#### **Himanshu:**

Escalate with the original incident context attached so leadership sees the real risk of continued deprioritization clearly.

Sometimes reliability work truly needs protected priority to survive against constant competing feature pressure.

#### **Interviewer:**

Would you set a hard deadline for every postmortem action item or allow some flexibility depending on the item?

#### **Himanshu:**

Critical items tied to real recurring risk deserve a hard deadline while lower risk items can have more flexibility.

Matching rigor to real risk avoids either being too rigid on trivial items or too loose on truly important ones.

#### **Interviewer:**

Have you built a system that successfully kept postmortem action items from being forgotten against competing feature work?

#### **Himanshu:**

Yes moving action items into the same backlog and sprint planning process as feature work dramatically improved completion rates.

The previous separate tracking spreadsheet had action items languishing unfinished for months at a time before that change.

That single process change did more for reliability than any individual technical fix we shipped that quarter.
