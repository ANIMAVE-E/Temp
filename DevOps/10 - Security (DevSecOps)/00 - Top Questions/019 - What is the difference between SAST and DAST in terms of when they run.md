# What is the difference between SAST and DAST in terms of when they run

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-difference-between-sast-and-dast-in-terms-of-when-they-run

#### **Interviewer:**

What is the difference between SAST and DAST in terms of when they run?

#### **Himanshu:**

SAST runs early against source code often on every commit or pull request before anything is deployed.

DAST needs a running application so it runs later against a deployed build in a test or staging environment.

#### **Interviewer:**

Why does this timing difference matter for how quickly each tool gives feedback to a developer?

#### **Himanshu:**

- SAST can give feedback within minutes right inside a pull request
- DAST requires a full deployment cycle first which naturally takes longer
- That gap means SAST fits a fast inner loop while DAST fits a later pipeline stage

#### **Interviewer:**

Would you ever run DAST earlier in the pipeline to close that timing gap?

#### **Himanshu:**

Running it against an ephemeral preview environment per pull request brings DAST feedback much closer to SAST's speed.

That setup takes more infrastructure investment but shortens the feedback loop meaningfully.

#### **Interviewer:**

What would you do if DAST consistently took too long and slowed down every pipeline run?

#### **Himanshu:**

Scoping DAST to run against only the changed areas or running it less frequently than every single build.

Balancing thoroughness against pipeline speed keeps DAST valuable without becoming a bottleneck everyone dreads.

#### **Interviewer:**

Have you set up a pipeline where both SAST and DAST run at their appropriate stage?

#### **Himanshu:**

Yes SAST ran on every pull request while DAST ran against a staging deployment before each release.

That staged approach gave fast feedback early and a deeper check later without slowing down every single commit.

It struck a good balance between speed and thoroughness across the whole pipeline.
