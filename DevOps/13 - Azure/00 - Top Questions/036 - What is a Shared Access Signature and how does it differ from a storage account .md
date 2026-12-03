# What is a Shared Access Signature and how does it differ from a storage account key

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-a-shared-access-signature-and-how-does-it-differ-from-a-storage-account-key

#### **Interviewer:**

What is a Shared Access Signature and how does it differ from a storage account key?

#### **Himanshu:**

A Shared Access Signature grants temporary scoped access to specific storage resources without exposing the full account key.

A storage account key grants complete unrestricted access to the entire storage account making it far more sensitive to expose.

#### **Interviewer:**

Why is granting a Shared Access Signature preferable to simply sharing the storage account key with a third party?

#### **Himanshu:**

- A leaked SAS token has limited scope and an expiration limiting the damage compared to a full account key
- The account key grants unrestricted access making its exposure a far more severe security incident
- That narrower blast radius makes SAS tokens the appropriate tool for any external or scoped access need

#### **Interviewer:**

What would you scope a Shared Access Signature to when granting access for a specific narrow use case?

#### **Himanshu:**

Limit it to the specific container or blob the exact permissions needed and a short reasonable expiration window.

That narrow scoping follows the same least privilege principle that applies to any other access grant in a well governed system.

#### **Interviewer:**

Would you ever share a storage account key directly with an external party or application?

#### **Himanshu:**

Rarely if ever since a SAS token can almost always provide the narrower scoped access that party truly needs instead.

Sharing the full account key should be treated as a significant exception requiring strong justification given the risk it carries.

#### **Interviewer:**

Have you replaced a shared storage account key with a properly scoped Shared Access Signature to reduce a real security risk?

#### **Himanshu:**

Yes a third party integration had been given the full storage account key when it only ever needed access to one specific container.

Replacing that key with a narrowly scoped SAS token closed a significant unnecessary exposure risk with zero impact on the integration.

That change reflected the same least privilege discipline that matters for any credential shared outside a system's own boundary.
