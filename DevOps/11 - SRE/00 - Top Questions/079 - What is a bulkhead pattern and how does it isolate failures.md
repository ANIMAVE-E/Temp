# What is a bulkhead pattern and how does it isolate failures

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-a-bulkhead-pattern-and-how-does-it-isolate-failures

#### **Interviewer:**

What is a bulkhead pattern and how does it isolate failures?

#### **Himanshu:**

A bulkhead pattern partitions resources like thread pools or connections so one failing dependency cannot exhaust everything.

It isolates failures by containing the damage to the specific partition affected rather than the whole shared resource pool.

#### **Interviewer:**

Why does sharing a single resource pool across all dependencies create such a serious hidden risk?

#### **Himanshu:**

- One slow dependency can consume every available thread or connection in the shared pool
- That exhaustion then blocks calls to completely unrelated healthy dependencies as well
- A single failure ends up taking down far more than the one dependency that originally failed

#### **Interviewer:**

What would a practical bulkhead implementation look like for a service calling several downstream dependencies?

#### **Himanshu:**

Separate thread pools or connection limits assigned per dependency rather than one shared pool for everything.

If one dependency's pool gets exhausted the others keep functioning normally without any shared interference.

#### **Interviewer:**

How would you size each partition when implementing a bulkhead for multiple dependencies?

#### **Himanshu:**

Size partitions based on each dependency's typical call volume and criticality rather than splitting resources evenly.

Uneven sizing usually reflects reality better since dependencies rarely have identical importance or traffic patterns.

#### **Interviewer:**

Have you implemented a bulkhead pattern that prevented one failing dependency from taking down unrelated ones?

#### **Himanshu:**

Yes a slow third party API was consuming the entire shared thread pool and blocking calls to unrelated internal services.

Splitting thread pools per dependency contained that same slowdown to only the affected dependency during the next incident.

It was one of the clearest examples I have of a small architectural change preventing a much larger outage.
