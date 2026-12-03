# What is the difference between testing backups and merely taking backups

*SRE › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/sre/sre-what-is-the-difference-between-testing-backups-and-merely-taking-backups

#### **Interviewer:**

What is the difference between testing backups and merely taking backups?

#### **Himanshu:**

Taking backups produces a stored copy of data while testing backups confirms that copy can be restored successfully.

A backup that has never been tested is an unverified assumption rather than a proven safety net.

#### **Interviewer:**

Why do so many teams stop at taking backups without ever moving on to testing them?

#### **Himanshu:**

- Taking backups is automated and easy to set up once and forget
- Testing requires deliberate ongoing effort that competes with other priorities
- Without an incident forcing the question nobody notices the gap until it is too late

#### **Interviewer:**

What would you say to a team that believes taking regular backups alone is sufficient protection?

#### **Himanshu:**

Ask them directly when the last successful restore test happened and what the result was.

That question alone often reveals whether their confidence is based on real evidence or simply on assumption.

#### **Interviewer:**

How would you build restore testing into a team's regular workflow rather than treating it as an afterthought?

#### **Himanshu:**

Schedule it like any other recurring maintenance task with an owner and a calendar reminder rather than leaving it optional.

Treating it as a required checklist item keeps it from quietly slipping every quarter.

#### **Interviewer:**

Have you convinced a team to start testing backups after relying only on taking them for years?

#### **Himanshu:**

Yes a team had taken nightly backups for years without a single restore test ever being performed.

Our first test revealed a schema mismatch that would have made the restore fail during a real emergency.

That single finding turned restore testing into a permanent quarterly practice for the whole team.
