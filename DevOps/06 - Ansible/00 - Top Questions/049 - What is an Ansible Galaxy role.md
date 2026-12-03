# What is an Ansible Galaxy role

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-an-ansible-galaxy-role

#### **Interviewer:**

What is an Ansible Galaxy role?

#### **Himanshu:**

A community published role hosted on Ansible Galaxy that anyone can download and reuse rather than writing similar logic from scratch.

It follows the exact same standard role directory structure as any role you would write yourself. Just published for broader reuse.

#### **Interviewer:**

Why would a team reach for a Galaxy role rather than writing their own equivalent from scratch?

#### **Himanshu:**

- A popular well maintained Galaxy role has typically already been tested against many real world edge cases
- Writing an equivalent from scratch means taking on discovering and handling all those same edge cases yourself
- It saves real development time for common well understood configuration needs

#### **Interviewer:**

Is there a real risk of depending too heavily on a Galaxy role rather than writing your own?

#### **Himanshu:**

Yes. You become somewhat dependent on that role's maintainers continuing to support and update it correctly over time.

A poorly maintained or abandoned Galaxy role can become a real liability if it stops receiving updates for newer software versions or emerging best practices.

#### **Interviewer:**

What would you check before adopting a specific Galaxy role for a important piece of infrastructure?

#### **Himanshu:**

Its actual maintenance activity recent commit history and how many other users rely on it in production.

A role with active recent maintenance and broad real world adoption is a safer bet than one that looks abandoned or has very limited actual usage.

#### **Interviewer:**

Have you evaluated and adopted a real Galaxy role for a production need and how did that evaluation go?

#### **Himanshu:**

Yes we evaluated a well established Galaxy role for configuring a common database engine against writing our own from scratch.

The Galaxy role was actively maintained with a large active user base and covered edge cases we had not even considered ourselves. So we adopted it rather than reinventing something already solved well.

For something more specific to our own unique internal tooling though we still wrote our own role since no Galaxy option matched our particular internal need.
