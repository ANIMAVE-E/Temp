# What is the Horizontal Pod Autoscaler

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-horizontal-pod-autoscaler

#### **Interviewer:**

What is the Horizontal Pod Autoscaler?

#### **Himanshu:**

A controller that automatically adjusts a Deployment or StatefulSet's replica count based on observed metrics.

Most commonly CPU or memory usage but it can also use custom application level metrics.

#### **Interviewer:**

How does the HPA decide when to scale a workload up or down?

#### **Himanshu:**

It continuously compares current metric usage against a target value you configure such as fifty percent average CPU utilization.

If usage rises meaningfully above that target it scales replicas up. If usage drops well below it it scales replicas back down.

#### **Interviewer:**

What metrics can the HPA scale against besides basic CPU and memory?

#### **Himanshu:**

- Custom metrics exposed by the application itself such as queue depth
- External metrics from a system outside the cluster entirely
- Multiple metrics at once where the HPA scales based on whichever one demands the most replicas

#### **Interviewer:**

Does the HPA scale instantly the moment a metric crosses its target or is there some kind of dampening involved?

#### **Himanshu:**

There is dampening built in specifically to avoid rapid flapping between scaling up and down.

It uses a stabilization window that looks at recent scaling recommendations and avoids reacting to short lived spikes that would settle back down on their own.

#### **Interviewer:**

Have you configured HPA for a real workload and what target did you use?

#### **Himanshu:**

Yes for an API service with bursty traffic that spiked several times a day around specific business hours.

We set the HPA to target seventy percent average CPU utilization with a reasonable minimum and maximum replica range.

It handled those traffic spikes automatically without anyone needing to manually scale anything which had previously been a recurring manual task for our on call rotation.
