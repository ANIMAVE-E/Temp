# What is the difference between a role and a collection

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-a-role-and-a-collection

#### **Interviewer:**

What is the actual difference between a role and a Collection?

#### **Himanshu:**

A role is a self contained reusable unit of tasks variables and handlers.

A Collection is a broader packaging format that can bundle multiple roles together with custom modules plugins and documentation all in one distributable unit.

#### **Interviewer:**

Can a Collection contain more than one role within it?

#### **Himanshu:**

- Yes a Collection can bundle several related roles together
- It can also include modules and plugins that those roles themselves depend on
- This makes a Collection a larger and more comprehensive unit than any single role alone

#### **Interviewer:**

Why would a team choose to publish a Collection rather than just publishing individual standalone roles?

#### **Himanshu:**

Because a Collection lets you bundle everything related together as one coherent package rather than scattering related content across several separate role publications.

It also lets you ship custom modules alongside the roles that use them. Something a plain role publication alone could never express.

#### **Interviewer:**

Would a small simple reusable piece of logic benefit from becoming a full Collection rather than staying a simple role?

#### **Himanshu:**

Not necessarily. For something small and self contained a plain role is simpler to publish and consume without the added Collection level packaging overhead.

Collections earn their added structure once you have multiple related pieces of content that make more sense bundled together than published separately.

#### **Interviewer:**

Have you decided between publishing something as a plain role versus a full Collection for a real internal need?

#### **Himanshu:**

Yes for a single self contained configuration pattern used by just one team a plain role was simpler and sufficient.

For a broader internal automation library bundling several related roles alongside custom modules our platform team had built we packaged it as a proper Collection since that better reflected its broader interconnected scope.

That decision came down to matching the packaging format to the actual scope and interconnectedness of what we were trying to publish and share.
