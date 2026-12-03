# What is the difference between a plugin based dynamic inventory and a custom script

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-the-difference-between-a-plugin-based-dynamic-inventory-and-a-custom-script

#### **Interviewer:**

What is the actual difference between a plugin based dynamic inventory and a custom script based one?

#### **Himanshu:**

A plugin based inventory uses Ansible's own built in inventory plugin system configured through simple YAML.

A custom script is an executable you write yourself that outputs inventory data in the specific JSON format Ansible expects.

#### **Interviewer:**

Why would Ansible favor the plugin approach as the modern recommended pattern over custom scripts?

#### **Himanshu:**

- Plugins are configured declaratively through YAML rather than requiring custom code
- They are maintained and tested by the broader Ansible community or the provider itself
- Custom scripts require you to correctly implement Ansible's specific expected output format yourself

#### **Interviewer:**

Is there ever still a reason to write a custom script rather than using an existing plugin?

#### **Himanshu:**

Yes when your actual data source has no existing plugin built for it at all. A proprietary internal system for example.

In that specific case a custom script or a custom plugin you write yourself becomes necessary since no off the shelf option exists to cover it.

#### **Interviewer:**

What would be involved in writing a correct custom inventory script from scratch?

#### **Himanshu:**

Implementing the specific JSON output format Ansible expects. Including a list command returning all groups and hosts and a host command returning variables for one specific host.

Getting that exact expected format right is the trickiest part. A subtle formatting mistake can cause confusing inventory resolution errors that are not always obvious to diagnose.

#### **Interviewer:**

Have you written a custom inventory script because no existing plugin covered your specific need?

#### **Himanshu:**

Yes we had a proprietary internal service tracking our fleet that had no existing Ansible plugin built for it at all.

Writing a custom script that queried that internal service and returned properly formatted inventory JSON let our playbooks target that fleet the exact same way they would target any plugin based dynamic inventory.

Getting the exact JSON format correct took some careful trial and error but once working it integrated seamlessly with the rest of our normal Ansible workflow.
