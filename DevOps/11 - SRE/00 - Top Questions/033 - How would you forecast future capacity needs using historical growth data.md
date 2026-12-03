# How would you forecast future capacity needs using historical growth data

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-forecast-future-capacity-needs-using-historical-growth-data

#### **Interviewer:**

How would you forecast future capacity needs using historical growth data?

#### **Himanshu:**

Plot resource usage trends over time and extrapolate forward while accounting for known upcoming changes.

Simple linear extrapolation works for stable growth but seasonal or event driven services need a more nuanced model.

#### **Interviewer:**

Why would a simple linear extrapolation fail for a service with strong seasonal traffic patterns?

#### **Himanshu:**

- Linear models assume steady growth and miss sharp temporary spikes tied to specific events
- A holiday or sale period can dwarf normal daily growth trends entirely
- Ignoring that seasonality risks under provisioning right when demand is highest

#### **Interviewer:**

What would you do differently when forecasting for a brand new service without much historical data?

#### **Himanshu:**

Lean on comparable existing services and conservative estimates until enough real data accumulates to refine the model.

Building in extra buffer capacity early protects against the higher uncertainty in those initial forecasts.

#### **Interviewer:**

How would you validate that a capacity forecast is accurate before committing budget to it?

#### **Himanshu:**

Compare short term forecasts against real outcomes and refine the model based on where it was off.

A forecast that consistently misses in one direction signals a systematic bias worth correcting before scaling further.

#### **Interviewer:**

Have you built a capacity forecast that turned out to be significantly wrong and had to be corrected?

#### **Himanshu:**

Yes an early forecast badly underestimated mobile traffic growth and we scrambled to add capacity mid quarter.

After that miss we started tracking platform specific growth separately which made later forecasts far more accurate.

That mistake taught me to break down growth by segment rather than relying on one blended overall trend.
