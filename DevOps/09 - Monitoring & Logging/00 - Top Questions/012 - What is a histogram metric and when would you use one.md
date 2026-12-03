# What is a histogram metric and when would you use one

*Monitoring & Logging › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-a-histogram-metric-and-when-would-you-use-one

#### **Interviewer:**

What is a histogram metric and when would you use one?

#### **Himanshu:**

A histogram buckets observed values into ranges letting you see the distribution rather than just an average.

You would use one for something like request latency where the full distribution matters more than a single number.

#### **Interviewer:**

Why would a average alone be misleading compared to seeing the full distribution a histogram provides?

#### **Himanshu:**

- An average can look fine even while a meaningful subset of requests are very slow
- A histogram reveals that hidden slow tail an average would completely mask
- That tail behavior often matters more for real user experience than the actual average

#### **Interviewer:**

What would you look for specifically within a histogram's bucket data during an investigation?

#### **Himanshu:**

Checking higher percentiles like the ninety ninth to see how badly the actual worst requests are performing.

That tail percentile often reveals a real problem an average would have completely hidden from view.

#### **Interviewer:**

Would you use a histogram for every single metric you collect?

#### **Himanshu:**

No only where the actual distribution shape matters. A simple counter often does not need histogram level detail.

Histograms add real storage and query cost so I would reserve them for metrics where that detail matters.

#### **Interviewer:**

Have you used a histogram to catch a real latency problem an average alone would have missed?

#### **Himanshu:**

Yes our average latency looked healthy while the histogram revealed a meaningful tail of requests running very slow.

That tail turned out to correlate with a specific slow database query affecting only a subset of actual requests.

Without the histogram's detail that real problem would have stayed hidden behind a perfectly reasonable looking average.
