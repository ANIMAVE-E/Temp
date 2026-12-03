# What is the difference between Ansible Galaxy and Ansible Automation Hub

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-ansible-galaxy-and-ansible-automation-hub

#### **Interviewer:**

What is the actual difference between Ansible Galaxy and Ansible Automation Hub?

#### **Himanshu:**

Ansible Galaxy is the open community driven registry for roles and collections. Free and open to anyone.

Ansible Automation Hub is a curated registry with content officially certified and supported by Red Hat. Part of the paid Red Hat Ansible Automation Platform offering.

#### **Interviewer:**

Why would an organization pay for Automation Hub access rather than just using the free Galaxy registry?

#### **Himanshu:**

- Certified content comes with vendor support and quality guarantees
- Enterprises with compliance requirements often need that certified provenance
- Automation Hub content is vetted more rigorously than the open community content on Galaxy

#### **Interviewer:**

Does that mean Galaxy content is lower quality compared to Automation Hub content?

#### **Himanshu:**

Not necessarily lower quality. Just without the same formal certification and vendor backed support guarantee that Automation Hub content specifically carries.

Plenty of excellent well maintained roles and collections exist on Galaxy without ever needing that formal certification process at all.

#### **Interviewer:**

Would a small team without strict compliance requirements benefit from Automation Hub over just using Galaxy?

#### **Himanshu:**

Probably not enough to justify the added cost. Galaxy's free open content is sufficient for most teams without formal compliance obligations.

Automation Hub's real value proposition targets larger enterprises with specific vendor support and certification requirements rather than every team universally.

#### **Interviewer:**

Have you worked somewhere that specifically needed Automation Hub's certified content rather than relying on free Galaxy content?

#### **Himanshu:**

Yes a larger enterprise client had a compliance requirement that any third party automation content be formally vetted and vendor supported.

That specific requirement pointed toward Automation Hub's certified content rather than the open Galaxy registry despite the added licensing cost involved.

For most of our own smaller internal projects without that same compliance obligation though the free Galaxy registry served us perfectly well.
