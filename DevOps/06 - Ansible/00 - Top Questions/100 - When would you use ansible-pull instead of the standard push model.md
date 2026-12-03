# When would you use ansible-pull instead of the standard push model

*Ansible › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-when-would-you-use-ansible-pull-instead-of-the-standard-push-model

#### **Interviewer:**

When would you choose ansible-pull over the standard push model?

#### **Himanshu:**

For large or ephemeral fleets where each host benefits from configuring itself immediately on boot without waiting for a central control node to reach it.

It also helps when hosts might not always be reachable from a central control node. Something behind restrictive networking for example.

#### **Interviewer:**

What are some concrete real world scenarios where that networking limitation would make push mode impractical?

#### **Himanshu:**

- Hosts behind a firewall that blocks inbound connections from a central control node
- Hosts on a unreliable or intermittent network connection
- A fleet distributed across environments where a single control node cannot practically reach everything

#### **Interviewer:**

Does choosing pull mode mean giving up all centralized visibility into what configuration is running where?

#### **Himanshu:**

Not entirely though it requires more deliberate effort. Each host reports its own pull results somewhere central rather than a control node naturally already knowing the outcome of every push.

Building that visibility back in requires additional tooling like centralized logging from each host's own pull runs.

#### **Interviewer:**

Would you recommend pull mode as a default or reserve it specifically for these narrower specific scenarios?

#### **Himanshu:**

Reserve it specifically. Push mode's centralized control and visibility fit most teams' actual needs far better as a default.

Pull mode earns its added complexity specifically in scenarios like ephemeral fleets or restrictive networking where push mode would struggle.

#### **Interviewer:**

Have you chosen pull mode specifically because of a real networking limitation that made push mode impractical?

#### **Himanshu:**

Yes a fleet of edge devices sat behind restrictive networking that made inbound SSH connections from our central control node unreliable.

Switching those specific devices to pull mode meant they could reliably configure themselves on their own schedule without depending on an inbound connection that our networking setup could not reliably guarantee.

It was the right tool for that specific narrow scenario even though the rest of our infrastructure stayed comfortably on the standard push model.
