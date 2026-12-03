# What is a rootkit and how would system integrity monitoring detect one

*Security (DevSecOps) › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-a-rootkit-and-how-would-system-integrity-monitoring-detect-one

#### **Interviewer:**

What is a rootkit and how would system integrity monitoring detect one?

#### **Himanshu:**

A rootkit is malicious software designed to hide its own presence while maintaining privileged access to a system.

Integrity monitoring detects it by comparing critical system files against a known good baseline and flagging any unexpected change.

#### **Interviewer:**

Why is a rootkit specifically designed to hide harder to detect than typical malware?

#### **Himanshu:**

- A rootkit often modifies the operating system itself to conceal its own files and processes
- Standard tools querying the system for a process list might not even see the rootkit running
- That deep concealment is exactly why detection often requires comparing against an external trusted baseline

#### **Interviewer:**

Why does comparing against an external baseline matter rather than trusting the system's own reported state?

#### **Himanshu:**

A compromised system can lie about its own state since the rootkit controls what gets reported back.

An external independent comparison bypasses that lie by checking against data the compromised system cannot manipulate.

#### **Interviewer:**

Would you run integrity monitoring continuously or only periodically as a scheduled check?

#### **Himanshu:**

Continuously ideally since a rootkit could operate undetected for a long time between infrequent periodic checks.

Faster detection limits how long a compromise can persist before someone notices and responds to it.

#### **Interviewer:**

Have you used integrity monitoring to detect a real unauthorized system modification?

#### **Himanshu:**

Yes integrity monitoring flagged an unexpected change to a critical system binary that turned out to be unauthorized.

Investigating it immediately confirmed a real compromise that would have otherwise gone unnoticed for much longer.

That catch reinforced why comparing against a trusted external baseline matters more than trusting the system's own reports.
