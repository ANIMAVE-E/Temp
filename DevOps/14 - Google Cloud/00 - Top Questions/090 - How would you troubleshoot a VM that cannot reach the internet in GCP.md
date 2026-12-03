# How would you troubleshoot a VM that cannot reach the internet in GCP

*Google Cloud › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-how-would-you-troubleshoot-a-vm-that-cannot-reach-the-internet-in-gcp

#### **Interviewer:**

How would you troubleshoot a VM that cannot reach the internet in GCP?

#### **Himanshu:**

Check whether the VM has an external IP or relies on Cloud NAT then verify the firewall rules and route table allow outbound traffic.

Working through that sequence methodically usually isolates whether the problem is addressing routing or firewall configuration specifically.

#### **Interviewer:**

Why would checking for an external IP or Cloud NAT be the natural first step in this specific troubleshooting sequence?

#### **Himanshu:**

- A VM without an external IP and without Cloud NAT configured has no path to reach the internet at all
- Confirming that basic connectivity path exists first avoids wasting time debugging firewall rules that were never the real issue
- Working from that foundational layer upward keeps the troubleshooting sequence efficient and systematic

#### **Interviewer:**

What would you check next if the VM did have proper outbound connectivity configured but traffic was still blocked?

#### **Himanshu:**

Review the firewall rules for an explicit deny blocking outbound traffic on the required port or protocol.

A default deny rule or an overly restrictive custom rule is a common cause once basic connectivity has already been confirmed.

#### **Interviewer:**

Would you assume a firewall rule was the cause before confirming the VM's outbound connectivity path was correctly configured?

#### **Himanshu:**

No jumping straight to firewall rules without confirming the connectivity path first risks missing a more fundamental configuration issue.

Working through the layers in order from connectivity path to firewall keeps the diagnosis grounded rather than guessing.

#### **Interviewer:**

Have you diagnosed a real VM connectivity issue that traced back to a missing Cloud NAT configuration rather than a firewall problem?

#### **Himanshu:**

Yes a VM without an external IP had no Cloud NAT configured leaving it with no path to reach the internet at all.

Everyone initially suspected the firewall rules until checking the basic connectivity path revealed the real missing piece.

That case reinforced starting the troubleshooting sequence from the most foundational layer rather than jumping to firewall rules first.
