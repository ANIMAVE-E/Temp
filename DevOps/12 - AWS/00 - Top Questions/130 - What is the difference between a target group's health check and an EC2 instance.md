# What is the difference between a target group's health check and an EC2 instance status check

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-difference-between-a-target-groups-health-check-and-an-ec2-instance-status-check

#### **Interviewer:**

What is the difference between a target group's health check and an EC2 instance status check?

#### **Himanshu:**

A target group health check verifies the application is truly responding correctly to real requests routed by the load balancer.

An EC2 instance status check verifies the underlying instance and system are running without checking application level correctness at all.

#### **Interviewer:**

Why do you need both of these different levels of health checking rather than relying on just one?

#### **Himanshu:**

- An instance can pass its status check while the application running on it is still completely broken
- A target group health check catches that application level failure the instance status check would miss entirely
- Together they cover both infrastructure health and actual application correctness

#### **Interviewer:**

Could you give an example scenario where an instance passes its status check but fails the target group health check?

#### **Himanshu:**

The operating system and network are healthy but the application process has crashed or is stuck in a bad state.

The instance itself looks perfectly fine at the infrastructure level while the actual service is not functioning correctly at all.

#### **Interviewer:**

How would you design a target group health check to catch this kind of application level failure effectively?

#### **Himanshu:**

Point it at an endpoint that exercises real application logic rather than one that simply returns a static success response.

A shallow health check endpoint that always returns success would completely miss the exact kind of failure it is meant to catch.

#### **Interviewer:**

Have you diagnosed a situation where a healthy looking instance status check masked a real application level problem?

#### **Himanshu:**

Yes an instance passed every status check while its application had silently deadlocked and stopped responding to real requests.

The target group's deeper health check caught that failure and removed the instance from rotation before users were significantly affected.

It reinforced why relying only on infrastructure level status checks would have left that failure completely undetected.
