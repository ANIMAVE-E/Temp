# How would you override a role's default variable from a playbook

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-would-you-override-a-roles-default-variable-from-a-playbook

#### **Interviewer:**

How would you override a role's default variable from a playbook?

#### **Himanshu:**

Passing that variable directly in the playbook's vars section when calling the role or setting it through group_vars or host_vars.

Since role defaults sit at the lowest precedence any of these other definitions will take priority and override it automatically.

#### **Interviewer:**

Why does that low default precedence matter for how roles are meant to be designed and used?

#### **Himanshu:**

- It means a role's defaults are meant to be easily overridable fallbacks
- Callers should not need special syntax to override them
- This is exactly what makes a role flexible and reusable across many different callers with different needs

#### **Interviewer:**

What would happen if you tried overriding a variable defined in a role's vars directory rather than its defaults directory?

#### **Himanshu:**

That override would fail to take effect since vars sits at a much higher precedence than most normal caller level overrides.

This is exactly the defaults versus vars distinction discussed earlier. A common source of confusion when someone tries overriding something that was placed in the wrong directory.

#### **Interviewer:**

Would you recommend documenting a role's overridable defaults clearly for anyone consuming it?

#### **Himanshu:**

Yes important. A README listing every default variable and its actual purpose makes a role dramatically easier for someone else to correctly consume and customize.

Without that documentation a caller would need to read through the role's own internal task files just to discover what is even overridable in the first place.

#### **Interviewer:**

Have you documented a real role's defaults and seen that documentation help other engineers use it correctly?

#### **Himanshu:**

Yes we maintained a clear README for our most widely used internal role listing every override able default variable along with its actual purpose and expected type.

New team members consistently referenced that documentation rather than needing to dig through the role's internal task files to figure out what they could customize.

It reduced the number of questions our team fielded about how to correctly use that specific role once that documentation was properly in place.
