# What is the difference between local and remote state

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-the-difference-between-local-and-remote-state

#### **Interviewer:**

What is the actual difference between local and remote state?

#### **Himanshu:**

Local state lives as a file on whoever's machine happens to run Terraform.

Remote state lives in a shared backend like S3 or Terraform Cloud that every team member and CI pipeline can consistently access.

#### **Interviewer:**

What breaks down about local state once more than one person needs to work on the same infrastructure?

#### **Himanshu:**

- Two people running apply from their own separate local state copies can easily conflict
- There is no natural locking mechanism to prevent simultaneous applies
- Losing that one local state file means losing Terraform's entire memory of what it manages

#### **Interviewer:**

What advantages does a remote backend provide beyond just shared access?

#### **Himanshu:**

Most remote backends also support state locking preventing two applies from running against the same state simultaneously.

Many also provide encryption at rest and versioned history letting you recover a previous state if something ever goes wrong with the current one.

#### **Interviewer:**

Would you ever recommend local state for a real team project despite its limitations?

#### **Himanshu:**

Only for personal experimentation or a single person learning project. Never for anything a team depends on.

The moment more than one person or one automated pipeline touches the same infrastructure remote state stops being optional and becomes a requirement.

#### **Interviewer:**

Have you migrated a real project from local to remote state and what problem was it solving?

#### **Himanshu:**

Yes an early project started with local state during initial solo development and quickly caused conflicts once a second engineer joined.

Migrating to an S3 backend with DynamoDB based locking eliminated those conflicts completely and let both of us confidently run applies without stepping on each other's changes.

That migration took maybe twenty minutes total and probably saved us from several future headaches we never even had to experience.
