# What is the difference between load shedding and backpressure

*SRE › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-load-shedding-and-backpressure

#### **Interviewer:**

What is the difference between load shedding and backpressure?

#### **Himanshu:**

Backpressure signals upstream to slow down while load shedding drops excess work outright to protect the system.

Backpressure assumes the producer can cooperate while load shedding assumes it cannot or should not wait.

#### **Interviewer:**

Why would a system choose to drop work entirely instead of signaling the producer to simply slow down?

#### **Himanshu:**

- Some producers cannot be signaled at all such as an external client sending uncoordinated traffic
- During a severe spike even a slowed producer might still overwhelm the system
- Dropping the least important work preserves capacity for the requests that matter most

#### **Interviewer:**

How would a system decide which requests to shed when load shedding kicks in?

#### **Himanshu:**

Prioritize by business value shedding low priority background work before ever touching critical user facing requests.

A clear priority tier defined in advance avoids making that decision under pressure during an actual incident.

#### **Interviewer:**

Could a system use both backpressure and load shedding together rather than choosing only one?

#### **Himanshu:**

Yes many systems apply backpressure first and fall back to shedding only once backpressure alone is not enough.

Layering both gives graceful handling for moderate spikes and a hard safety net for extreme ones.

#### **Interviewer:**

Have you implemented load shedding as a last resort protection for a system under extreme load?

#### **Himanshu:**

Yes during a traffic surge far beyond any forecast we shed low priority analytics requests to protect checkout traffic.

Checkout stayed fully responsive while analytics data was simply delayed and backfilled once the surge passed.

That tradeoff protected revenue during the spike at the cost of a temporary and fully recoverable data delay.
