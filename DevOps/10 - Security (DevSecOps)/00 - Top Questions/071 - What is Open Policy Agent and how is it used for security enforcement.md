# What is Open Policy Agent and how is it used for security enforcement

*Security (DevSecOps) › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-open-policy-agent-and-how-is-it-used-for-security-enforcement

#### **Interviewer:**

What is Open Policy Agent and how is it used for security enforcement?

#### **Himanshu:**

OPA is a general purpose policy engine letting teams write and enforce rules as code across many different systems.

It gets used by evaluating a request or configuration against defined rules and returning an allow or deny decision.

#### **Interviewer:**

Why would a general purpose policy engine be useful across many different systems rather than building custom checks each time?

#### **Himanshu:**

- The same policy language and engine can enforce rules for Kubernetes CI pipelines and cloud infrastructure alike
- That consistency avoids reinventing similar enforcement logic separately for every different system
- Teams can reuse policy expertise rather than learning a new custom mechanism for each integration

#### **Interviewer:**

What kind of concrete rule would you enforce with OPA in a Kubernetes environment specifically?

#### **Himanshu:**

Blocking a Pod specification from being created if it requests running as the root user.

OPA evaluates that specification against the defined rule and rejects it automatically before it ever gets scheduled.

#### **Interviewer:**

Would you write every security rule in OPA or reserve it for specific kinds of checks?

#### **Himanshu:**

Reserving it for policy style checks that fit a clear allow or deny decision model works best.

Some complex checks may still need custom tooling outside what a general policy engine naturally expresses well.

#### **Interviewer:**

Have you used OPA to enforce a real security rule and did it catch something before deployment?

#### **Himanshu:**

Yes an OPA policy blocked a Kubernetes manifest requesting privileged container access during a routine deployment.

That block happened automatically without anyone needing to manually review every manifest for that specific setting.

It reinforced why policy as code enforcement scales far better than relying on manual review alone.
