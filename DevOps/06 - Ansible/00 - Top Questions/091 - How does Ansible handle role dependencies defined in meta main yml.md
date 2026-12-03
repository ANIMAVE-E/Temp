# How does Ansible handle role dependencies defined in meta main yml

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-does-ansible-handle-role-dependencies-defined-in-meta-main-yml

#### **Interviewer:**

How does Ansible handle role dependencies defined in a role's meta main yml file?

#### **Himanshu:**

It automatically runs each declared dependency role before running the role that declared them.

This happens transparently. A caller invoking the dependent role never needs to explicitly call those underlying dependencies themselves.

#### **Interviewer:**

What would happen if two different roles in the same playbook both declared a dependency on the exact same third role?

#### **Himanshu:**

- By default that shared dependency would run twice
- Once for each role that declared it as a dependency
- You can mark a dependency to run only once if that repeated execution would cause a problem

#### **Interviewer:**

Why would running that shared dependency twice cause a problem for some roles but not others?

#### **Himanshu:**

Because a idempotent dependency running twice causes no real harm. It just reports no change the second time.

A dependency with non idempotent side effects though could cause a real problem if it executes more than once within the same run.

#### **Interviewer:**

How would you mark a dependency to run only once regardless of how many roles declare it?

#### **Himanshu:**

Setting run_once on that dependency declaration ensures it only executes the first time it is encountered. Not every single time a role declares it.

This is important to understand for any dependency with real side effects that should not happen more than once within the same overall playbook run.

#### **Interviewer:**

Have you run into a real problem caused by a shared dependency running more than once unexpectedly?

#### **Himanshu:**

Yes a shared dependency role that generated a unique identifier as one of its side effects ran twice since two separate roles both declared it as a dependency without either being marked run_once.

That double execution caused a confusing inconsistency since two different identifiers ended up generated when only one was ever intended.

Marking that specific dependency as run_once resolved it completely and became a standard practice we applied to every dependency with non idempotent side effects going forward.
