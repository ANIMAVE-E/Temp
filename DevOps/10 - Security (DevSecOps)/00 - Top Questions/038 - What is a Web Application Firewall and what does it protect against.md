# What is a Web Application Firewall and what does it protect against

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-a-web-application-firewall-and-what-does-it-protect-against

#### **Interviewer:**

What is a Web Application Firewall and what does it protect against?

#### **Himanshu:**

A WAF inspects incoming web traffic and blocks requests matching known malicious patterns before they reach the application.

It commonly protects against injection attacks cross site scripting and other common web application attack patterns.

#### **Interviewer:**

Why would you need a WAF if the application itself is already written securely?

#### **Himanshu:**

- No application is perfectly free of every possible vulnerability
- A WAF adds an extra layer catching a known attack pattern even if the application has a real flaw
- That extra layer buys time to fix an underlying issue without leaving it fully exposed in the meantime

#### **Interviewer:**

Would you rely on a WAF instead of fixing an underlying application vulnerability once discovered?

#### **Himanshu:**

No a WAF rule is a temporary mitigation not a substitute for fixing the real underlying flaw.

Relying on the WAF alone long term leaves the actual bug sitting there waiting to be bypassed eventually.

#### **Interviewer:**

What would you watch out for when configuring WAF rules that could cause a real problem?

#### **Himanshu:**

An overly aggressive rule blocking legitimate traffic that happens to resemble a malicious pattern.

Tuning rules carefully against real traffic patterns avoids that kind of disruptive false positive.

#### **Interviewer:**

Have you used a WAF to buy time before fixing a real application vulnerability?

#### **Himanshu:**

Yes a WAF rule blocked exploitation attempts against a known vulnerability while the actual code fix was still in progress.

That temporary mitigation prevented real exploitation during the window needed to properly test and deploy the fix.

Once the fix shipped we kept the WAF rule anyway as an additional defensive layer.
