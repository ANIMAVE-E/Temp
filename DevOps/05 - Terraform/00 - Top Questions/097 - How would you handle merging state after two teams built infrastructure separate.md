# How would you handle merging state after two teams built infrastructure separately

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-handle-merging-state-after-two-teams-built-infrastructure-separately

#### **Interviewer:**

How would you handle merging state after two teams built overlapping infrastructure completely separately?

#### **Himanshu:**

Carefully identifying exactly which resources are duplicated versus which are unique to each team's own configuration.

For duplicates deciding which team's version becomes the source of truth. Then importing or removing the other side's tracking accordingly.

#### **Interviewer:**

What would be the risk of just importing everything from both configurations into one shared state without careful review first?

#### **Himanshu:**

- The same real resource could end up tracked twice by two different resource addresses
- This creates ambiguity about which configuration is the source of truth
- A future apply from either side could then conflict with the other unpredictably

#### **Interviewer:**

How would you go about identifying which resources overlap between two separately built configurations?

#### **Himanshu:**

Comparing actual resource IDs and real world identifiers between both teams' state files rather than just comparing resource names or addresses.

Two differently named resource blocks could still point at the exact same real infrastructure. Only checking the real underlying identifiers reliably reveals a duplicate.

#### **Interviewer:**

What would the actual reconciliation process look like once you have identified the overlaps?

#### **Himanshu:**

Removing the duplicate tracking from one side through state rm while confirming the other side's configuration accurately represents that resource.

Running plan afterward on both sides to confirm neither shows any unexpected change is the verification step that the reconciliation was done correctly.

#### **Interviewer:**

Have you navigated a real merge like this between two teams that had built overlapping infrastructure independently?

#### **Himanshu:**

Yes after a reorg two teams had separately created nearly identical VPC configurations without realizing the overlap until a networking conflict surfaced.

We carefully compared real resource IDs identified the duplicates and consolidated tracking under one team's configuration while removing the redundant tracking from the other.

It was careful methodical work but avoided what could have become a much messier ongoing conflict between two configurations both trying to manage overlapping real infrastructure.
