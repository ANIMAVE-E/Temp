# How would you troubleshoot a permission denied error when Ansible tries to escalate privileges

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-would-you-troubleshoot-a-permission-denied-error-when-ansible-tries-to-escalate-privileges

#### **Interviewer:**

How would you troubleshoot a permission denied error when Ansible tries to escalate privileges through become?

#### **Himanshu:**

Checking the connection user's actual sudo configuration on the target host to confirm it allows escalation to the requested become_user.

Running with increased verbosity often reveals the exact underlying command and error that failed rather than just a generic permission denied message.

#### **Interviewer:**

What are the actual common root causes behind this specific kind of privilege escalation failure?

#### **Himanshu:**

- The connection user not being in the sudoers file at all
- Sudo requiring a password that Ansible was not configured to supply
- A specific escalation to a non root become_user not being explicitly permitted in that host's sudo configuration

#### **Interviewer:**

How would you confirm whether the issue is about sudo configuration versus something else entirely like a connection problem?

#### **Himanshu:**

Testing sudo directly through a manual SSH session as that exact same connection user confirms whether the underlying sudo configuration itself works outside of Ansible entirely.

If manual sudo also fails the problem is clearly in the host's own sudo configuration rather than anything specific to how Ansible itself is invoking it.

#### **Interviewer:**

What would you check if manual sudo worked fine but Ansible's own become still somehow failed?

#### **Himanshu:**

Whether Ansible is configured to supply a password for sudo if that host's configuration requires one. Or a mismatch in exactly which become_user was specified.

Comparing the exact manual sudo command against what Ansible is attempting often reveals a subtle difference explaining the discrepancy.

#### **Interviewer:**

Have you debugged a real permission denied escalation failure down to its actual specific root cause?

#### **Himanshu:**

Yes an escalation failure traced back to our connection user not being permitted to escalate to a specific non root become_user in that host's sudoers configuration.

Manual sudo testing as that same connection user confirmed the exact same restriction outside of Ansible entirely. Which pointed us directly at the actual host configuration rather than anything about how Ansible itself was invoking it.

Updating that host's sudoers configuration to properly permit that specific escalation resolved it and became a standard part of our onboarding checklist for any new host we intended to manage through Ansible.
