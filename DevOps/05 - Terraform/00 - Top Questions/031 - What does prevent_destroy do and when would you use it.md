# What does prevent_destroy do and when would you use it

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-does-prevent-destroy-do-and-when-would-you-use-it

#### **Interviewer:**

What does prevent_destroy do and when would you use it?

#### **Himanshu:**

It blocks Terraform from destroying a specific resource. Any plan or apply that would destroy it fails with an error instead.

You would use it on critical resources like a production database where an accidental destroy would be catastrophic.

#### **Interviewer:**

Does prevent_destroy stop every possible way that resource could be destroyed?

#### **Himanshu:**

- It blocks destruction through normal Terraform plan and apply operations
- It does not prevent manual deletion through the cloud console directly
- It also does not prevent a full terraform destroy if that flag itself is somehow removed from the resource first

#### **Interviewer:**

Why would someone need to remove the prevent_destroy flag before a legitimate intentional destroy could happen?

#### **Himanshu:**

Because the whole point of the flag is making an accidental destroy require a deliberate extra step to bypass.

Requiring someone to explicitly edit the configuration to remove that protection before a destroy can proceed adds a real deliberate friction point against careless mistakes.

#### **Interviewer:**

What would happen if you tried to apply a change that would replace a resource protected by prevent_destroy?

#### **Himanshu:**

It would fail the same way a plain destroy would since a replace operation still requires destroying the old resource as part of that process.

This is a useful side effect. It also protects against an accidental forced replacement. Not just an explicit destroy command.

#### **Interviewer:**

Have you relied on prevent_destroy to catch a real accidental destroy attempt before it happened?

#### **Himanshu:**

Yes an unrelated configuration change accidentally triggered a forced replacement on our production database due to an immutable attribute change nobody had noticed.

Because prevent_destroy was set on that resource the apply failed with a clear error instead of silently destroying and recreating a production database.

That single protection prevented what would have been a serious data loss incident from a mistake nobody had even realized they were making.
