# How would you install a third party role from Galaxy

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-would-you-install-a-third-party-role-from-galaxy

#### **Interviewer:**

How would you install a third party role from Galaxy?

#### **Himanshu:**

Running ansible-galaxy install against that role's name which downloads it into your local roles directory.

A requirements file listing every role your project depends on lets you install them all together with one single command rather than one by one.

#### **Interviewer:**

Why would using a requirements file be preferred over installing each role individually by hand?

#### **Himanshu:**

- It gives you one single reproducible source listing every dependency your project needs
- New team members can install every required role with one command rather than hunting down each one manually
- It lets you pin specific versions for each role rather than always getting whatever is latest

#### **Interviewer:**

Why does pinning a specific role version in that requirements file matter rather than always installing latest?

#### **Himanshu:**

Because a role update could introduce a breaking change you have not tested against yet.

Pinning gives you control over exactly when you adopt a newer version rather than being surprised by an unexpected breaking change on your next fresh install.

#### **Interviewer:**

Does installing a role this way put it under your own project's version control or does it stay external?

#### **Himanshu:**

By default it stays external. Downloaded into a local directory that is typically excluded from your own project's version control.

The requirements file itself is what you commit. Recording exactly which roles and versions your project depends on without vendoring the role's own code into your repository.

#### **Interviewer:**

Have you set up a requirements file for a real project's third party role dependencies?

#### **Himanshu:**

Yes we maintained a requirements file listing every Galaxy role our playbooks depended on along with pinned specific versions for each one.

A new team member could clone our repository and run one single install command to pull down every dependency exactly as we had tested it. Rather than needing to manually discover and install each role individually.

It also meant upgrading a specific role's version was a deliberate reviewable change to that requirements file. Not something that happened silently on some future fresh install.
