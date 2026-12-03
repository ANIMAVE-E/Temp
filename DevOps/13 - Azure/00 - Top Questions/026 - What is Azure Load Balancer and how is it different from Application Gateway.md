# What is Azure Load Balancer and how is it different from Application Gateway

*Azure › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/azure/azure-what-is-azure-load-balancer-and-how-is-it-different-from-application-gateway

#### **Interviewer:**

What is Azure Load Balancer and how is it different from Application Gateway?

#### **Himanshu:**

Azure Load Balancer operates at the network layer distributing raw TCP or UDP traffic without inspecting application content.

Application Gateway operates at the application layer with content aware routing capabilities like path based routing and SSL termination.

#### **Interviewer:**

Why would Azure split load balancing into two distinct services rather than keeping one general purpose option?

#### **Himanshu:**

- Different workloads have fundamentally different needs around routing intelligence versus raw throughput
- Application Gateway's content aware routing adds overhead that some latency sensitive workloads cannot afford
- Load Balancer's simpler network layer approach delivers extremely high performance for workloads not needing application awareness

#### **Interviewer:**

What kind of workload would specifically benefit from Load Balancer's raw performance over Application Gateway's smarter routing?

#### **Himanshu:**

A high throughput low latency service like a real time backend often benefits more from Load Balancer's simplicity and speed.

Application Gateway's extra routing intelligence adds value for typical web applications but is unnecessary overhead for that kind of workload.

#### **Interviewer:**

Would you ever use both Load Balancer and Application Gateway together within the same overall architecture?

#### **Himanshu:**

Yes some architectures layer Load Balancer in front of internal services while Application Gateway handles external web facing traffic.

That combination captures benefits neither option alone would fully provide for the different traffic patterns involved.

#### **Interviewer:**

Have you had to choose between Load Balancer and Application Gateway for a real workload and explain that tradeoff to a team?

#### **Himanshu:**

Yes a team defaulted to Application Gateway for everything until a latency sensitive internal service revealed Load Balancer was the better technical fit.

Explaining the layer difference and the performance tradeoff helped the team make a more informed choice for future similar services.

That conversation is now something I have repeated with several teams making the same default assumption about which service to reach for.
