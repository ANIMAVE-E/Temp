# What is the difference between pipeline as code and configuring pipelines through a UI

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-pipeline-as-code-and-configuring-pipelines-through-a-ui

#### **Interviewer:**

What is the actual difference between pipeline as code and configuring pipelines through a UI?

#### **Himanshu:**

Pipeline as code defines the pipeline in a file committed to version control. UI configuration stores that same definition somewhere inside the CI tool itself.

That difference in where the definition lives is what drives every other practical difference between the two approaches.

#### **Interviewer:**

What capabilities does UI based configuration lack compared to pipeline as code?

#### **Himanshu:**

- No version history of exactly how the pipeline evolved over time
- No natural code review process before a change takes effect
- No easy way to keep the pipeline consistent across multiple branches

#### **Interviewer:**

Is there ever a legitimate reason to still use UI based configuration despite these real limitations?

#### **Himanshu:**

For quick exploratory testing or a truly throwaway pipeline UI configuration can be faster to set up without any real long term cost.

For anything meant to persist and be relied upon though pipeline as code's benefits outweigh that initial setup convenience.

#### **Interviewer:**

Would you recommend a team migrate an existing UI configured pipeline to pipeline as code even if it is currently working fine?

#### **Himanshu:**

Yes if that pipeline is expected to persist and evolve over time. The migration effort pays for itself the first time a question arises about how or why the pipeline changed.

For a short lived pipeline nearing the end of its useful life the migration effort might not be worth it. Context matters here.

#### **Interviewer:**

Have you migrated a real UI configured pipeline to pipeline as code and what specific problem prompted that migration?

#### **Himanshu:**

Yes an older pipeline configured entirely through the UI had accumulated changes over years with nobody able to explain exactly why certain settings existed anymore.

Migrating it to a proper committed pipeline file gave us version history going forward and let us finally review and clean up settings that no longer made sense.

That migration effort paid for itself almost immediately once we could finally trace exactly when and why specific pipeline behavior had been introduced.
