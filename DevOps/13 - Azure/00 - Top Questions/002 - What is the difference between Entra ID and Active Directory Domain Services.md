# What is the difference between Entra ID and Active Directory Domain Services

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-entra-id-and-active-directory-domain-services

#### **Interviewer:**

What is the difference between Entra ID and Active Directory Domain Services?

#### **Himanshu:**

Entra ID is a cloud native identity service built around modern protocols like OAuth and SAML rather than traditional directory protocols.

Active Directory Domain Services provides traditional domain join group policy and LDAP capabilities that many legacy applications still depend on.

#### **Interviewer:**

Why would an organization need both of these services rather than choosing one exclusively?

#### **Himanshu:**

- Legacy applications often depend on traditional protocols like LDAP or Kerberos that Entra ID does not natively provide
- Modern cloud native applications benefit from Entra ID's simpler token based authentication model instead
- Many organizations run both together to support their mix of legacy and modern application needs

#### **Interviewer:**

How would Azure AD Domain Services specifically bridge the gap between these two identity approaches?

#### **Himanshu:**

It provides a managed domain service compatible with traditional protocols while still syncing identity from Entra ID as the source.

That bridge lets legacy applications requiring traditional domain join capability work within an otherwise cloud native identity strategy.

#### **Interviewer:**

Would you recommend a brand new cloud native application integrate with Entra ID directly or through Domain Services?

#### **Himanshu:**

Directly with Entra ID since a new application has no legacy protocol constraint requiring the added complexity of Domain Services.

Domain Services specifically exists to bridge legacy needs rather than being the preferred path for new application development.

#### **Interviewer:**

Have you designed an identity strategy combining Entra ID and Domain Services to support both legacy and modern applications?

#### **Himanshu:**

Yes an organization had legacy applications requiring traditional domain join alongside newer applications built for modern token based authentication.

Running both services together let each application type integrate with whichever identity approach truly matched its own architecture.

That combined strategy avoided forcing either the legacy or modern applications into an identity model that did not naturally fit them.
