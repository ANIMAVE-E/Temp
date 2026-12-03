# What safeguards would you put in place before enabling continuous deployment to production

*CI/CD › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-safeguards-would-you-put-in-place-before-enabling-continuous-deployment-to-production

#### **Interviewer:**

What safeguards would you put in place before enabling continuous deployment to production?

#### **Himanshu:**

- A comprehensive and fast automated test suite the team trusts
- Canary or staged rollouts limiting exposure before a full release
- Automated rollback triggered by health checks rather than requiring manual intervention
- Strong observability so a problem is caught quickly after deployment

#### **Interviewer:**

Which of these safeguards would you consider the most critical to get right before enabling continuous deployment?

#### **Himanshu:**

The trusted test suite comes first since every other safeguard depends on catching problems before deployment in the first place.

Without confidence in tests every other safeguard is just reacting to problems that should have been caught earlier.

#### **Interviewer:**

What would happen if a team enabled continuous deployment without first building strong observability?

#### **Himanshu:**

A real problem could go unnoticed for a while since nobody would have visibility into what changed or what broke.

Observability is what turns a fast pipeline into a fast and safe one by catching issues quickly after they happen.

#### **Interviewer:**

Would you roll out all of these safeguards at once or introduce continuous deployment gradually?

#### **Himanshu:**

Gradually makes more sense. Building trust in tests first then adding canary rollouts and automated rollback before removing manual gates.

That staged approach lets the team validate each safeguard works before relying on it fully in production.

#### **Interviewer:**

Have you helped a team build up these safeguards before enabling continuous deployment?

#### **Himanshu:**

Yes we spent months improving test coverage and reliability before even considering removing our manual approval gate.

Once tests were trusted we added canary rollouts and automated rollback triggered by real health check failures.

Only after all of that was proven reliable did we enable continuous deployment straight to production for that team.
