# What is VPC peering and what are its limitations

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-vpc-peering-and-what-are-its-limitations

#### **Interviewer:**

What is VPC peering and what are its limitations?

#### **Himanshu:**

VPC peering directly connects two VPCs allowing private traffic to flow between them as if on the same network.

Its main limitation is that it does not support transitive routing so peered VPCs cannot route through each other.

#### **Interviewer:**

Why does the lack of transitive routing become a real problem as an organization's number of VPCs grows?

#### **Himanshu:**

- Every VPC that needs to communicate with every other VPC requires its own separate peering connection
- The number of required connections grows quickly as more VPCs are added to the architecture
- That growing complexity becomes hard to manage and reason about at any meaningful scale

#### **Interviewer:**

What alternative would you recommend once VPC peering's lack of transitivity becomes a real operational burden?

#### **Himanshu:**

A Transit Gateway centralizes routing between many VPCs without needing a separate connection for every single pair.

That centralized model scales far more cleanly than the growing mesh of individual peering connections.

#### **Interviewer:**

Would VPC peering still make sense for a small number of VPCs despite this limitation?

#### **Himanshu:**

Yes for just two or three VPCs peering remains simple and perfectly adequate without needing the added complexity of a Transit Gateway.

The tradeoff only becomes worth addressing once the number of interconnected VPCs grows meaningfully.

#### **Interviewer:**

Have you hit VPC peering's transitive routing limitation in a real architecture and had to redesign around it?

#### **Himanshu:**

Yes an organization had grown to a dozen VPCs each needing its own peering connections creating an unmanageable mesh.

Migrating to a Transit Gateway consolidated all that routing into one central hub and dramatically simplified the network.

That migration is a clear example of a design that worked fine early on but needed to evolve as scale increased.
