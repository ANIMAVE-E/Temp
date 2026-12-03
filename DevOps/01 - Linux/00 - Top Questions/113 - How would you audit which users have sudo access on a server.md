# How would you audit which users have sudo access on a server

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-would-you-audit-which-users-have-sudo-access-on-a-server

#### **Interviewer:**

How would you audit which users have sudo access on a server?

#### **Himanshu:**

Start with etc sudoers and everything under etc sudoers.d since rules can be split across included files not just the main file.

Getent group sudo or wheel depending on the distro also shows which users are in the group that typically grants broad sudo access.

#### **Interviewer:**

Why check both the sudoers files and the group membership separately?

#### **Himanshu:**

Because sudo access can be granted two different ways and checking only one gives an incomplete picture.

A user might be granted access directly by name in a sudoers rule or indirectly by being a member of a group that itself has a sudoers rule.

Missing either path means missing part of who has elevated access on that box.

#### **Interviewer:**

What would you specifically look for as red flags during an audit like this?

#### **Himanshu:**

- Any rule granting NOPASSWD since it removes the password confirmation step for that user
- Broad ALL equals ALL ALL rules where a narrower command specific rule would be safer
- Stale entries for users who have left the team but were never removed
- Sudoers.d files with unexpectedly loose permissions since sudoers files should be tightly restricted

Any of these on its own may be justified but they are exactly the kind of thing that quietly accumulates over time if nobody audits it regularly.

#### **Interviewer:**

How would you track sudo usage after granting it not just who has access?

#### **Himanshu:**

Var log auth.log or the secure log depending on distro records every sudo invocation including the command that was run.

For anything more serious than casual auditing auditd rules specifically watching sudoers file changes and sudo execution give a much more reliable tamper resistant trail.

#### **Interviewer:**

Have you found a problem doing an audit like this in the past?

#### **Himanshu:**

Yes a former contractor's account still had full sudo access months after their engagement had ended.

Nobody had specifically removed them from the sudo group when their access should have been revoked. It had simply been missed during offboarding.

That finding was part of why we started running this kind of sudo audit on a fixed schedule instead of only ad hoc.
