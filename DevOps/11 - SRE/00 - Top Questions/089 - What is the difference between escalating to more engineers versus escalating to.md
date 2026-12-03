# What is the difference between escalating to more engineers versus escalating to leadership

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-escalating-to-more-engineers-versus-escalating-to-leadership

#### **Interviewer:**

What is the difference between escalating to more engineers versus escalating to leadership?

#### **Himanshu:**

Escalating to more engineers adds technical capacity while escalating to leadership adds visibility and decision authority.

Both forms of escalation serve different purposes during a prolonged or serious incident.

#### **Interviewer:**

Why would a team need to escalate to leadership specifically when more engineers are already actively working the problem?

#### **Himanshu:**

- Some decisions like accepting significant customer impact require authority beyond an individual engineer
- Leadership visibility can unlock resources or vendor support engineers alone cannot access
- External communication decisions often need leadership sign off during a serious incident

#### **Interviewer:**

Could escalating to leadership too early ever slow down a technical response rather than helping it?

#### **Himanshu:**

Yes premature leadership involvement can add pressure and distract responders who are still deep in active diagnosis.

Calibrating the timing of that escalation matters just as much as calibrating the timing for adding more engineers.

#### **Interviewer:**

How would you decide which type of escalation an incident needs at a given point in time?

#### **Himanshu:**

If the blocker is technical capacity escalate to engineers while a blocker involving authority or resources needs leadership.

Sometimes an incident needs both simultaneously rather than choosing strictly between the two options.

#### **Interviewer:**

Have you had to escalate to leadership specifically because a decision required authority beyond the engineering team?

#### **Himanshu:**

Yes a decision to intentionally degrade a feature to stabilize the platform needed leadership sign off before proceeding.

Engineers alone had the technical solution ready but lacked the authority to accept that customer facing tradeoff.

That escalation got the decision made quickly once the right people were looped in with clear context.
