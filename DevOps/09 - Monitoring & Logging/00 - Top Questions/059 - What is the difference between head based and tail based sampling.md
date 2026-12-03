# What is the difference between head based and tail based sampling

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-the-difference-between-head-based-and-tail-based-sampling

#### **Interviewer:**

What is the difference between head based and tail based sampling?

#### **Himanshu:**

Head based sampling decides whether to keep a trace right at the start before the request finishes.

Tail based sampling waits until the request completes and decides based on the outcome such as whether it errored.

#### **Interviewer:**

Why would tail based sampling matter more for catching rare failures than head based sampling?

#### **Himanshu:**

- Head based sampling decides blindly before knowing whether the request will fail
- A rare failure could easily fall outside a random head based sample
- Tail based sampling can specifically keep every failed request regardless of the overall sample rate

#### **Interviewer:**

What cost does tail based sampling introduce that head based sampling avoids?

#### **Himanshu:**

It needs to buffer the full trace until the request finishes before deciding whether to keep it.

That buffering adds memory and infrastructure complexity head based sampling never has to deal with.

#### **Interviewer:**

Would you use tail based sampling for every service or only specific critical ones?

#### **Himanshu:**

Given its added cost it often makes sense to reserve it for services where catching every failure matters most.

Less critical services can often get by fine with simpler head based sampling.

#### **Interviewer:**

Have you adopted tail based sampling for a real system and did it catch something head based sampling would have missed?

#### **Himanshu:**

Yes we moved a critical payment service to tail based sampling specifically to never miss a failed request.

It caught a rare failure pattern that a random head based sample would very likely have skipped entirely.

That trace gave us the exact detail needed to diagnose an issue we had struggled to reproduce otherwise.
