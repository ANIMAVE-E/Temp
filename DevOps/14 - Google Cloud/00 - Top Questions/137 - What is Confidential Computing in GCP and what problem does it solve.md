# What is Confidential Computing in GCP and what problem does it solve

*Google Cloud › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-confidential-computing-in-gcp-and-what-problem-does-it-solve

#### **Interviewer:**

What is Confidential Computing in GCP and what problem does it solve?

#### **Himanshu:**

Confidential Computing encrypts data in use within memory using hardware based isolation rather than only encrypting data at rest or in transit.

It solves the problem of data being exposed in plaintext while actively being processed which traditional encryption approaches leave unaddressed.

#### **Interviewer:**

Why does encrypting data while it is actively being processed matter compared to only encrypting it at rest and in transit?

#### **Himanshu:**

- Traditional encryption protects data while stored or being transmitted but leaves it exposed in plaintext during actual processing
- That processing window represents a real gap where sensitive data could be exposed if the underlying infrastructure were compromised
- Confidential Computing closes that gap using hardware based isolation protecting data even during active computation

#### **Interviewer:**

What risk would remain even with encryption at rest and in transit fully implemented if Confidential Computing were not also applied?

#### **Himanshu:**

Sensitive data would still exist in plaintext in memory during processing leaving it exposed to a sufficiently privileged infrastructure level compromise.

Confidential Computing closes that specific gap by keeping data encrypted even during that active processing window.

#### **Interviewer:**

Would every workload need Confidential Computing or is it more relevant for specifically sensitive regulated data?

#### **Himanshu:**

Its value concentrates on truly sensitive or regulated data where that processing time exposure represents a real meaningful risk.

A workload handling non sensitive data gets far less practical benefit from the added complexity and cost Confidential Computing introduces.

#### **Interviewer:**

Have you deployed Confidential Computing to protect a real sensitive workload's data during active processing?

#### **Himanshu:**

Yes a workload processing regulated customer data needed protection against exposure even during active computation not just storage.

Enabling Confidential Computing for that specific workload closed the processing time exposure gap that standard encryption alone had left.

That deployment was scoped specifically to the sensitive workload rather than applied broadly across every unrelated system.
