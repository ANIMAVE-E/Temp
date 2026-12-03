# How does containerd relate to Docker under the hood

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-does-containerd-relate-to-docker-under-the-hood

#### **Interviewer:**

How does containerd relate to Docker under the hood?

#### **Himanshu:**

Containerd is the actual container runtime Docker Engine itself uses internally.

Docker Engine sits one layer above containerd providing the CLI the build system and networking.

#### **Interviewer:**

Was containerd always a separate independent project or did it originate directly as part of Docker itself?

#### **Himanshu:**

It originated as a specific internal component within Docker itself later extracted out and donated to the CNCF.

That extraction is really exactly what let other tools especially Kubernetes use containerd directly on its own.

#### **Interviewer:**

What specific capabilities does containerd provide on its own?

#### **Himanshu:**

- Containerd handles image pull and storage plus low level container lifecycle management directly
- Docker Engine adds the CLI the image build system and default networking on top
- Kubernetes when using containerd directly provides its own separate scheduling and networking instead

#### **Interviewer:**

If someone is running containerd directly without full Docker Engine can they still use familiar docker commands?

#### **Himanshu:**

Not directly through the docker CLI itself since that specific CLI is part of Docker Engine not containerd.

Nerdctl is a lower level CLI tool that talks to containerd directly and is explicitly designed to feel quite similar to docker.

#### **Interviewer:**

Have you personally ever had to interact directly with containerd itself rather than through Docker or Kubernetes?

#### **Himanshu:**

Yes. Debugging a unusual container startup issue on a Kubernetes node once required checking containerd's own logs directly.

Crictl let me inspect containerd's actual container state directly well below what kubectl itself was showing.
