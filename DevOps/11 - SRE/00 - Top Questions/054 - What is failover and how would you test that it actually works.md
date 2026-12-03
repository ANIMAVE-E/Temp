# What is failover and how would you test that it actually works

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-failover-and-how-would-you-test-that-it-actually-works

#### **Interviewer:**

What is failover and how would you test that it works?

#### **Himanshu:**

Failover is the process of automatically switching to a backup component when the primary one fails.

Testing it means deliberately triggering a failure and confirming the switch happens correctly within an acceptable time.

#### **Interviewer:**

Why is deliberately triggering a real failure the only reliable way to confirm failover truly works?

#### **Himanshu:**

- A failover mechanism that has never been triggered carries hidden and unverified assumptions
- Configuration drift over time can quietly break a failover path nobody has tested recently
- Only a real triggered failure proves the switch happens the way the design intended

#### **Interviewer:**

How often would you recommend testing a critical system's failover mechanism?

#### **Himanshu:**

Regularly on a set schedule rather than only once during initial setup and never again after that.

Systems change over time so a failover path validated a year ago may no longer behave the same way today.

#### **Interviewer:**

What would you measure during a failover test beyond simply whether the switch happened?

#### **Himanshu:**

The time it took to detect the failure and complete the switch along with any data loss during that window.

Those numbers matter just as much as the binary pass or fail result of whether failover occurred at all.

#### **Interviewer:**

Have you tested a failover mechanism that turned out not to work the way everyone assumed?

#### **Himanshu:**

Yes a database failover configuration had silently broken months earlier and nobody had tested it since it was set up.

We only discovered the gap during a scheduled test which meant a real outage would have gone far worse than expected.

That discovery is why I now push hard for regular scheduled failover testing on every critical system.
