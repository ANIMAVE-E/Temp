# How does a Service find the Pods it should route to

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-does-a-service-find-the-pods-it-should-route-to

#### **Interviewer:**

How does a Kubernetes Service find the Pods it should route traffic to?

#### **Himanshu:**

Through label selectors. A Service defines a set of labels and Kubernetes continuously watches for any Pod matching those exact labels.

That matching happens dynamically and automatically. There is no manual registration step needed at all.

#### **Interviewer:**

What happens behind the scenes once Kubernetes identifies a matching set of Pods?

#### **Himanshu:**

Kubernetes creates and continuously maintains an Endpoints object listing the current IP addresses of every matching healthy Pod.

That Endpoints object updates automatically as Pods come and go. It reacts as they pass or fail readiness checks and as the matching set changes over time.

#### **Interviewer:**

Does the Endpoints object include every single Pod matching the selector regardless of that Pod's current health?

#### **Himanshu:**

No only Pods that are currently passing their readiness probe get included.

A Pod matching the label selector but currently failing its readiness check gets automatically excluded from Endpoints. Traffic simply will not be routed to it until it becomes ready again.

#### **Interviewer:**

How would you check whether a Service's Endpoints are populated correctly in a real cluster?

#### **Himanshu:**

- Kubectl get endpoints against the specific Service name shows the current list directly
- An empty list there despite Pods appearing to be running usually points at a selector mismatch or a widespread readiness failure
- Comparing the Service's selector labels directly against the actual labels on the Pods you expect it to match is the fastest way to spot a mismatch

#### **Interviewer:**

Have you used that Endpoints check specifically to diagnose a real routing problem?

#### **Himanshu:**

Yes traffic to a Service was failing entirely and checking Endpoints directly immediately showed an empty list.

That instantly ruled out anything being wrong inside the Pods themselves since traffic was never even reaching them at all.

It redirected the investigation straight to the Service's selector configuration which is exactly where the actual mismatch turned out to be.
