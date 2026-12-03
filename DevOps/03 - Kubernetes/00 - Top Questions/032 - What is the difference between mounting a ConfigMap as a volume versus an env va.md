# What is the difference between mounting a ConfigMap as a volume versus an env variable

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-mounting-a-configmap-as-a-volume-versus-an-env-variable

#### **Interviewer:**

What is the difference between mounting a ConfigMap as a volume versus injecting it as an environment variable?

#### **Himanshu:**

As an environment variable each key becomes a fixed value read once when the container starts.

As a mounted volume each key becomes a file and updates to the ConfigMap can show up inside the running container.

#### **Interviewer:**

Why would a live update to a mounted ConfigMap file matter versus one baked in as an env variable?

#### **Himanshu:**

Because an application that watches its config files for changes can pick up new configuration without needing a restart at all.

An environment variable is fixed for the lifetime of that container process. The only way to change it is restarting the container entirely.

#### **Interviewer:**

Is there a real delay before a mounted ConfigMap file reflects an update inside the container?

#### **Himanshu:**

- Kubelet syncs ConfigMap volume changes on a periodic interval rather than instantly
- The delay is usually under a minute but is not guaranteed to be immediate
- Env variables never update at all until the Pod is recreated

#### **Interviewer:**

When would you still prefer environment variables over a mounted volume despite that limitation?

#### **Himanshu:**

When the application already reads configuration from environment variables and changing that would mean touching application code.

Simple values like a feature flag or a log level are also often easier to reason about as a plain environment variable than as a file to be parsed.

#### **Interviewer:**

Have you run into a real problem caused by choosing the wrong one of these two approaches?

#### **Himanshu:**

Yes we originally injected a rate limit setting as an environment variable expecting to tune it frequently without redeploying.

Every single tweak still required a full Pod restart which slowed down our iteration during a traffic incident.

Switching that specific value to a mounted ConfigMap volume let the application pick up new limits within about thirty seconds without any restart at all.
