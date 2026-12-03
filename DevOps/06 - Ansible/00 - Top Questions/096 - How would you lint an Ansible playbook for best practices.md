# How would you lint an Ansible playbook for best practices

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-would-you-lint-an-ansible-playbook-for-best-practices

#### **Interviewer:**

How would you lint an Ansible playbook for best practices?

#### **Himanshu:**

Running ansible-lint against it which checks for common mistakes and deviations from established community best practices.

It catches a wide range of issues from style inconsistencies to real potential bugs before they ever reach an actual run.

#### **Interviewer:**

What are some concrete categories of issues ansible-lint catches?

#### **Himanshu:**

- Deprecated syntax that should be updated to a current recommended equivalent
- Missing task names that would make debugging output harder to follow
- Use of the shell or command modules where a purpose built module would be more appropriate
- Risky patterns like hardcoded credentials directly in a playbook

#### **Interviewer:**

Would you recommend treating every single ansible-lint warning as something that must be fixed before merging?

#### **Himanshu:**

Not universally. Some warnings represent stylistic preference rather than an actual correctness issue. Context matters for deciding which warnings deserve action.

Configuring ansible-lint to match your team's own actual standards rather than blindly accepting every default rule keeps its output useful rather than noisy.

#### **Interviewer:**

How would you integrate ansible-lint into a real team's development workflow?

#### **Himanshu:**

Running it as an automated CI check on every pull request so issues get caught before merge rather than discovered later.

Many teams also run it locally through a pre commit hook giving even faster feedback before a change ever reaches the shared CI pipeline at all.

#### **Interviewer:**

Have you integrated ansible-lint into a real CI pipeline and what did it catch early that would have otherwise been missed?

#### **Himanshu:**

Yes we added it as a required CI check and it immediately flagged several instances of unnecessary shell module usage where a proper purpose built module would have been the more reliable choice.

It also caught a couple of tasks missing descriptive names which had previously made debugging failed runs harder than it needed to be.

Having that automated check running consistently on every pull request meant these kinds of issues got caught and fixed early rather than accumulating unnoticed across a growing codebase.
