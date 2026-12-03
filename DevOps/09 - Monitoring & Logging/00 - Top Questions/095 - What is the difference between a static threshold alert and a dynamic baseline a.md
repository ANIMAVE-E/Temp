# What is the difference between a static threshold alert and a dynamic baseline alert

*Monitoring & Logging › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-a-static-threshold-alert-and-a-dynamic-baseline-alert

#### **Interviewer:**

What is the difference between a static threshold alert and a dynamic baseline alert?

#### **Himanshu:**

A static threshold fires whenever a metric crosses one fixed number regardless of context.

A dynamic baseline alert compares current behavior against a learned expected pattern and fires on meaningful deviation.

#### **Interviewer:**

Why would a static threshold be simpler to reason about despite its known weaknesses?

#### **Himanshu:**

- Anyone can look at the number and immediately understand exactly when it fires
- There is no hidden model behavior to question when something goes wrong
- That transparency has real value even though it comes at the cost of flexibility

#### **Interviewer:**

When would a static threshold be the better choice despite dynamic detection being available?

#### **Himanshu:**

For a metric with truly stable predictable behavior a simple threshold works fine without added complexity.

Reserving dynamic detection for metrics with real variability keeps the overall system easier to understand.

#### **Interviewer:**

Would you mix both approaches across different metrics in the same system?

#### **Himanshu:**

Yes most real systems end up with a mix using static thresholds for stable metrics and dynamic detection for variable ones.

Forcing every metric into one single approach usually fits some of them poorly.

#### **Interviewer:**

Have you decided between these two approaches for a real metric and what drove that decision?

#### **Himanshu:**

Yes a metric with predictable stable behavior kept its simple static threshold since dynamic detection would have added no real value.

A separate metric with strong daily variation moved to dynamic detection since a static threshold there produced constant noise.

Matching the approach to each metric's actual behavior rather than picking one default for everything worked out better.
