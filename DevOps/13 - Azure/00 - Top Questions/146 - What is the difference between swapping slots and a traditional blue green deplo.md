# What is the difference between swapping slots and a traditional blue green deployment

*Azure › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-the-difference-between-swapping-slots-and-a-traditional-blue-green-deployment

#### **Interviewer:**

What is the difference between swapping slots and a traditional blue green deployment?

#### **Himanshu:**

Swapping slots is App Service's built in managed implementation of the same underlying blue green deployment pattern.

A traditional blue green deployment often requires manually managing separate environments and traffic routing yourself outside of a managed platform feature.

#### **Interviewer:**

Why does having this pattern built directly into the platform matter compared to implementing it manually?

#### **Himanshu:**

- Manual blue green implementations require building and maintaining your own environment and traffic routing logic
- App Service's built in slot swap handles that mechanics automatically without custom infrastructure work
- That built in support significantly reduces the engineering effort needed to adopt this deployment pattern

#### **Interviewer:**

What would a manual blue green implementation need to build that App Service's slot swap already provides out of the box?

#### **Himanshu:**

Separate environment provisioning traffic routing logic and warm up handling that App Service's slot mechanism handles automatically.

Building all of that manually represents real engineering effort the built in feature completely removes.

#### **Interviewer:**

Would you ever still build a manual blue green deployment for an App Service application rather than using slots?

#### **Himanshu:**

Rarely if ever since slots already provide this exact pattern with far less engineering effort than a custom implementation.

A manual approach would only make sense for a very specific need slots truly could not accommodate.

#### **Interviewer:**

Have you compared the effort of a manual blue green deployment against using App Service's built in slot swap feature?

#### **Himanshu:**

Yes a team considered building custom blue green infrastructure before realizing App Service's slots already provided that exact capability.

Using the built in feature saved significant engineering time compared to what building and maintaining a custom solution would have required.

That realization reinforced why checking for a platform native solution first can save considerable unnecessary engineering effort.
