# What is the difference between an image's manifest and a manifest list for multi arch images

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-the-difference-between-an-images-manifest-and-a-manifest-list-for-multi-arch-images

#### **Interviewer:**

What is the difference between an image's manifest and a manifest list for multi architecture images?

#### **Himanshu:**

A regular image manifest describes one specific image built for one specific architecture.

A manifest list points at several separate architecture specific manifests letting a single shared tag resolve to the correct one automatically.

#### **Interviewer:**

Can you walk through exactly what happens when someone pulls an image that has a manifest list behind it?

#### **Himanshu:**

- The Docker client first fetches the manifest list for that specific tag
- It compares the list against its own current local architecture
- It selects the specific manifest matching that local architecture and pulls it transparently

#### **Interviewer:**

Why has this specific multi architecture support become more important in recent years?

#### **Himanshu:**

ARM based infrastructure has grown considerably. Apple Silicon on the developer side and ARM based cloud instances on production.

Without manifest list support a team would need separate differently tagged images for each distinct architecture.

#### **Interviewer:**

How would you build a multi architecture image that produces a proper manifest list?

#### **Himanshu:**

Docker buildx build with the platform flag specifying both target architectures builds for both and automatically assembles the manifest list.

BuildKit itself handles the actual cross compilation or emulation needed to build for a different architecture.

#### **Interviewer:**

Have you had to set up multi architecture builds for a real image?

#### **Himanshu:**

Yes. Once several developers had moved to Apple Silicon our existing amd64 only images started running considerably slower under emulation.

Setting up buildx to build proper multi arch images meant those developers could pull a native arm64 image instead.
