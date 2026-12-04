# Docker

*skill roadmap* · about 90 hours · DevOps

> Step by step guide to learning Docker in 2026

Source: https://roadmap.algorithmxlr8.io/docker

Docker packages an app and everything it needs into a container, so it runs the same on your laptop, a teammate's machine and a production server. It ended the era of works on my machine and is now a basic skill for backend, DevOps and cloud work.
This roadmap covers containers from the first run command to building small images, composing multi container apps, securing them and shipping them through a pipeline.

## 1. Why Containers

### Overview *(rec)*

Understand the problem containers solve before running your first one.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-why-docker

- *article*: [OS level virtualization](https://en.wikipedia.org/wiki/OS-level_virtualization)

### Containers vs VMs

A virtual machine carries a full guest OS. A container shares the host kernel and isolates only the process, so it starts fast and uses less memory.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-virtual-machine-vs-container

### Images and containers

An image is a read only template. A container is a running instance of that image.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-what-is-a-docker-image

### Registries

A registry stores and serves images. Docker Hub is the default public one.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-registry

- *official*: [Docker Hub](https://hub.docker.com/)

### OCI standards

The Open Container Initiative defines image and runtime formats so tools stay interchangeable.

- *official*: [Open Container Initiative](https://opencontainers.org/)

## 2. Installation

### Overview *(rec)*

Get a working Docker setup and check it runs.

- *official*: [Docker documentation](https://docs.docker.com/)

### Docker Desktop *(rec)*

The easiest way to run Docker on macOS and Windows with a built in engine and UI.

### Podman *(alt)*

A daemonless, rootless alternative with a Docker compatible command line.

- *official*: [Podman](https://podman.io/)

### Docker Engine on Linux

Install the engine directly from your distribution or Docker's package repository.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-engine

### Hello world

Run the hello-world image to confirm the client, daemon and registry are all working.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-high-level-request-flow-docker-run

## 3. Running Containers

### Overview *(rec)*

Learn the everyday commands that start, inspect and stop containers.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-container-lifecycle

- *official*: [Docker CLI reference](https://docs.docker.com/reference/cli/docker/)

### docker run

Create and start a container. Learn flags for detached mode, names, ports, environment variables and auto removal.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-run

### docker ps and logs

List running containers and read their output to see what is happening.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-ps

### docker exec

Open a shell or run a command inside a running container for debugging.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-exec

### Start, stop, rm

Manage the container lifecycle and clean up stopped containers.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-stop

### Pulling images

Download images and understand tags, digests and why latest is risky.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-pull-image

### Resource limits

Cap memory and CPU for a container so one process cannot starve the rest.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-resource-limits

### More

#### checkpoint

Checkpoint: Container user. You can now run, inspect and clean up containers from public images.

## 4. Dockerfiles

### Overview *(rec)*

A Dockerfile is a recipe that builds your own image.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-what-is-dockerfile

- *official*: [Dockerfile reference](https://docs.docker.com/reference/dockerfile/)

### FROM and base images

Pick a small, trusted base such as an official slim or alpine variant.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-from

### COPY and WORKDIR

Bring your code into the image and set the folder commands run in.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-copy

### RUN

Execute build steps such as installing packages. Each RUN creates a layer.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-run

### CMD vs ENTRYPOINT

Define what the container runs by default and how arguments combine.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-cmd-vs-entrypoint

### ENV and ARG

Build time arguments and run time environment variables are different things.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-env-vs-arg

### EXPOSE and USER

Document the port and drop root privileges for safer containers.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-expose

### dockerignore

Keep node_modules, git history and secrets out of the build context.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-dockerignore

## 5. Building Images

### Overview *(rec)*

Build fast, small and reproducible images.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-build-process

- *official*: [Docker: Building best practices](https://docs.docker.com/build/building/best-practices/)

### docker build

Build an image from a context and tag it. Learn tags and version naming.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-build

### Layers and caching

Order Dockerfile steps from least to most changing so the cache saves minutes on every build.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-layer-caching

### Multi stage builds *(rec)*

Compile in one stage and copy only the output into a tiny final image.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-multi-stage-builds

### BuildKit and buildx

The modern builder with parallel steps, cache mounts and multi platform images.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-build-optimization

### Image size

Slim bases, fewer layers and no build tools in the final image shrink download time and attack surface.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-image-size-optimization

### Distroless images *(opt)*

Minimal images with no shell or package manager, great for production.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-alpine-vs-distroless-images

## 6. Data and Volumes

### Overview *(rec)*

Containers are disposable, so keep important data outside them.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-why-volumes

- *official*: [Docker: Volumes](https://docs.docker.com/engine/storage/volumes/)

### Volumes

Docker managed storage that survives container removal. The default choice for databases.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-named-volumes

### Bind mounts

Map a host folder into a container. Great for live code reloading in development.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-bind-mounts

### tmpfs mounts

In memory storage for temporary or sensitive data.

### Backing up volumes

Copy data out using a helper container or a database dump.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-data-persistence

## 7. Networking

### Overview *(rec)*

Containers talk to each other and the outside world through virtual networks.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-container-to-container-communication

- *official*: [Docker: Networking](https://docs.docker.com/engine/network/)

### Port publishing

Map a host port to a container port so you can reach the app from outside.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-port-publishing

### Bridge networks

The default network type. User defined bridges give containers DNS names for each other.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-bridge-network

### Host and none modes

Use the host network stack directly or switch networking off entirely.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-host-network

### Service discovery

Reach other containers by name instead of fragile IP addresses.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-dns-resolution

### Overlay networks *(opt)*

Span networks across several hosts, mainly for Swarm.

## 8. Docker Compose

### Overview *(rec)*

Describe a multi container app in one YAML file and start it with one command.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-why-docker-compose

- *official*: [Docker Compose](https://docs.docker.com/compose/)

### compose.yaml

Define services, images, ports, volumes and networks in a readable file.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-compose-file-structure

### up and down

Start and stop the whole stack, with logs and rebuilds as needed.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-common-compose-commands

### Environment and secrets

Pass configuration with env files and keep real secrets out of the repository.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-env-files

### Health checks

Tell Docker how to know a service is ready, and make dependent services wait.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-health-checks

### Profiles and overrides

Use one base file plus overrides for dev, test and production settings.

### More

#### checkpoint

Checkpoint: Multi container apps. You can now run an app, a database and a cache together with one command.

## 9. Docker Internals

### Overview *(rec)*

What really happens under the hood when a container starts.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-daemon

### Namespaces

Give each container its own view of processes, network and mounts.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-namespaces

### cgroups

Limit and account for the CPU and memory a container uses.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-cgroups

### Union filesystems

Stack read only image layers under one writable layer.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-union-file-system

### OverlayFS

The union filesystem Docker uses on most Linux hosts.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-overlayfs

### Copy on write

Share files between containers until one of them changes a file.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-copy-on-write

### containerd

The daemon that manages container lifecycles for Docker and Kubernetes.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-containerd

### runc

The low level runtime that actually creates the container process.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-runc

## 10. Registries and Sharing

### Overview *(rec)*

Move images between machines and teams.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-registry

### Docker Hub

Push and pull public and private repositories.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-hub

### Private registries

Use a cloud registry such as ECR, GHCR or Artifact Registry for company images.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-push-image

- *official*: [GitHub Container Registry](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-container-registry)

### Tagging strategy

Use version tags and git SHAs. Avoid depending on a moving latest tag.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-tag-image

### Image signing

Sign and verify images so you know what you deploy is what you built.

## 11. Security

### Overview *(rec)*

Containers isolate but they are not a perfect sandbox. Build safe habits early.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-least-privilege-principle

- *official*: [Docker: Security](https://docs.docker.com/engine/security/)

### Run as non root

Switch to an unprivileged user inside the image.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-root-vs-non-root-containers

### Image scanning

Scan for known vulnerabilities with tools such as Trivy or Docker Scout.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-image-vulnerability-scanning

- *tool*: [Trivy](https://trivy.dev/)

### Secrets handling

Never bake keys into images. Use build secrets and runtime secret stores.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-secrets-concept

### Read only filesystems

Make the root filesystem read only and drop unneeded Linux capabilities.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-read-only-filesystem

### Trusted base images

Prefer official or verified publishers and rebuild regularly for patches.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-official-images

## 12. Debugging and Ops

### Overview *(rec)*

Find out why a container is slow, failing or restarting.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-container-not-starting

### Logs and inspect

Read logs and use inspect to see config, mounts and networks.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-inspect

### docker stats

Watch live CPU, memory and I/O per container.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-resource-utilization

### Restart policies

Choose always, on-failure or unless-stopped for services that must come back.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-restart-policies

### Pruning

Remove unused images, volumes and build cache to reclaim disk space.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-disk-space-issues

### Docker events *(opt)*

Stream daemon events to understand what happened and when.

### Exit codes

Read what a container exit code says about why it stopped.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-exit-codes

### Network issues

Trace why containers cannot reach each other or the outside world.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-networking-issues

## 13. CI and Deployment

### Overview *(rec)*

Build and ship images automatically.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-build-docker-images

### Building in CI

Run docker build in GitHub Actions or GitLab CI with layer caching.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-build-docker-images

### Deploying to servers

Pull an image on a VM and run it with Compose or a systemd unit.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-automated-deployment

### Managed container platforms

Services such as AWS ECS, Google Cloud Run and Azure Container Apps run containers without servers to patch.

### Dev containers

Define a full development environment as a container so onboarding takes minutes.

- *official*: [Dev Containers](https://containers.dev/)

## 14. Orchestration

### Overview *(opt)*

When one machine is not enough, learn how containers are scheduled across many.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-container-orchestration

- *official*: [Kubernetes](https://kubernetes.io/)

### Docker Swarm

Docker's built in orchestrator, simple but less common today.

### Kubernetes

The industry standard orchestrator. See the Kubernetes roadmap next.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-what-is-kubernetes

### Service mesh basics

Sidecar proxies that add traffic control and encryption between services.

Lesson: https://algorithmxlr8.io/hld/topic/service-mesh

### Container observability

Metrics, logs and traces for fleets of containers.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-monitoring-containers

### More

#### checkpoint

Checkpoint: Production minded. You can build small secure images, compose services and ship them through a pipeline.

## FAQ

**How long does it take to learn Docker?**

The basics of running containers and writing a Dockerfile take a weekend. Becoming comfortable with networking, volumes, Compose and image hygiene usually takes three to six weeks of real use.

**Do I need Linux knowledge first?**

Basic command line skills help a lot, since containers are Linux processes. You do not need to be an expert. Learning files, processes and ports along the way is enough.

**Is Docker the same as Kubernetes?**

No. Docker builds and runs containers. Kubernetes is an orchestrator that runs many containers across many machines. Learn Docker first, then move to Kubernetes if you need that scale.

**Do I have to use Docker Desktop?**

No. You can use Docker Engine on Linux, or alternatives such as Podman, Colima or Rancher Desktop. The image format and most commands are shared because of open standards.

## Related roadmaps

- [kubernetes](kubernetes.md)
- [devops](devops.md)
- [linux](linux.md)

