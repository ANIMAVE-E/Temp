# How would you write a script to test connectivity to a list of internal services and report failures

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-test-connectivity-to-a-list-of-internal-services-and-report-failures

#### **Interviewer:**

How would you write a script to test connectivity to a list of internal services and report failures?

#### **Himanshu:**

Reading the list of services from a configuration file then attempting a real connection or health check against each one.

Collecting results into a summary report clearly showing which services failed and why.

#### **Interviewer:**

Why would you run these checks concurrently rather than sequentially one at a time?

#### **Himanshu:**

- Sequential checks take far longer against a large list of services
- Concurrent checks finish much faster since network waiting time overlaps
- A faster overall check gives quicker feedback during an active investigation

#### **Interviewer:**

What would you capture for each failed connectivity check to make the report useful?

#### **Himanshu:**

The service name the actual error encountered and how long the check waited before timing out.

That detail helps distinguish a unreachable service from one that is just responding unusually slowly.

#### **Interviewer:**

Would you run this script continuously as monitoring or only on demand during an investigation?

#### **Himanshu:**

Both have value. Running it continuously catches problems proactively while on demand runs help during an active investigation.

A continuous scheduled version paired with an on demand mode covers both proactive and reactive real use cases.

#### **Interviewer:**

Have you built and used this kind of connectivity check script during a real investigation?

#### **Himanshu:**

Yes during an incident I ran a connectivity check script across our internal services to quickly narrow down what was affected.

It revealed only a specific subset of services were unreachable which pointed us toward a shared network dependency.

That fast targeted check saved significant time compared to manually checking each service one by one during the incident.
