# What is the difference between system routes and user defined routes

*Azure › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-system-routes-and-user-defined-routes

#### **Interviewer:**

What is the difference between system routes and user defined routes?

#### **Himanshu:**

System routes are automatically created by Azure providing default connectivity between subnets and to the internet.

User defined routes are manually configured to override that default behavior for a specific custom routing requirement.

#### **Interviewer:**

Why does Azure provide these automatic system routes rather than requiring every network to be manually configured from scratch?

#### **Himanshu:**

- Most networks need straightforward default connectivity without any special routing requirement
- Automatic system routes let a network function correctly immediately without manual configuration
- That default behavior only needs overriding when a specific requirement truly calls for custom routing

#### **Interviewer:**

What would happen to network connectivity if a user defined route accidentally conflicted with expected default behavior?

#### **Himanshu:**

Traffic could get routed somewhere unintended breaking connectivity that would have worked fine under the original system route.

That risk is exactly why user defined routes need careful review since they can introduce unexpected routing behavior if misconfigured.

#### **Interviewer:**

Would you use user defined routes broadly across a network or reserve them for specific narrow requirements?

#### **Himanshu:**

Reserve them for specific narrow requirements since broad unnecessary use increases the risk of an unexpected routing conflict.

Most subnets are well served by default system routing without needing any custom override at all.

#### **Interviewer:**

Have you debugged a connectivity issue that traced back to a user defined route unexpectedly overriding default system routing?

#### **Himanshu:**

Yes a service lost connectivity after a user defined route was added for an unrelated purpose but accidentally affected its traffic path too.

Reviewing the effective routes revealed exactly how that unrelated route had unintentionally overridden the expected default system behavior.

It reinforced why user defined routes need careful scoping to avoid unintended side effects on unrelated traffic.
