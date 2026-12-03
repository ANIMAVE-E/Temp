# How would you design monitoring for a system with hundreds of microservices

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-how-would-you-design-monitoring-for-a-system-with-hundreds-of-microservices

#### **Interviewer:**

How would you design monitoring for a system with hundreds of microservices?

#### **Himanshu:**

Standardizing a common set of golden signals and instrumentation across every service rather than letting each team invent its own.

Layering service level dashboards on top of a system wide overview so both a specific team and a broader on call rotation stay covered.

#### **Interviewer:**

Why does standardization matter so much more at this scale than it would for a handful of services?

#### **Himanshu:**

- Without a shared standard every team builds monitoring differently making cross service comparison hard
- A shared standard lets any engineer check an unfamiliar service using the same mental model
- That consistency becomes essential once nobody can hold hundreds of custom setups in their head

#### **Interviewer:**

How would you avoid every one of those hundreds of services generating its own flood of independent alerts?

#### **Himanshu:**

Applying symptom based alerting consistently and grouping related failures rather than letting each service page independently.

A shared dependency failure across many services should surface as one coordinated alert rather than hundreds of separate ones.

#### **Interviewer:**

What tooling investment would matter most to operate monitoring at this scale sustainably?

#### **Himanshu:**

Automation for onboarding a new service onto the standard monitoring setup without manual per service configuration.

Without that automation adding each new service to hundreds becomes an ever growing manual burden.

#### **Interviewer:**

Have you built monitoring for a real system at this scale and what mattered most in practice?

#### **Himanshu:**

Yes we standardized instrumentation and dashboards across several hundred services using shared templates.

Automating onboarding for new services was what kept that standard from decaying as the fleet grew.

Without that automation teams would have quietly drifted back toward inconsistent custom monitoring over time.
