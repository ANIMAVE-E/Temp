# What is Application Insights and how does it relate to Azure Monitor

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-application-insights-and-how-does-it-relate-to-azure-monitor

#### **Interviewer:**

What is Application Insights and how does it relate to Azure Monitor?

#### **Himanshu:**

Application Insights is Azure Monitor's application performance monitoring feature specifically focused on tracing requests and dependencies.

It is not a separate product but a specialized capability built on top of the same underlying Azure Monitor and Log Analytics infrastructure.

#### **Interviewer:**

Why does Application Insights specifically matter for understanding application behavior beyond what generic infrastructure metrics provide?

#### **Himanshu:**

- It automatically instruments requests dependencies and exceptions without requiring extensive manual instrumentation
- That automatic tracing reveals application level behavior infrastructure metrics alone would never capture
- The distributed tracing capability specifically helps diagnose problems spanning multiple interdependent services

#### **Interviewer:**

What would debugging an application performance problem look like without Application Insights compared to using it?

#### **Himanshu:**

Without it engineers would need to manually correlate logs across services which is slow and error prone at real scale.

Application Insights automates that correlation directly showing the full request timeline without needing manual log reconstruction.

#### **Interviewer:**

Would you instrument every application with Application Insights or only ones you suspect might have performance issues?

#### **Himanshu:**

Instrument every application since a bottleneck can appear anywhere and partial coverage leaves blind spots in the tracing data.

Comprehensive instrumentation coverage is what makes Application Insights truly useful for finding an unexpected root cause anywhere.

#### **Interviewer:**

Have you used Application Insights to find a bottleneck in a distributed application that would have been hard to locate through logs alone?

#### **Himanshu:**

Yes a slow API request traced through Application Insights revealed an unexpected delay in a dependency nobody initially suspected was involved.

Correlating that same delay through separate service logs alone would have taken far longer to piece together manually.

That investigation is exactly the kind of problem distributed tracing tools like Application Insights are specifically built to solve quickly.
