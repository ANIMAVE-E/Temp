# What is a Secret and how is it different from a ConfigMap

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-a-secret-and-how-is-it-different-from-a-configmap

#### **Interviewer:**

What is a Secret and how is it different from a ConfigMap?

#### **Himanshu:**

A Secret is meant for sensitive data. Passwords. API keys. Certificates.

A ConfigMap is meant for non sensitive configuration. Functionally they work quite similarly but Secrets get some additional protective handling.

#### **Interviewer:**

What actual additional protective handling does a Secret get compared to a ConfigMap?

#### **Himanshu:**

- Kubectl get and describe do not show the actual raw values by default the way they do for a ConfigMap
- Kubernetes can be configured to encrypt Secrets at rest within etcd though this is not automatic
- Some tooling specifically treats Secrets differently in logs and output to avoid accidentally exposing them

#### **Interviewer:**

Are Secrets encrypted by default or is that something you have to deliberately set up yourself?

#### **Himanshu:**

By default Secrets are only base64 encoded not encrypted at all. Encoding is trivially reversible and offers no real actual security on its own.

Real encryption at rest within etcd requires deliberately enabling and properly configuring that feature yourself. It does not happen automatically out of the box.

#### **Interviewer:**

Given that default gap does that mean people sometimes have a false sense of security specifically around Secrets?

#### **Himanshu:**

Yes this is a common and important misconception. Assuming Secrets are automatically fully protected out of the box is a real risk.

Anyone with sufficient access to the cluster or direct access to etcd can potentially read Secret values if encryption at rest was never properly configured.

#### **Interviewer:**

Have you had to explicitly enable encryption at rest for Secrets in a real cluster?

#### **Himanshu:**

Yes during a security review it came up that our Secrets were sitting in etcd only base64 encoded with no real encryption applied at all.

Enabling encryption at rest and properly rotating the encryption keys afterward closed that specific real gap.

That review also prompted us to move our most sensitive values into a dedicated external secrets manager instead of relying purely on native Kubernetes Secrets alone. Production database credentials were a good example of exactly that kind of value.
