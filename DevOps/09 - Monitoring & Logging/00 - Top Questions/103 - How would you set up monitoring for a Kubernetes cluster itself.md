# How would you set up monitoring for a Kubernetes cluster itself

*Monitoring & Logging › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/monitoring-logging/monitoring-logging-how-would-you-set-up-monitoring-for-a-kubernetes-cluster-itself

#### **Interviewer:**

How would you set up monitoring for a Kubernetes cluster itself?

#### **Himanshu:**

Deploying a metrics stack scraping both the control plane and every node for resource and health data.

Layering cluster wide dashboards on top covering node health pod scheduling and control plane component status.

#### **Interviewer:**

Why does control plane health specifically deserve its own dedicated monitoring separate from application metrics?

#### **Himanshu:**

- A struggling control plane can affect scheduling and API responsiveness across the entire cluster
- That impact touches every workload at once rather than being isolated to a single service
- Catching a control plane issue early prevents a much broader cluster wide problem later

#### **Interviewer:**

What node level signals would you specifically watch beyond basic CPU and memory usage?

#### **Himanshu:**

Disk pressure pod eviction events and node readiness status all matter for overall cluster health.

A node under disk pressure can start evicting pods well before CPU or memory numbers look concerning at all.

#### **Interviewer:**

Would you monitor the cluster the same way regardless of how many workloads it runs?

#### **Himanshu:**

The core approach stays consistent but a larger cluster benefits from more aggregated fleet wide views.

A small cluster can rely more on individual node dashboards without needing that extra aggregation layer.

#### **Interviewer:**

Have you caught a real cluster level problem through this kind of monitoring before it affected many workloads?

#### **Himanshu:**

Yes a node showing disk pressure was caught early and drained before it started evicting running pods.

Without that specific signal we likely would have discovered the problem only once pods started failing across that node.

That early catch avoided disruption to every workload that happened to be scheduled on that specific node.
