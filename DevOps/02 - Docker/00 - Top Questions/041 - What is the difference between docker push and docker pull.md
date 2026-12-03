# What is the difference between docker push and docker pull

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-docker-push-and-docker-pull

#### **Interviewer:**

What is the difference between docker push and docker pull?

#### **Himanshu:**

Docker push uploads an image from your local machine to a registry.

Docker pull downloads an image from a registry to your local machine.

#### **Interviewer:**

What gets transferred during a push? Is it the whole image every time or something smarter?

#### **Himanshu:**

Only layers the registry does not already have get uploaded.

Layers that already exist on the registry are simply referenced rather than reuploaded.

This is why pushing a new version that only changed its final application layer is usually fast.

#### **Interviewer:**

Does pulling work the same efficient way only fetching layers you do not already have locally?

#### **Himanshu:**

Yes. Exactly the same principle in reverse.

Docker pull checks which layers are already present locally and only downloads the ones that are missing.

This is why pulling a new version of an image you have already run before is usually much faster than the very first pull.

#### **Interviewer:**

Is there any authentication difference between pushing and pulling from a private registry?

#### **Himanshu:**

Both require authentication against a private registry though the specific permission needed can differ.

A read only credential is enough to pull while pushing requires write access.

A CI job that only needs to deploy an already built image should only need pull access.

#### **Interviewer:**

Have you had to think carefully about who or what needs push access versus just pull access?

#### **Himanshu:**

Yes. During a security review we found several CI jobs had been granted push access even though they only ever needed to pull an already built image.

Scoping those credentials down to pull only reduced the number of places a compromised credential could push a malicious image.

A meaningful reduction in blast radius for very little actual operational cost.
