# What is the difference between a pull request pipeline and a merge pipeline

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-the-difference-between-a-pull-request-pipeline-and-a-merge-pipeline

#### **Interviewer:**

What is the actual difference between a pull request pipeline and a merge pipeline?

#### **Himanshu:**

A pull request pipeline runs against a proposed change before it merges. Giving reviewers confidence the change is safe to accept.

A merge pipeline runs after a change has landed on the target branch. Often triggering the actual build and deployment of that now merged code.

#### **Interviewer:**

Why would a team want these as two separate pipelines rather than one single combined pipeline handling both purposes?

#### **Himanshu:**

- A pull request pipeline needs to run against unmerged proposed code
- A merge pipeline runs against the actual final merged result
- Combining them could blur the distinction between reviewing a proposal and shipping something

#### **Interviewer:**

Does a pull request pipeline need to run the exact same checks as the merge pipeline or can it be a lighter subset?

#### **Himanshu:**

It can be a lighter subset focused on fast feedback. Things like unit tests and linting. While the merge pipeline handles the full deployment process.

That distinction lets reviewers get quick feedback on a proposal without needing the pull request pipeline to also handle heavier deployment specific concerns.

#### **Interviewer:**

What would go wrong if a team relied purely on the pull request pipeline's results without a separate merge pipeline check?

#### **Himanshu:**

The actual merged result could differ from what was tested if the merge itself introduced a conflict or unexpected interaction between changes.

A separate merge pipeline check on the actual final merged state catches exactly this kind of issue that pull request testing alone could miss.

#### **Interviewer:**

Have you structured a real project with separate pull request and merge pipelines and what did each one specifically handle?

#### **Himanshu:**

Yes our pull request pipeline ran fast unit tests and linting for quick reviewer feedback while our merge pipeline ran the full test suite and actual deployment process.

That separation meant reviewers got fast signal during review while the more thorough and slower checks happened only once after a change had merged.

It struck a good balance between fast iteration during review and thoroughness before anything reached production.
