# What is Microsoft Entra ID and what was it previously called

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-microsoft-entra-id-and-what-was-it-previously-called

#### **Interviewer:**

What is Microsoft Entra ID and what was it previously called?

#### **Himanshu:**

Microsoft Entra ID is Azure's cloud based identity and access management service formerly known as Azure Active Directory.

It handles authentication and authorization for users and applications across Azure and many connected external services.

#### **Interviewer:**

Why does understanding this rename matter for anyone reading older documentation or existing infrastructure code?

#### **Himanshu:**

- Older documentation and existing Terraform or ARM templates still reference the previous Azure AD naming
- Confusing the old and new names can lead to searching for the wrong resource type or documentation
- Recognizing both names as the same underlying service avoids that confusion during real work

#### **Interviewer:**

What was the reasoning behind Microsoft renaming Azure Active Directory to Entra ID?

#### **Himanshu:**

The rename reflected a broader identity platform strategy separating the Entra brand from the traditional on premises Active Directory product.

That distinction helps clarify that Entra ID is a distinct cloud native identity service rather than simply Active Directory hosted in the cloud.

#### **Interviewer:**

Would you say Entra ID and traditional on premises Active Directory serve the same purpose despite the similar naming?

#### **Himanshu:**

They overlap in purpose but are architecturally different with Entra ID being cloud native rather than a hosted version of on premises AD.

Organizations often run both together in a hybrid setup rather than choosing one exclusively over the other.

#### **Interviewer:**

Have you worked with infrastructure code or documentation that still referenced the older Azure AD name after the rename?

#### **Himanshu:**

Yes several existing Terraform modules still referenced Azure AD resource types months after the official rename to Entra ID.

Understanding both names as referring to the same service prevented confusion when those older references appeared in day to day work.

It reinforced why staying aware of naming history matters when working across a mix of older and newer Azure resources.
