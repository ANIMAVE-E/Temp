# What is the difference between kubectl apply and kubectl create

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-the-difference-between-kubectl-apply-and-kubectl-create

#### **Interviewer:**

What is the actual difference between kubectl apply and kubectl create?

#### **Himanshu:**

Kubectl create makes a new object and fails if one with that name already exists.

Kubectl apply creates the object if it does not exist and updates it if it does. Computing the difference automatically.

#### **Interviewer:**

How does kubectl apply compute what needs to change when you reapply a manifest?

#### **Himanshu:**

It compares the manifest you are applying against the last applied configuration it stored and the object's current live state.

From that three way comparison it works out exactly which fields changed and sends only that specific patch.

#### **Interviewer:**

Why would that three way comparison matter compared to a simpler direct overwrite?

#### **Himanshu:**

- It preserves fields that were set by other actors like a controller adding annotations
- A naive full overwrite could accidentally wipe out fields your manifest never mentioned
- This is what makes apply safe for the declarative workflow of repeatedly reapplying the same manifest

#### **Interviewer:**

Why would a team ever choose kubectl create over apply given apply sounds strictly more capable?

#### **Himanshu:**

For a one off imperative action like quickly creating a test object where the safety net of tracking previous state is not needed.

For anything managed as ongoing infrastructure though apply is almost always the better default since it supports repeatable declarative workflows.

#### **Interviewer:**

Have you run into an issue caused by mixing kubectl create and apply on the same object?

#### **Himanshu:**

Yes an object originally created with kubectl create had no last applied configuration annotation stored on it at all.

The first kubectl apply against that object afterward behaved unexpectedly since it had no previous state to properly diff against.

After that we standardized on always using apply from the very first time an object was created so that three way diff behavior worked correctly from day one.
