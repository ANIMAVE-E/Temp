# How would you design a pipeline to build test and deploy a containerized application

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-design-a-pipeline-to-build-test-and-deploy-a-containerized-application

#### **Interviewer:**

How would you design a pipeline to build test and deploy a containerized application?

#### **Himanshu:**

Building the container image first. Running automated tests against it. Pushing the tested image to a registry. Then deploying that exact tagged image to your target environment.

Each stage depends on the previous one succeeding. Ensuring only a tested image ever reaches deployment.

#### **Interviewer:**

What would the actual sequence of stages look like structured this way?

#### **Himanshu:**

- Build the container image from your application source
- Run tests against that built image rather than against raw uncontainerized source
- Push the tested image to your artifact registry with proper tags
- Deploy that exact tagged image to your target environment

#### **Interviewer:**

Why would you want tests running against the built container image rather than against raw source code earlier in the pipeline?

#### **Himanshu:**

Because testing against the actual containerized artifact confirms the image itself works correctly. Not just that the raw source code passes tests in some different uncontainerized context.

This catches container specific issues like a missing dependency in the image that a raw source level test would never reveal.

#### **Interviewer:**

Does this pipeline structure change if you are deploying to Kubernetes versus a simpler container platform?

#### **Himanshu:**

The build and test stages stay largely the same. The deploy stage's specific mechanism differs. Applying Kubernetes manifests versus a simpler direct container run command.

The underlying principle of build test then deploy a tested tagged image stays consistent regardless of the specific target platform's own deployment mechanism.

#### **Interviewer:**

Have you built a real pipeline following this exact structure and what container specific issue did testing against the built image catch?

#### **Himanshu:**

Yes our pipeline tested against the actual built container image and caught a missing runtime dependency that had only been installed in our local development environment. Not in the container's own base image.

Testing against raw source code alone would never have revealed that gap since the dependency existed locally but not within the actual container being deployed.

That catch reinforced why testing the actual deployable artifact rather than something adjacent to it matters for catching real container specific issues before they ever reach production.
