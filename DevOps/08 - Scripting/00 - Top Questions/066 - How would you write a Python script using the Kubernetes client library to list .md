# How would you write a Python script using the Kubernetes client library to list Pods in CrashLoopBackOff

*Scripting › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-python-script-using-the-kubernetes-client-library-to-list-pods-in-crashloopbackoff

#### **Interviewer:**

How would you write a Python script using the Kubernetes client library to list Pods in CrashLoopBackOff?

#### **Himanshu:**

Listing Pods across the target namespace then checking each container status for the actual CrashLoopBackOff waiting reason.

Collecting matching Pods into a report showing which specific ones are stuck in that failure state.

#### **Interviewer:**

Why would you need to check container status specifically rather than the Pod's overall phase for this?

#### **Himanshu:**

- A Pod's overall phase does not directly expose the specific reason like CrashLoopBackOff
- Container status holds that detailed waiting reason a script needs to check
- Checking at the container level catches the exact failure state rather than a vague overall status

#### **Interviewer:**

What would you do once the script identifies Pods stuck in CrashLoopBackOff?

#### **Himanshu:**

Depending on the use case either alerting the team or automatically pulling recent logs from each affected Pod for context.

That additional log context saves someone the manual step of individually checking every Pod flagged by the report.

#### **Interviewer:**

Would you run this script on a schedule or only manually when someone suspects a problem?

#### **Himanshu:**

Running it on a schedule catches CrashLoopBackOff Pods proactively rather than waiting for someone to notice manually.

A scheduled run paired with alerting turns this into an early warning system rather than a purely reactive manual check.

#### **Interviewer:**

Have you built and run this kind of script against a real cluster and did it catch something useful?

#### **Himanshu:**

Yes a scheduled script scanned for CrashLoopBackOff Pods across our cluster and alerted the team automatically when found.

It once caught a batch of Pods failing due to a bad image tag before anyone had manually noticed the actual problem.

That early detection let us roll back the bad image well before it impacted real user facing traffic.
