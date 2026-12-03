# How would you troubleshoot a VM that cannot reach the internet in Azure

*Azure › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-how-would-you-troubleshoot-a-vm-that-cannot-reach-the-internet-in-azure

#### **Interviewer:**

How would you troubleshoot a VM that cannot reach the internet in Azure?

#### **Himanshu:**

Work through the chain methodically checking route table NAT Gateway or public IP configuration NSG and effective routes in that order.

Each layer needs to be correctly configured for outbound connectivity to work end to end.

#### **Interviewer:**

Why is following that specific order important rather than jumping straight to checking NSG rules first?

#### **Himanshu:**

- A missing route makes traffic never even attempt to leave the subnet regardless of NSG rules
- Checking routing first quickly rules out the most fundamental possible cause before investigating finer details
- That systematic order avoids wasting time on NSG rules when the actual problem is more basic

#### **Interviewer:**

What would a VM specifically need configured correctly to reach the internet directly with its own public IP?

#### **Himanshu:**

A public IP address a correctly routed subnet and NSG rules permitting the outbound traffic being attempted.

Missing any single one of those specific pieces would break internet connectivity despite the other two being correct.

#### **Interviewer:**

How would the debugging process differ for a VM in a subnet relying on a NAT Gateway for outbound internet access instead?

#### **Himanshu:**

Check for a properly configured NAT Gateway attached to that subnet since VMs without their own public IP route outbound traffic differently.

That distinction is exactly why understanding the difference between direct public IP and NAT Gateway routing matters during troubleshooting.

#### **Interviewer:**

Have you debugged a real Azure VM connectivity problem where the root cause was different from what you initially suspected?

#### **Himanshu:**

Yes a VM in a private subnet could not reach the internet and the initial suspicion was an NSG misconfiguration.

The actual root cause turned out to be a missing NAT Gateway which the NSG rules had nothing to do with at all.

Working through the chain systematically rather than jumping to the first suspicion found the real cause much faster.
