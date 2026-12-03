# What is the difference between OPA and a hardcoded validation script

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-difference-between-opa-and-a-hardcoded-validation-script

#### **Interviewer:**

What is the difference between OPA and a hardcoded validation script?

#### **Himanshu:**

A hardcoded script bakes rules directly into custom code specific to one system.

OPA separates the policy logic from the enforcement mechanism using a shared declarative language across systems.

#### **Interviewer:**

Why would that separation between policy and enforcement mechanism matter so much for maintainability?

#### **Himanshu:**

- Updating a policy in OPA does not require touching or redeploying application code
- A hardcoded script mixes policy logic with implementation making updates riskier
- Separated policy logic is also easier for a non engineer to review and understand

#### **Interviewer:**

Would a hardcoded validation script ever be the better choice over using OPA?

#### **Himanshu:**

For a truly simple one off check the overhead of adopting OPA might not be worth it.

OPA earns its value once policies grow numerous or need to apply consistently across multiple systems.

#### **Interviewer:**

What would migrating from hardcoded validation scripts to OPA involve in practice?

#### **Himanshu:**

Extracting the existing logic into OPA's policy language and replacing scattered custom checks with centralized enforcement.

That migration often reveals inconsistencies between scripts that had quietly drifted apart over time.

#### **Interviewer:**

Have you migrated real hardcoded validation logic to OPA and did it reveal any hidden inconsistency?

#### **Himanshu:**

Yes migrating several hardcoded scripts to OPA revealed two of them enforced slightly different versions of what was meant to be the same rule.

Consolidating them into one shared OPA policy fixed that inconsistency nobody had noticed while the logic was scattered.

It reinforced why centralizing policy logic matters beyond just convenience.
