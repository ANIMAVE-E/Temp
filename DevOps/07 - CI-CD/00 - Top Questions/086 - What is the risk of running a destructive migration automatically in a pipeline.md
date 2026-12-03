# What is the risk of running a destructive migration automatically in a pipeline

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-risk-of-running-a-destructive-migration-automatically-in-a-pipeline

#### **Interviewer:**

What is the actual risk of running a destructive migration automatically in a pipeline?

#### **Himanshu:**

A destructive migration like dropping a column or table cannot easily be undone once applied. An automated pipeline running it without review risks permanent real data loss.

This is different from an additive migration where a mistake is usually far more recoverable.

#### **Interviewer:**

What would be a good safeguard specifically for destructive migrations that additive ones might not need?

#### **Himanshu:**

- Requiring explicit human review and approval before a destructive migration runs
- Taking a backup immediately before applying it regardless of how confident anyone feels
- Testing it thoroughly against a realistic copy of production data first

#### **Interviewer:**

Why does testing against a realistic copy of production data matter more for destructive migrations than for typical additive ones?

#### **Himanshu:**

Because the actual real world data volume and edge cases in production could reveal a problem that a smaller or cleaner test dataset would never surface.

A destructive migration behaving correctly against a small test dataset provides far less confidence than the exact same migration proven safe against something realistically resembling production scale.

#### **Interviewer:**

Would you recommend a separate deliberate process specifically for destructive migrations rather than folding them into your normal deployment pipeline?

#### **Himanshu:**

Yes worth treating destructive migrations as a distinct category deserving their own more careful deliberate process. Not the exact same automated flow as routine additive changes.

That distinction reflects the different real risk level between an easily reversible additive change and a permanent destructive one.

#### **Interviewer:**

Have you caught a real problem specifically because you treated a destructive migration with this kind of extra caution?

#### **Himanshu:**

Yes testing a destructive migration against a realistic copy of production data revealed it would have dropped data still referenced by a different part of our system nobody had considered during initial review.

Catching that during our careful testing process before it ever reached real production avoided what would have been a serious and permanent data loss incident.

That catch alone justified every bit of the extra care and process overhead we had deliberately built specifically around handling destructive migrations differently from routine ones.
