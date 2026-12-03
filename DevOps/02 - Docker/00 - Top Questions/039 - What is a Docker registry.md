# What is a Docker registry

*Docker › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-a-docker-registry

#### **Interviewer:**

What is a Docker registry?

#### **Himanshu:**

A storage and distribution system for Docker images where images are pushed to and pulled from identified by name and tag.

Docker Hub is the most well known public registry but the concept applies equally to private and self hosted registries.

#### **Interviewer:**

What does an image reference consist of when you specify a registry beyond just the image name?

#### **Himanshu:**

- Registry-host defaulting to Docker Hub if omitted
- Namespace often an organization or username
- Image-name the actual repository name
- Tag identifying a specific version defaulting to latest if omitted

Omitting the registry host defaults to Docker Hub which is why most simple examples never explicitly mention a registry at all.

#### **Interviewer:**

How does authentication work when pushing or pulling from a registry that is not fully public?

#### **Himanshu:**

Docker login against the specific registry host authenticates your local Docker client.

It stores credentials so subsequent push and pull commands do not need to reauthenticate each time.

In an automated context like CI that same authentication typically happens through a service account or token scoped to what that pipeline needs.

#### **Interviewer:**

What gets stored on the registry when you push an image? Is it the whole image as one file?

#### **Himanshu:**

No. A registry stores individual layers as separate content addressed blobs plus a manifest describing how those layers combine.

This is exactly why pushing an image that shares layers with something already on the registry is fast.

Only the new layers need to be uploaded.

#### **Interviewer:**

Have you had to set up or troubleshoot registry authentication in a CI pipeline?

#### **Himanshu:**

Yes. A pipeline started failing to push images after a service account's token had expired.

The resulting error message was not very clear about the actual root cause at first.

Once we traced it back to expired registry credentials rotating the token and adding expiry monitoring prevented that failure from recurring.
