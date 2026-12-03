# What is Azure Virtual WAN and when would you use it over VNet peering

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azure-virtual-wan-and-when-would-you-use-it-over-vnet-peering

#### **Interviewer:**

What is Azure Virtual WAN and when would you use it over VNet peering?

#### **Himanshu:**

Azure Virtual WAN acts as a central hub connecting many VNets and on premises networks through one managed routing point.

You would use it once VNet Peering's growing mesh of individual connections becomes unwieldy to manage at meaningful scale.

#### **Interviewer:**

Why does centralizing routing through Virtual WAN scale so much better than the growing mesh VNet Peering requires at larger scale?

#### **Himanshu:**

- Adding a new VNet only requires one connection to the hub rather than a separate connection to every existing VNet
- Centralized routing tables make the overall network far easier to reason about and audit
- That linear growth pattern replaces what would otherwise be exponential connection growth under peering alone

#### **Interviewer:**

What tradeoffs come with adopting Virtual WAN compared to the simplicity of direct VNet peering for a smaller network?

#### **Himanshu:**

Additional cost and a central point that needs careful route management as the network grows more complex over time.

That complexity is a reasonable tradeoff once the scale of interconnected networks justifies the centralized approach.

#### **Interviewer:**

Would you recommend starting with Virtual WAN from day one or migrating to it once peering becomes unwieldy?

#### **Himanshu:**

For an organization expecting meaningful growth starting with Virtual WAN avoids a painful later migration from a mesh of peering connections.

A smaller organization with only a couple of VNets can reasonably start simpler and adopt Virtual WAN once the need becomes clear.

#### **Interviewer:**

Have you designed a network around Virtual WAN from the start and seen it handle growth smoothly over time?

#### **Himanshu:**

Yes an organization anticipating rapid VNet growth adopted Virtual WAN early rather than starting with simple direct peering.

As new VNets were added over the following year each one connected cleanly to the hub without any architectural rework being needed.

That early investment avoided the painful mesh to hub migration other teams in the same organization eventually had to perform later.
