# What is GCP's resource hierarchy from Organization down to Resource

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-gcps-resource-hierarchy-from-organization-down-to-resource

#### **Interviewer:**

What is GCP's resource hierarchy from Organization down to Resource?

#### **Himanshu:**

The Organization sits at the top containing folders which contain projects which in turn contain the actual resources.

Each level lets you apply policy and access control at the right scope rather than managing every resource individually.

#### **Interviewer:**

Why does having this multi level hierarchy matter compared to managing every resource with flat individual controls?

#### **Himanshu:**

- A policy applied at the Organization level automatically cascades down to every folder project and resource beneath it
- That inheritance means broad organizational rules do not need to be manually replicated across every individual resource
- The hierarchy also mirrors how large organizations naturally structure their teams and business units

#### **Interviewer:**

How would you decide what belongs in a folder versus what should live directly as a project under the Organization?

#### **Himanshu:**

Folders typically group projects by team or business unit while individual projects hold the actual deployable resources.

That grouping lets policy apply consistently across every project within a folder without configuring each project separately.

#### **Interviewer:**

Would you say every organization needs the full depth of this hierarchy or is it sometimes overkill?

#### **Himanshu:**

A very small organization might reasonably use fewer levels while a large enterprise benefits from the full hierarchy's structure.

Applying the full depth prematurely for a small team adds unnecessary complexity without a clear corresponding benefit.

#### **Interviewer:**

Have you designed a resource hierarchy for a growing organization and seen it scale well as more teams joined?

#### **Himanshu:**

Yes an organization growing from a handful to dozens of teams adopted a hierarchy separating by folder and project early.

That structure scaled cleanly as new teams joined since onboarding simply meant provisioning a new project following the same established pattern.

It avoided the painful restructuring some other organizations face after growing past an initial flat project organization.
