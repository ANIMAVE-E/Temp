# Why does Kubernetes use Pods instead of running containers directly

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-why-does-kubernetes-use-pods-instead-of-running-containers-directly

#### **Interviewer:**

Why does Kubernetes wrap containers inside a Pod instead of just scheduling containers directly?

#### **Himanshu:**

Because some containers need to be scheduled and scaled together as one single unit rather than independently.

A Pod gives a shared network namespace and shared storage to every container inside it so they can cooperate closely.

#### **Interviewer:**

What does that shared network namespace inside a Pod give you in practice?

#### **Himanshu:**

Every container in the same Pod shares one IP address and one port space.

They can reach each other over localhost exactly like processes on the same machine would.

That is what makes tight sidecar patterns like a log shipper sitting next to an application container practical.

#### **Interviewer:**

If a Pod usually only runs one container anyway why not just make the container itself the basic scheduling unit?

#### **Himanshu:**

Because even a single container Pod still benefits from that consistent wrapper.

It gives Kubernetes one uniform abstraction to schedule scale and restart regardless of whether one container or several are inside.

Multi container patterns like init containers and sidecars would be far harder to express cleanly without that shared wrapper already existing.

#### **Interviewer:**

Have you designed a Pod with more than one container and what problem did that solve?

#### **Himanshu:**

Yes we ran a log forwarding sidecar alongside our main application container inside the same Pod.

The sidecar read log files written to a shared volume by the app container and shipped them out to our logging backend.

Keeping them in one Pod meant they were always scheduled together and always shared that same volume without any extra networking setup needed.
