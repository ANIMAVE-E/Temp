# What is diff mode and how does it complement check mode

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-diff-mode-and-how-does-it-complement-check-mode

#### **Interviewer:**

What is diff mode in Ansible and how does it complement check mode?

#### **Himanshu:**

A mode that shows the actual before and after content of files a task would change. Not just whether something would change.

Combined with check mode it lets you see exactly what would be different in a file's content without ever applying that change for real.

#### **Interviewer:**

Why would seeing the actual content difference matter beyond just knowing a change would happen?

#### **Himanshu:**

- A simple changed indicator does not tell you exactly what content would differ
- Diff mode shows the precise lines that would be added removed or modified
- This is much more useful for confidently reviewing a proposed configuration change

#### **Interviewer:**

Does diff mode work together with check mode or can it also be used during a real apply run?

#### **Himanshu:**

It can be used with either. Combined with check mode for a pure preview or during a real apply to see exactly what changed as it happened.

Using both together during a real apply gives you a confirmed record of precisely what changed. Not just that something did.

#### **Interviewer:**

Would you recommend running diff mode by default for every playbook run or only selectively?

#### **Himanshu:**

For critical configuration changes running with diff enabled is a good habit. For routine runs with well understood behavior it can add unnecessary verbosity.

Reserving it specifically for changes you want to review carefully strikes a reasonable balance between visibility and unnecessary noise.

#### **Interviewer:**

Have you used diff mode to catch a unexpected content change before it was applied?

#### **Himanshu:**

Yes running a playbook with check mode and diff mode together showed a template rendering with an unexpected value in one specific line we had not anticipated.

Seeing that exact line level difference made the actual problem immediately obvious in a way a simple changed indicator alone never would have.

We traced it back to an incorrect variable reference in the template and fixed it before ever applying that change for real.
