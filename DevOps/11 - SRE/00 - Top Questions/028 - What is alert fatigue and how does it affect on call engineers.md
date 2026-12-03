# What is alert fatigue and how does it affect on call engineers

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-alert-fatigue-and-how-does-it-affect-on-call-engineers

#### **Interviewer:**

What is alert fatigue and how does it affect on call engineers?

#### **Himanshu:**

Alert fatigue is the desensitization that happens when engineers receive too many low value or noisy alerts.

It leads to slower response times and sometimes missed critical alerts buried among the noise.

#### **Interviewer:**

Why is a missed critical alert such a serious risk once alert fatigue sets in for a team?

#### **Himanshu:**

- A tired desensitized responder treats every page with the same reduced urgency regardless of severity
- Important signals get lost in a flood of low value noise the team has learned to ignore
- By the time someone notices the real issue the impact has already grown far larger

#### **Interviewer:**

What steps would you take to reduce alert fatigue on a team that is already overwhelmed?

#### **Himanshu:**

Audit every existing alert and remove or tune ones that rarely require real action from a human.

Tie remaining alerts directly to user impact so every page that fires deserves immediate attention.

#### **Interviewer:**

How would you prevent alert fatigue from creeping back in after an initial cleanup effort?

#### **Himanshu:**

Review alert volume and false positive rates on a regular cadence rather than treating cleanup as a one time task.

Any new alert added to the system should go through the same bar for real actionable value before being approved.

#### **Interviewer:**

Have you seen alert fatigue directly cause a missed incident on a team you worked with?

#### **Himanshu:**

Yes a team ignored a critical database alert buried among dozens of routine ones and the outage ran for hours.

That incident forced a full alert audit that cut the noisy volume by more than half within a month.

Response times on real incidents improved dramatically once the team could trust every page again.
