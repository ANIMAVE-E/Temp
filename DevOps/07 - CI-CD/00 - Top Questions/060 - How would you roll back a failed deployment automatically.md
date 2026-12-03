# How would you roll back a failed deployment automatically

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-roll-back-a-failed-deployment-automatically

#### **Interviewer:**

How would you roll back a failed deployment automatically?

#### **Himanshu:**

Configuring a post deployment health check or smoke test that automatically triggers a rollback if it fails.

The specific rollback mechanism itself depends on your deployment strategy. Reverting a Git commit for GitOps or switching traffic back for blue green.

#### **Interviewer:**

What would you need to define clearly before this kind of automated rollback could work reliably?

#### **Himanshu:**

- A clear definition of what counts as failure
- A health check or smoke test that reliably detects that failure condition
- A rollback mechanism that can execute quickly once failure is detected

#### **Interviewer:**

Why does that first point about clearly defining failure matter so much?

#### **Himanshu:**

Because an automated system can only react to what it is told to check for. A vague or incomplete failure definition means real problems could slip through undetected.

Investing real thought into what constitutes failure for your specific service is exactly what makes automated rollback trustworthy rather than just theoretically nice to have.

#### **Interviewer:**

Is there a risk of an automated rollback triggering on something that was not a real problem?

#### **Himanshu:**

Yes a real risk if your failure detection is too sensitive or noisy. A false positive could trigger an unnecessary rollback for something that was never broken.

Tuning your detection to balance catching real problems against avoiding false positives is worth deliberate care rather than setting it either too loose or too aggressive without real thought.

#### **Interviewer:**

Have you set up automated rollback for a real service and did it ever trigger correctly during an actual incident?

#### **Himanshu:**

Yes our automated rollback triggered correctly when a deployment's post deployment health check failed due to a real configuration error in that specific release.

The rollback reverted to the previous working version within moments. Well before most real users had any meaningful chance to notice the underlying issue.

That successful real world trigger validated our careful upfront work defining exactly what counted as failure for that specific health check.
