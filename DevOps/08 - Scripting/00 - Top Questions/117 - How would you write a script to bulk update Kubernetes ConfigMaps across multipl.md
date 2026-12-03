# How would you write a script to bulk update Kubernetes ConfigMaps across multiple namespaces

*Scripting › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-how-would-you-write-a-script-to-bulk-update-kubernetes-configmaps-across-multiple-namespaces

#### **Interviewer:**

How would you write a script to bulk update Kubernetes ConfigMaps across multiple namespaces?

#### **Himanshu:**

Listing every target namespace then updating each matching ConfigMap through the Kubernetes API with the actual new values.

Running it in dry run mode first to preview exactly which ConfigMaps would change before applying anything.

#### **Interviewer:**

Why would you want that dry run preview specifically for a bulk update spanning multiple namespaces?

#### **Himanshu:**

- A bulk change across many namespaces has a much larger actual blast radius than a single update
- A mistake in the update logic could affect every matching namespace simultaneously
- The preview catches an obvious mistake before it reaches every real namespace

#### **Interviewer:**

What would you do if updating a ConfigMap requires the consuming Pods to restart to pick up the new values?

#### **Himanshu:**

Triggering a rolling restart of the affected Deployments after the ConfigMap update completes successfully.

Without that restart step the ConfigMap change would exist but not take effect for already running Pods.

#### **Interviewer:**

Would you update every namespace simultaneously or roll the update out gradually across namespaces?

#### **Himanshu:**

Rolling it out gradually limits actual blast radius if the update logic has a mistake affecting only a subset of namespaces.

A small batch first followed by the rest once confidence is established is safer than updating everything all at once.

#### **Interviewer:**

Have you built and run this kind of bulk ConfigMap update script across real namespaces?

#### **Himanshu:**

Yes I built a script updating a shared configuration value across dozens of namespaces during a platform wide change.

The dry run preview caught a namespace filter bug before any real ConfigMap was touched incorrectly.

Rolling the update out gradually with restarts triggered afterward completed the change safely without any actual disruption.
