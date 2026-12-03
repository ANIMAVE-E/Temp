# How would you write a script to test failover by simulating a primary node going down

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-test-failover-by-simulating-a-primary-node-going-down

#### **Interviewer:**

How would you write a script to test failover by simulating a primary node going down?

#### **Himanshu:**

Gracefully stopping or isolating the primary node in a controlled test environment then observing the actual failover response.

Confirming a secondary node takes over and the system continues serving traffic without any real data loss.

#### **Interviewer:**

Why would you run this simulation in a controlled test environment rather than directly against real production?

#### **Himanshu:**

- A real production test could cause a real outage if failover does not work as expected
- A controlled environment lets you validate failover safely without any actual real user impact
- Only once confident in a test environment would production chaos testing become reasonably safe

#### **Interviewer:**

What metrics would you check to confirm the failover worked correctly?

#### **Himanshu:**

Actual time to detect the failure time to complete failover and whether any data loss occurred during the transition.

Those metrics together tell you whether failover met its expected recovery objectives rather than just technically happening.

#### **Interviewer:**

Would you run this failover test regularly or only once when the system was first set up?

#### **Himanshu:**

Running it regularly matters since infrastructure changes over time could break failover without anyone noticing.

A one time test only proves failover worked at that specific moment not that it still works today.

#### **Interviewer:**

Have you run this kind of failover simulation and did it reveal a real gap?

#### **Himanshu:**

Yes a scheduled failover test in our staging environment once revealed the secondary node was not promoted correctly.

That gap turned out to be a misconfiguration that had silently gone unnoticed since the last actual infrastructure change.

Catching it through regular testing prevented that same gap from being discovered during a real production incident.
