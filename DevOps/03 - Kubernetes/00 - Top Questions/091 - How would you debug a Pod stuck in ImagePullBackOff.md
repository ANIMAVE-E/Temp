# How would you debug a Pod stuck in ImagePullBackOff

*Kubernetes › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-how-would-you-debug-a-pod-stuck-in-imagepullbackoff

#### **Interviewer:**

How would you debug a Pod stuck in ImagePullBackOff?

#### **Himanshu:**

Kubectl describe pod first. The events section almost always shows the exact specific reason the image pull failed.

That reason usually narrows it down immediately to one of a fairly small handful of common causes.

#### **Interviewer:**

What are the most common actual causes behind an image pull failure?

#### **Himanshu:**

- A typo in the image name or tag that simply does not exist in the registry
- Missing or incorrect registry credentials for a private registry
- The image exists but the specific node cannot reach the registry over the network at all
- A rate limit being hit on the registry side specifically

#### **Interviewer:**

How would you distinguish between a typo and a credentials problem just from the error message alone?

#### **Himanshu:**

A typo usually produces a fairly clear not found or manifest unknown style error.

A credentials problem usually produces something more explicitly about unauthorized access or a pull access denied message instead.

Reading the actual specific error text carefully in the events section rather than just assuming the cause tends to save real time here.

#### **Interviewer:**

If it does turn out to be a credentials issue how would you verify and fix that?

#### **Himanshu:**

Checking whether the correct imagePullSecret is referenced on the Pod or its ServiceAccount is the first step.

Then confirming that secret itself contains valid unexpired credentials for that specific registry.

A secret that exists but references outdated credentials produces exactly the same visible symptom as a secret that is missing entirely. Both possibilities are worth checking.

#### **Interviewer:**

Have you debugged a real ImagePullBackOff issue in production?

#### **Himanshu:**

Yes a deploy started failing with ImagePullBackOff right after we rotated our registry credentials for a routine security reason.

The imagePullSecret referenced in our cluster still had the old now invalid credentials baked into it.

Updating that secret with the newly rotated credentials resolved it immediately. It prompted us to add that specific secret update as an explicit required step in our credential rotation checklist going forward.
