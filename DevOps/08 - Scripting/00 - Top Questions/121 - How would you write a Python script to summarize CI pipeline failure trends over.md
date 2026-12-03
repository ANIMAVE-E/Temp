# How would you write a Python script to summarize CI pipeline failure trends over the last month

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-python-script-to-summarize-ci-pipeline-failure-trends-over-the-last-month

#### **Interviewer:**

How would you write a Python script to summarize CI pipeline failure trends over the last month?

#### **Himanshu:**

Pulling pipeline run history from the CI system's API then aggregating failures by day and by actual root cause category.

Producing a summary report showing whether failures are trending up down or staying roughly flat over time.

#### **Interviewer:**

Why would you categorize failures by root cause rather than just tracking a raw daily failure count?

#### **Himanshu:**

- A raw count alone does not reveal what is driving the failures
- Categorizing by cause like flaky tests versus real infrastructure issues guides where to focus effort
- That breakdown turns a vague trend into something actionable for the team

#### **Interviewer:**

How would you determine a failure's root cause category programmatically rather than manually reviewing every log?

#### **Himanshu:**

Matching failure logs against known patterns for common categories like timeout errors or specific test names.

Anything not matching a known pattern gets flagged as uncategorized for someone to review manually.

#### **Interviewer:**

Would you run this summary script on a schedule or generate it only when someone specifically requests it?

#### **Himanshu:**

Running it on a schedule turns pipeline health into an ongoing tracked metric rather than a one off occasional check.

A scheduled weekly summary keeps the team continuously aware of whether pipeline reliability is improving or degrading.

#### **Interviewer:**

Have you built and used this kind of failure trend summary and did it change how the team prioritized work?

#### **Himanshu:**

Yes a monthly summary revealed flaky tests accounted for the overwhelming majority of our actual pipeline failures.

That data driven insight shifted the team's priority toward fixing flaky tests rather than chasing infrastructure improvements.

Failure rates dropped significantly once that prioritization shift happened based on the summary's findings.
