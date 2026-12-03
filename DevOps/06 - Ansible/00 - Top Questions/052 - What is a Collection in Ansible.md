# What is a Collection in Ansible

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-a-collection-in-ansible

#### **Interviewer:**

What is a Collection in Ansible?

#### **Himanshu:**

A packaging format that bundles roles modules plugins and documentation together as one distributable unit.

It extends beyond what a single role could package on its own. Bundling multiple related pieces of content together.

#### **Interviewer:**

Why did Ansible introduce Collections as a packaging format beyond just roles?

#### **Himanshu:**

- Roles alone could not bundle custom modules or plugins together with related tasks
- Many vendors wanted to ship their own modules alongside roles that use them
- Collections gave a single unified way to package all of that related content together

#### **Interviewer:**

What does a typical Collection contain beyond just roles?

#### **Himanshu:**

Custom modules and plugins specific to that Collection's purpose along with any roles and documentation bundled alongside them.

A cloud provider's own official Collection for example often bundles their custom modules together with roles built specifically around using those modules correctly.

#### **Interviewer:**

Does adopting a Collection change how you reference its content within a playbook compared to a plain role?

#### **Himanshu:**

Yes you typically reference Collection content using its fully qualified name including the Collection's own namespace.

That naming convention avoids naming collisions between different Collections that might otherwise define modules or roles sharing the exact same simple name.

#### **Interviewer:**

Have you adopted a real Collection for a cloud provider's own modules rather than relying purely on the old core Ansible modules?

#### **Himanshu:**

Yes we adopted the official AWS Collection which bundled updated modules and roles specifically maintained by the team most familiar with that provider's actual API.

It gave us access to newer functionality and fixes far faster than waiting for updates to land in Ansible's own older bundled core modules.

That shift toward Collection based content is how most modern Ansible provider integrations are maintained and distributed today.
