# How would you determine a service's actual breaking point through testing

*SRE › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-how-would-you-determine-a-services-actual-breaking-point-through-testing

#### **Interviewer:**

How would you determine a service's actual breaking point through testing?

#### **Himanshu:**

Gradually increase load in a controlled test until the service starts showing clear signs of failure or degradation.

Track exactly which metric crosses an unacceptable threshold first to identify the specific limiting factor.

#### **Interviewer:**

Why is it important to identify the specific limiting factor rather than just knowing the overall traffic level where failure occurs?

#### **Himanshu:**

- The limiting factor tells you exactly what to fix or scale to raise the breaking point further
- A vague traffic number alone gives no direction for where to invest engineering effort
- Different limiting factors like CPU memory or a downstream dependency each need a completely different fix

#### **Interviewer:**

What precautions would you take when running a breaking point test to avoid impacting real production traffic?

#### **Himanshu:**

Run it in an isolated environment or during a carefully controlled window with an immediate abort plan ready.

A breaking point test deliberately pushes toward failure so real user impact needs to be fully ruled out in advance.

#### **Interviewer:**

How would you use a discovered breaking point to inform capacity planning going forward?

#### **Himanshu:**

Set alerting and scaling thresholds with meaningful margin below the confirmed breaking point rather than right up against it.

That margin protects against the natural variance between controlled test conditions and messier real world traffic.

#### **Interviewer:**

Have you determined a service's breaking point and used that finding to drive a concrete scaling decision?

#### **Himanshu:**

Yes a breaking point test revealed the database connection pool was the true limiting factor well before CPU became a concern.

Increasing that specific pool size raised the breaking point significantly and directly informed our new capacity planning target.

That test turned a vague sense of the system's limits into a specific number the whole team could plan around.
