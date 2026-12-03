# What is Sigstore and what problem does it solve for supply chain security

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-sigstore-and-what-problem-does-it-solve-for-supply-chain-security

#### **Interviewer:**

What is Sigstore and what problem does it solve for supply chain security?

#### **Himanshu:**

Sigstore provides free easy code signing without requiring teams to manage their own long lived signing keys.

It solves the problem of key management being hard enough that many teams simply skip signing altogether.

#### **Interviewer:**

Why would managing signing keys yourself discourage teams from adopting code signing at all?

#### **Himanshu:**

- Storing and rotating long lived private keys safely is real ongoing operational work
- A leaked signing key undermines the entire point of signing in the first place
- That overhead pushes many teams to skip signing rather than deal with key management

#### **Interviewer:**

How does Sigstore avoid needing teams to manage their own long lived private keys?

#### **Himanshu:**

It issues short lived certificates tied to an identity like an OIDC login rather than a permanent stored key.

Each signing event gets its own ephemeral credential that expires almost immediately after use.

#### **Interviewer:**

Would you trust Sigstore for every kind of artifact or only lower stakes ones?

#### **Himanshu:**

Its model is solid enough for critical artifacts too since the identity based approach avoids the key leakage risk entirely.

Adoption has grown specifically because it removes the traditional tradeoff between convenience and security.

#### **Interviewer:**

Have you adopted Sigstore for a real project and did it meaningfully lower the barrier to signing?

#### **Himanshu:**

Yes we had avoided signing for years specifically because managing keys felt like unnecessary operational burden.

Adopting Sigstore let us start signing every artifact without ever having to manage a private key ourselves.

That barrier being removed is the direct reason signing finally became standard practice across our pipelines.
