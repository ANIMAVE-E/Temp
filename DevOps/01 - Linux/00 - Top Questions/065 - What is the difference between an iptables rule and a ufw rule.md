# What is the difference between an iptables rule and a ufw rule

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-what-is-the-difference-between-an-iptables-rule-and-a-ufw-rule

#### **Interviewer:**

Iptables versus ufw and what is the actual relationship there?

#### **Himanshu:**

Ufw is a friendlier frontend.

Underneath and it is still generating and managing iptables rules and it just gives you much simpler commands to work with.

#### **Interviewer:**

Can you give an example of that simplicity in practice?

#### **Himanshu:**

Ufw allow 22 instead of writing out the full raw iptables syntax by hand.

Much easier to remember and far less error prone for the common cases most people need.

#### **Interviewer:**

Does ufw cover everything iptables is capable of?

#### **Himanshu:**

No. Not really.

Ufw is built specifically for common and simple cases.

For complex rule sets and with specific chains and advanced matching logic and you would still go straight to iptables or nftables on newer systems and directly.

#### **Interviewer:**

Would you ever mix ufw and raw iptables rules on the same server?

#### **Himanshu:**

I would generally avoid that.

Since ufw is managing iptables underneath and manually adding raw iptables rules alongside it can create confusing conflicts and where ufw's own state no longer matches what is configured on the system.

If I need something ufw cannot express cleanly and I would rather commit fully to raw iptables or nftables for that server and instead of mixing both approaches together.
