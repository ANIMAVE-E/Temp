# What is a variable in Ansible and where can it be defined

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-a-variable-in-ansible-and-where-can-it-be-defined

#### **Interviewer:**

What is a variable in Ansible and where can it be defined?

#### **Himanshu:**

A named value that can be referenced throughout playbooks templates and tasks to make configuration dynamic rather than hardcoded.

It can be defined in many places including inventory files playbooks role defaults group_vars host_vars and even passed on the command line.

#### **Interviewer:**

Why does Ansible support so many different places to define the same kind of variable?

#### **Himanshu:**

- Different scopes make sense for different kinds of configuration
- A role's own default is different from an environment specific override
- This flexibility lets you organize variables in whatever way matches your infrastructure's real structure

#### **Interviewer:**

What is the actual practical downside of having this many places a variable could be defined?

#### **Himanshu:**

It can make tracing where a specific variable's actual value came from harder. Especially for someone newer to a large existing codebase.

Understanding Ansible's variable precedence order becomes important for correctly reasoning about which definition wins when multiple sources define the same variable.

#### **Interviewer:**

Would you recommend picking just one or two of these locations consistently rather than using all of them freely?

#### **Himanshu:**

Yes. Establishing a clear consistent convention for where different kinds of variables live makes a codebase far easier to navigate over time.

Something like role defaults for sensible fallbacks and group_vars for environment specific overrides is a common and reasonably clear convention many teams settle on.

#### **Interviewer:**

Have you had to establish this kind of variable convention for a real team and what problem did it solve?

#### **Himanshu:**

Yes an early codebase had variables defined inconsistently across playbooks inventory files and role defaults with no clear pattern.

Establishing a clear convention where role defaults held sensible fallbacks and group_vars held environment specific overrides made it dramatically easier for anyone to quickly find where a given variable's actual value was coming from.

That consistency paid off the most once the codebase grew large enough that tracing variable origins by memory alone was no longer realistic.
