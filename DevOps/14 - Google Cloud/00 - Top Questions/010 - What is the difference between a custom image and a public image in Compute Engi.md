# What is the difference between a custom image and a public image in Compute Engine

*Google Cloud › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/gcp/gcp-what-is-the-difference-between-a-custom-image-and-a-public-image-in-compute-engine

#### **Interviewer:**

What is the difference between a custom image and a public image in Compute Engine?

#### **Himanshu:**

A public image is a pre built operating system image provided by Google or third parties available to any GCP project.

A custom image is one you build yourself often with your own software preinstalled tailored specifically to your organization's needs.

#### **Interviewer:**

Why would a team invest in maintaining custom images rather than simply using public images with startup scripts?

#### **Himanshu:**

- Custom images boot faster since software is already baked in rather than installed at launch time
- They ensure every instance launches with a known consistent verified software configuration
- That consistency reduces variability and startup time compared to installing everything fresh on every boot

#### **Interviewer:**

What would a team need to build and maintain in order to keep custom images useful over time?

#### **Himanshu:**

An automated image build pipeline that rebuilds the image whenever the base OS or application dependencies change meaningfully.

Without that automation custom images quickly go stale and lose the consistency benefit they were originally built to provide.

#### **Interviewer:**

Would you recommend custom images for every workload or only ones with specific startup time or consistency requirements?

#### **Himanshu:**

Reserve them for workloads where startup speed or configuration consistency truly matters enough to justify the maintenance investment.

A simple workload with a lightweight startup script often does not need the added overhead of maintaining a custom image.

#### **Interviewer:**

Have you built a custom image pipeline that solved a real startup time or consistency problem for a production workload?

#### **Himanshu:**

Yes a fleet relying on startup scripts had inconsistent boot times and occasional failures from external dependency downloads at launch.

Switching to a custom image with dependencies pre baked eliminated that inconsistency and cut boot time significantly across the whole fleet.

That change turned an unreliable startup process into a fast and consistent one every single time an instance launched.
