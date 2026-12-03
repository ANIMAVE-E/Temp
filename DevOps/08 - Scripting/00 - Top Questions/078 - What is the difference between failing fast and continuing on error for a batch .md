# What is the difference between failing fast and continuing on error for a batch script

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-the-difference-between-failing-fast-and-continuing-on-error-for-a-batch-script

#### **Interviewer:**

What is the actual difference between failing fast and continuing on error for a batch script?

#### **Himanshu:**

Failing fast stops the entire batch immediately at the first error encountered.

Continuing on error keeps processing remaining items while tracking which ones failed along the way.

#### **Interviewer:**

When would you prefer failing fast over continuing on error for a batch operation?

#### **Himanshu:**

- When an early failure likely signals a systemic problem affecting every remaining item too
- When partial completion of the batch could leave data in an inconsistent state
- When continuing risks wasting time processing items destined to fail for the same reason

#### **Interviewer:**

When would you prefer continuing on error instead?

#### **Himanshu:**

When failures are likely isolated to specific items rather than reflecting a shared systemic problem.

In that case continuing maximizes actual completed work while still surfacing exactly which items need attention.

#### **Interviewer:**

Would you build a script that lets the operator choose between these two behaviors at runtime?

#### **Himanshu:**

Yes offering a flag to switch between fail fast and continue on error gives flexibility for different actual situations.

That flexibility lets the same script adapt to both a systemic outage scenario and a normal batch of independent items.

#### **Interviewer:**

Have you chosen the wrong behavior for a real batch script and had to fix it after the fact?

#### **Himanshu:**

Yes an early script continued on error by default and masked a systemic issue that should have stopped the batch immediately.

Adding a fail fast mode for that specific systemic failure case would have surfaced the real problem much sooner.

It taught me to think carefully about which behavior fits a given batch operation rather than defaulting blindly to one.
