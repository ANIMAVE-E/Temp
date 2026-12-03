# Docker

Images, containers, Dockerfiles, volumes, networking, Compose and the internals behind them.

Group: Containers & Orchestration

## 01. Docker Fundamentals

- [What is Docker?](01%20-%20Docker%20Fundamentals/01%20-%20What%20is%20Docker-.md)
- [Why Docker?](01%20-%20Docker%20Fundamentals/02%20-%20Why%20Docker-.md)
- [Problems Docker Solves](01%20-%20Docker%20Fundamentals/03%20-%20Problems%20Docker%20Solves.md)
- [Virtual Machine vs Container](01%20-%20Docker%20Fundamentals/04%20-%20Virtual%20Machine%20vs%20Container.md)
- [Benefits of Containers](01%20-%20Docker%20Fundamentals/05%20-%20Benefits%20of%20Containers.md)
- [Containerization](01%20-%20Docker%20Fundamentals/06%20-%20Containerization.md)
- [Docker Use Cases](01%20-%20Docker%20Fundamentals/07%20-%20Docker%20Use%20Cases.md)

## 02. Docker Architecture

- [Docker Client](02%20-%20Docker%20Architecture/01%20-%20Docker%20Client.md)
- [Docker Daemon](02%20-%20Docker%20Architecture/02%20-%20Docker%20Daemon.md)
- [Docker Engine](02%20-%20Docker%20Architecture/03%20-%20Docker%20Engine.md)
- [Docker Registry](02%20-%20Docker%20Architecture/04%20-%20Docker%20Registry.md)
- [Docker Hub](02%20-%20Docker%20Architecture/05%20-%20Docker%20Hub.md)
- [Docker Workflow](02%20-%20Docker%20Architecture/06%20-%20Docker%20Workflow.md)
- [High-Level Request Flow (docker run)](02%20-%20Docker%20Architecture/07%20-%20High-Level%20Request%20Flow%20(docker%20run).md)

## 03. Docker Images

- [What is a Docker Image?](03%20-%20Docker%20Images/01%20-%20What%20is%20a%20Docker%20Image-.md)
- [Image Layers](03%20-%20Docker%20Images/02%20-%20Image%20Layers.md)
- [Base Image](03%20-%20Docker%20Images/03%20-%20Base%20Image.md)
- [Official Images](03%20-%20Docker%20Images/04%20-%20Official%20Images.md)
- [Pull Image](03%20-%20Docker%20Images/05%20-%20Pull%20Image.md)
- [Push Image](03%20-%20Docker%20Images/06%20-%20Push%20Image.md)
- [Tag Image](03%20-%20Docker%20Images/07%20-%20Tag%20Image.md)
- [Image History](03%20-%20Docker%20Images/08%20-%20Image%20History.md)
- [Image Inspect](03%20-%20Docker%20Images/09%20-%20Image%20Inspect.md)
- [Image Caching](03%20-%20Docker%20Images/10%20-%20Image%20Caching.md)
- [Multi-stage Images (Concept)](03%20-%20Docker%20Images/11%20-%20Multi-stage%20Images%20(Concept).md)

## 04. Docker Containers

- [What is a Container?](04%20-%20Docker%20Containers/01%20-%20What%20is%20a%20Container-.md)
- [Container Lifecycle](04%20-%20Docker%20Containers/02%20-%20Container%20Lifecycle.md)
- [docker run](04%20-%20Docker%20Containers/03%20-%20docker%20run.md)
- [docker exec](04%20-%20Docker%20Containers/04%20-%20docker%20exec.md)
- [docker ps](04%20-%20Docker%20Containers/05%20-%20docker%20ps.md)
- [docker logs](04%20-%20Docker%20Containers/06%20-%20docker%20logs.md)
- [docker inspect](04%20-%20Docker%20Containers/07%20-%20docker%20inspect.md)
- [docker stop](04%20-%20Docker%20Containers/08%20-%20docker%20stop.md)
- [docker start](04%20-%20Docker%20Containers/09%20-%20docker%20start.md)
- [docker restart](04%20-%20Docker%20Containers/10%20-%20docker%20restart.md)
- [docker rm](04%20-%20Docker%20Containers/11%20-%20docker%20rm.md)
- [Detached vs Interactive Mode](04%20-%20Docker%20Containers/12%20-%20Detached%20vs%20Interactive%20Mode.md)
- [Port Mapping](04%20-%20Docker%20Containers/13%20-%20Port%20Mapping.md)

## 05. Dockerfile

- [What is Dockerfile?](05%20-%20Dockerfile/01%20-%20What%20is%20Dockerfile-.md)
- [Docker Build Process](05%20-%20Dockerfile/02%20-%20Docker%20Build%20Process.md)
- [Build Context](05%20-%20Dockerfile/03%20-%20Build%20Context.md)
- [FROM](05%20-%20Dockerfile/04%20-%20FROM.md)
- [RUN](05%20-%20Dockerfile/05%20-%20RUN.md)
- [CMD](05%20-%20Dockerfile/06%20-%20CMD.md)
- [ENTRYPOINT](05%20-%20Dockerfile/07%20-%20ENTRYPOINT.md)
- [COPY](05%20-%20Dockerfile/08%20-%20COPY.md)
- [ADD](05%20-%20Dockerfile/09%20-%20ADD.md)
- [WORKDIR](05%20-%20Dockerfile/10%20-%20WORKDIR.md)
- [ENV](05%20-%20Dockerfile/11%20-%20ENV.md)
- [ARG](05%20-%20Dockerfile/12%20-%20ARG.md)
- [EXPOSE](05%20-%20Dockerfile/13%20-%20EXPOSE.md)
- [USER](05%20-%20Dockerfile/14%20-%20USER.md)
- [VOLUME](05%20-%20Dockerfile/15%20-%20VOLUME.md)
- [HEALTHCHECK](05%20-%20Dockerfile/16%20-%20HEALTHCHECK.md)
- [CMD vs ENTRYPOINT](05%20-%20Dockerfile/17%20-%20CMD%20vs%20ENTRYPOINT.md)
- [COPY vs ADD](05%20-%20Dockerfile/18%20-%20COPY%20vs%20ADD.md)
- [RUN vs CMD](05%20-%20Dockerfile/19%20-%20RUN%20vs%20CMD.md)
- [ENV vs ARG](05%20-%20Dockerfile/20%20-%20ENV%20vs%20ARG.md)
- [Dockerfile Best Practices](05%20-%20Dockerfile/21%20-%20Dockerfile%20Best%20Practices.md)

## 06. Docker Build

- [docker build](06%20-%20Docker%20Build/01%20-%20docker%20build.md)
- [Build Cache](06%20-%20Docker%20Build/02%20-%20Build%20Cache.md)
- [Layer Caching](06%20-%20Docker%20Build/03%20-%20Layer%20Caching.md)
- [.dockerignore](06%20-%20Docker%20Build/04%20-%20.dockerignore.md)
- [Multi-stage Builds](06%20-%20Docker%20Build/05%20-%20Multi-stage%20Builds.md)
- [Build Arguments](06%20-%20Docker%20Build/06%20-%20Build%20Arguments.md)
- [Image Optimization](06%20-%20Docker%20Build/07%20-%20Image%20Optimization.md)

## 07. Docker Volumes

- [Why Volumes?](07%20-%20Docker%20Volumes/01%20-%20Why%20Volumes-.md)
- [Named Volumes](07%20-%20Docker%20Volumes/02%20-%20Named%20Volumes.md)
- [Anonymous Volumes](07%20-%20Docker%20Volumes/03%20-%20Anonymous%20Volumes.md)
- [Bind Mounts](07%20-%20Docker%20Volumes/04%20-%20Bind%20Mounts.md)
- [Volume Lifecycle](07%20-%20Docker%20Volumes/05%20-%20Volume%20Lifecycle.md)
- [Data Persistence](07%20-%20Docker%20Volumes/06%20-%20Data%20Persistence.md)
- [Volume vs Bind Mount](07%20-%20Docker%20Volumes/07%20-%20Volume%20vs%20Bind%20Mount.md)

## 08. Docker Networking

- [Bridge Network](08%20-%20Docker%20Networking/01%20-%20Bridge%20Network.md)
- [Host Network](08%20-%20Docker%20Networking/02%20-%20Host%20Network.md)
- [None Network](08%20-%20Docker%20Networking/03%20-%20None%20Network.md)
- [Custom Networks](08%20-%20Docker%20Networking/04%20-%20Custom%20Networks.md)
- [Container-to-Container Communication](08%20-%20Docker%20Networking/05%20-%20Container-to-Container%20Communication.md)
- [DNS Resolution](08%20-%20Docker%20Networking/06%20-%20DNS%20Resolution.md)
- [Port Publishing](08%20-%20Docker%20Networking/07%20-%20Port%20Publishing.md)
- [Expose vs Publish](08%20-%20Docker%20Networking/08%20-%20Expose%20vs%20Publish.md)

## 09. Environment Variables

- [Runtime Variables](09%20-%20Environment%20Variables/01%20-%20Runtime%20Variables.md)
- [.env Files](09%20-%20Environment%20Variables/02%20-%20.env%20Files.md)
- [Passing Secrets (Concept)](09%20-%20Environment%20Variables/03%20-%20Passing%20Secrets%20(Concept).md)

## 10. Docker Compose

- [Why Docker Compose?](10%20-%20Docker%20Compose/01%20-%20Why%20Docker%20Compose-.md)
- [Compose File Structure](10%20-%20Docker%20Compose/02%20-%20Compose%20File%20Structure.md)
- [Services](10%20-%20Docker%20Compose/03%20-%20Services.md)
- [Networks](10%20-%20Docker%20Compose/04%20-%20Networks.md)
- [Volumes](10%20-%20Docker%20Compose/05%20-%20Volumes.md)
- [Environment Variables](10%20-%20Docker%20Compose/06%20-%20Environment%20Variables.md)
- [depends_on](10%20-%20Docker%20Compose/07%20-%20depends_on.md)
- [Restart Policies](10%20-%20Docker%20Compose/08%20-%20Restart%20Policies.md)
- [Health Checks](10%20-%20Docker%20Compose/09%20-%20Health%20Checks.md)
- [Common Compose Commands](10%20-%20Docker%20Compose/10%20-%20Common%20Compose%20Commands.md)

## 11. Docker Security

- [Root vs Non-root Containers](11%20-%20Docker%20Security/01%20-%20Root%20vs%20Non-root%20Containers.md)
- [USER Instruction](11%20-%20Docker%20Security/02%20-%20USER%20Instruction.md)
- [Read-only Filesystem](11%20-%20Docker%20Security/03%20-%20Read-only%20Filesystem.md)
- [Docker Secrets (Concept)](11%20-%20Docker%20Security/04%20-%20Docker%20Secrets%20(Concept).md)
- [Image Vulnerability Scanning](11%20-%20Docker%20Security/05%20-%20Image%20Vulnerability%20Scanning.md)
- [Least Privilege Principle](11%20-%20Docker%20Security/06%20-%20Least%20Privilege%20Principle.md)

## 12. Docker Performance

- [Image Size Optimization](12%20-%20Docker%20Performance/01%20-%20Image%20Size%20Optimization.md)
- [Alpine vs Distroless Images](12%20-%20Docker%20Performance/02%20-%20Alpine%20vs%20Distroless%20Images.md)
- [Resource Limits](12%20-%20Docker%20Performance/03%20-%20Resource%20Limits.md)
- [Build Optimization](12%20-%20Docker%20Performance/04%20-%20Build%20Optimization.md)

## 13. Docker Internals

- [Namespaces](13%20-%20Docker%20Internals/01%20-%20Namespaces.md)
- [cgroups](13%20-%20Docker%20Internals/02%20-%20cgroups.md)
- [Union File System](13%20-%20Docker%20Internals/03%20-%20Union%20File%20System.md)
- [OverlayFS](13%20-%20Docker%20Internals/04%20-%20OverlayFS.md)
- [Copy-on-Write](13%20-%20Docker%20Internals/05%20-%20Copy-on-Write.md)
- [containerd](13%20-%20Docker%20Internals/06%20-%20containerd.md)
- [runc](13%20-%20Docker%20Internals/07%20-%20runc.md)

## 14. Docker Debugging

- [Container Logs](14%20-%20Docker%20Debugging/01%20-%20Container%20Logs.md)
- [Exit Codes](14%20-%20Docker%20Debugging/02%20-%20Exit%20Codes.md)
- [Networking Issues](14%20-%20Docker%20Debugging/03%20-%20Networking%20Issues.md)
- [Volume Issues](14%20-%20Docker%20Debugging/04%20-%20Volume%20Issues.md)
- [Container Not Starting](14%20-%20Docker%20Debugging/05%20-%20Container%20Not%20Starting.md)
- [Disk Space Issues](14%20-%20Docker%20Debugging/06%20-%20Disk%20Space%20Issues.md)

## Top Interview Questions

- [What is Docker and what problem does it solve](00%20-%20Top%20Questions/001%20-%20What%20is%20Docker%20and%20what%20problem%20does%20it%20solve.md) · Easy
- [What is the difference between a container and a virtual machine](00%20-%20Top%20Questions/002%20-%20What%20is%20the%20difference%20between%20a%20container%20and%20a%20virtual%20machine.md) · Easy
- [What is a Docker image](00%20-%20Top%20Questions/003%20-%20What%20is%20a%20Docker%20image.md) · Easy
- [What is the difference between an image and a container](00%20-%20Top%20Questions/004%20-%20What%20is%20the%20difference%20between%20an%20image%20and%20a%20container.md) · Easy
- [What is a Dockerfile](00%20-%20Top%20Questions/005%20-%20What%20is%20a%20Dockerfile.md) · Easy
- [What does the FROM instruction do in a Dockerfile](00%20-%20Top%20Questions/006%20-%20What%20does%20the%20FROM%20instruction%20do%20in%20a%20Dockerfile.md) · Easy
- [What is the difference between CMD and ENTRYPOINT](00%20-%20Top%20Questions/007%20-%20What%20is%20the%20difference%20between%20CMD%20and%20ENTRYPOINT.md) · Easy
- [What is the difference between COPY and ADD](00%20-%20Top%20Questions/008%20-%20What%20is%20the%20difference%20between%20COPY%20and%20ADD.md) · Easy
- [What is a build context in Docker](00%20-%20Top%20Questions/009%20-%20What%20is%20a%20build%20context%20in%20Docker.md) · Easy
- [What is a layer in a Docker image](00%20-%20Top%20Questions/010%20-%20What%20is%20a%20layer%20in%20a%20Docker%20image.md) · Easy
- [Why does layer order in a Dockerfile matter for caching](00%20-%20Top%20Questions/011%20-%20Why%20does%20layer%20order%20in%20a%20Dockerfile%20matter%20for%20caching.md) · Easy
- [What is the difference between docker build and docker run](00%20-%20Top%20Questions/012%20-%20What%20is%20the%20difference%20between%20docker%20build%20and%20docker%20run.md) · Easy
- [What does docker run -d do](00%20-%20Top%20Questions/013%20-%20What%20does%20docker%20run%20-d%20do.md) · Easy
- [What is the difference between docker start and docker run](00%20-%20Top%20Questions/014%20-%20What%20is%20the%20difference%20between%20docker%20start%20and%20docker%20run.md) · Easy
- [How do you list running containers](00%20-%20Top%20Questions/015%20-%20How%20do%20you%20list%20running%20containers.md) · Easy
- [How do you list all containers including stopped ones](00%20-%20Top%20Questions/016%20-%20How%20do%20you%20list%20all%20containers%20including%20stopped%20ones.md) · Easy
- [How do you remove a container](00%20-%20Top%20Questions/017%20-%20How%20do%20you%20remove%20a%20container.md) · Easy
- [How do you remove an image](00%20-%20Top%20Questions/018%20-%20How%20do%20you%20remove%20an%20image.md) · Easy
- [What is the difference between docker rm and docker rmi](00%20-%20Top%20Questions/019%20-%20What%20is%20the%20difference%20between%20docker%20rm%20and%20docker%20rmi.md) · Easy
- [How do you view logs of a running container](00%20-%20Top%20Questions/020%20-%20How%20do%20you%20view%20logs%20of%20a%20running%20container.md) · Easy
- [How do you get a shell inside a running container](00%20-%20Top%20Questions/021%20-%20How%20do%20you%20get%20a%20shell%20inside%20a%20running%20container.md) · Easy
- [What is the difference between docker exec and docker attach](00%20-%20Top%20Questions/022%20-%20What%20is%20the%20difference%20between%20docker%20exec%20and%20docker%20attach.md) · Easy
- [What is a detached container versus an attached one](00%20-%20Top%20Questions/023%20-%20What%20is%20a%20detached%20container%20versus%20an%20attached%20one.md) · Easy
- [What is a named volume in Docker](00%20-%20Top%20Questions/024%20-%20What%20is%20a%20named%20volume%20in%20Docker.md) · Easy
- [What is the difference between a volume and a bind mount](00%20-%20Top%20Questions/025%20-%20What%20is%20the%20difference%20between%20a%20volume%20and%20a%20bind%20mount.md) · Easy
- [What is a tmpfs mount used for](00%20-%20Top%20Questions/026%20-%20What%20is%20a%20tmpfs%20mount%20used%20for.md) · Easy
- [Why should containers avoid writing to their writable layer for persistent data](00%20-%20Top%20Questions/027%20-%20Why%20should%20containers%20avoid%20writing%20to%20their%20writable%20layer%20for%20persistent%20data.md) · Easy
- [What is the default Docker network driver](00%20-%20Top%20Questions/028%20-%20What%20is%20the%20default%20Docker%20network%20driver.md) · Easy
- [What is the difference between bridge host and none network modes](00%20-%20Top%20Questions/029%20-%20What%20is%20the%20difference%20between%20bridge%20host%20and%20none%20network%20modes.md) · Easy
- [How do containers on the same bridge network communicate](00%20-%20Top%20Questions/030%20-%20How%20do%20containers%20on%20the%20same%20bridge%20network%20communicate.md) · Easy
- [What is Docker Compose used for](00%20-%20Top%20Questions/031%20-%20What%20is%20Docker%20Compose%20used%20for.md) · Easy
- [What is the difference between docker run and docker compose up](00%20-%20Top%20Questions/032%20-%20What%20is%20the%20difference%20between%20docker%20run%20and%20docker%20compose%20up.md) · Easy
- [How does Compose handle service dependencies with depends_on](00%20-%20Top%20Questions/033%20-%20How%20does%20Compose%20handle%20service%20dependencies%20with%20depends_on.md) · Easy
- [What is a multi stage build and why is it useful](00%20-%20Top%20Questions/034%20-%20What%20is%20a%20multi%20stage%20build%20and%20why%20is%20it%20useful.md) · Easy
- [How does a multi stage build reduce final image size](00%20-%20Top%20Questions/035%20-%20How%20does%20a%20multi%20stage%20build%20reduce%20final%20image%20size.md) · Easy
- [What is the difference between an ENV and an ARG instruction](00%20-%20Top%20Questions/036%20-%20What%20is%20the%20difference%20between%20an%20ENV%20and%20an%20ARG%20instruction.md) · Easy
- [What is the difference between a build time and a runtime variable in Docker](00%20-%20Top%20Questions/037%20-%20What%20is%20the%20difference%20between%20a%20build%20time%20and%20a%20runtime%20variable%20in%20Docker.md) · Easy
- [What is Docker Hub and how does it differ from a private registry](00%20-%20Top%20Questions/038%20-%20What%20is%20Docker%20Hub%20and%20how%20does%20it%20differ%20from%20a%20private%20registry.md) · Easy
- [What is a Docker registry](00%20-%20Top%20Questions/039%20-%20What%20is%20a%20Docker%20registry.md) · Easy
- [How do you tag an image before pushing it to a registry](00%20-%20Top%20Questions/040%20-%20How%20do%20you%20tag%20an%20image%20before%20pushing%20it%20to%20a%20registry.md) · Easy
- [What is the difference between docker push and docker pull](00%20-%20Top%20Questions/041%20-%20What%20is%20the%20difference%20between%20docker%20push%20and%20docker%20pull.md) · Easy
- [What is image digest versus image tag](00%20-%20Top%20Questions/042%20-%20What%20is%20image%20digest%20versus%20image%20tag.md) · Easy
- [Why are image tags like latest considered risky in production](00%20-%20Top%20Questions/043%20-%20Why%20are%20image%20tags%20like%20latest%20considered%20risky%20in%20production.md) · Easy
- [What is a container's PID 1 and why does it matter](00%20-%20Top%20Questions/044%20-%20What%20is%20a%20container's%20PID%201%20and%20why%20does%20it%20matter.md) · Easy
- [What happens if your container's main process does not handle SIGTERM](00%20-%20Top%20Questions/045%20-%20What%20happens%20if%20your%20container's%20main%20process%20does%20not%20handle%20SIGTERM.md) · Easy
- [What is the difference between graceful shutdown and a forced container kill](00%20-%20Top%20Questions/046%20-%20What%20is%20the%20difference%20between%20graceful%20shutdown%20and%20a%20forced%20container%20kill.md) · Medium
- [What is a health check in Docker and how do you define one](00%20-%20Top%20Questions/047%20-%20What%20is%20a%20health%20check%20in%20Docker%20and%20how%20do%20you%20define%20one.md) · Medium
- [What is the difference between HEALTHCHECK and an external monitoring probe](00%20-%20Top%20Questions/048%20-%20What%20is%20the%20difference%20between%20HEALTHCHECK%20and%20an%20external%20monitoring%20probe.md) · Medium
- [What is Docker's restart policy and what options does it support](00%20-%20Top%20Questions/049%20-%20What%20is%20Docker's%20restart%20policy%20and%20what%20options%20does%20it%20support.md) · Medium
- [What is the difference between on-failure and always restart policies](00%20-%20Top%20Questions/050%20-%20What%20is%20the%20difference%20between%20on-failure%20and%20always%20restart%20policies.md) · Medium
- [How do you limit CPU and memory for a container](00%20-%20Top%20Questions/051%20-%20How%20do%20you%20limit%20CPU%20and%20memory%20for%20a%20container.md) · Medium
- [What happens when a container exceeds its memory limit](00%20-%20Top%20Questions/052%20-%20What%20happens%20when%20a%20container%20exceeds%20its%20memory%20limit.md) · Medium
- [What is the difference between memory limit and memory reservation](00%20-%20Top%20Questions/053%20-%20What%20is%20the%20difference%20between%20memory%20limit%20and%20memory%20reservation.md) · Medium
- [What is a distroless image and why would you use one](00%20-%20Top%20Questions/054%20-%20What%20is%20a%20distroless%20image%20and%20why%20would%20you%20use%20one.md) · Medium
- [What is the difference between an Alpine based image and a full OS base image](00%20-%20Top%20Questions/055%20-%20What%20is%20the%20difference%20between%20an%20Alpine%20based%20image%20and%20a%20full%20OS%20base%20image.md) · Medium
- [Why is running a container as root considered a security risk](00%20-%20Top%20Questions/056%20-%20Why%20is%20running%20a%20container%20as%20root%20considered%20a%20security%20risk.md) · Medium
- [How do you run a container as a non root user](00%20-%20Top%20Questions/057%20-%20How%20do%20you%20run%20a%20container%20as%20a%20non%20root%20user.md) · Medium
- [What is a read only root filesystem in Docker and why use it](00%20-%20Top%20Questions/058%20-%20What%20is%20a%20read%20only%20root%20filesystem%20in%20Docker%20and%20why%20use%20it.md) · Medium
- [What is image scanning and why is it part of a secure pipeline](00%20-%20Top%20Questions/059%20-%20What%20is%20image%20scanning%20and%20why%20is%20it%20part%20of%20a%20secure%20pipeline.md) · Medium
- [What is the difference between a vulnerability in the base image and in your app layer](00%20-%20Top%20Questions/060%20-%20What%20is%20the%20difference%20between%20a%20vulnerability%20in%20the%20base%20image%20and%20in%20your%20app.md) · Medium
- [What is Docker Content Trust](00%20-%20Top%20Questions/061%20-%20What%20is%20Docker%20Content%20Trust.md) · Medium
- [What is the difference between COPY --chown and a separate chown RUN step](00%20-%20Top%20Questions/062%20-%20What%20is%20the%20difference%20between%20COPY%20--chown%20and%20a%20separate%20chown%20RUN%20step.md) · Medium
- [What causes Docker image bloat and how do you reduce it](00%20-%20Top%20Questions/063%20-%20What%20causes%20Docker%20image%20bloat%20and%20how%20do%20you%20reduce%20it.md) · Medium
- [What is .dockerignore used for](00%20-%20Top%20Questions/064%20-%20What%20is%20.dockerignore%20used%20for.md) · Medium
- [How do you reduce the number of layers in a Dockerfile](00%20-%20Top%20Questions/065%20-%20How%20do%20you%20reduce%20the%20number%20of%20layers%20in%20a%20Dockerfile.md) · Medium
- [What is a build cache invalidation and how do you avoid it accidentally](00%20-%20Top%20Questions/066%20-%20What%20is%20a%20build%20cache%20invalidation%20and%20how%20do%20you%20avoid%20it%20accidentally.md) · Medium
- [How does Docker decide whether to use the build cache for a layer](00%20-%20Top%20Questions/067%20-%20How%20does%20Docker%20decide%20whether%20to%20use%20the%20build%20cache%20for%20a%20layer.md) · Medium
- [What is BuildKit and how is it different from the legacy builder](00%20-%20Top%20Questions/068%20-%20What%20is%20BuildKit%20and%20how%20is%20it%20different%20from%20the%20legacy%20builder.md) · Medium
- [What is a Docker network's DNS resolution mechanism for service names](00%20-%20Top%20Questions/069%20-%20What%20is%20a%20Docker%20network's%20DNS%20resolution%20mechanism%20for%20service%20names.md) · Medium
- [How does Docker handle container to container communication across hosts](00%20-%20Top%20Questions/070%20-%20How%20does%20Docker%20handle%20container%20to%20container%20communication%20across%20hosts.md) · Medium
- [What is Docker Swarm and how is it different from Kubernetes](00%20-%20Top%20Questions/071%20-%20What%20is%20Docker%20Swarm%20and%20how%20is%20it%20different%20from%20Kubernetes.md) · Medium
- [What is a Swarm service versus a standalone container](00%20-%20Top%20Questions/072%20-%20What%20is%20a%20Swarm%20service%20versus%20a%20standalone%20container.md) · Medium
- [What is the difference between docker stack deploy and docker compose up](00%20-%20Top%20Questions/073%20-%20What%20is%20the%20difference%20between%20docker%20stack%20deploy%20and%20docker%20compose%20up.md) · Medium
- [What is an overlay network in Docker Swarm](00%20-%20Top%20Questions/074%20-%20What%20is%20an%20overlay%20network%20in%20Docker%20Swarm.md) · Medium
- [What is a Docker secret and how does it differ from an environment variable](00%20-%20Top%20Questions/075%20-%20What%20is%20a%20Docker%20secret%20and%20how%20does%20it%20differ%20from%20an%20environment%20variable.md) · Medium
- [Why is passing secrets via environment variables considered risky](00%20-%20Top%20Questions/076%20-%20Why%20is%20passing%20secrets%20via%20environment%20variables%20considered%20risky.md) · Medium
- [What is the difference between build args and secrets for sensitive build data](00%20-%20Top%20Questions/077%20-%20What%20is%20the%20difference%20between%20build%20args%20and%20secrets%20for%20sensitive%20build%20data.md) · Medium
- [How would you debug a container that exits immediately after starting](00%20-%20Top%20Questions/078%20-%20How%20would%20you%20debug%20a%20container%20that%20exits%20immediately%20after%20starting.md) · Medium
- [How would you debug a container that is running but not reachable on its port](00%20-%20Top%20Questions/079%20-%20How%20would%20you%20debug%20a%20container%20that%20is%20running%20but%20not%20reachable%20on%20its%20port.md) · Medium
- [What is the difference between EXPOSE and -p when publishing ports](00%20-%20Top%20Questions/080%20-%20What%20is%20the%20difference%20between%20EXPOSE%20and%20-p%20when%20publishing%20ports.md) · Medium
- [What does -P versus -p 8080:80 do differently](00%20-%20Top%20Questions/081%20-%20What%20does%20-P%20versus%20-p%208080-80%20do%20differently.md) · Medium
- [How would you inspect the low level configuration of a running container](00%20-%20Top%20Questions/082%20-%20How%20would%20you%20inspect%20the%20low%20level%20configuration%20of%20a%20running%20container.md) · Medium
- [What does docker inspect return that docker ps does not](00%20-%20Top%20Questions/083%20-%20What%20does%20docker%20inspect%20return%20that%20docker%20ps%20does%20not.md) · Medium
- [What is the difference between docker stats and docker inspect](00%20-%20Top%20Questions/084%20-%20What%20is%20the%20difference%20between%20docker%20stats%20and%20docker%20inspect.md) · Medium
- [How would you debug high memory usage in a containerized application](00%20-%20Top%20Questions/085%20-%20How%20would%20you%20debug%20high%20memory%20usage%20in%20a%20containerized%20application.md) · Medium
- [What is copy on write and how does it apply to container layers](00%20-%20Top%20Questions/086%20-%20What%20is%20copy%20on%20write%20and%20how%20does%20it%20apply%20to%20container%20layers.md) · Medium
- [How does the union filesystem in Docker combine image layers](00%20-%20Top%20Questions/087%20-%20How%20does%20the%20union%20filesystem%20in%20Docker%20combine%20image%20layers.md) · Medium
- [What is the difference between OverlayFS and other storage drivers](00%20-%20Top%20Questions/088%20-%20What%20is%20the%20difference%20between%20OverlayFS%20and%20other%20storage%20drivers.md) · Medium
- [Why can too many stopped containers or dangling images fill up disk space](00%20-%20Top%20Questions/089%20-%20Why%20can%20too%20many%20stopped%20containers%20or%20dangling%20images%20fill%20up%20disk%20space.md) · Medium
- [How do you clean up unused Docker resources safely](00%20-%20Top%20Questions/090%20-%20How%20do%20you%20clean%20up%20unused%20Docker%20resources%20safely.md) · Medium
- [What is the difference between docker system prune and docker image prune](00%20-%20Top%20Questions/091%20-%20What%20is%20the%20difference%20between%20docker%20system%20prune%20and%20docker%20image%20prune.md) · Medium
- [How would you set up zero downtime deployment with plain Docker containers](00%20-%20Top%20Questions/092%20-%20How%20would%20you%20set%20up%20zero%20downtime%20deployment%20with%20plain%20Docker%20containers.md) · Medium
- [What is a blue green deployment and how would you implement it with Docker](00%20-%20Top%20Questions/093%20-%20What%20is%20a%20blue%20green%20deployment%20and%20how%20would%20you%20implement%20it%20with%20Docker.md) · Medium
- [What is the difference between rolling updates in Swarm versus Kubernetes](00%20-%20Top%20Questions/094%20-%20What%20is%20the%20difference%20between%20rolling%20updates%20in%20Swarm%20versus%20Kubernetes.md) · Medium
- [How would you handle container logs at scale across many hosts](00%20-%20Top%20Questions/095%20-%20How%20would%20you%20handle%20container%20logs%20at%20scale%20across%20many%20hosts.md) · Medium
- [What is the json-file logging driver and its main limitation](00%20-%20Top%20Questions/096%20-%20What%20is%20the%20json-file%20logging%20driver%20and%20its%20main%20limitation.md) · Medium
- [How would you ship container logs to a centralized logging system](00%20-%20Top%20Questions/097%20-%20How%20would%20you%20ship%20container%20logs%20to%20a%20centralized%20logging%20system.md) · Medium
- [What is the difference between application logs and container runtime logs](00%20-%20Top%20Questions/098%20-%20What%20is%20the%20difference%20between%20application%20logs%20and%20container%20runtime%20logs.md) · Medium
- [How would you troubleshoot a container that keeps restarting in a crash loop](00%20-%20Top%20Questions/099%20-%20How%20would%20you%20troubleshoot%20a%20container%20that%20keeps%20restarting%20in%20a%20crash%20loop.md) · Medium
- [What is an init process inside a container and why might you need tini](00%20-%20Top%20Questions/100%20-%20What%20is%20an%20init%20process%20inside%20a%20container%20and%20why%20might%20you%20need%20tini.md) · Medium
- [Why do zombie processes accumulate inside long running containers without a proper init](00%20-%20Top%20Questions/101%20-%20Why%20do%20zombie%20processes%20accumulate%20inside%20long%20running%20containers%20without%20a%20prop.md) · Hard
- [What is the difference between docker cp and a bind mount for moving files](00%20-%20Top%20Questions/102%20-%20What%20is%20the%20difference%20between%20docker%20cp%20and%20a%20bind%20mount%20for%20moving%20files.md) · Hard
- [How would you debug DNS resolution failures inside a container](00%20-%20Top%20Questions/103%20-%20How%20would%20you%20debug%20DNS%20resolution%20failures%20inside%20a%20container.md) · Hard
- [What is the difference between an image's entrypoint script and its CMD default arguments](00%20-%20Top%20Questions/104%20-%20What%20is%20the%20difference%20between%20an%20image's%20entrypoint%20script%20and%20its%20CMD%20default%20.md) · Hard
- [How would you pass runtime configuration into a container without rebuilding the image](00%20-%20Top%20Questions/105%20-%20How%20would%20you%20pass%20runtime%20configuration%20into%20a%20container%20without%20rebuilding%20the.md) · Hard
- [What is the twelve factor app principle around config and how does it apply to containers](00%20-%20Top%20Questions/106%20-%20What%20is%20the%20twelve%20factor%20app%20principle%20around%20config%20and%20how%20does%20it%20apply%20to%20c.md) · Hard
- [How would you design a Dockerfile for a compiled language versus an interpreted one](00%20-%20Top%20Questions/107%20-%20How%20would%20you%20design%20a%20Dockerfile%20for%20a%20compiled%20language%20versus%20an%20interpreted%20.md) · Hard
- [What is the difference between caching dependencies and caching the full build in a Dockerfile](00%20-%20Top%20Questions/108%20-%20What%20is%20the%20difference%20between%20caching%20dependencies%20and%20caching%20the%20full%20build%20i.md) · Hard
- [How would you reduce build time in CI for a Docker image build](00%20-%20Top%20Questions/109%20-%20How%20would%20you%20reduce%20build%20time%20in%20CI%20for%20a%20Docker%20image%20build.md) · Hard
- [What is layer squashing and when would you use it](00%20-%20Top%20Questions/110%20-%20What%20is%20layer%20squashing%20and%20when%20would%20you%20use%20it.md) · Hard
- [How would you sign and verify container images in a supply chain security setup](00%20-%20Top%20Questions/111%20-%20How%20would%20you%20sign%20and%20verify%20container%20images%20in%20a%20supply%20chain%20security%20setup.md) · Hard
- [What is an SBOM and how does it relate to container images](00%20-%20Top%20Questions/112%20-%20What%20is%20an%20SBOM%20and%20how%20does%20it%20relate%20to%20container%20images.md) · Hard
- [How would you enforce that only approved base images are used across an organization](00%20-%20Top%20Questions/113%20-%20How%20would%20you%20enforce%20that%20only%20approved%20base%20images%20are%20used%20across%20an%20organiza.md) · Hard
- [What is a container escape and how do namespaces and capabilities limit it](00%20-%20Top%20Questions/114%20-%20What%20is%20a%20container%20escape%20and%20how%20do%20namespaces%20and%20capabilities%20limit%20it.md) · Hard
- [How would you restrict a container's syscalls using seccomp](00%20-%20Top%20Questions/115%20-%20How%20would%20you%20restrict%20a%20container's%20syscalls%20using%20seccomp.md) · Hard
- [What is AppArmor's role in constraining what a container can do](00%20-%20Top%20Questions/116%20-%20What%20is%20AppArmor's%20role%20in%20constraining%20what%20a%20container%20can%20do.md) · Hard
- [How would you design resource quotas for multi tenant Docker hosts](00%20-%20Top%20Questions/117%20-%20How%20would%20you%20design%20resource%20quotas%20for%20multi%20tenant%20Docker%20hosts.md) · Hard
- [What is the difference between soft and hard CPU limits for a container](00%20-%20Top%20Questions/118%20-%20What%20is%20the%20difference%20between%20soft%20and%20hard%20CPU%20limits%20for%20a%20container.md) · Hard
- [How would you migrate a fleet of services from Docker Compose to Kubernetes](00%20-%20Top%20Questions/119%20-%20How%20would%20you%20migrate%20a%20fleet%20of%20services%20from%20Docker%20Compose%20to%20Kubernetes.md) · Hard
- [What is the difference between an image's manifest and a manifest list for multi arch images](00%20-%20Top%20Questions/120%20-%20What%20is%20the%20difference%20between%20an%20image's%20manifest%20and%20a%20manifest%20list%20for%20multi.md) · Hard
- [How would you build a single Docker image that runs on both amd64 and arm64](00%20-%20Top%20Questions/121%20-%20How%20would%20you%20build%20a%20single%20Docker%20image%20that%20runs%20on%20both%20amd64%20and%20arm64.md) · Hard
- [What is the difference between a container runtime and a container orchestrator](00%20-%20Top%20Questions/122%20-%20What%20is%20the%20difference%20between%20a%20container%20runtime%20and%20a%20container%20orchestrator.md) · Hard
- [How does containerd relate to Docker under the hood](00%20-%20Top%20Questions/123%20-%20How%20does%20containerd%20relate%20to%20Docker%20under%20the%20hood.md) · Hard
- [What is the Open Container Initiative and why does it matter](00%20-%20Top%20Questions/124%20-%20What%20is%20the%20Open%20Container%20Initiative%20and%20why%20does%20it%20matter.md) · Hard
- [How would you debug slow container startup times in production](00%20-%20Top%20Questions/125%20-%20How%20would%20you%20debug%20slow%20container%20startup%20times%20in%20production.md) · Hard
- [What is the difference between eager and lazy image pulling policies](00%20-%20Top%20Questions/126%20-%20What%20is%20the%20difference%20between%20eager%20and%20lazy%20image%20pulling%20policies.md) · Hard
- [How would you design a rollback strategy if a new container image is faulty in production](00%20-%20Top%20Questions/127%20-%20How%20would%20you%20design%20a%20rollback%20strategy%20if%20a%20new%20container%20image%20is%20faulty%20in%20p.md) · Hard
- [What is image immutability and why is it a core container principle](00%20-%20Top%20Questions/128%20-%20What%20is%20image%20immutability%20and%20why%20is%20it%20a%20core%20container%20principle.md) · Hard
