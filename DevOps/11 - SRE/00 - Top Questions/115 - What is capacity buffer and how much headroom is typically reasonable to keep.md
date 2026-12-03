# What is capacity buffer and how much headroom is typically reasonable to keep

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-capacity-buffer-and-how-much-headroom-is-typically-reasonable-to-keep

#### **Interviewer:**

What is capacity buffer and how much headroom is typically reasonable to keep?

#### **Himanshu:**

Capacity buffer is the spare capacity kept beyond current demand to absorb unexpected spikes or growth.

A reasonable buffer is often somewhere between twenty and forty percent though the right number depends heavily on the service.

#### **Interviewer:**

Why does the right buffer size vary so much between different types of services rather than having one universal number?

#### **Himanshu:**

- A service with volatile unpredictable traffic needs a larger buffer than one with steady predictable demand
- The cost of running out of capacity differs greatly depending on how critical the service is
- A one size fits all buffer either wastes money on stable services or under protects volatile ones

#### **Interviewer:**

How would you determine the right buffer size for a specific service rather than guessing at a round number?

#### **Himanshu:**

Look at historical traffic variance and how quickly the service can scale to inform a data driven buffer target.

A service that scales slowly needs a larger buffer to cover the time it takes to add real capacity.

#### **Interviewer:**

Would you keep the same buffer size year round or adjust it seasonally for a service with predictable seasonal spikes?

#### **Himanshu:**

Adjust it seasonally since a fixed buffer either wastes money most of the year or falls short during known peak periods.

Matching buffer size to known seasonal patterns is far more efficient than a single static number applied year round.

#### **Interviewer:**

Have you tuned a service's capacity buffer based on real traffic variance data rather than a default guess?

#### **Himanshu:**

Yes analyzing a year of traffic data showed a service needed a much larger buffer during specific weekly peaks than average.

Adjusting the buffer to match that real pattern avoided both wasted spend during quiet periods and risk during known peaks.

That data driven approach replaced what had previously been a rough guess nobody had ever validated.
