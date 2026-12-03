# How would you validate that autoscaling actually kicks in fast enough during a real traffic spike

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-validate-that-autoscaling-actually-kicks-in-fast-enough-during-a-real-traffic-spike

#### **Interviewer:**

How would you validate that autoscaling kicks in fast enough during a real traffic spike?

#### **Himanshu:**

Run a controlled test that simulates a realistic sudden spike and measure the time between trigger and new capacity coming online.

Compare that measured lag against how quickly real traffic in production tends to ramp up.

#### **Interviewer:**

Why is comparing against real production ramp up speed so important rather than just confirming autoscaling eventually works?

#### **Himanshu:**

- Autoscaling that eventually works is useless if the spike overwhelms the system before new capacity arrives
- Real spikes can ramp up faster than a slow test scenario might suggest
- The comparison reveals whether there is a dangerous timing gap between demand and available capacity

#### **Interviewer:**

What would you do if a validation test revealed autoscaling was too slow for realistic spike speeds?

#### **Himanshu:**

Tune scaling triggers to react earlier or add a pre warmed buffer capacity to cover the gap during the scaling delay.

Sometimes the fix is technical while other times it is simply adjusting trigger thresholds to react sooner.

#### **Interviewer:**

How often would you recommend revalidating autoscaling speed as a system continues to evolve over time?

#### **Himanshu:**

Whenever the underlying infrastructure or deployment process changes since those changes can affect actual scaling speed.

A cadence tied to meaningful changes is more reliable than an arbitrary fixed schedule that might miss a real regression.

#### **Interviewer:**

Have you validated autoscaling speed and found a gap that would have caused real problems during an actual traffic spike?

#### **Himanshu:**

Yes a validation test revealed new instances took nearly five minutes to become ready which was far too slow for real spikes.

Optimizing the instance startup process cut that time significantly and closed the dangerous gap before it caused a real outage.

That test caught a problem that would have otherwise only surfaced during an actual high stakes production traffic spike.
