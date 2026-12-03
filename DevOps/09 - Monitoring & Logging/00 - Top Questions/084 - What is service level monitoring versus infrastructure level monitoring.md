# What is service level monitoring versus infrastructure level monitoring

*Monitoring & Logging › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-what-is-service-level-monitoring-versus-infrastructure-level-monitoring

#### **Interviewer:**

What is service level monitoring versus infrastructure level monitoring?

#### **Himanshu:**

Service level monitoring tracks how well an application is performing from a user facing perspective.

Infrastructure level monitoring tracks the underlying hosts networks and resources the application runs on.

#### **Interviewer:**

Why would a service look healthy at the service level while infrastructure level monitoring shows real trouble?

#### **Himanshu:**

- A resource under pressure has not yet degraded user facing behavior enough to show up in service metrics
- Infrastructure problems often precede a service level problem by minutes or longer
- That lag is exactly why watching both layers together catches issues earlier

#### **Interviewer:**

Would you alert on infrastructure metrics directly or only through their eventual service level impact?

#### **Himanshu:**

Both have value. Infrastructure alerts catch trouble early while service level alerts confirm real user impact.

Relying purely on service level signals means always reacting after the fact rather than before.

#### **Interviewer:**

How would you correlate an infrastructure level issue with the service level symptom it eventually causes?

#### **Himanshu:**

Shared labels like host or region on both sets of metrics let a dashboard show them side by side.

That correlation turns two separate signals into one coherent story during an actual investigation.

#### **Interviewer:**

Have you used infrastructure level monitoring to catch a problem before it became a service level incident?

#### **Himanshu:**

Yes rising disk pressure on a host was caught well before it caused any visible service degradation.

Addressing it proactively avoided what would likely have become a real user facing incident.

That early catch only happened because infrastructure monitoring was watched independently rather than waiting for service impact.
