# What does the kube-apiserver do

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-does-the-kube-apiserver-do

#### **Interviewer:**

What does the kube-apiserver do?

#### **Himanshu:**

It is the front door for the entire cluster. Every request whether from kubectl a controller or another component goes through it.

It validates requests enforces authentication and authorization and persists the resulting state to etcd.

#### **Interviewer:**

What happens step by step when you run something like kubectl apply against a manifest?

#### **Himanshu:**

Kubectl sends the request to the API server which first authenticates who is making it and then checks whether that identity is authorized for that action.

If both checks pass the API server validates the object's schema and writes the new desired state into etcd.

#### **Interviewer:**

Does the kube-apiserver itself do anything to make that desired state become real?

#### **Himanshu:**

- No the API server only accepts validates and stores the desired state
- Controllers and the scheduler are what watch for changes and take action
- This separation is why the API server can stay simple and stateless relative to everything reacting to it

#### **Interviewer:**

Why is the API server usually described as the only component that talks directly to etcd?

#### **Himanshu:**

Because centralizing that access through one component keeps etcd's data consistent and properly guarded behind a single well defined interface.

Every other component including the scheduler and controllers only ever talks to the API server. Never touching etcd directly themselves.

#### **Interviewer:**

Have you had to debug an issue that traced back to the API server itself rather than a downstream controller?

#### **Himanshu:**

Yes during a period of heavy cluster activity the API server started rate limiting some of our automation's requests.

Requests were being rejected with throttling errors that initially looked like a bug in our own tooling until we traced it back to API server request limits being hit.

Spreading that automation's requests out over time instead of firing them all at once resolved it without needing any change to the cluster itself.
