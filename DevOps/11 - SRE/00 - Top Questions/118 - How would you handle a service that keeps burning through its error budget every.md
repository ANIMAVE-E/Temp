# How would you handle a service that keeps burning through its error budget every month

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-handle-a-service-that-keeps-burning-through-its-error-budget-every-month

#### **Interviewer:**

How would you handle a service that keeps burning through its error budget every month?

#### **Himanshu:**

Investigate whether the pattern points to a recurring root cause rather than treating each month as an isolated incident.

A repeated pattern usually signals a structural problem that needs a real fix rather than continued short term firefighting.

#### **Interviewer:**

Why is treating each month's budget burn as isolated the wrong approach once a repeated pattern becomes clear?

#### **Himanshu:**

- Isolated treatment misses the connection between recurring incidents and their likely shared root cause
- Repeated firefighting without addressing the root cause guarantees the same pattern continues indefinitely
- Recognizing the pattern is often the first step toward finally fixing the real underlying problem

#### **Interviewer:**

What would you do if a review of past incidents on this service revealed several distinctly different root causes?

#### **Himanshu:**

Look for a common structural weakness like inadequate testing or fragile architecture connecting those different causes.

Often varied surface causes still trace back to one shared underlying weakness worth addressing directly.

#### **Interviewer:**

Would you pause all feature work on this service until the recurring budget burn pattern is resolved?

#### **Himanshu:**

If the budget stays exhausted month after month that pause is exactly what the error budget policy should trigger.

Continuing feature work while ignoring a clear recurring pattern defeats the entire purpose of having the policy.

#### **Interviewer:**

Have you diagnosed a service repeatedly burning through its error budget and found the shared root cause behind it?

#### **Himanshu:**

Yes a service kept missing its budget every month and investigation revealed a shared fragile dependency behind most incidents.

Fixing that one dependency finally broke the recurring pattern that had persisted for several months beforehand.

That investigation showed why looking across months for a pattern matters more than reacting to each incident alone.
