# What is VPC Peering in GCP and what are its limitations

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-vpc-peering-in-gcp-and-what-are-its-limitations

#### **Interviewer:**

What is VPC Peering in GCP and what are its limitations?

#### **Himanshu:**

VPC Peering directly connects two VPC networks allowing private traffic to flow between them as if on the same network.

Its main limitation is that it does not support transitive routing so peered VPCs cannot route traffic through each other.

#### **Interviewer:**

Why does the lack of transitive routing become a real problem as an organization's number of VPCs grows over time?

#### **Himanshu:**

- Every VPC needing to communicate with every other VPC requires its own separate peering connection
- The number of required connections grows quickly as more VPCs are added to the overall architecture
- That growing complexity becomes hard to manage and reason about at any meaningful scale

#### **Interviewer:**

What alternative would you recommend once VPC Peering's lack of transitivity becomes a real operational burden?

#### **Himanshu:**

A Shared VPC or a Network Connectivity Center hub approach centralizes connectivity without needing a separate connection for every pair.

That centralized model scales far more cleanly than the growing mesh of individual peering connections would.

#### **Interviewer:**

Would VPC Peering still make sense for a small number of VPCs despite this transitivity limitation?

#### **Himanshu:**

Yes for just two or three VPCs peering remains simple and perfectly adequate without needing a more centralized approach.

The tradeoff only becomes worth addressing once the number of interconnected VPCs grows meaningfully beyond that small scale.

#### **Interviewer:**

Have you hit VPC Peering's transitive routing limitation in a real architecture and had to redesign around it?

#### **Himanshu:**

Yes an organization had grown to a dozen VPCs each needing its own peering connections creating an unmanageable mesh over time.

Migrating to a centralized connectivity hub consolidated all that routing and dramatically simplified the overall network design.

That migration is a clear example of a design working fine early on but needing to evolve as network scale increased.
