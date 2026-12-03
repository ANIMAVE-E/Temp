# What is the difference between a composite action and a reusable workflow

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-a-composite-action-and-a-reusable-workflow

#### **Interviewer:**

What is the actual difference between a composite action and a reusable workflow?

#### **Himanshu:**

A composite action bundles a sequence of steps into a single reusable step you can include within a job.

A reusable workflow operates at a higher level. Called as an entire separate job rather than just one step within an existing job.

#### **Interviewer:**

Why would you choose a composite action over a reusable workflow for a specific piece of shared logic?

#### **Himanshu:**

- A composite action fits naturally alongside other steps within an existing job
- It is lighter weight for something that is really just a sequence of steps rather than a full separate job
- A reusable workflow makes more sense when the shared logic needs its own dedicated job with its own runner

#### **Interviewer:**

Can a composite action accept inputs the same way a reusable workflow can?

#### **Himanshu:**

Yes both support inputs letting the caller customize behavior. The real difference is about their actual granularity and scope. Not about parameterization capability.

A composite action operates at the step level while a reusable workflow operates at the job level. Each fitting a different scale of reuse need.

#### **Interviewer:**

Would you recommend defaulting to composite actions for smaller reuse needs and reserving reusable workflows for larger ones?

#### **Himanshu:**

Yes a reasonable default. Matching the granularity of your reusable piece to its actual scope avoids unnecessary structural overhead.

A composite action for a few shared steps. A reusable workflow for something needing its own dedicated job structure.

#### **Interviewer:**

Have you chosen between these two for a real piece of shared logic and what determined the choice?

#### **Himanshu:**

Yes a shared set of steps for checking out code and setting up our specific build environment fit naturally as a composite action reused within several different jobs.

A separate larger deployment process needing its own dedicated runner and job level structure made more sense as a reusable workflow instead.

That distinction between something fitting within an existing job versus something needing its own separate job was the deciding factor each time.
