# What is an error budget and how is it calculated from an SLO

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-an-error-budget-and-how-is-it-calculated-from-an-slo

#### **Interviewer:**

What is an error budget and how is it calculated from an SLO?

#### **Himanshu:**

An error budget is the allowed amount of unreliability within an SLO period expressed as one hundred minus the SLO.

If the SLO is ninety nine point nine percent then the error budget is zero point one percent of that period's total time.

#### **Interviewer:**

Why express reliability as a spendable budget instead of just a target percentage to hit?

#### **Himanshu:**

- A budget framing gives teams permission to take risk instead of chasing perfection endlessly
- It turns an abstract percentage into a concrete number of minutes teams can track and spend
- Spending the budget deliberately on a risky launch is a conscious tradeoff rather than an accident

#### **Interviewer:**

How would a team decide what to spend that budget on during a given period?

#### **Himanshu:**

Risky deployments experimental features or infrastructure migrations are common candidates for spending part of the budget.

The remaining budget acts as a buffer against unplanned incidents that were never part of the deliberate plan.

#### **Interviewer:**

What would you tell a team that has never tracked their error budget at all?

#### **Himanshu:**

Start simple by calculating it from existing SLO data even if nobody has been watching it closely before now.

Just seeing the number tends to change behavior since spending suddenly becomes visible instead of invisible.

#### **Interviewer:**

Have you helped a team calculate their error budget for the first time?

#### **Himanshu:**

Yes a team had an SLO on paper but never converted it into a tracked budget with a visible dashboard.

Once we built that dashboard the team noticed they had already overspent the budget for the quarter without realizing it.

That visibility alone changed how carefully they approached the next few risky deployments.
