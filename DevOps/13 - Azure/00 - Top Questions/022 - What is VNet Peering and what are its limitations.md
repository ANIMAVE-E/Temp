# What is VNet Peering and what are its limitations

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-vnet-peering-and-what-are-its-limitations

#### **Interviewer:**

What is VNet Peering and what are its limitations?

#### **Himanshu:**

VNet Peering directly connects two virtual networks allowing private traffic to flow between them as if on the same network.

Its main limitation is that it does not support transitive routing so peered VNets cannot route traffic through each other.

#### **Interviewer:**

Why does the lack of transitive routing become a real problem as an organization's number of VNets grows over time?

#### **Himanshu:**

- Every VNet needing to communicate with every other VNet requires its own separate peering connection
- The number of required connections grows quickly as more VNets are added to the overall architecture
- That growing complexity becomes hard to manage and reason about at any meaningful scale

#### **Interviewer:**

What alternative would you recommend once VNet Peering's lack of transitivity becomes a real operational burden?

#### **Himanshu:**

Azure Virtual WAN centralizes routing between many VNets without needing a separate connection for every single pair.

That centralized model scales far more cleanly than the growing mesh of individual peering connections would.

#### **Interviewer:**

Would VNet Peering still make sense for a small number of VNets despite this transitivity limitation?

#### **Himanshu:**

Yes for just two or three VNets peering remains simple and perfectly adequate without needing the added complexity of Virtual WAN.

The tradeoff only becomes worth addressing once the number of interconnected VNets grows meaningfully beyond that small scale.

#### **Interviewer:**

Have you hit VNet Peering's transitive routing limitation in a real architecture and had to redesign around it?

#### **Himanshu:**

Yes an organization had grown to a dozen VNets each needing its own peering connections creating an unmanageable mesh over time.

Migrating to Virtual WAN consolidated all that routing into one central hub and dramatically simplified the overall network design.

That migration is a clear example of a design working fine early on but needing to evolve as network scale increased.
