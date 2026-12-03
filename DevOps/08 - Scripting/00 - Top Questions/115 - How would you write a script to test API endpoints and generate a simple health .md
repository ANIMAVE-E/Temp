# How would you write a script to test API endpoints and generate a simple health report

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-test-api-endpoints-and-generate-a-simple-health-report

#### **Interviewer:**

How would you write a script to test API endpoints and generate a simple health report?

#### **Himanshu:**

Calling each defined endpoint checking response status and latency against expected thresholds.

Compiling those results into a clear summary report showing which endpoints are healthy and which are not.

#### **Interviewer:**

Why would you check latency in addition to just response status for this kind of health report?

#### **Himanshu:**

- An endpoint returning a healthy status could still be responding unusually slowly
- Slow responses often signal a real degradation before an actual outright failure occurs
- Including latency gives an earlier warning than waiting for a status code to fail

#### **Interviewer:**

Would you run these endpoint checks concurrently or sequentially for this kind of health report?

#### **Himanshu:**

Concurrently makes sense for a large list of endpoints since each check mostly waits on actual network response time.

That concurrency finishes the full health report dramatically faster than checking each endpoint sequentially one at a time.

#### **Interviewer:**

What would you do with this health report once the script generates it?

#### **Himanshu:**

Publishing it somewhere visible to the team or alerting automatically if any endpoint falls below its expected threshold.

A passive report nobody looks at provides far less value than one tied to actual proactive alerting.

#### **Interviewer:**

Have you built and run this kind of API health check script and did it catch a real degradation?

#### **Himanshu:**

Yes a scheduled script checked every internal API endpoint's status and latency every few minutes.

It once caught a specific endpoint's latency creeping up gradually before it crossed into outright failure.

That early warning let the team investigate and fix the underlying issue before it became a real outage.
