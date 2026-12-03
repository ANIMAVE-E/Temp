# What is the difference between building an image in CI and building it on the deployment target

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-building-an-image-in-ci-and-building-it-on-the-deployment-target

#### **Interviewer:**

What is the actual difference between building an image in CI and building it on the deployment target?

#### **Himanshu:**

Building in CI produces one tested artifact that then gets promoted through environments unchanged.

Building on the deployment target means each environment produces its own separate build. Reintroducing the exact rebuild consistency risk discussed earlier.

#### **Interviewer:**

Why would building on the deployment target be considered a anti pattern given that consistency risk?

#### **Himanshu:**

- It breaks the guarantee that what was tested is what deploys
- Each environment's build could differ subtly from another's
- It also adds real build time to every single deployment rather than just once

#### **Interviewer:**

Is there ever a legitimate reason to build directly on a deployment target rather than in CI?

#### **Himanshu:**

Rare. Perhaps a constrained environment that cannot pull a pre built image for some real specific technical reason.

For the vast majority of real modern deployment setups building once in CI and promoting that exact artifact is the correct and recommended approach.

#### **Interviewer:**

What would you check first if you suspected a real project was building on its deployment target rather than properly in CI?

#### **Himanshu:**

Checking whether the actual deployment process includes a build step or simply pulls an already built image from a registry.

If a build happens at deployment time that is a real signal worth investigating and likely correcting toward the safer CI build and promote model.

#### **Interviewer:**

Have you found and fixed a real case where a team was mistakenly building on their deployment target instead of properly in CI?

#### **Himanshu:**

Yes an older deployment script built the container image directly on the target server as part of its own deployment process rather than pulling an already tested image.

Migrating that to a proper CI build with image promotion eliminated the real inconsistency risk and also meaningfully sped up our actual deployments since building no longer happened on that critical path.

It was a good example of an anti pattern that had gone unnoticed simply because it happened to work most of the time despite carrying real underlying risk.
