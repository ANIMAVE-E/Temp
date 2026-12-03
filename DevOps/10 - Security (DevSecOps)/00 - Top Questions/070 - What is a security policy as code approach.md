# What is a security policy as code approach

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-a-security-policy-as-code-approach

#### **Interviewer:**

What is a security policy as code approach?

#### **Himanshu:**

It defines security rules as machine readable code that gets automatically enforced rather than living only as a written document.

That code can run as an automated check in a pipeline rather than depending on a human remembering to apply the rule.

#### **Interviewer:**

Why would encoding policy as executable rules matter more than keeping it as a written document alone?

#### **Himanshu:**

- A written policy depends entirely on people remembering and correctly applying it every time
- Encoded policy runs automatically and consistently regardless of who is involved
- That consistency closes the gap between what a policy says and what happens in real practice

#### **Interviewer:**

Would you still keep a written version of a policy once it exists as enforced code?

#### **Himanshu:**

Yes the written version explains the intent and reasoning that the code alone does not communicate well.

Together they cover both human understanding and automated consistent enforcement.

#### **Interviewer:**

What would you do if the code enforcing a policy and the written policy document ever disagreed with each other?

#### **Himanshu:**

Treating that disagreement as a bug needing an immediate fix since the two are meant to represent the same real intent.

Letting them drift apart quietly undermines trust in both the documentation and the automated enforcement.

#### **Interviewer:**

Have you implemented policy as code for a real security rule and did it catch a real violation?

#### **Himanshu:**

Yes a policy as code check blocked a deployment attempting to create a resource violating our encryption requirement.

That automated block caught it immediately rather than relying on someone manually noticing the violation later.

It reinforced why automated enforcement matters far more than a written policy nobody actively checks against.
