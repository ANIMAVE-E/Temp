# What is a corrective action and how do you ensure it actually gets done after a postmortem

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-a-corrective-action-and-how-do-you-ensure-it-actually-gets-done-after-a-postmortem

#### **Interviewer:**

What is a corrective action and how do you ensure it gets done after a postmortem?

#### **Himanshu:**

A corrective action is a specific concrete step meant to prevent a similar incident from happening again.

Ensuring it gets done means assigning a clear owner and due date then tracking it like any other work item.

#### **Interviewer:**

Why do corrective actions so often get written down but never completed without that explicit tracking?

#### **Himanshu:**

- Postmortem action items compete against louder feature deadlines for the same limited time
- Without an owner nobody feels personally responsible for pushing the item forward
- Without a due date the item quietly slips down every backlog until it is forgotten

#### **Interviewer:**

What would you do if a corrective action kept getting deprioritized sprint after sprint?

#### **Himanshu:**

Escalate it with the incident context attached so leadership sees the real risk of continued deprioritization.

Sometimes reliability work needs explicit protection from leadership to survive against constant feature pressure.

#### **Interviewer:**

How would you track corrective actions across many postmortems so nothing falls through the cracks?

#### **Himanshu:**

A shared tracker linking every action back to its originating postmortem with status visible to the whole team.

Regular review of open items in a recurring meeting keeps stale action items from disappearing silently.

#### **Interviewer:**

Have you seen a corrective action get dropped and the same incident happen again as a result?

#### **Himanshu:**

Yes a database timeout fix was postponed twice and the exact same outage recurred within the same quarter.

After that repeat incident leadership finally protected the fix with real priority and it shipped within a week.

It was a painful way to learn how costly an ignored corrective action can truly become.
