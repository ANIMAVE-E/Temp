# What is a dashboard versus an alert and when should you use each

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-a-dashboard-versus-an-alert-and-when-should-you-use-each

#### **Interviewer:**

What is a dashboard versus an alert and when should you use each?

#### **Himanshu:**

A dashboard is something a person actively looks at while an alert actively reaches out when a condition is met.

Use a dashboard for exploration and context and an alert for anything that needs immediate attention.

#### **Interviewer:**

Why would turning every metric on a dashboard into an alert be a mistake?

#### **Himanshu:**

- Most dashboard metrics are useful context rather than something requiring immediate action
- Alerting on everything overwhelms the team with notifications for things that do not need one
- That overload eventually leads people to ignore alerts altogether

#### **Interviewer:**

How would you decide whether a specific metric deserves to become an alert rather than staying dashboard only?

#### **Himanshu:**

Asking whether someone would want to be woken up at three in the morning for that specific condition.

If the honest answer is no it probably belongs on a dashboard rather than as a paging alert.

#### **Interviewer:**

Would you ever remove an alert and keep it as dashboard only after reviewing its real value?

#### **Himanshu:**

Yes reviewing alert history sometimes reveals one that never once led to meaningful action being taken.

Demoting that alert to dashboard only reduces noise without losing any real visibility.

#### **Interviewer:**

Have you reviewed a real alerting setup and demoted alerts that did not deserve to page anyone?

#### **Himanshu:**

Yes an audit of our alerts found several that had never once required an actual response in over a year.

We moved those to a dashboard and kept alerting reserved for conditions that truly needed a person paged.

That cleanup meaningfully reduced alert fatigue across the whole on call rotation.
