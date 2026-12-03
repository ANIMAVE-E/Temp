# How would you enforce that only approved base images are used across an organization

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-would-you-enforce-that-only-approved-base-images-are-used-across-an-organization

#### **Interviewer:**

How would you enforce that only approved base images get used across an entire organization?

#### **Himanshu:**

A combination of a curated internal base image registry plus policy enforcement in CI.

The underlying idea is that teams pull their base images from a small vetted internal set.

#### **Interviewer:**

What does a curated internal base image set look like in practice?

#### **Himanshu:**

- A small number of well maintained regularly patched base images covering the main language runtimes
- Each one already scanned and vetted before ever being made available for general use
- A clear well defined update process keeping them current with upstream security patches

#### **Interviewer:**

How would you technically enforce this policy beyond simply asking teams to please comply voluntarily?

#### **Himanshu:**

An admission control policy in a Kubernetes context can block deployment of any image that does not originate from an approved source.

A policy check step in CI can similarly fail the build if it detects a non approved base image.

#### **Interviewer:**

Is there a real meaningful tradeoff to this kind of centralized enforcement?

#### **Himanshu:**

There is a real tradeoff. Teams lose some flexibility to freely pick whatever base image best suits their own needs.

Getting the actual scope and update cadence right is really the actual hard part of doing this well.

#### **Interviewer:**

Have you helped set up this kind of enforcement and what was the biggest challenge rolling it out?

#### **Himanshu:**

Yes. The biggest challenge was building and maintaining the approved image set in a way that kept pace with legitimate team needs.

We set up a lightweight request process letting a team request a new base image get added within a day or two.
