# Why is rebuilding an artifact for each environment considered an anti pattern

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-why-is-rebuilding-an-artifact-for-each-environment-considered-an-anti-pattern

#### **Interviewer:**

Why is rebuilding an artifact for each environment considered an anti pattern?

#### **Himanshu:**

Because it breaks the guarantee that what you tested is exactly what deploys. Each rebuild introduces risk of subtle drift even from identical source code.

That broken guarantee undermines much of the real confidence a proper testing process is meant to provide in the first place.

#### **Interviewer:**

What are the actual concrete real risks this anti pattern introduces beyond just theoretical concern?

#### **Himanshu:**

- A dependency resolving differently between two separate builds
- A build tool or environment difference producing a subtly different result
- Real difficulty reproducing a production issue since staging never ran the exact same artifact

#### **Interviewer:**

Why does that last point about reproducing a production issue matter so much during a real incident?

#### **Himanshu:**

Because if staging never ran the exact same artifact as production you cannot fully trust that reproducing an issue in staging will behave identically.

That uncertainty during an already stressful incident is exactly the kind of avoidable friction proper artifact promotion eliminates entirely.

#### **Interviewer:**

Is this anti pattern a common mistake or something teams rarely fall into?

#### **Himanshu:**

Fairly common. Especially for teams that started with separate build steps per environment out of convenience and never revisited that early decision.

Recognizing this as an anti pattern worth actively fixing rather than just an accepted quirk of how the pipeline happens to work is the first step toward improving it.

#### **Interviewer:**

Have you helped a real team recognize and fix this anti pattern in their own existing pipeline?

#### **Himanshu:**

Yes a team had been rebuilding separately for each environment for years without questioning it. Simply because that was how their pipeline had originally been set up.

Pointing out the consistency risk this created and migrating them to proper artifact promotion resolved a lingering class of confusing intermittent bugs they had struggled to explain for a long time.

It was a good example of how a long standing but rarely questioned pattern can quietly cause real ongoing problems until someone steps back and reconsiders it.
