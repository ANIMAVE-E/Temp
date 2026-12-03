# What is a supply chain attack and give an example scenario

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-a-supply-chain-attack-and-give-an-example-scenario

#### **Interviewer:**

What is a supply chain attack and give an example scenario?

#### **Himanshu:**

A supply chain attack compromises something upstream a system depends on rather than attacking the system directly.

A common scenario is an attacker publishing a malicious update to a popular package that many projects pull in automatically.

#### **Interviewer:**

Why would this kind of attack be especially effective compared to attacking a target directly?

#### **Himanshu:**

- One compromised upstream component can affect every downstream project depending on it
- Downstream teams often trust that dependency without deeply reviewing every update
- That trust is exactly what lets a compromise spread far wider than a direct attack ever could

#### **Interviewer:**

What would make a team more resilient against this kind of attack even if a dependency gets compromised?

#### **Himanshu:**

Pinning exact dependency versions rather than automatically pulling the latest release without review.

That pinning gives a team a real window to evaluate an update before it silently enters their build.

#### **Interviewer:**

Would pinning versions alone fully protect a team from a supply chain attack?

#### **Himanshu:**

No pinning slows automatic exposure but a team still needs to review updates before bumping that pin.

Pinning without ever reviewing what changed just delays the same risk rather than eliminating it.

#### **Interviewer:**

Have you seen a real supply chain attack or a close call that reinforced why this risk matters?

#### **Himanshu:**

Yes a widely used package once had a malicious version published that several of our own dependencies pulled in.

Our pinned versions meant we were not automatically exposed the moment that malicious release went live.

That close call reinforced why version pinning combined with actual review of updates matters as a real practice.
