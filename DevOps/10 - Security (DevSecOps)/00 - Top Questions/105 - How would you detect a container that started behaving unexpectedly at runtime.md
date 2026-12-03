# How would you detect a container that started behaving unexpectedly at runtime

*Security (DevSecOps) › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-how-would-you-detect-a-container-that-started-behaving-unexpectedly-at-runtime

#### **Interviewer:**

How would you detect a container that started behaving unexpectedly at runtime?

#### **Himanshu:**

Comparing observed behavior against a known baseline of what that container normally does during regular operation.

A deviation like an unfamiliar process a new network destination or unusual file access signals something worth investigating.

#### **Interviewer:**

Why does establishing a behavioral baseline matter for catching this kind of unexpected activity?

#### **Himanshu:**

- Without a baseline every action looks equally unremarkable with nothing to compare against
- A defined baseline gives a concrete reference point for what counts as truly unusual
- That comparison is what turns raw runtime data into a real actionable detection signal

#### **Interviewer:**

What would you do once a container was flagged as behaving unexpectedly compared to its baseline?

#### **Himanshu:**

Isolating that specific container immediately to contain any potential compromise while investigating the underlying cause.

Isolation limits real damage even before fully understanding whether the deviation was truly malicious or entirely benign.

#### **Interviewer:**

Would you automatically isolate every flagged container or require human confirmation first?

#### **Himanshu:**

For high confidence signals automatic isolation reacts faster while ambiguous signals deserve human review before acting.

That balance avoids both a dangerous delay for a clear threat and unnecessary disruption from an uncertain false alarm.

#### **Interviewer:**

Have you caught a real container behaving unexpectedly at runtime and how did you respond?

#### **Himanshu:**

Yes a container began making network connections to a destination it had never contacted before under normal operation.

That deviation triggered isolation and investigation which confirmed an actual compromise rather than a benign explanation.

Responding quickly based on that behavioral deviation limited the compromise before it could spread any further.
