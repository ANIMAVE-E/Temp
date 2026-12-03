# What is a build artifact

*CI/CD › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-build-artifact

#### **Interviewer:**

What is a build artifact?

#### **Himanshu:**

The actual output produced by a build pipeline. A compiled binary a container image or a packaged application ready to be deployed.

It represents a specific tested version of your code frozen at a specific point rather than the raw source itself.

#### **Interviewer:**

Why does treating this artifact as immutable once created matter for a trustworthy pipeline?

#### **Himanshu:**

- It guarantees what you tested is exactly what gets deployed
- Any change would require producing a brand new artifact rather than modifying the existing one
- This immutability is what makes promoting the same artifact across environments safe

#### **Interviewer:**

What would happen if a build artifact were mutable and could be modified after it was already created?

#### **Himanshu:**

You would lose the guarantee that what passed testing is exactly what later gets deployed. Someone could modify it in between without anyone realizing.

That broken guarantee would undermine the entire trust the rest of your pipeline depends on. Testing something that might not reflect what eventually ships.

#### **Interviewer:**

How would you verify a build artifact has not been tampered with between when it was built and when it is deployed?

#### **Himanshu:**

Through a checksum or cryptographic signature generated at build time that can be verified again right before deployment.

Any mismatch between that original signature and what is about to be deployed would indicate the artifact had been altered somewhere along the way.

#### **Interviewer:**

Have you implemented this kind of artifact integrity verification for a real pipeline?

#### **Himanshu:**

Yes we generated a checksum for every container image at build time and verified it again immediately before deployment to confirm nothing had changed in between.

That verification step never caught an actual tampering incident in our case but it gave us real confidence the guarantee was being enforced rather than just assumed.

It became a standard part of our deployment pipeline for anything security sensitive enough to justify that extra verification step.
