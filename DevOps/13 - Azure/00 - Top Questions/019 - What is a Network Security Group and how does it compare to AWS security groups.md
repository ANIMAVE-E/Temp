# What is a Network Security Group and how does it compare to AWS security groups

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-a-network-security-group-and-how-does-it-compare-to-aws-security-groups

#### **Interviewer:**

What is a Network Security Group and how does it compare to AWS security groups?

#### **Himanshu:**

A Network Security Group filters inbound and outbound traffic to Azure resources based on rules similar in concept to AWS security groups.

Unlike AWS security groups an NSG can attach to either a subnet or an individual network interface rather than only the resource itself.

#### **Interviewer:**

Why does this ability to attach at either the subnet or interface level matter for how NSGs are typically designed in practice?

#### **Himanshu:**

- A subnet level NSG applies consistent rules to every resource within that subnet without configuring each one individually
- An interface level NSG lets a specific resource have additional rules beyond what the subnet already applies
- That flexibility lets teams choose the right granularity for each specific security requirement

#### **Interviewer:**

What would happen if both a subnet level and an interface level NSG applied to the same piece of traffic simultaneously?

#### **Himanshu:**

Both sets of rules get evaluated and traffic must be allowed by both layers to reach its destination successfully.

That layered evaluation is similar in spirit to how multiple policy layers combine in other cloud platforms' access control models.

#### **Interviewer:**

Would you recommend always using both subnet and interface level NSGs together or is one usually sufficient?

#### **Himanshu:**

Subnet level alone is often sufficient for most resources while interface level adds value for resources needing distinct rules.

Applying both everywhere without real need adds unnecessary management complexity for the marginal additional control it provides.

#### **Interviewer:**

Have you designed NSG rules at both the subnet and interface level to solve a real access control requirement?

#### **Himanshu:**

Yes a subnet held mostly uniform resources except one that needed additional restrictive rules beyond what the subnet level NSG already provided.

Adding an interface level NSG specifically for that one resource layered the extra restriction without affecting anything else in the subnet.

It was a clean way to handle an exception without redesigning the broader subnet level security rules for every other resource.
