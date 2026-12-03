# What is the difference between Binary Authorization and simple image scanning

*Google Cloud › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-binary-authorization-and-simple-image-scanning

#### **Interviewer:**

What is the difference between Binary Authorization and simple image scanning?

#### **Himanshu:**

Image scanning detects known vulnerabilities within a container image's contents.

Binary Authorization enforces a policy at deploy time requiring signed proof that required checks including scanning already passed before deployment.

#### **Interviewer:**

Why does enforcing that policy at deploy time matter more than simply running a vulnerability scan at some earlier point in the pipeline?

#### **Himanshu:**

- A scan result from earlier in the pipeline provides no guarantee the same image reaching deployment is the one that was scanned
- Binary Authorization requires proof at the moment of deployment itself rather than trusting an earlier disconnected scan result
- That deploy time enforcement closes the gap between when scanning happened and when deployment occurs

#### **Interviewer:**

What gap exists between running a vulnerability scan early in a pipeline and deploying the image later that Binary Authorization specifically closes?

#### **Himanshu:**

Nothing technically guarantees the image deployed later is the exact same one that passed the earlier scan without deploy time enforcement.

Binary Authorization closes that gap by requiring verifiable proof at deployment rather than trusting an earlier disconnected check.

#### **Interviewer:**

Would image scanning alone be sufficient without Binary Authorization enforcing that its results were honored at deploy time?

#### **Himanshu:**

No scanning alone only detects vulnerabilities without any mechanism ensuring a vulnerable image cannot still be deployed anyway.

Binary Authorization adds that missing enforcement layer turning scan results into an actual deployment gate rather than just information.

#### **Interviewer:**

Have you combined image scanning with Binary Authorization to close a real gap between detection and enforcement on a project?

#### **Himanshu:**

Yes a project had vulnerability scanning in place but no technical enforcement preventing a flagged image from still being deployed.

Adding Binary Authorization turned that scanning result into an actual deployment gate closing the enforcement gap that had existed before.

That combination gave both detection and enforcement rather than detection alone without any real teeth behind it.
