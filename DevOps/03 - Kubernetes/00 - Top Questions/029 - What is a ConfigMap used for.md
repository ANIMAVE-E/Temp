# What is a ConfigMap used for

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-configmap-used-for

#### **Interviewer:**

What is a ConfigMap used for?

#### **Himanshu:**

It stores non sensitive configuration data as key value pairs that Pods can consume.

Environment variables. Command line arguments. Configuration files. All can be sourced from a ConfigMap rather than being hardcoded directly into a container image.

#### **Interviewer:**

Why does keeping configuration separate from the image itself matter?

#### **Himanshu:**

It lets you use the exact same image across different environments with only the configuration changing between them.

Without that separation you would need an entirely separate image build for every single environment just to change a config value.

That directly undermines the whole build once deploy everywhere principle containers are meant to support in the first place.

#### **Interviewer:**

How would you get data from a ConfigMap into a running Pod?

#### **Himanshu:**

- As individual environment variables injected directly into the container
- As a mounted volume where each key becomes a separate file inside the container
- As command line arguments referencing specific ConfigMap values

#### **Interviewer:**

What happens if you update a ConfigMap while Pods using it are already running?

#### **Himanshu:**

It depends on how the ConfigMap was consumed.

A ConfigMap mounted as a volume typically updates automatically inside the running Pod after some delay. No restart is needed for that specific case.

A ConfigMap consumed as an environment variable does not update automatically at all. The Pod needs to be restarted for that new value to take effect.

#### **Interviewer:**

Have you run into confusion caused by that specific difference between volume mounted and environment variable ConfigMap usage?

#### **Himanshu:**

Yes someone updated a ConfigMap expecting the change to apply immediately and it did not since that Pod consumed it as environment variables.

They spent real time confused about why their change appeared to have no effect at all before realizing the Pod needed a restart to pick up that new value.

Since then documenting which consumption method each of our services uses has saved that same confusion from recurring for other people on the team.
