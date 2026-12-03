# How do you gather facts about a remote host

*Ansible › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-do-you-gather-facts-about-a-remote-host

#### **Interviewer:**

How do you gather facts about a remote host in Ansible?

#### **Himanshu:**

By default Ansible automatically gathers facts at the start of every play unless you explicitly disable that behavior.

You can also explicitly run the setup module directly to gather facts on demand outside of a play's automatic collection step.

#### **Interviewer:**

What would be a good reason to disable this automatic fact gathering for a specific play?

#### **Himanshu:**

- A play that does not use any facts at all does not need the overhead of collecting them
- Speeding up runs against very large inventories where fact gathering time adds up meaningfully
- A play running against something that does not support Python and thus cannot support normal fact gathering at all

#### **Interviewer:**

How would you inspect exactly what facts were gathered for a specific host to understand what is available?

#### **Himanshu:**

Running the setup module directly with the debug module against that host to print out its full collected facts.

That direct inspection is the clearest way to see exactly what data is available before trying to reference a specific fact in your actual playbook logic.

#### **Interviewer:**

Does gathering facts once at the start of a play mean those facts stay accurate for the entire rest of that play even if something changes during execution?

#### **Himanshu:**

Not automatically. Facts reflect the state at the moment they were gathered. Something changing mid play would not automatically update that already collected fact.

If a play needs updated facts partway through you would need to explicitly re run the setup module to refresh them rather than assuming they stay current automatically.

#### **Interviewer:**

Have you had to explicitly refresh facts partway through a real play because something changed during execution?

#### **Himanshu:**

Yes a play installed a network interface configuration and a later task needed the updated network fact reflecting that new interface.

Explicitly re running the setup module after the configuration change gave us the updated fact we needed rather than relying on the stale value gathered at the very start of the play.

It was a good reminder that facts are a snapshot in time. Not something that automatically stays synchronized with every change happening during a play's own execution.
