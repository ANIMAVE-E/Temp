# What is a CronJob used for

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-cronjob-used-for

#### **Interviewer:**

What is a CronJob used for?

#### **Himanshu:**

Running a Job on a repeating schedule defined with standard cron syntax.

Things like nightly backups or periodic cleanup tasks are the classic use case.

#### **Interviewer:**

What happens under the hood each time a CronJob's schedule triggers?

#### **Himanshu:**

Kubernetes creates a fresh Job object for that specific run which in turn creates the Pod that does the work.

Each scheduled run is its own independent Job with its own completion and failure tracking rather than one long lived process.

#### **Interviewer:**

What happens if a previous scheduled run is still going when the next scheduled time arrives?

#### **Himanshu:**

- Allow lets the new run start even while the previous one is still going
- Forbid skips the new run entirely until the previous one finishes
- Replace cancels the still running previous Job and starts the new one immediately

#### **Interviewer:**

Why would choosing the wrong concurrency policy cause a real problem?

#### **Himanshu:**

Allow could mean two overlapping runs both trying to write to the same output at the same time causing corrupted or duplicated results.

For anything not safe to run concurrently Forbid is usually the safer default to reach for.

#### **Interviewer:**

Have you run into an issue with a CronJob's scheduling or concurrency behavior?

#### **Himanshu:**

Yes a nightly report generation CronJob occasionally ran long enough to still be active when the next night's run triggered.

With the concurrency policy left at its default Allow both runs executed at once and produced two conflicting report files.

Switching the policy to Forbid fixed it completely since the second run simply waited until the schedule's next actual trigger instead of overlapping.
