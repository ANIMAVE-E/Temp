# What are Labels and Selectors used for

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-are-labels-and-selectors-used-for

#### **Interviewer:**

What are Labels and Selectors used for in Kubernetes?

#### **Himanshu:**

Labels are key value tags attached to objects like Pods.

Selectors query against those labels to find matching objects. That is how Services and Deployments find the right Pods.

#### **Interviewer:**

Can you walk through a concrete example of how a Service uses a selector to find its Pods?

#### **Himanshu:**

A Service defines a selector like app equals payments-api.

Kubernetes continuously watches for any Pod carrying that exact label and adds its IP to the Service's list of Endpoints automatically.

If a Pod's label ever changes it can silently drop out of that Service without anyone touching the Service object itself.

#### **Interviewer:**

What are some common ways teams organize their labeling scheme beyond just app name?

#### **Himanshu:**

- App for the application or component name
- Environment for staging or production
- Version for tracking a specific release
- Tier for frontend backend or database roles

#### **Interviewer:**

What happens if a label selector accidentally matches more Pods than intended?

#### **Himanshu:**

A Service or Deployment can end up managing or routing to Pods it was never meant to include.

This is a common source of production incidents. Two unrelated Deployments accidentally sharing an overlapping label can cause one to scale down Pods belonging to the other.

#### **Interviewer:**

Have you run into a real incident caused by a label selector matching too broadly?

#### **Himanshu:**

Yes two different teams both used app equals worker as a label for completely different services.

A Deployment rollout from one team briefly terminated Pods belonging to the other team's service because both matched the same selector scope.

After that we standardized on a mandatory owning-team label prefix for every Deployment so selectors could never accidentally overlap across teams again.
