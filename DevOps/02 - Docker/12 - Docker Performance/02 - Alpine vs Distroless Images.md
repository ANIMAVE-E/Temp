# Alpine vs Distroless Images

*Docker › Docker Performance*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/docker-alpine-vs-distroless-images

Charvi was the SRE at a healthtech company in Chennai whose booking platform served about 2,000 clinics. After a push to shrink images, the team lead sent a one line message: "Move everything to Alpine." Charvi started with the Python reports service. The image dropped from 212 MB to 141 MB, which looked great on the pull request.

Then CI got slow. The build went from 2 minutes to 17, because two packages in `requirements.txt` had no wheels built for Alpine's musl libc, so pip compiled them from source with gcc on every clean build. A week later the Go appointments service moved to a distroless image instead, just 14 MB. At 11:40 PM on a Sunday, during a payment callback incident, the on call engineer typed `docker exec -it appointments sh` and got an error. There was no shell. Twenty minutes went into working out how to look inside a container that had no tools at all.

Both images were small. They were small in completely different ways, and the team had picked them without knowing the difference.

![Map of this topic. A black header node labelled Alpine vs Distroless Images points to a dashed box with six parts. Top row: two kinds of small, tiny distro versus no distro, in yellow. Alpine in practice, apk, musl and BusyBox. Distroless in practice, static, python3 and nonroot. Bottom row: debugging with no shell, debug tags and kubectl debug, in yellow. Choosing per service, a simple decision path. Interview questions, what they really ask, in grey.](../images/docker-alpine-vs-distroless-images/1796028502566-920175878.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. Two Different Ways to Be Small

> 💡 **In one line**
> 
> Alpine is a complete but tiny Linux distribution built on musl libc and BusyBox, with a shell and the apk package manager, while distroless images contain only your app's runtime dependencies on glibc, with no shell and no package manager at all.

**Alpine Linux** is a real distribution. It is small because it uses **musl** instead of glibc as its C library and **BusyBox**, one binary that provides `sh`, `ls`, `wget` and dozens of other tools. You can install more with `apk`.

**Distroless** images, maintained by Google under `gcr.io/distroless`, are built from Debian packages but strip out everything an app does not need to run. You get glibc, CA certificates, timezone data, a `/etc/passwd` with root and nonroot users, and for language images the runtime itself. There is no `sh`, no `apt` and no `ls`.

![Two rows comparing the images. First row, Alpine: a white node, Alpine base with musl libc and a BusyBox shell. A yellow node, apk package manager, add tools any time. A black node, your app on about an 8 MB base. Second row, distroless: a white node, distroless base with glibc, CA certificates and tzdata. A yellow node, nothing else, no shell and no apk or apt. A black node, your app on about 2 MB for the static image.](../images/docker-alpine-vs-distroless-images/1796028503507-596152432.png)

*Alpine keeps a tiny operating system. Distroless keeps no operating system tools at all.*

---

## 2. What Is Inside Each One

|  | Alpine | Distroless | Debian slim |
|---|---|---|---|
| C library | musl | glibc | glibc |
| Shell | BusyBox sh | None (debug tags add BusyBox) | bash and sh |
| Package manager | apk | None | apt |
| Base size, uncompressed | about 8 MB | about 2 MB (static) to 20 MB (base) | about 75 MB |
| Default user | root | root, or UID 65532 with :nonroot tags | root |
| Scanner support | Reads the apk database | Reads the Debian package lists it ships | Reads the dpkg database |
| Best fit | Small images where you want a shell | Production images of compiled or runtime apps | Anything where compatibility matters most |

Sizes are approximate for linux/amd64 and change with each release. Both Alpine and distroless are scanned by tools like Trivy and Grype, so moving to either one does not hide vulnerabilities, it simply leaves fewer packages to have them.

---

## 3. Alpine in Practice

Here is the reports service on Alpine. The pattern is normal Dockerfile work, with `apk` instead of `apt`.

```dockerfile
FROM python:3.12-alpine
RUN apk add --no-cache libpq \
    && adduser -D -u 10001 app
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY src ./src
USER 10001
CMD ["python", "-m", "src.reports"]
```

*`apk add --no-cache` installs without keeping the package index, so no cleanup step is needed. `adduser -D` creates a user with no password.*

The trap is the C library. Python wheels, Node.js native addons and some JVM tools are often built for glibc. pip looks for `musllinux` wheels on Alpine, and if a package does not publish one, pip builds it from source. That needs `gcc`, `musl-dev` and headers, usually through `apk add build-base` in a build stage, and it can take many minutes. That compile step was where Charvi's 17 minutes went.

```plaintext
Collecting clinicpdf-native==1.4.0
  Downloading clinicpdf_native-1.4.0.tar.gz (2.1 MB)
  Installing build dependencies ... done
  Getting requirements to build wheel ... done
Building wheels for collected packages: clinicpdf-native
  Building wheel for clinicpdf-native (pyproject.toml) ... done
```

*A pip log for an internal package that publishes only source. The same happens for any package with no matching wheel. The words tar.gz and Building wheel mean compiling from source.*

> **Note**
> 
> Older Alpine releases also had DNS resolver differences from glibc that surprised Kubernetes users. Recent musl versions fixed the biggest gap, but test DNS heavy services properly before switching.

---

## 4. Distroless in Practice

Distroless shines for compiled languages. A Go binary built with `CGO_ENABLED=0` needs no C library at all, so the `static` image is enough.

```dockerfile
FROM golang:1.25 AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/appointments ./cmd/appointments

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /out/appointments /appointments
USER 65532:65532
EXPOSE 8080
ENTRYPOINT ["/appointments"]
```

*The :nonroot tag runs as UID 65532. ENTRYPOINT uses the exec form because there is no shell to run a string command.*

For interpreted languages there are runtime images such as `python3`, `java` and `nodejs` variants. The documented pattern for Python builds a virtual environment on the matching Debian release and copies it across.

```dockerfile
FROM debian:12-slim AS build
RUN apt-get update \
    && apt-get install -y --no-install-recommends python3-venv \
    && rm -rf /var/lib/apt/lists/* \
    && python3 -m venv /venv
COPY requirements.txt /requirements.txt
RUN /venv/bin/pip install --no-cache-dir -r /requirements.txt

FROM gcr.io/distroless/python3-debian12:nonroot
COPY --from=build /venv /venv
COPY src /app/src
WORKDIR /app
ENTRYPOINT ["/venv/bin/python3", "-m", "src.reports"]
```

*The build stage and the runtime share Debian 12's Python, so the venv's links still point at a real interpreter. Newer Debian releases get their own image suffix; keep both stages on the same one.*

Because the build stage uses glibc, pip downloads normal `manylinux` wheels, so nothing compiles from source.

---

## 5. Debugging a Container With No Shell

This is the price of distroless. On Docker Engine 27 the familiar command fails like this:

```bash
docker exec -it appointments sh
```

```plaintext
OCI runtime exec failed: exec failed: unable to start container process: exec: "sh": executable file not found in $PATH: unknown
```

You have three good options, and none of them means adding a shell to production.

- **Borrow namespaces with a tools container:** a second container joins the app's process and network namespaces, bringing its own tools.
- **Use a debug tag:** every distroless image has a `:debug` variant with a BusyBox shell. Use it in staging to reproduce issues, not as the production image.
- **Use kubectl debug in Kubernetes:** it adds an ephemeral container to the running pod with the image you choose.

```bash
docker run --rm -it --pid=container:appointments --network=container:appointments busybox:1.37 sh
ps
wget -qO- http://localhost:8080/healthz
```

*Inside the busybox shell, ps shows the app's processes and localhost is the app's own network.*

```plaintext
PID   USER     TIME  COMMAND
    1 65532     0:41 /appointments
   14 root      0:00 sh
   20 root      0:00 ps
{"status":"ok","db":"ok","queue":"degraded"}
```

```bash
kubectl debug -it pod/appointments-7d9c6f8b5-x2k4q --image=busybox:1.37 --target=app -- sh
```

*--target shares the process namespace of the container named app, so you can see its processes.*

---

## 6. Choosing Per Service

There is no single winner. The right choice depends on the language and how the team debugs.

![Decision path from top to bottom. First decision, static binary, Go or Rust with no cgo? If yes, a black node, distroless static with the nonroot tag. If no, second decision, need a shell at run time? If yes, a yellow node, Alpine, if musl works for you. If no, third decision, is there a distroless image for your runtime? If yes, a yellow node, distroless runtime such as java, python3 or nodejs. If no, a white node, slim Debian, the safe default.](../images/docker-alpine-vs-distroless-images/1796028504191-130172052.png)

*A quick way to pick a base for each service instead of one rule for all.*

| Workload | Usual choice | Why |
|---|---|---|
| Go or Rust static binary | distroless static nonroot | Smallest, nothing to exploit, no libc needed |
| Java service | distroless java or a slim JRE image | glibc compatibility and a fixed runtime |
| Python with native packages | Debian slim or distroless python3 | manylinux wheels install without compiling |
| Small tools, cron jobs, sidecars | Alpine | Tiny and still has a shell for scripts |
| Anything you are unsure about | Debian slim | Fewest surprises, easy to debug |

---

## 7. Charvi's Fix

1. **Rolled the reports service back from Alpine** and moved it to a two stage build on `python3-debian12:nonroot`. CI went back to 2 minutes and the image settled at 151 MB.
2. **Kept the Go appointments service on distroless static**, now with the `:nonroot` tag, at 14 MB.
3. **Moved the small backup cron job to Alpine**, because it runs shell scripts and needs `pg_dump` from apk.
4. **Wrote a debug runbook** with the `--pid=container:` command and the `kubectl debug` line, and pinned a `busybox` tag in the internal registry.
5. **Added a CI check** that fails if a production Dockerfile uses a `:debug` tag.

A month later the payment callback queue misbehaved again at night. This time the engineer on call ran the runbook command, saw the `queue: degraded` health response within two minutes, and restarted the consumer. Nobody tried to install a shell in production.

> 💡 **What changed**
> 
> Charvi stopped treating small as one property. Alpine is small with a toolbox, distroless is small with no toolbox, and slim is a little bigger with full compatibility. Picking per service, and planning how to debug the no toolbox images, removed both the slow builds and the 11 PM panic.

---

## 8. Myths and Mistakes

**✅ Pros**

- Reality: distroless images are scanned like any other, and they simply contain fewer packages.
- Reality: Alpine's musl libc can cause slow builds or subtle differences for glibc built software.
- Reality: distroless can be debugged well with shared namespaces, debug tags and kubectl debug.

**❌ Cons**

- Myth: distroless images cannot have any vulnerabilities.
- Myth: Alpine is a drop in replacement for every Debian based image.
- Myth: you cannot debug a container that has no shell.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Moving Python services to Alpine without checking wheels | pip compiles packages and builds get slow | Check for musllinux wheels or stay on glibc |
| Using CMD in shell form on distroless | The container fails because there is no /bin/sh | Use the exec form with a JSON array |
| Shipping the :debug tag to production | A shell is back for any attacker | Use debug tags only in staging or for local reproduction |
| Building with cgo and running on static | The binary cannot find libc at start up | Set CGO_ENABLED=0 or use the base or cc variant |
| Mixing Debian releases between stages | Copied venvs or libraries point at missing files | Keep build and runtime on the same release |

---

## 9. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the difference between Alpine and distroless? | Alpine is a tiny distro with musl, shell and apk; distroless has only runtime files on glibc |
| Why can Alpine slow down Python builds? | No musllinux wheel for some packages, so pip compiles from source |
| How do you debug a distroless container? | Shared PID and network namespaces, :debug tags in staging, kubectl debug ephemeral containers |
| Which image would you use for a Go service? | distroless static nonroot with CGO_ENABLED=0 |
| Does distroless remove the need for scanning? | No, it reduces packages, but scanners still find CVEs in what remains |

#### A weak answer and a strong one

> Distroless is better than Alpine because it is smaller and more secure.

> They are small in different ways. Alpine is a full tiny distro on musl with a shell and apk, which is handy for tools but can break or slow down glibc built software. Distroless ships only the runtime on glibc with no shell, which is great for Go and Java services. I pick per service, use the nonroot tags, and debug distroless with kubectl debug or a container that shares the app's namespaces.

---

## 10. Try This Today

You need Docker and about 30 minutes. Everything here is free.

- **Compare the bases:** pull `alpine:3.22`, `debian:12-slim` and `gcr.io/distroless/static-debian12`, then compare sizes with `docker image ls`.
- **Feel the difference:** run `docker run --rm alpine:3.22 sh -c 'ls /bin | head'`, then try `docker run --rm gcr.io/distroless/static-debian12 sh` and read the error.
- **Build a Go hello world:** use the multi-stage Dockerfile from section 4 and check the final size.
- **Debug it:** start it with a name, then attach a `busybox` container with `--pid=container:` and run `ps`.

---

## 11. Key Takeaways

- Alpine is a tiny full distro on musl with BusyBox and apk; distroless keeps only runtime files on glibc with no shell.
- musl can force pip and npm to compile native code, so check wheels and addons before moving to Alpine.
- Distroless static with the nonroot tag is the natural home for Go and Rust binaries.
- Plan debugging for distroless: shared namespaces, :debug tags in staging and kubectl debug.
- Choose per service, and Debian slim stays a perfectly good default.
- Next up is **Resource Limits**, which shows how to cap a container's memory and CPU so one service cannot starve the rest of the host.
