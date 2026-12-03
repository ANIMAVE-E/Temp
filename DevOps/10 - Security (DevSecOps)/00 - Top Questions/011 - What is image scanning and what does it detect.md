# What is image scanning and what does it detect

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-image-scanning-and-what-does-it-detect

#### **Interviewer:**

What is image scanning and what does it detect?

#### **Himanshu:**

Image scanning inspects a container image's layers and installed packages for known vulnerabilities.

It typically detects outdated packages with published CVEs misconfigurations and sometimes embedded secrets.

#### **Interviewer:**

Why would you scan an image rather than just trusting the base image vendor to keep it secure?

#### **Himanshu:**

- A base image can be secure at build time but accumulate known issues as new CVEs get published later
- Your own application layer adds packages the vendor never controlled at all
- Scanning at build time catches both categories before the image ever reaches production

#### **Interviewer:**

What would you do if a scan flagged a vulnerability with no available fix yet?

#### **Himanshu:**

Assessing whether the vulnerable code path is even reachable in your specific usage before deciding how to respond.

If it is reachable a temporary mitigation or switching the dependency might be necessary until a fix ships.

#### **Interviewer:**

Would you block every build that has any flagged vulnerability regardless of severity?

#### **Himanshu:**

No blocking on every low severity finding would grind development to a halt for issues posing little real risk.

Blocking makes sense for critical and high severity findings with clear justification for anything lower.

#### **Interviewer:**

Have you used image scanning to catch a real vulnerability before it reached production?

#### **Himanshu:**

Yes a scan flagged a critical vulnerability in a base image dependency during a routine build.

Updating that base image before deployment avoided shipping a known exploitable issue to production.

It reinforced why scanning needs to run on every build rather than only occasionally as a periodic check.
