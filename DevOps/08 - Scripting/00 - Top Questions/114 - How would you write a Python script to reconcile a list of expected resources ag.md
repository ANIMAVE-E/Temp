# How would you write a Python script to reconcile a list of expected resources against actual cloud state

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-python-script-to-reconcile-a-list-of-expected-resources-against-actual-cloud-state

#### **Interviewer:**

How would you write a Python script to reconcile a list of expected resources against actual cloud state?

#### **Himanshu:**

Loading the expected resource list from a source of truth then querying the cloud provider for what exists.

Comparing the two sets to report anything missing extra or mismatched between expectation and real state.

#### **Interviewer:**

Why would you treat this as a three way comparison rather than just checking whether everything expected exists?

#### **Himanshu:**

- Missing resources represent something expected that was never created
- Extra unexpected resources could represent something created outside the actual intended process
- A mismatch in configuration reveals drift between what was intended and what exists

#### **Interviewer:**

Why would extra unexpected resources matter as much as missing expected ones?

#### **Himanshu:**

An extra resource could represent shadow infrastructure created outside proper process that nobody is tracking.

That untracked resource could carry real cost or security implications nobody accounted for.

#### **Interviewer:**

Would you automatically fix any reconciliation gap found or just report it for manual review?

#### **Himanshu:**

Reporting for manual review first especially for extra resources since automatically deleting something could be dangerous.

Missing resources might be safer to auto create depending on how confident the script is in the actual source of truth.

#### **Interviewer:**

Have you built and run this kind of reconciliation script and did it catch real drift?

#### **Himanshu:**

Yes a scheduled script compared our infrastructure as code definitions against actual live cloud state weekly.

It once caught several resources created manually outside our actual standard provisioning process.

That catch prompted a conversation with the team about tightening access to prevent that kind of drift from recurring.
