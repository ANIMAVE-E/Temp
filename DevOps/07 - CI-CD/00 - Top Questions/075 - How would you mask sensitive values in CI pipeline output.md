# How would you mask sensitive values in CI pipeline output

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-mask-sensitive-values-in-ci-pipeline-output

#### **Interviewer:**

How would you mask sensitive values in CI pipeline output?

#### **Himanshu:**

Registering the actual secret value with your CI system as a secret. Most CI tools then automatically replace any occurrence of that value in log output with a placeholder.

This masking happens automatically once a value is properly registered as a secret rather than a plain variable.

#### **Interviewer:**

Does this automatic masking catch a secret regardless of how it appears in the output?

#### **Himanshu:**

- It reliably catches the exact literal value appearing directly in output
- It can miss a transformed or encoded version of that same value
- This is exactly why avoiding unnecessary transformation of secrets before printing anything matters

#### **Interviewer:**

Why would a transformed version of a secret slip past this automatic masking?

#### **Himanshu:**

Because the masking works by matching the exact registered value. A base64 encoded or otherwise transformed version simply looks like a different string entirely to that matching logic.

Understanding this limitation is important for not over trusting automatic masking as a complete solution against every possible way a secret could leak.

#### **Interviewer:**

What would you do beyond relying on automatic masking to further reduce this risk?

#### **Himanshu:**

Being deliberate about never intentionally printing secret related output. Even something you assume is safely transformed.

Treating automatic masking as a real safety net for accidental exposure. Not a license to freely print anything secret related assuming it will always be caught.

#### **Interviewer:**

Have you relied on this automatic masking and confirmed it worked during a real pipeline run?

#### **Himanshu:**

Yes we registered our database credentials as proper secrets and confirmed through a test run that any accidental reference to them in log output was masked with a placeholder.

That verification gave us real confidence the masking was working correctly rather than just assuming it did without ever testing it.

It became a standard practice to verify masking behavior for any newly registered secret before trusting it in production pipeline runs.
