# How would you fetch a value from an external system like Vault inside a playbook

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-would-you-fetch-a-value-from-an-external-system-like-vault-inside-a-playbook

#### **Interviewer:**

How would you fetch a value from an external system like Vault inside a playbook?

#### **Himanshu:**

Using the hashi_vault lookup plugin referencing the specific secret path you need to retrieve.

Ansible authenticates against Vault and returns the requested value directly for use wherever that lookup expression appears in your task.

#### **Interviewer:**

What credentials does Ansible need to successfully authenticate against Vault for this kind of lookup?

#### **Himanshu:**

- A Vault token or another supported authentication method configured ahead of time
- Proper network access from the control node to reach the Vault server
- Sufficient permissions scoped to read the specific secret path being requested

#### **Interviewer:**

Does this lookup happen once at the start of a playbook run or every single time the value is referenced?

#### **Himanshu:**

It queries Vault fresh each time that specific lookup expression is evaluated during the run. Not cached automatically across multiple references.

If the exact same secret is referenced many times across a playbook you might want to fetch it once into a variable rather than repeating the lookup call unnecessarily.

#### **Interviewer:**

Why would repeating that lookup call unnecessarily matter beyond just minor inefficiency?

#### **Himanshu:**

Because every lookup call is a network round trip to Vault. Repeating it many times across a large playbook adds real unnecessary overhead and load on Vault itself.

Fetching it once into a variable early in the play and referencing that variable everywhere else is the more efficient and cleaner pattern.

#### **Interviewer:**

Have you used this Vault lookup pattern for a real production playbook and did you run into the repeated call issue?

#### **Himanshu:**

Yes early on we referenced the same Vault lookup expression directly in several separate tasks which caused several redundant network calls to Vault during every single run.

Refactoring it to fetch that value once into a variable at the start of the play and referencing that variable everywhere else meaningfully reduced both our run time and the unnecessary load on our Vault server.

It became a standard practice for us to fetch any repeatedly used lookup value once early rather than scattering the same lookup call across multiple separate tasks.
