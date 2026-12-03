# What is EC2 and what are the main components of an instance

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-ec2-and-what-are-the-main-components-of-an-instance

#### **Interviewer:**

What is EC2 and what are the main components of an instance?

#### **Himanshu:**

EC2 is AWS's virtual server service letting you rent compute capacity on demand rather than owning physical hardware.

An instance combines a machine image compute resources storage volumes and network configuration into one running unit.

#### **Interviewer:**

Why does understanding each of these separate components matter rather than treating an instance as one single unit?

#### **Himanshu:**

- Each component can be sized or configured independently to match specific workload needs
- Storage and compute scale separately which affects both cost and performance tuning decisions
- Understanding the pieces helps diagnose which specific component is causing a performance problem

#### **Interviewer:**

How would you decide which instance size and family to choose for a new workload?

#### **Himanshu:**

Match the family to the workload's dominant resource need like compute memory or storage throughput.

Starting with a reasonable estimate and adjusting based on real observed usage is more reliable than guessing upfront.

#### **Interviewer:**

Would you always choose the largest instance size available to avoid any performance concerns?

#### **Himanshu:**

No oversizing wastes money and larger is not always better if the workload cannot use the extra capacity.

Right sizing based on real utilization data delivers better cost efficiency than defaulting to the biggest option.

#### **Interviewer:**

Have you had to right size an EC2 fleet that was significantly overprovisioned for its real workload?

#### **Himanshu:**

Yes a fleet running on oversized instances was using well under half its allocated CPU and memory on average.

Downsizing to a smaller instance family cut infrastructure cost significantly with no measurable impact on performance.

That project reinforced how much waste can hide in default instance sizing choices nobody had revisited in years.
