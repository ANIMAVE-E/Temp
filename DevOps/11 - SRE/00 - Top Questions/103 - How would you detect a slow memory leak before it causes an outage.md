# How would you detect a slow memory leak before it causes an outage

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-detect-a-slow-memory-leak-before-it-causes-an-outage

#### **Interviewer:**

How would you detect a slow memory leak before it causes an outage?

#### **Himanshu:**

Track memory usage trends over days or weeks rather than only looking at a short term snapshot of current usage.

A slow steady upward trend with no corresponding traffic increase is the classic early signature of a memory leak.

#### **Interviewer:**

Why does a short term snapshot of memory usage fail to reveal a slow leak that a longer trend view would catch?

#### **Himanshu:**

- A slow leak grows gradually and looks completely normal within any single short observation window
- Only a longer trend reveals the steady climb that distinguishes a leak from normal fluctuation
- Without that longer view the leak stays invisible until memory finally runs out entirely

#### **Interviewer:**

What tooling would help pinpoint the actual source of a confirmed memory leak once the trend has been spotted?

#### **Himanshu:**

Heap profiling and memory snapshots taken over time help identify exactly which object type is accumulating unexpectedly.

That deeper profiling data usually points directly to the specific code path responsible for the leak.

#### **Interviewer:**

Would you set an automated alert on memory trend rather than relying on someone manually noticing the pattern?

#### **Himanshu:**

Yes an automated trend based alert catches the pattern reliably without depending on a human happening to look at the right time.

Manual observation is unreliable for a slow pattern that only becomes obvious after days of gradual accumulation.

#### **Interviewer:**

Have you caught a memory leak through trend monitoring before it caused a real production outage?

#### **Himanshu:**

Yes a gradual memory climb over two weeks was caught by a trend alert well before it would have exhausted available memory.

Profiling traced it to an unclosed connection pool that a quick code fix resolved before any user ever noticed a problem.

That early catch is exactly the kind of outcome trend based monitoring is designed to deliver.
