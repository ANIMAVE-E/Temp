# What is the difference between ALB NLB and the classic load balancer

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-alb-nlb-and-the-classic-load-balancer

#### **Interviewer:**

What is the difference between ALB NLB and the classic load balancer?

#### **Himanshu:**

ALB operates at the application layer with content based routing while NLB operates at the network layer for raw high performance traffic.

The classic load balancer is the older generation service largely superseded by these two more capable modern options.

#### **Interviewer:**

Why would AWS split load balancing into two distinct modern services rather than keeping one general purpose option?

#### **Himanshu:**

- Different workloads have fundamentally different needs around routing intelligence versus raw throughput
- ALB's content aware routing adds overhead that some latency sensitive workloads cannot afford
- NLB's simpler network layer approach delivers extremely high performance for workloads that do not need application awareness

#### **Interviewer:**

What kind of workload would specifically benefit from NLB's raw performance over ALB's smarter routing?

#### **Himanshu:**

A high throughput low latency service like a real time gaming backend often benefits more from NLB's simplicity.

ALB's extra routing intelligence adds value for typical web applications but is unnecessary overhead for that kind of workload.

#### **Interviewer:**

Would you ever use both ALB and NLB together within the same overall architecture?

#### **Himanshu:**

Yes some architectures layer NLB in front of ALB to combine static IP support with ALB's content based routing capability.

That combination captures benefits neither option alone would fully provide.

#### **Interviewer:**

Have you had to choose between ALB and NLB for a real workload and explain that tradeoff to a team?

#### **Himanshu:**

Yes a team defaulted to ALB for everything until a latency sensitive service revealed NLB was the better technical fit.

Explaining the layer difference and the performance tradeoff helped the team make a more informed choice for future services.

That conversation is now something I have repeated with several teams making the same default assumption.
