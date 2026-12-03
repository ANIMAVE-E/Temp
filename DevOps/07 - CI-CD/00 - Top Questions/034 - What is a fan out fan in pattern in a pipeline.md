# What is a fan out fan in pattern in a pipeline

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-fan-out-fan-in-pattern-in-a-pipeline

#### **Interviewer:**

What is a fan out fan in pattern in a pipeline?

#### **Himanshu:**

A structure where one stage splits into several parallel branches that fan out. Then later converge back into a single subsequent stage that fans them back in.

It combines the benefit of parallelization for the independent branches with a clean coordination point once they all complete.

#### **Interviewer:**

What would a concrete real world example of this pattern look like in a pipeline?

#### **Himanshu:**

- A build stage fanning out into separate parallel test jobs for different test categories
- Each of those parallel jobs completing independently
- A subsequent deploy stage fanning back in only once every parallel test job has succeeded

#### **Interviewer:**

Why does that fan in point matter for correctness rather than just letting the deploy stage start whenever it happens to be ready?

#### **Himanshu:**

Because deploying before every parallel test job has confirmed success would risk shipping something that had not passed all required checks.

The fan in point is exactly what enforces that all required parallel work has completed successfully before the pipeline is allowed to proceed further.

#### **Interviewer:**

Does this pattern require any special configuration to correctly express that fan in dependency?

#### **Himanshu:**

Yes. Most CI systems let a stage or job explicitly depend on multiple upstream jobs completing before it starts.

Correctly configuring that dependency is exactly what makes the fan in point enforce the guarantee it is meant to provide rather than just being a visual pattern with no real enforcement behind it.

#### **Interviewer:**

Have you structured a real pipeline using this fan out fan in pattern and what did it protect against?

#### **Himanshu:**

Yes our pipeline fanned out into separate parallel jobs for unit tests integration tests and security scanning. All fanning back in at a single deploy stage requiring every one of them to have succeeded.

That structure meant a failure in any single one of those parallel checks blocked deployment. Exactly the safety guarantee we needed while still benefiting from the real speed of running them in parallel.

It was a good example of getting both speed and safety together rather than needing to trade one off against the other.
