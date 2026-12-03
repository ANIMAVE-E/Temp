# What is the AWS Load Balancer Controller and what role does it play in EKS

*AWS › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-the-aws-load-balancer-controller-and-what-role-does-it-play-in-eks

#### **Interviewer:**

What is the AWS Load Balancer Controller and what role does it play in EKS?

#### **Himanshu:**

The AWS Load Balancer Controller watches Kubernetes ingress and service resources and automatically provisions matching ALB or NLB resources.

It bridges Kubernetes native configuration with actual AWS load balancing infrastructure without requiring manual AWS console setup.

#### **Interviewer:**

Why does this automated bridging between Kubernetes resources and AWS infrastructure matter for teams running EKS?

#### **Himanshu:**

- Manually provisioning and updating load balancers to match changing Kubernetes services is tedious and error prone
- The controller keeps AWS load balancer configuration automatically synchronized with the desired state defined in Kubernetes
- That automation lets teams manage networking purely through familiar Kubernetes manifests rather than separate AWS tooling

#### **Interviewer:**

What would happen to load balancer configuration if a Kubernetes ingress resource changed without this controller running?

#### **Himanshu:**

Nothing would automatically update on the AWS side since the controller is specifically what translates that Kubernetes change into real infrastructure.

Without it teams would need to manually recreate that translation work themselves for every single configuration change.

#### **Interviewer:**

Would you say this controller is optional for running workloads on EKS or effectively a required component?

#### **Himanshu:**

It is effectively required for any workload needing to expose traffic through an ALB or NLB using native Kubernetes ingress or service objects.

Without it teams would need an entirely separate manual process for managing load balancer infrastructure outside of Kubernetes.

#### **Interviewer:**

Have you deployed the AWS Load Balancer Controller and seen it simplify managing ingress for an EKS cluster?

#### **Himanshu:**

Yes before adopting the controller a team manually created and updated ALBs to match their changing Kubernetes services which was error prone.

After deploying the controller ingress changes in Kubernetes manifests automatically kept the underlying ALB configuration in sync without any manual step.

That automation eliminated a recurring source of configuration drift between Kubernetes and the actual AWS infrastructure.
