# What is the difference between build time scanning and runtime threat detection

*Security (DevSecOps) › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-difference-between-build-time-scanning-and-runtime-threat-detection

#### **Interviewer:**

What is the difference between build time scanning and runtime threat detection?

#### **Himanshu:**

Build time scanning inspects an image before deployment while runtime threat detection watches behavior after deployment.

One prevents known bad things from shipping while the other catches active exploitation of whatever slipped through.

#### **Interviewer:**

Why can't build time scanning alone guarantee a deployed container stays completely safe afterward?

#### **Himanshu:**

- A vulnerability could be disclosed after the scan already passed cleanly
- An attacker could exploit application logic that no static scan would ever flag
- Only runtime detection observes what happens live once the container is truly running

#### **Interviewer:**

Would you consider runtime detection more important than build time scanning if you had to prioritize one?

#### **Himanshu:**

Neither should be skipped since they cover different windows of real risk that do not overlap cleanly.

Prioritizing one heavily while ignoring the other leaves a real gap the neglected layer was specifically meant to close.

#### **Interviewer:**

What would you do if runtime detection flagged something build time scanning should have caught earlier?

#### **Himanshu:**

Investigating why the scan missed it and updating scanning rules or coverage to close that specific gap going forward.

That feedback loop between runtime findings and build time coverage keeps both layers improving over time together.

#### **Interviewer:**

Have you used both layers together and had one catch something the other one missed?

#### **Himanshu:**

Yes runtime detection once caught active exploitation of a vulnerability that had been disclosed after our last scan.

That catch reinforced why relying on build time scanning alone would have left a real window of exposure open.

It became the reason we invested in continuous rescanning alongside runtime detection rather than a one time build check.
