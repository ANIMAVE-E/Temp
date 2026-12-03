# How would you version and publish a reusable Terraform module

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-version-and-publish-a-reusable-terraform-module

#### **Interviewer:**

How would you version and publish a reusable Terraform module?

#### **Himanshu:**

Following semantic versioning through git tags on the module's own repository.

A registry then reads those tags to expose specific versions consumers can pin to explicitly.

#### **Interviewer:**

Why does semantic versioning specifically matter for how consumers adopt updates to a shared module?

#### **Himanshu:**

- A patch version signals a safe backward compatible fix
- A minor version signals new backward compatible functionality
- A major version signals a breaking change consumers need to actively review before adopting

#### **Interviewer:**

What would go wrong if a module maintainer released a breaking change as a minor version bump instead of a major one?

#### **Himanshu:**

Consumers with a version constraint allowing minor updates would automatically pick up that breaking change without any warning.

This erodes trust in the module's versioning. Consumers can no longer safely rely on the semantic versioning convention if it is not followed correctly.

#### **Interviewer:**

What would a responsible process for publishing a breaking change to a widely used internal module look like?

#### **Himanshu:**

Releasing it as a proper major version bump and clearly documenting exactly what changed and why in release notes.

Communicating that breaking change directly to known consumers ahead of time is also worth doing for anything widely depended upon internally.

#### **Interviewer:**

Have you maintained a real internal module and had to navigate a breaking change release?

#### **Himanshu:**

Yes we needed to rename a variable in a widely used networking module to better reflect its actual purpose.

We released it as a major version with the old variable name still supported temporarily alongside a clear deprecation warning before eventually removing it entirely in a later major release.

That gradual deprecation approach gave every consuming team enough time to update at their own pace rather than forcing an immediate breaking migration all at once.
