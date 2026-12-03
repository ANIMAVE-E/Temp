# What is the tradeoff between log retention length and storage cost

*Monitoring & Logging › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-tradeoff-between-log-retention-length-and-storage-cost

#### **Interviewer:**

What is the tradeoff between log retention length and storage cost?

#### **Himanshu:**

Longer retention gives more historical data to investigate but costs more to store over time.

Shorter retention saves money but risks not having the data available when an investigation needs to look back further.

#### **Interviewer:**

What kind of investigation would specifically suffer from too short a retention window?

#### **Himanshu:**

- A slow burning issue that only becomes visible weeks after it started
- A compliance audit asking about activity from months in the past
- Both need data that a short retention window would have already deleted

#### **Interviewer:**

How would you decide where to draw the line between these two competing pressures?

#### **Himanshu:**

Balancing the realistic cost of losing old data against the real cost of storing it longer than needed.

Looking at how often past investigations needed to reach beyond a candidate retention window helps make that call concrete.

#### **Interviewer:**

Would you set the same retention length for every service regardless of its criticality?

#### **Himanshu:**

Not necessarily. A critical service handling sensitive data might warrant longer retention than a low stakes internal tool.

Matching retention length to actual risk avoids paying for unnecessary retention across the board.

#### **Interviewer:**

Have you had to justify a retention length tradeoff decision to stakeholders outside engineering?

#### **Himanshu:**

Yes a compliance team wanted longer retention than our engineering cost analysis originally recommended.

We settled on a middle ground meeting the compliance need while keeping storage cost within a reasonable range.

That conversation reinforced that retention decisions often involve more than just engineering cost alone.
