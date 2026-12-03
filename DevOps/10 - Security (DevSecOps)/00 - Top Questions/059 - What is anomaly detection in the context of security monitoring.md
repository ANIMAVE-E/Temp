# What is anomaly detection in the context of security monitoring

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-anomaly-detection-in-the-context-of-security-monitoring

#### **Interviewer:**

What is anomaly detection in the context of security monitoring?

#### **Himanshu:**

It identifies behavior deviating from an established normal pattern rather than matching a predefined known bad signature.

That approach catches something novel a signature based system would miss since it has never seen that pattern before.

#### **Interviewer:**

Why would signature based detection alone leave a real gap that anomaly detection helps close?

#### **Himanshu:**

- A signature only catches attacks matching a pattern someone already defined ahead of time
- A brand new attack technique has no existing signature to match against
- Anomaly detection catches that gap by flagging unusual behavior regardless of whether it matches anything known

#### **Interviewer:**

What tradeoff comes with relying on anomaly detection compared to signature based detection?

#### **Himanshu:**

A higher rate of false positives since unusual does not always mean malicious in every single case.

Tuning that sensitivity carefully matters to keep the false positive rate from overwhelming the team responding to alerts.

#### **Interviewer:**

Would you rely on anomaly detection alone or combine it with signature based detection?

#### **Himanshu:**

Combining both gives broader coverage than either approach alone since they catch different categories of threat.

Signature detection handles known threats efficiently while anomaly detection covers the unknown gaps left behind.

#### **Interviewer:**

Have you used anomaly detection to catch something a signature based system had missed entirely?

#### **Himanshu:**

Yes an anomaly detection system flagged unusual data access volume that matched no known attack signature at all.

Investigating it revealed a real compromised account being used in a way nobody had anticipated or written a rule for.

That catch reinforced why relying purely on known signatures leaves a real blind spot worth closing.
