# What is the precedence between role defaults and playbook vars

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-precedence-between-role-defaults-and-playbook-vars

#### **Interviewer:**

What is the actual precedence between role defaults and playbook vars?

#### **Himanshu:**

Playbook vars take precedence over role defaults.

This is exactly what makes a role's defaults easily overridable. A caller's own explicit vars naturally win without needing any special syntax.

#### **Interviewer:**

Why does this specific precedence ordering matter for how roles are meant to be reused across different callers?

#### **Himanshu:**

- A role's defaults represent a sensible fallback. Not a value that should be hard to change
- A caller passing their own explicit value represents a deliberate override
- This ordering lets the same role behave differently for different callers without modifying the role itself

#### **Interviewer:**

What would happen if this precedence were reversed and role defaults somehow won over playbook vars?

#### **Himanshu:**

A role would become far less reusable since callers could no longer reliably override its behavior through normal simple variable definitions.

Every override attempt would need some special mechanism to take effect. Defeating much of the point of having overridable defaults in the first place.

#### **Interviewer:**

Does this precedence relationship hold true regardless of where exactly the playbook vars are defined?

#### **Himanshu:**

Mostly yes though the full precedence chain does have other levels like group_vars and host_vars each with their own specific position relative to role defaults.

Understanding the complete chain rather than just this one specific pairing in isolation gives you the full accurate picture for any given real situation.

#### **Interviewer:**

Have you relied on this specific precedence relationship to build a flexible reusable role?

#### **Himanshu:**

Yes we built a role with sensible defaults for a common configuration pattern and every calling playbook could freely override any specific value simply by setting it as a normal playbook var.

That reliable precedence relationship meant we never needed any special override syntax or workaround. Just normal straightforward variable definitions worked exactly as expected every single time.

It made that role practical to reuse across many different callers with meaningfully different configuration needs without ever needing to modify the role's own internal code.
