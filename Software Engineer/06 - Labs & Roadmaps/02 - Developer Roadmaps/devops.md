# DevOps Engineer

*role roadmap* · about 650 hours · DevOps, Absolute Beginners

> Step by step guide for DevOps, SRE or any other operations role in 2026

Source: https://roadmap.algorithmxlr8.io/devops

DevOps is the practice of getting software from a developer's laptop to production quickly and safely, then keeping it healthy. A DevOps or SRE engineer builds the pipelines, platforms and monitoring that make that possible.
It is a mix of Linux, networking, automation, cloud and a habit of treating infrastructure as code. The goal is always the same: fewer manual steps, faster feedback and fewer 3 AM surprises.

## 1. Operating Systems

### Overview

Servers run operating systems. You will spend a lot of time inside them, so get comfortable.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/what-is-linux

- *official*: [Linux kernel documentation](https://docs.kernel.org/)

### Linux fundamentals

Filesystem layout, users, permissions and package managers.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/linux-architecture

- *article*: [Linux](https://en.wikipedia.org/wiki/Linux)

### Processes and services

Inspect processes, signals and manage services with systemd.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/systemctl-status

- *official*: [systemd](https://systemd.io/)

### Shell and terminal

Pipes, redirection, grep, sed and awk for quick answers.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/bash/what-is-bash

- *article*: [Unix shell](https://en.wikipedia.org/wiki/Unix_shell)

### Text editors

Learn enough vim or nano to edit files over SSH.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/linux/normal-mode

### Windows Server basics *(opt)*

Useful in mixed enterprise environments.

## 2. Scripting

### Overview *(rec)*

Automate anything you do twice.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-what-is-shell-scripting

### Bash scripting

Variables, loops, functions and exit codes.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-bash-basics

- *official*: [GNU Bash manual](https://www.gnu.org/software/bash/manual/)

### Python

A readable language for glue code and tooling.

- *official*: [Python docs](https://docs.python.org/3/)

### Go

Compile fast single binaries for tools and operators.

- *official*: [Go documentation](https://go.dev/doc/)

### PowerShell *(opt)*

Scripting for Windows heavy environments.

## 3. Networking

### Overview *(rec)*

Most outages are network problems in disguise.

Lesson: https://algorithmxlr8.io/hld/topic/osi-model

- *article*: [Computer network](https://en.wikipedia.org/wiki/Computer_network)

### TCP IP and ports

Addressing, subnets, routing and how connections work.

Lesson: https://algorithmxlr8.io/hld/topic/tcp-vs-udp

- *article*: [Internet protocol suite](https://en.wikipedia.org/wiki/Internet_protocol_suite)

### DNS

Records, TTLs and resolution. DNS is often the root cause.

Lesson: https://algorithmxlr8.io/hld/topic/dns

- *article*: [Domain Name System](https://en.wikipedia.org/wiki/Domain_Name_System)

### HTTP and TLS

Status codes, headers and certificates.

Lesson: https://algorithmxlr8.io/hld/topic/http-vs-https

### Firewalls and security groups

Allow only the traffic you intend.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-security-groups

### Load balancers and proxies

Layer 4 and layer 7 traffic distribution.

Lesson: https://algorithmxlr8.io/hld/topic/what-are-load-balancers

- *official*: [Nginx documentation](https://nginx.org/en/docs/)

### VPN and tunnels *(opt)*

Secure private access to networks.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-vpn

## 4. Version Control

### Overview *(rec)*

Everything is code, so everything lives in Git.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/what-is-version-control

- *official*: [Git documentation](https://git-scm.com/doc)

### Git workflows

Branching, pull requests and trunk based development.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/github-flow

- *course*: [Pro Git book](https://git-scm.com/book/en/v2)

### GitHub or GitLab

Hosted platforms with built in CI.

- *official*: [GitLab Docs](https://docs.gitlab.com/)

### Monorepos and release tags

Organize and version what you ship.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/git-in-monorepos

### More

#### checkpoint

Checkpoint: Ops foundations. You can script on a Linux server and explain how a request travels across a network.

## 5. Containers

### Overview *(rec)*

Package apps with their dependencies so they run the same everywhere.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-what-is-docker

- *official*: [Docker documentation](https://docs.docker.com/)

### Docker

Images, layers, Dockerfiles and volumes.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-why-docker

### Docker Compose

Run multi container setups locally.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-why-docker-compose

### Image registries

Store and scan images in a registry.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-docker-registry

### Container security

Run as non root and keep images small and patched.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-docker-image-security

### Podman *(alt)*

A daemonless alternative to Docker.

- *official*: [Podman](https://podman.io/docs)

## 6. Kubernetes

### Overview *(rec)*

The standard for running containers at scale.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-what-is-kubernetes

- *official*: [Kubernetes documentation](https://kubernetes.io/docs/home/)

### Core objects

Pods, Deployments, Services and ConfigMaps.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-what-is-a-pod

### Networking and ingress

Route external traffic into the cluster.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-what-is-ingress

### Storage and state

Persistent volumes and stateful workloads.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-persistent-volume-pv

### Helm and Kustomize

Package and customize manifests.

- *official*: [Helm](https://helm.sh/docs/)

### Operators and CRDs *(opt)*

Extend the cluster with custom controllers.

## 7. CI and CD

### Overview *(rec)*

Build test and release automatically on every change.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-why-cicd

- *article*: [Continuous integration](https://en.wikipedia.org/wiki/Continuous_integration)

### GitHub Actions

Workflows defined in YAML next to your code.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-workflow

- *official*: [GitHub Actions](https://docs.github.com/en/actions)

### GitLab CI *(alt)*

Built into GitLab with powerful pipelines.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-gitlab-ci-yml

### Jenkins *(alt)*

A flexible self hosted automation server.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-jenkins-pipeline

- *official*: [Jenkins](https://www.jenkins.io/doc/)

### Build and test stages

Cache dependencies and run checks in parallel.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-pipeline-stages

### Artifacts and versioning

Publish images and packages with traceable versions.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-artifact-versioning

### Deployment strategies

Rolling, blue green and canary releases.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-blue-green-deployment

- *article*: [Continuous delivery](https://en.wikipedia.org/wiki/Continuous_delivery)

## 8. GitOps

### Overview *(rec)*

Make Git the source of truth for what runs in production.

Lesson: https://algorithmxlr8.io/software-engineer/cs-core/git/gitops-basics

### Argo CD

Sync cluster state from a Git repository.

- *official*: [Argo CD](https://argo-cd.readthedocs.io/)

### Flux *(alt)*

A CNCF alternative with similar goals.

- *official*: [Flux](https://fluxcd.io/flux/)

### Progressive delivery

Gradual rollouts with automatic rollback.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ci-cd-canary-deployment

### Policy as code *(opt)*

Enforce rules with Kyverno or OPA Gatekeeper.

### More

#### checkpoint

Checkpoint: Delivery pipeline. You can take a commit to a running container in a cluster without manual steps.

## 9. Cloud Providers

### Overview *(rec)*

Rent compute and managed services on demand.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-what-is-cloud-computing

- *official*: [AWS documentation](https://docs.aws.amazon.com/)

### AWS

The largest provider with the broadest catalog.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-aws-global-infrastructure

### Azure *(alt)*

Strong in enterprises that use Microsoft tools.

- *official*: [Azure documentation](https://learn.microsoft.com/en-us/azure/)

### Google Cloud *(alt)*

Known for data tools and Kubernetes roots.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-why-google-cloud

- *official*: [Google Cloud documentation](https://cloud.google.com/docs)

### Compute and storage

Virtual machines, object storage and block volumes.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-ec2

### Identity and access

Least privilege roles and policies.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-iam-roles

### Managed databases

RDS style services that remove patching work.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-rds

### Serverless *(opt)*

Functions and event driven services.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-lambda

## 10. Infrastructure as Code

### Overview *(rec)*

Describe infrastructure in files and create it repeatably.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-infrastructure-as-code-iac

- *official*: [Terraform documentation](https://developer.hashicorp.com/terraform/docs)

### Terraform

Declarative provisioning across many providers.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-what-is-terraform

### OpenTofu *(alt)*

An open source fork compatible with Terraform workflows.

- *official*: [OpenTofu](https://opentofu.org/docs/)

### State and modules

Remote state, locking and reusable modules.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/terraform-what-is-state

### Cloud native IaC

CloudFormation, Bicep or Pulumi in a general language.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cloudformation

- *official*: [Pulumi](https://www.pulumi.com/docs/)

## 11. Configuration Management

### Overview *(rec)*

Keep servers configured the same way.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-configuration-management

### Ansible

Agentless automation with readable playbooks.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/ansible-what-is-ansible

- *official*: [Ansible](https://docs.ansible.com/)

### Chef and Puppet *(alt)*

Older agent based tools still found in many shops.

### Immutable images

Build golden images with Packer.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/sre-immutable-infrastructure

- *official*: [Packer](https://developer.hashicorp.com/packer/docs)

### cloud init *(opt)*

Bootstrap instances at first boot.

## 12. Observability

### Overview *(rec)*

Know what your systems are doing right now.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-what-is-observability

- *article*: [Observability](https://en.wikipedia.org/wiki/Observability_(software))

### Metrics

Prometheus collects time series and Grafana draws them.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-metrics

- *official*: [Prometheus](https://prometheus.io/docs/introduction/overview/)

### Logging

Centralize logs with Loki or an ELK stack.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-centralized-logging

- *official*: [Grafana](https://grafana.com/docs/)

### Tracing

OpenTelemetry shows where time is spent across services.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-what-is-distributed-tracing

- *official*: [OpenTelemetry](https://opentelemetry.io/docs/)

### Alerting

Page on symptoms users feel and avoid noisy alerts.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-alert-rules

### Commercial platforms *(opt)*

Datadog and similar all in one services.

### More

#### checkpoint

Checkpoint: Cloud platform builder. You can provision infrastructure with code and watch it with dashboards and alerts.

## 13. Reliability Engineering

### Overview *(rec)*

Design for failure and measure reliability.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/sre-what-is-sre

- *official*: [Google SRE book](https://sre.google/sre-book/table-of-contents/)

### SLIs and SLOs

Define what good means with numbers.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/sre-slo

### Error budgets

Balance feature speed against stability.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/sre-error-budget

### Incident response

On call, runbooks and clear communication.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/sre-incident-response

### Postmortems

Blameless reviews that lead to real fixes.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/sre-postmortem

### Capacity planning

Forecast growth and avoid surprise limits.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/sre-capacity-planning

### Chaos engineering *(opt)*

Test resilience by injecting failures.

## 14. Security

### Overview *(rec)*

Build security into the pipeline instead of bolting it on.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-what-is-devsecops

- *official*: [OWASP DevSecOps Guideline](https://owasp.org/www-project-devsecops-guideline/)

### Secrets management

Vault or cloud secret stores instead of env files.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-what-are-secrets

- *official*: [Vault](https://developer.hashicorp.com/vault/docs)

### Dependency and image scanning

Find known vulnerabilities before they ship.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-image-scanning

### Supply chain security

Sign artifacts and keep an SBOM.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-supply-chain-security

### Least privilege

Narrow roles and short lived credentials.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-principle-of-least-privilege

### Compliance automation *(opt)*

Audit trails for regulated industries.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/security-devsecops-cis-benchmarks-concept

## 15. Service Mesh and Networking

### Overview *(rec)*

Manage service to service traffic at scale.

Lesson: https://algorithmxlr8.io/hld/topic/service-mesh

### Ingress controllers

Nginx, Traefik or cloud load balancers.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-ingress-controller

### Service mesh

Istio or Linkerd add mTLS and traffic control.

Lesson: https://algorithmxlr8.io/hld/topic/service-mesh

- *official*: [Istio](https://istio.io/latest/docs/)

### API gateways

Central entry point with auth and rate limits.

Lesson: https://algorithmxlr8.io/hld/topic/api-gateways

### eBPF tools *(opt)*

Deep network and runtime visibility.

## 16. Platform Engineering

### Overview *(rec)*

Build internal tools that make developers faster.

### Internal developer platforms

Self service environments and golden paths.

- *official*: [Backstage](https://backstage.io/docs/overview/what-is-backstage)

### Cost management

Tag resources and track spend with FinOps habits.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-cost-explorer

### Developer experience

Measure and reduce friction in the delivery flow.

### Disaster recovery

Backups, RPO and RTO and practicing restores.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-disaster-recovery-strategies

### More

#### checkpoint

Checkpoint: Reliable platform. You can run services with clear SLOs, secure pipelines and a tested recovery plan.

## FAQ

**Do I need to be a developer first?**

You need to be comfortable writing scripts and reading application code, but you do not need to be a senior developer. Many people arrive from system administration or from software roles. Strong Linux and scripting skills matter most at the start.

**What is the difference between DevOps and SRE?**

DevOps is a culture and set of practices. SRE is a specific way of applying engineering to operations with targets like SLOs and error budgets. The day to day tools overlap heavily.

**Which cloud should I learn?**

AWS has the largest market share, so it is a safe default. Azure and Google Cloud are equally valid. The core ideas of compute, networking, storage and identity carry across all three.

**Do I need to learn every tool listed?**

No. Pick one tool per category and learn what problem it solves. Tools change often but the concepts behind pipelines, state and observability stay the same.

## Related roadmaps

- [docker](docker.md)
- [kubernetes](kubernetes.md)
- [aws](aws.md)
- [linux](linux.md)

