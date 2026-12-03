# How would you write a script to validate that a Kubernetes manifest matches a defined schema before applying it

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-validate-that-a-kubernetes-manifest-matches-a-defined-schema-before-applying-it

#### **Interviewer:**

How would you write a script to validate that a Kubernetes manifest matches a defined schema before applying it?

#### **Himanshu:**

Parsing the manifest and running it through a schema validator checking against the actual Kubernetes API's expected structure.

Rejecting any manifest failing that validation with a clear error before it ever reaches the cluster.

#### **Interviewer:**

Why would you validate against a schema rather than just letting kubectl apply fail if the manifest is wrong?

#### **Himanshu:**

- A early validation catches a mistake before it touches the real cluster
- Kubectl apply's own error messages are not always as clear as a dedicated schema validator's output
- Catching it upfront in a pipeline step keeps a bad manifest from ever reaching production

#### **Interviewer:**

Would you validate custom resource definitions the same way as standard built in Kubernetes resources?

#### **Himanshu:**

Yes custom resources need their own schema definitions but the actual validation approach works the same way.

Without that custom schema a validator would not know the expected structure for that specific custom resource.

#### **Interviewer:**

Would you run this validation as a local pre commit check or purely as a CI pipeline step?

#### **Himanshu:**

Both add value. A local check catches mistakes immediately while the CI step acts as a final safety net.

Relying on just one alone risks either a slower feedback loop or missing a check someone forgot to run locally.

#### **Interviewer:**

Have you built and used this kind of manifest validation and did it catch a real mistake before deployment?

#### **Himanshu:**

Yes a CI pipeline step validated every manifest against its schema before allowing a deployment to proceed.

It once caught a manifest with an incorrectly typed field that would have caused kubectl apply to fail confusingly.

That early catch saved time compared to debugging a cryptic kubectl error directly against the real cluster.
