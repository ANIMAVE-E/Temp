# Container Security

*AI Engineer › Security › Infrastructure Security* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/security/container-security

Dependency Security covered in the previous lesson checked the packages inside your application. This lesson covers Container Security. It is about the box those packages run in. A container image holds your code and its operating system packages and the container runtime decides how much of the host machine that box can touch.

![An application running inside an isolated containerized environment container security keeping that isolation genuinely intact and trustworthy a contained application that cannot reach beyond its own isolated boundary](../images/container-security/1785977825298-716673736.png)

*This is exactly what container security provides: keeping an application's isolation boundary genuinely intact so it cannot reach beyond it.*

---

## 1. Introduction

### 1.1 What is it?

Container Security is the set of practices that keep a container image clean and keep a running container limited to what it actually needs. It covers how you build the image and how you configure the container at run time and how you watch it while it runs. The goal is simple. If an attacker takes over the app inside the container they should stay stuck inside it.

### 1.2 Why does it exist?

Containers are not virtual machines. A virtual machine has its own kernel. Containers on one host all share the host's Linux kernel and are separated only by kernel features such as namespaces cgroups and capabilities. Those features are strong when configured well and easy to weaken by accident. One flag such as --privileged or one mounted Docker socket can turn a container into a door to the whole host. Container Security exists to keep that boundary strong.

### 1.3 Why should you learn it?

Almost every AI service is shipped as a container. Model servers RAG APIs and agent workers all run in Docker or Kubernetes. AI containers also carry extra risk. They often hold API keys for model providers and they sometimes run code written by an LLM. Knowing how to lock a container down is part of shipping any AI system safely.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Think of a hostel. Every student gets a room with a lock but the building has one shared water tank and one electricity line. A careful warden gives each student only a room key. A careless warden hands one student the master key to the meter room because it was easier that day. If that student turns out to be trouble the whole hostel suffers.
> 
> The shared building is the host kernel. Each room is a container. Running as root or in privileged mode is the master key.

### 2.2 Business problem

> 💡 **Business problem**
> 
> In February 2018 the cloud security firm RedLock reported that attackers had found a Tesla Kubernetes admin console with no password. From there they started containers that mined cryptocurrency inside Tesla's cloud account and a pod in that cluster exposed AWS credentials. Nothing exotic was needed. An open console and over powered workloads were enough. Basic container and cluster hardening would have stopped it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Dependency Security reduces the number of known bugs inside the box. It never reaches zero. New bugs appear and an AI agent may run code you did not review. Container Security is needed because you must plan for the day the app is compromised and make sure the damage stops at the container wall.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Image | A read only template that holds the app code and its OS packages |
| Container runtime | The software such as containerd and runc that starts containers from images |
| Namespace | A Linux kernel feature that gives a container its own view of processes network and files |
| cgroup | A kernel feature that limits CPU memory and process count for a container |
| Capability | One slice of root power such as NET_ADMIN or SYS_ADMIN that can be granted or dropped |
| seccomp | A filter that blocks risky system calls from inside the container |
| Privileged container | A container started with almost every capability and host device access |
| Container escape | A bug or misconfiguration that lets a process break out and act on the host |

### 3.2 Fundamental principles

Four principles guide container hardening. Build small images so there is less to attack. Run as a non-root user with every capability dropped unless one is truly needed. Make the filesystem read only and give the container only the network access and mounts it needs. Treat the image as untrusted until a scanner has checked it.

![Dependency Security covered in the previous lesson checking the code running inside a container compared with Container Security protecting the isolated environment that code actually runs within](../images/container-security/1785977827368-144250762.png)

*This comparison shows exactly how container security addresses the environment itself distinct from the code running inside it.*

### 3.3 Important components

- **Image layer.** Minimal base image pinned to a version and scanned with Trivy or Grype.
- **Build layer.** No secrets in ENV or ARG and a non-root USER set in the Dockerfile.
- **Runtime layer.** Dropped capabilities a read only root filesystem no privileged mode and resource limits.
- **Orchestrator layer.** Kubernetes Pod Security Standards network policies and service accounts with minimal rights.
- **Detection layer.** Runtime monitoring such as Falco that alerts on shells spawned in containers or unexpected file writes.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Pick a small base image such as python:3.12-slim and pin its version.
> - Build the image with a non-root user and without any secrets in its layers.
> - Scan the built image for vulnerable OS and language packages and fail the build on serious findings.
> - Run the container with all capabilities dropped a read only filesystem and CPU and memory limits.
> - Watch running containers for unusual behaviour and rebuild images regularly to pick up patched packages.

### 4.2 Internal processing

Inside the kernel a container is just a group of normal processes. Namespaces hide other processes and network interfaces from them. cgroups cap how much memory and CPU they can use. Capabilities and seccomp decide which privileged actions the kernel will refuse. Root inside a container is still UID 0 to the host kernel unless user namespaces remap it. So when an app runs as root and a kernel or runtime bug appears the attacker starts the escape with root rights.

![An application runs inside a container isolated from the host system directly container security practices keeping that isolation boundary genuinely strong and intact checking if something running inside the container could escape its intended isolation boundary the host system and other containers staying fully protected if no a container escape compromising the host system or neighboring containers if yes](../images/container-security/1785977828932-719370624.png)

*This flow is exactly the practical process behind keeping a container's isolation boundary genuinely trustworthy.*

### 4.3 Data flow

Follow one request. A user call reaches the API container through the network the orchestrator allows. The app reads its model and config from mounts that are read only. Secrets come in at run time from a secret store instead of being stored in the image. Any temporary files go to a small tmpfs. If the app is hijacked the attacker finds no shell tools in a slim image and no write access and no extra capabilities to abuse.

![Why container security matters for genuine trustworthy isolation including a compromised application contained properly not being able to reach beyond its own boundary limiting the damage even if every other defense covered earlier somehow fails and applying least privilege covered throughout this course directly to how an application runs](../images/container-security/1785977830710-412996287.png)

*Recognizing these benefits together is exactly why container security matters as a genuine final containment layer.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The image is built in CI from a pinned base and scanned before it is pushed to a private registry. The orchestrator pulls only from that registry and admission rules reject pods that run as root or ask for privileged mode. Each container runs with its own service account and network policy so it can talk only to the services it needs. A runtime sensor watches every container and raises alerts on suspicious actions.

![A container getting configured with the minimum privileges it genuinely needs the container runtime enforcing that isolation boundary independently of the application itself a compromised application inside the container staying contained within its own boundary the host system and neighboring containers remaining fully protected](../images/container-security/1785977832329-450923280.png)

*This end-to-end view is exactly how container security enforces isolation independently of what happens inside the application itself.*

### 5.2 Component interaction

- Dependency Security in the previous lesson keeps the packages inside the image patched. Image scanners extend that to OS packages.
- Tool Permission and Sandboxing in Module 6 relies on hardened containers or microVMs to run code that an LLM writes.
- Supply Chain Security in the next lesson makes sure the image you run is the exact image your pipeline built.

### 5.3 Scalability considerations

Hardening rules scale well because they are configuration. You write a secure base image and a pod template once and every service reuses them. In Kubernetes the built in Pod Security Admission can enforce the restricted profile on a whole namespace so new services cannot skip the rules.

### 5.4 Where it fits in production

Container security touches three stages. At build time you choose the base image and the user. At deploy time the orchestrator applies the security context and admission rules. At run time monitoring watches what the container actually does.

---

## 6. Examples

### 6.1 Beginner example

Here is a Dockerfile for a small FastAPI model service that runs as a non-root user. Below it is a docker run command that drops every capability and makes the filesystem read only with a small writable tmpfs for temporary files.

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
RUN useradd --create-home --uid 10001 appuser
USER 10001
EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
```

```bash
docker build -t rag-api:1.4.2 .

docker run --rm -p 8000:8000 \
  --read-only --tmpfs /tmp \
  --cap-drop ALL \
  --security-opt no-new-privileges:true \
  --memory 2g --pids-limit 256 \
  rag-api:1.4.2
```

### 6.2 Intermediate example

In Kubernetes the same rules go into the pod security context. This spec runs as a non-root user and blocks privilege escalation and drops all capabilities. It also sets memory and CPU limits and uses the default seccomp profile. The Trivy command scans the image and exits with code 1 on high or critical findings so CI can block the release.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: rag-api
spec:
  automountServiceAccountToken: false
  securityContext:
    runAsNonRoot: true
    runAsUser: 10001
    seccompProfile:
      type: RuntimeDefault
  containers:
    - name: api
      image: registry.example.com/rag-api:1.4.2
      securityContext:
        allowPrivilegeEscalation: false
        readOnlyRootFilesystem: true
        capabilities:
          drop: ["ALL"]
      resources:
        limits:
          memory: "2Gi"
          cpu: "1"
      volumeMounts:
        - name: tmp
          mountPath: /tmp
  volumes:
    - name: tmp
      emptyDir: {}
```

```bash
trivy image --severity HIGH,CRITICAL --exit-code 1 rag-api:1.4.2
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> In January 2024 Snyk disclosed a set of container escape bugs called Leaky Vessels. The most serious was CVE-2024-21626 in runc versions up to 1.1.11. A crafted image or Dockerfile could get a handle to the host filesystem through a leaked file descriptor. The fix shipped in runc 1.1.12. Teams that patched their hosts quickly and ran only images from their own scanned registry were protected twice. Teams that let anyone pull any public image onto shared build machines had to audit everything.

---

## 7. Code Implementation

### 7.1 Complete implementation

The program below is a small offline linter. It reads a Dockerfile and a runtime config and reports the most common container mistakes ranked by severity. Real tools such as Hadolint Trivy config scanning and Kubernetes admission controllers apply many more rules in the same way.

```python
DOCKERFILE = """
FROM python:latest
WORKDIR /app
COPY . .
ENV HF_TOKEN=hf_example_not_real
RUN pip install -r requirements.txt
CMD ["uvicorn", "main:app", "--host", "0.0.0.0"]
"""

RUN_CONFIG = {
    "privileged": True,
    "cap_add": ["SYS_ADMIN"],
    "read_only_rootfs": False,
    "volumes": ["/var/run/docker.sock:/var/run/docker.sock"],
    "memory_limit": None,
}

SECRET_WORDS = ("TOKEN", "SECRET", "PASSWORD", "API_KEY")


def check_dockerfile(text):
    findings = []
    lines = [line.strip() for line in text.strip().splitlines()]
    base = next(line.split()[1] for line in lines if line.startswith("FROM"))
    if ":" not in base or base.endswith(":latest"):
        findings.append(("MEDIUM", f"base image {base} is not pinned to a version"))
    if not any(line.startswith("USER") and "root" not in line for line in lines):
        findings.append(("HIGH", "no non-root USER instruction so the app runs as root"))
    for line in lines:
        if line.startswith(("ENV", "ARG")) and any(w in line.upper() for w in SECRET_WORDS):
            findings.append(("HIGH", f"secret baked into image layer: {line.split('=')[0]}"))
    return findings


def check_runtime(cfg):
    findings = []
    if cfg.get("privileged"):
        findings.append(("CRITICAL", "privileged mode gives the container almost full host access"))
    for cap in cfg.get("cap_add", []):
        findings.append(("HIGH", f"extra Linux capability added: {cap}"))
    if any("docker.sock" in v for v in cfg.get("volumes", [])):
        findings.append(("CRITICAL", "Docker socket mounted so the container can control the host"))
    if not cfg.get("read_only_rootfs"):
        findings.append(("LOW", "root filesystem is writable"))
    if not cfg.get("memory_limit"):
        findings.append(("MEDIUM", "no memory limit so one container can starve the host"))
    return findings


if __name__ == "__main__":
    order = {"CRITICAL": 0, "HIGH": 1, "MEDIUM": 2, "LOW": 3}
    results = check_dockerfile(DOCKERFILE) + check_runtime(RUN_CONFIG)
    for severity, message in sorted(results, key=lambda r: order[r[0]]):
        print(f"{severity:<8} {message}")
    blocking = [r for r in results if r[0] in ("CRITICAL", "HIGH")]
    print(f"{len(results)} findings, {len(blocking)} block the deploy")
```

Running the file prints this output.

```text
CRITICAL privileged mode gives the container almost full host access
CRITICAL Docker socket mounted so the container can control the host
HIGH     no non-root USER instruction so the app runs as root
HIGH     secret baked into image layer: ENV HF_TOKEN
HIGH     extra Linux capability added: SYS_ADMIN
MEDIUM   base image python:latest is not pinned to a version
MEDIUM   no memory limit so one container can starve the host
LOW      root filesystem is writable
8 findings, 5 block the deploy
```

### 7.2 Code explanation

- check_dockerfile flags an unpinned base image and a missing non-root USER and secrets stored in ENV or ARG. Anything set with ENV stays in the image layers and anyone who can pull the image can read it.
- check_runtime flags privileged mode and added capabilities and a mounted Docker socket and a writable root filesystem and a missing memory limit.
- Mounting /var/run/docker.sock is rated critical because a process that can talk to the Docker daemon can start a new privileged container and take over the host.
- Findings rated critical or high block the deploy. The rest are reported for later cleanup.

### 7.3 Best coding practices

- Use slim or distroless base images and pin them to a version or digest.
- Add a USER instruction with a fixed numeric UID and never run the app as root.
- Pass secrets at run time through a secret manager or a build secret mount. Never put them in ENV or ARG.
- Drop all capabilities and add back only the ones a specific feature needs.
- Use multi stage builds so compilers and build tools never reach the final image.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- **Trivy** and **Grype** scan images for vulnerable OS and language packages.
- **Hadolint** lints Dockerfiles for bad practices.
- **Docker Scout** shows image vulnerabilities inside the Docker toolchain.
- **Falco** watches system calls at run time and alerts on suspicious container behaviour.

### 8.2 Frameworks

On Kubernetes the main built in controls are the Pod Security Standards with their privileged baseline and restricted profiles. Pod Security Admission enforces them per namespace. Policy engines such as Kyverno and OPA Gatekeeper let you write custom rules such as only allowing images from your own registry. The CIS Docker and Kubernetes benchmarks give a checklist that tools such as kube-bench can test.

### 8.3 Tools

When a normal container boundary is not enough you can add a stronger sandbox. gVisor from Google runs a user space kernel between the container and the host. Kata Containers and AWS Firecracker run each workload in a lightweight virtual machine. These are common choices for running code that an LLM generated because that code is untrusted by definition.

### 8.4 When to use each

Use a non-root user and dropped capabilities and image scanning for every service. Add Kubernetes admission rules once you have more than a few services. Use gVisor or a microVM sandbox when the container will run untrusted code such as user uploads or code from an AI agent.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Limits the damage of a compromised app to one container.
- Smaller images mean fewer packages to patch and fewer tools for an attacker.
- Rules are written once as configuration and reused across every service.
- Resource limits also protect the host from runaway processes such as a model that leaks memory.

### 9.2 Drawbacks

- Containers share the host kernel so a kernel bug can still break isolation. Strong sandboxes cost more CPU and memory.
- Tight settings can break apps that write to unexpected paths or need a capability.
- GPU workloads need device access which widens the attack surface compared to CPU only containers.
- Images go stale. A secure image built six months ago now has known vulnerable packages.

### 9.3 Trade-offs

The trade-off is isolation against convenience and cost. Plain containers are cheap and fast. gVisor and microVMs give stronger isolation with some performance overhead. Most teams use hardened plain containers for their own trusted code and keep the heavier sandboxes for untrusted code.

### 9.4 Common mistakes

- Running as root because the base image defaults to it.
- Using --privileged or mounting the Docker socket to fix a permission error.
- Putting an OpenAI key or a Hugging Face token in an ENV line in the Dockerfile.
- Using the latest tag so the base image changes silently between builds.
- Assuming a container is as isolated as a virtual machine.

---

## 10. Best Practices

### 10.1 Industry standards

Widely used baselines include the CIS Docker and Kubernetes benchmarks and the Kubernetes restricted Pod Security Standard. The restricted profile requires running as non-root and blocks privilege escalation. It also requires dropping all capabilities and using the RuntimeDefault seccomp profile.

### 10.2 Optimization techniques

Shrink the image first because every removed package is one less thing to patch. Multi stage builds and distroless or slim bases often cut image size by a large factor. Rebuild images on a schedule so patched base layers are picked up even when your code has not changed.

### 10.3 Performance recommendations

Seccomp profiles and dropped capabilities add almost no runtime cost. Read only filesystems need a small tmpfs for temporary files. gVisor and microVM sandboxes do add overhead so measure the latency on your own workload before switching.

---

## 11. Real Company Usage

### 11.1 Kubernetes Pod Security Standards

The Kubernetes project defines three Pod Security Standards. Privileged is unrestricted. Baseline blocks known privilege escalations. Restricted follows current hardening best practice. The built in Pod Security Admission controller enforces them per namespace.

### 11.2 Google gVisor

Google open sourced gVisor in 2018. It intercepts system calls in a user space kernel so the container never talks to the host kernel directly. Google uses it in GKE Sandbox to isolate untrusted workloads.

### 11.3 AWS Firecracker

AWS open sourced Firecracker in 2018. It starts lightweight virtual machines in a fraction of a second and powers AWS Lambda and AWS Fargate. Several AI code execution sandbox services also run on Firecracker microVMs.

### 11.4 runc CVE-2019-5736

This 2019 bug let a malicious container overwrite the host runc binary and gain root on the host. The attack was much harder when the container did not run as root which is one of the clearest arguments for non-root containers.

### 11.5 Leaky Vessels CVE-2024-21626

Disclosed by Snyk in January 2024 this runc bug allowed container escape through a leaked file descriptor. It was fixed in runc 1.1.12 and showed why host runtimes must be patched as carefully as application packages.

### 11.6 Tesla Kubernetes cryptojacking

In 2018 attackers used an unprotected Tesla Kubernetes console to run cryptocurrency mining containers and found cloud credentials in the cluster. It remains a standard example of cluster level misconfiguration.

### 11.7 Production architecture

A typical production architecture has a private registry that only accepts scanned images. CI builds slim non-root images with pinned bases. Kubernetes enforces the restricted Pod Security Standard and network policies. Falco or a similar sensor watches runtime behaviour. Untrusted code such as agent generated scripts runs in a separate gVisor or microVM pool with no network access to internal services.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Harden the container for a small FastAPI model service and prove each control works.

### 12.2 Step-by-step implementation

1. Write a Dockerfile on python:3.12-slim with a non-root user as in section 6.1.
2. Run Hadolint on the Dockerfile and Trivy on the built image and fix every high finding.
3. Start the container with --read-only and --cap-drop ALL and confirm the API still works.
4. Exec into the container and try to write to /app and to read /etc/shadow. Both should fail.
5. Extend the linter from section 7 with one new rule such as flagging --network host.

### 12.3 Production-ready approach

A production-ready approach builds slim pinned non-root images in CI and scans them before push. It enforces the restricted pod profile with admission control and rebuilds images on a schedule. It monitors runtime behaviour and isolates untrusted code in a stronger sandbox.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a container that works in development as root and crashes in production when run as non-root because the app writes logs or a model cache into a folder owned by root. Fix it by setting ownership in the Dockerfile and by sending caches such as HF_HOME to a writable mounted path.

### 13.2 Debugging techniques

When a hardened container fails read the exact error first. Permission denied usually means a path needs a writable volume. Operation not permitted usually means a dropped capability or a seccomp block. Add back one specific permission at a time instead of switching to privileged mode.

### 13.3 Monitoring

Monitor for shells started inside containers and for writes to unexpected paths and outbound connections to unknown hosts. Falco ships rules for many of these patterns. A sudden CPU spike in an API container can also mean cryptomining.

### 13.4 Logging

Log image digests for every deployment so you know exactly which image was running when an incident happened. Keep orchestrator audit logs that record who changed a pod's security settings.

### 13.5 Security

Never mount the Docker socket into an app container and never give a pod cluster admin rights. Store model provider keys in a secret manager and inject them at run time. If an image ever contained a secret treat that secret as leaked and rotate it as covered in Secret Rotation.

### 13.6 Cost optimization

Hardening costs little and saves a lot. Resource limits also stop one runaway container from forcing you to scale up a whole node pool. Slim images pull faster and use less storage in the registry.

---

## 14. Summary

### 14.1 Key takeaways

- Containers share the host kernel so isolation depends on correct configuration.
- Run as non-root with dropped capabilities a read only filesystem and resource limits.
- Keep secrets out of images and scan every image before deploy.
- Use gVisor or microVMs for untrusted code such as LLM generated scripts.

### 14.2 Important points to remember

- Never use --privileged or mount the Docker socket in app containers.
- Pin base images and rebuild them regularly.
- Enforce the rules with Kubernetes admission control so new services cannot skip them.
- The next lesson covers Supply Chain Security which protects the whole path code takes from commit to production.

### 14.3 Quick revision

Container Security keeps a compromised app trapped inside its container by building small clean images and running them as non-root with minimal capabilities and enforcing those rules in the orchestrator. The next lesson covers Supply Chain Security.

