# How would you use historical metrics to forecast when you will run out of capacity

*Monitoring & Logging › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-how-would-you-use-historical-metrics-to-forecast-when-you-will-run-out-of-capacity

#### **Interviewer:**

How would you use historical metrics to forecast when you will run out of capacity?

#### **Himanshu:**

Plotting the resource's usage trend over time and extending that trend forward against its known hard limit.

The point where the projected trend crosses that limit gives an estimated timeline for when capacity runs out.

#### **Interviewer:**

Why would a simple linear extrapolation sometimes give a misleading forecast?

#### **Himanshu:**

- Growth is often not perfectly linear and can accelerate or slow down over time
- A seasonal spike could distort a short window of data used for the projection
- A longer historical window with the right model tends to produce a more reliable forecast

#### **Interviewer:**

How would you build in a safety margin for uncertainty in this kind of forecast?

#### **Himanshu:**

Planning to act well before the trend reaches the hard limit rather than waiting until the last possible moment.

That buffer accounts for the forecast being an estimate rather than a guaranteed exact date.

#### **Interviewer:**

Would you revisit this forecast regularly or treat it as a one time calculation?

#### **Himanshu:**

Revisiting it regularly as new data comes in keeps the forecast accurate as real growth patterns evolve.

A forecast calculated once and never updated could drift badly out of date as conditions change over time.

#### **Interviewer:**

Have you used this kind of forecast to plan a real capacity expansion ahead of time?

#### **Himanshu:**

Yes a forecast built from several months of historical data predicted a database would hit its limit within a quarter.

That lead time let us plan and execute a scaling project well before capacity became a real constraint.

Without that forecast we would likely have discovered the problem only once performance started visibly degrading.
