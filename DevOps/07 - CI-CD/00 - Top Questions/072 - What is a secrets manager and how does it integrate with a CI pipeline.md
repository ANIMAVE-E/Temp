# What is a secrets manager and how does it integrate with a CI pipeline

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-what-is-a-secrets-manager-and-how-does-it-integrate-with-a-ci-pipeline

#### **Interviewer:**

What is a secrets manager and how does it integrate with a CI pipeline?

#### **Himanshu:**

A dedicated system for securely storing and controlling access to sensitive credentials. A pipeline queries it at run time rather than hardcoding secrets anywhere in its own configuration.

This keeps secrets out of your pipeline definition and version control entirely while still letting the pipeline use them when needed.

#### **Interviewer:**

What specific credentials would a CI pipeline retrieve from a secrets manager during a typical run?

#### **Himanshu:**

- Cloud provider credentials needed to deploy infrastructure or applications
- Database credentials needed for a real integration test
- API keys for any external service the pipeline needs to interact with

#### **Interviewer:**

Why does querying a secrets manager at run time matter more than it might initially seem compared to storing secrets directly in the CI system's own configuration?

#### **Himanshu:**

Because a secrets manager typically provides centralized access control auditing and rotation capability that a CI system's own basic secret storage often lacks.

Centralizing secrets in one dedicated system also means rotating a compromised credential only needs to happen in one single place rather than across many separate pipeline configurations.

#### **Interviewer:**

Does using a secrets manager mean the CI pipeline itself needs no credentials at all?

#### **Himanshu:**

No it still needs some credential to authenticate against the secrets manager itself in the first place.

The goal is minimizing that credential's scope to only what is needed to read specific secrets. Not granting it broad direct access to every actual production system itself.

#### **Interviewer:**

Have you integrated a real secrets manager into a CI pipeline and what real benefit did it deliver over your previous approach?

#### **Himanshu:**

Yes we moved from storing secrets directly in our CI system's own configuration to querying them dynamically from a dedicated secrets manager at pipeline run time.

That change gave us centralized rotation capability. Updating a compromised credential in one place immediately took effect across every pipeline that used it rather than needing manual updates scattered across many configurations.

It also gave our security team audit visibility into exactly which pipeline accessed which specific secret and when.
