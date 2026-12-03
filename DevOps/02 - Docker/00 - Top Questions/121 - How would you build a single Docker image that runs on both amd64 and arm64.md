# How would you build a single Docker image that runs on both amd64 and arm64

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-would-you-build-a-single-docker-image-that-runs-on-both-amd64-and-arm64

#### **Interviewer:**

How would you build a single Docker image reference that runs correctly on both amd64 and arm64?

#### **Himanshu:**

Docker buildx build with the platform flag specifying both target architectures pushed directly to a registry.

Under the hood buildx builds a separate image for each architecture then assembles them into a single shared manifest list.

#### **Interviewer:**

What happens mechanically when buildx builds for an architecture different from the machine you are running the build on?

#### **Himanshu:**

If the builder has QEMU based emulation available it can emulate the target architecture directly though this tends to be slower.

Alternatively buildx can use cross compilation directly if the language toolchain in use supports that.

#### **Interviewer:**

Which of these two general approaches would you prefer and why specifically?

#### **Himanshu:**

Cross compilation is generally considerably faster and more reliable whenever your specific toolchain supports it well.

- Go and Rust support solid native cross compilation directly
- A multi stage Dockerfile using build arguments can compile natively for each target architecture without emulation
- For languages lacking good cross compilation support emulation remains the necessary practical fallback

#### **Interviewer:**

Can you walk through what that TARGETARCH based cross compilation pattern looks like concretely in a real Dockerfile?

#### **Himanshu:**

Buildx automatically supplies build arguments like TARGETARCH during a multi platform build.

A Dockerfile can reference that value and pass it into the compiler invocation to correctly direct output for the target architecture.

#### **Interviewer:**

Have you set this up for a real image and did you end up choosing cross compilation or emulation?

#### **Himanshu:**

Yes. For a Go service we used native cross compilation since Go's own support is excellent.

For a separate service with noticeably weaker cross compilation support we relied on QEMU based emulation instead which was slower but pragmatic.
