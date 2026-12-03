# What is the difference between Secrets Manager's automatic rotation and manually rotating a secret

*AWS › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-secrets-managers-automatic-rotation-and-manually-rotating-a-secret

#### **Interviewer:**

What is the difference between Secrets Manager's automatic rotation and manually rotating a secret?

#### **Himanshu:**

Automatic rotation uses a Lambda function to periodically update the secret and its underlying credential without any human involvement.

Manual rotation depends entirely on someone remembering to update the credential which introduces real risk of it being forgotten.

#### **Interviewer:**

Why does removing the human dependency from rotation matter so much for real world security posture?

#### **Himanshu:**

- Humans forget recurring maintenance tasks especially ones without an immediate visible consequence
- A stale unrotated credential sitting unnoticed for years is a common real world security finding
- Automating the process removes that dependency on someone remembering entirely

#### **Interviewer:**

What would need to be built or configured to support automatic rotation for a custom application credential?

#### **Himanshu:**

A rotation Lambda function implementing the specific steps to generate test and deploy a new credential for that system.

AWS provides templates for common database types but a custom system typically needs a tailored rotation function.

#### **Interviewer:**

Would you say automatic rotation is worth the setup effort for every credential or only the most critical ones?

#### **Himanshu:**

Prioritize it for truly critical credentials first since the setup effort is real and should be weighed against the risk.

Lower risk credentials might reasonably stay on manual rotation until the team has capacity to automate them too.

#### **Interviewer:**

Have you set up automatic rotation for a credential that had previously gone unrotated for a long time under manual process?

#### **Himanshu:**

Yes a database password had not been rotated in over two years despite a policy requiring quarterly manual rotation.

Setting up automatic rotation closed that gap permanently and removed the reliance on anyone remembering to do it manually.

That fix directly addressed a finding that had been flagged in more than one prior security review.
