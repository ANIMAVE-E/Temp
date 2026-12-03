# How would you use Ansible for configuration drift detection

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-how-would-you-use-ansible-for-configuration-drift-detection

#### **Interviewer:**

How would you use Ansible for configuration drift detection?

#### **Himanshu:**

Running playbooks regularly in check mode against your fleet and reviewing whether any task reports a would be change.

Since check mode never applies anything a clean run confirms your real infrastructure still matches what the playbook expects.

#### **Interviewer:**

What would you do with a scheduled check mode run that revealed drift on some hosts?

#### **Himanshu:**

- Investigate why that specific drift happened before deciding how to respond
- Decide whether the drift was intentional and should be reflected back into the playbook itself
- Or decide it was accidental and should be corrected by applying the playbook for real

#### **Interviewer:**

Why would running this drift detection through check mode be preferable to just applying the playbook regularly and letting it silently correct anything it finds?

#### **Himanshu:**

Because silently auto correcting could accidentally revert a intentional manual change nobody had documented yet.

Reviewing detected drift before deciding how to respond avoids that risk of blindly overwriting something that might have been a deliberate legitimate change.

#### **Interviewer:**

Would you recommend alerting the team automatically when this kind of scheduled drift detection finds something?

#### **Himanshu:**

Yes valuable. A scheduled check mode run that silently finds drift with nobody looking at the results provides little real benefit.

Integrating it with alerting so the team gets notified when drift is detected makes this practice meaningfully more useful in practice.

#### **Interviewer:**

Have you set up this kind of scheduled drift detection with alerting for a real fleet?

#### **Himanshu:**

Yes we ran a nightly check mode pass across our fleet with results posted to our team's monitoring dashboard whenever drift was detected.

It caught a manually applied emergency fix that had never been reflected back into our playbook. Something that could have silently been reverted the next time someone ran a real apply without that visibility.

That catch prompted us to properly incorporate that fix into our actual playbook rather than leaving it as an undocumented manual change vulnerable to being accidentally undone later.
