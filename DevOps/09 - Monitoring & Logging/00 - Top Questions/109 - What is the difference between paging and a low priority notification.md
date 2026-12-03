# What is the difference between paging and a low priority notification

*Monitoring & Logging › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-paging-and-a-low-priority-notification

#### **Interviewer:**

What is the difference between paging and a low priority notification?

#### **Himanshu:**

Paging interrupts someone immediately regardless of the time including waking them up if needed.

A low priority notification sits waiting to be checked whenever the recipient next looks at it.

#### **Interviewer:**

Why does that distinction matter so much when configuring an alert's destination?

#### **Himanshu:**

- Routing a low value alert to paging trains people to resent and eventually ignore pages
- Routing a truly urgent condition to a low priority channel risks it going unnoticed for hours
- Getting this mapping wrong in either direction actively undermines the alerting system's reliability

#### **Interviewer:**

How would you decide which destination a specific alert truly deserves?

#### **Himanshu:**

Asking whether the condition would still matter if nobody looked at it for several hours.

If waiting that long is acceptable it belongs as a low priority notification rather than a page.

#### **Interviewer:**

Would you ever downgrade an alert from paging to low priority after observing how it behaved over time?

#### **Himanshu:**

Yes reviewing paging history sometimes reveals an alert that never once needed immediate action.

Downgrading that alert reduces unnecessary interruption without losing the visibility it still provides.

#### **Interviewer:**

Have you corrected a real alert routed to the wrong destination and what changed once you fixed it?

#### **Himanshu:**

Yes a truly urgent condition had been misrouted to a low priority channel and sat unnoticed during an incident.

Rerouting it to proper paging ensured that same condition would reliably wake someone up going forward.

That single fix closed a real gap that could have caused a much slower response the next time it happened.
