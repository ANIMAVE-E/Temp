# What is a deployment freeze and when would a team use one

*CI/CD › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-deployment-freeze-and-when-would-a-team-use-one

#### **Interviewer:**

What is a deployment freeze and when would a team use one?

#### **Himanshu:**

A deployment freeze pauses all non critical deployments for a defined period to reduce risk during a sensitive window.

Teams use one around major events like holiday shopping seasons or right before a high stakes launch.

#### **Interviewer:**

Why would a team want to pause deployments rather than just being extra careful during that window?

#### **Himanshu:**

- Even careful deployments carry some real risk of an unexpected issue
- A freeze removes that risk entirely during the period that matters most
- It keeps the system stable exactly when stability matters the most

#### **Interviewer:**

Would a deployment freeze block every kind of change or just certain ones?

#### **Himanshu:**

Usually critical fixes like security patches or actual outage fixes stay allowed through an exception process.

Non critical feature work is what gets paused since it carries risk without being urgent enough to justify it.

#### **Interviewer:**

What would you do if a urgent fix was needed during an active deployment freeze?

#### **Himanshu:**

Following whatever exception process the team defined ahead of time. Usually requiring extra approval given the added real risk.

That process lets urgent fixes through while still keeping the freeze meaningful for everything else during the sensitive window.

#### **Interviewer:**

Have you worked at a company that used deployment freezes and how did it go?

#### **Himanshu:**

Yes we froze deployments during our busiest sales period each year except for a defined exception process for critical fixes.

It worked well since our system stayed stable during the exact window when an incident would have hurt the most.

The one time we needed an exception for an urgent fix the process let it through quickly without compromising the overall freeze.
