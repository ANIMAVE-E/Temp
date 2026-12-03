# What is the difference between Pod Security Standards baseline and restricted

*Kubernetes › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-pod-security-standards-baseline-and-restricted

#### **Interviewer:**

What is the actual difference between the baseline and restricted Pod Security Standards?

#### **Himanshu:**

Baseline blocks the most obviously dangerous configurations while still allowing reasonably normal workloads through with minimal friction.

Restricted enforces a much stricter set of security best practices and will reject many configurations baseline would still allow.

#### **Interviewer:**

Can you give a concrete example of something baseline would allow but restricted would reject?

#### **Himanshu:**

- Running as the root user is blocked by restricted but allowed by baseline
- Certain Linux capabilities beyond the default set are more tightly limited under restricted
- Restricted also requires a properly defined seccomp profile that baseline does not require at all

#### **Interviewer:**

Why would a team not just default every namespace straight to restricted if it is the more secure option?

#### **Himanshu:**

Because plenty of existing workloads and third party Helm charts are not written to comply with restricted's stricter requirements out of the box.

Jumping straight to restricted without first testing existing workloads against it risks breaking things that baseline would have allowed through without any issue.

#### **Interviewer:**

What would a careful rollout from no policy to restricted look like in practice?

#### **Himanshu:**

Starting with baseline in enforce mode to block the worst configurations while testing restricted in warn mode alongside it.

Once workloads are confirmed compliant with restricted's stricter rules through that warn mode testing you can safely switch enforcement up to restricted itself.

#### **Interviewer:**

Have you pushed a namespace from baseline up to restricted and what had to change to make that work?

#### **Himanshu:**

Yes moving a namespace to restricted surfaced a few containers that were running as root simply because nobody had ever explicitly set a non root user in their Dockerfile.

Updating those images to run as a proper non root user by default let the namespace pass restricted's requirements without any actual functional change to the application itself.

It was a good forcing function for cleaning up security practices that had just never been prioritized before that enforcement existed.
