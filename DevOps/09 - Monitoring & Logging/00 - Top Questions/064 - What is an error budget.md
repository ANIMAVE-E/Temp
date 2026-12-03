# What is an error budget

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-an-error-budget

#### **Interviewer:**

What is an error budget?

#### **Himanshu:**

An error budget is the amount of unreliability a service is allowed before it breaches its SLO.

If the SLO allows ninety nine point nine percent availability the remaining zero point one percent is the budget.

#### **Interviewer:**

Why does framing reliability as a spendable budget change how teams think about it?

#### **Himanshu:**

- It reframes downtime as something intentionally allocated rather than purely something to avoid
- A team with budget remaining can take more risk with a release
- A team that has exhausted its budget knows to slow down and prioritize stability

#### **Interviewer:**

What would you do once a service consistently exhausts its error budget every period?

#### **Himanshu:**

Pausing new feature work in favor of reliability improvements until the budget resets.

Continuing to ship risky changes while already over budget just compounds the underlying problem.

#### **Interviewer:**

Would you ever adjust the SLO instead of changing behavior when the budget keeps running out?

#### **Himanshu:**

Only if the SLO itself turns out to have been unrealistic rather than the team's own practices being at fault.

Loosening a target just to stop the budget from running out defeats the entire purpose of having one.

#### **Interviewer:**

Have you used an error budget to make a real release decision?

#### **Himanshu:**

Yes a team paused a risky rollout after seeing their error budget was nearly exhausted for that period.

Waiting until the budget reset avoided pushing the service past its reliability target.

That decision turned an abstract policy into something the team used to guide real behavior.
