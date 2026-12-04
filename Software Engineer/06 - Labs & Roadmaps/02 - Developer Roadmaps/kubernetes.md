# Kubernetes

*skill roadmap* · about 180 hours · DevOps

> Step by step guide to learning Kubernetes in 2026

Source: https://roadmap.algorithmxlr8.io/kubernetes

Kubernetes is an open source system that runs and manages containers across a group of machines. It restarts failed apps, scales them up and down, rolls out new versions without downtime and gives every service a stable network address.
This roadmap starts with the core objects and the architecture behind them, then moves through configuration, storage, networking, security, packaging and day two operations. Use a local cluster to try every step.

## 1. Container Basics

### Overview *(rec)*

Kubernetes assumes you already know what a container is. Refresh the essentials first.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-container-orchestration

- *official*: [Kubernetes documentation](https://kubernetes.io/docs/home/)

### Docker and images

Build an image, run it, and push it to a registry. Everything in Kubernetes starts from an image.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-what-is-a-docker-image

### Why orchestrate

Running containers by hand does not handle failures, scaling or rollouts across machines. An orchestrator does.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-why-kubernetes

### Container runtimes

containerd and CRI-O are the runtimes Kubernetes uses underneath. Docker is no longer needed on nodes.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-container-runtime

- *official*: [containerd](https://containerd.io/)

### OCI images

A shared image format means the same image works across tools.

## 2. Architecture

### Overview *(rec)*

Know the parts of a cluster so errors make sense.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-kubernetes-architecture-overview

- *official*: [Kubernetes components](https://kubernetes.io/docs/concepts/overview/components/)

### Control plane

The API server, etcd, scheduler and controller manager decide what should run and where.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-control-plane

### Nodes

Worker machines that run your pods. Each runs a kubelet and a network proxy.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-worker-nodes

### API server

The front door for every command. All tools talk to it over REST.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-api-server

### etcd

The key value store that holds the whole state of the cluster. Back it up.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-etcd

### Controllers and reconciliation

Controllers compare desired state with actual state and keep fixing the difference.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-reconciliation

## 3. Local Setup

### Overview *(rec)*

Create a safe cluster to experiment on.

### kind *(rec)*

Runs a Kubernetes cluster inside Docker containers. Fast and great for CI.

- *official*: [kind](https://kind.sigs.k8s.io/)

### minikube *(alt)*

A single node local cluster with helpful addons.

- *official*: [minikube](https://minikube.sigs.k8s.io/)

### k3d and k3s *(alt)*

A lightweight distribution that starts in seconds.

### Docker Desktop cluster

A one click cluster if you already use Docker Desktop.

## 4. kubectl

### Overview *(rec)*

The command line client you will use every day.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-get

- *official*: [kubectl reference](https://kubernetes.io/docs/reference/kubectl/)

### get and describe

List objects and read their details and recent events.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-describe

### apply and delete

Create or change objects from YAML and remove them again.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-apply

### logs and exec

Read container output and open a shell inside a pod.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-logs

### Contexts and namespaces

Switch between clusters and scopes without typing flags every time.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-namespaces

### port-forward

Reach a pod or service from your laptop for debugging.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-port-forward

### Aliases and plugins *(opt)*

Shortcuts and tools like k9s speed up daily work.

## 5. Pods

### Overview *(rec)*

The smallest deployable unit. One or more containers that share network and storage.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-what-is-a-pod

- *official*: [Pods](https://kubernetes.io/docs/concepts/workloads/pods/)

### Pod spec

Image, ports, environment and resource settings written in YAML.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-pod-manifest

### Labels and selectors

Key value tags that group objects and let other objects find them.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-labels

### Multi container pods

Sidecar and init containers that help the main app.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-multi-container-pods

### Init containers

Run setup steps to completion before the app container starts.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-init-containers

### Sidecar containers

Helpers that run next to the app for proxies, logs and sync.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-sidecar-containers

### Pod lifecycle

Pending, Running, Succeeded and Failed, plus restart behaviour.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-pod-lifecycle

### Probes

Liveness, readiness and startup checks tell Kubernetes when to restart or route traffic.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-liveness-probe

### Requests and limits

Reserve and cap CPU and memory so scheduling is fair and predictable.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-resource-requests

### More

#### checkpoint

Checkpoint: First workloads. You can now write a pod spec, apply it and read its logs and events.

## 6. Health Checks

### Overview *(rec)*

Tell Kubernetes when a container is alive, ready and fully started.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-health-check-strategies

### Liveness probes

Restart a container that has stopped responding.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-liveness-probe

### Readiness probes

Send traffic only to pods that are ready to serve it.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-readiness-probe

### Startup probes

Give slow starting apps time before other probes kick in.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-startup-probe

## 7. Workloads

### Overview *(rec)*

You rarely create pods directly. Use higher level controllers instead.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-desired-state

- *official*: [Workloads](https://kubernetes.io/docs/concepts/workloads/)

### Deployments *(rec)*

Declare how many replicas you want and let Kubernetes handle rolling updates and rollbacks.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-what-is-deployment

### ReplicaSets

The object under a Deployment that keeps the right number of pods alive.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-replicaset

### StatefulSets

For apps that need stable names and storage, such as databases.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-statefulset

### DaemonSets

Run one pod on every node, for logging or monitoring agents.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-daemonset

### Jobs and CronJobs

Run tasks to completion or on a schedule.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-job

### Rolling updates

Replace pods gradually and roll back fast if something breaks.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-rolling-updates

## 8. Services and Networking

### Overview *(rec)*

Give pods stable addresses and expose them to users.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-why-services

- *official*: [Services and networking](https://kubernetes.io/docs/concepts/services-networking/)

### ClusterIP

An internal virtual IP and DNS name for a group of pods.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-clusterip

### NodePort and LoadBalancer

Expose a service outside the cluster directly or through a cloud load balancer.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-nodeport

### Ingress *(rec)*

Route HTTP and HTTPS traffic by host and path to many services behind one entry point.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-what-is-ingress

### Gateway API

The newer, more expressive successor to Ingress for traffic routing.

### DNS and CoreDNS

Every service gets a name. Learn how lookups resolve inside the cluster.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-coredns

### Network policies

Firewall rules that decide which pods can talk to each other.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-network-policies

### CNI plugins *(opt)*

Calico, Cilium and Flannel provide the pod network.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-cni

## 9. Configuration

### Overview *(rec)*

Keep config and secrets out of images.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-configmap-vs-secret

- *official*: [Configuration](https://kubernetes.io/docs/concepts/configuration/)

### ConfigMaps

Plain configuration injected as environment variables or files.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-configmap

### Secrets

Sensitive values for pods. Remember that by default they are only base64 encoded.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-secrets

### External secrets

Sync secrets from Vault or a cloud secret manager instead of storing them in Git.

### Namespaces

Split a cluster into logical areas for teams or environments.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-namespaces

### Resource quotas

Limit how much each namespace can consume.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-resourcequota

## 10. Storage

### Overview *(rec)*

Pods are temporary. Learn how to keep data.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-stateful-storage-concepts

- *official*: [Storage](https://kubernetes.io/docs/concepts/storage/)

### Volumes

Mount storage into a pod, from simple temporary folders to cloud disks.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-volumes

### PersistentVolumes and Claims

Request storage with a claim and let the cluster bind it to a volume.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-persistent-volume-claim-pvc

### StorageClasses

Describe types of storage and enable dynamic provisioning.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-storageclass

### CSI drivers

The standard plugin interface for storage providers.

### Backups and snapshots

Protect stateful data with volume snapshots and external backups.

### More

#### checkpoint

Checkpoint: Real apps. You can now deploy a web app with config, storage and a public route.

## 11. Scheduling and Scaling

### Overview *(rec)*

Place pods well and grow with demand.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-pod-scheduling-basics

- *official*: [Scheduling](https://kubernetes.io/docs/concepts/scheduling-eviction/)

### Node selectors and affinity

Steer pods toward or away from certain nodes.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-node-affinity

### Taints and tolerations

Keep general pods off special nodes unless they opt in.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-taints

### Horizontal Pod Autoscaler *(rec)*

Add or remove replicas based on CPU or custom metrics.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-horizontal-pod-autoscaler-hpa

### Vertical Pod Autoscaler

Adjust requests and limits based on observed usage.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-vertical-pod-autoscaler-concept

### Cluster autoscaling

Add nodes when pods cannot be scheduled, and remove them when idle. Karpenter is a popular option.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-cluster-autoscaler-concept

### Pod disruption budgets

Keep enough replicas up during upgrades and drains.

## 12. Security

### Overview *(rec)*

A default cluster is not locked down. Learn the main controls.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-security-context

- *official*: [Security](https://kubernetes.io/docs/concepts/security/)

### RBAC

Roles and bindings define who can do what to which resources.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-rbac

### Service accounts

Identities for pods when they call the API or cloud services.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-service-accounts

### Pod security standards

Baseline and restricted profiles that block risky pod settings.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-pod-security-standards

### Image security

Scan images, sign them and only allow trusted registries.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/docker-image-vulnerability-scanning

### Policy engines

Kyverno and OPA Gatekeeper enforce rules at admission time.

### Runtime security *(opt)*

Tools such as Falco watch for suspicious behaviour inside running containers.

## 13. Packaging and GitOps

### Overview *(rec)*

Manage many manifests without copy and paste.

### Helm *(rec)*

The package manager for Kubernetes. Charts bundle templates and values.

- *official*: [Helm](https://helm.sh/docs/)

### Kustomize *(alt)*

Overlay based customisation built into kubectl.

- *official*: [Kustomize](https://kustomize.io/)

### Argo CD *(rec)*

Keeps the cluster in sync with a Git repository.

- *official*: [Argo CD](https://argo-cd.readthedocs.io/)

### Flux *(alt)*

Another CNCF GitOps tool with a controller based design.

### Operators and CRDs

Extend Kubernetes with custom resources and controllers that manage complex apps.

## 14. Observability

### Overview *(rec)*

See what your cluster and apps are doing.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-monitoring-kubernetes

### Metrics

Prometheus scrapes metrics and Grafana draws dashboards.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-kubectl-top

- *official*: [Prometheus](https://prometheus.io/docs/)

### Logging

Collect container logs centrally with tools like Fluent Bit and Loki.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-kubectl-logs

### Tracing

Follow requests across services with OpenTelemetry.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-what-is-distributed-tracing

### Events and debugging

Use describe, events and ephemeral debug containers to find problems.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-events

### Alerting

Page on symptoms users feel, not on every noisy metric.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/monitoring-logging-alertmanager

## 15. Troubleshooting

### Overview *(rec)*

Read the common failure states and fix them fast.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-debugging-pods

### Pending pods

Pods that cannot be scheduled, usually for lack of resources.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-pending-pods

### CrashLoopBackOff

A container that keeps crashing right after it starts.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-crashloopbackoff

### ImagePullBackOff

Kubernetes cannot pull the image from the registry.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-imagepullbackoff

### OOMKilled

A container killed for using more memory than its limit.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-oomkilled

### Node not ready

A node the control plane can no longer trust to run pods.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-node-not-ready

### Service not reachable

Traffic that never reaches the pods behind a service.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-service-not-reachable

## 16. Operations

### Overview *(opt)*

Keep clusters healthy over time.

### Managed Kubernetes

EKS, GKE and AKS run the control plane for you.

Lesson: https://algorithmxlr8.io/devops/engineering/home/topic/aws-eks

### Upgrades

Plan version upgrades regularly because old versions lose support quickly.

### Cost control

Right size requests, use spot nodes and track spend per namespace.

### Multi cluster

Run several clusters for isolation or regions and manage them consistently.

### Service mesh

Istio or Linkerd add mutual TLS and traffic shaping between services.

Lesson: https://algorithmxlr8.io/hld/topic/service-mesh

### More

#### checkpoint

Checkpoint: Cluster operator. You can now secure, scale, observe and upgrade a cluster with GitOps.

## FAQ

**Should I learn Docker before Kubernetes?**

Yes. Kubernetes runs container images, so you should be able to build and run them first. Spend a couple of weeks on Docker and then come back here.

**How long does it take to learn Kubernetes?**

The core objects take about a month of regular practice. Production topics such as security, autoscaling and upgrades take several more months of hands on work.

**Do I need to run my own cluster?**

Not for learning. Use kind, minikube or k3d locally. At work most teams use a managed service such as EKS, GKE or AKS so they do not have to operate the control plane.

**Is Kubernetes overkill for my project?**

Often yes. For a few services a managed container platform or a single VM with Compose is simpler. Kubernetes pays off when you have many services, many teams or strict scaling needs.

## Related roadmaps

- [docker](docker.md)
- [devops](devops.md)
- [aws](aws.md)

