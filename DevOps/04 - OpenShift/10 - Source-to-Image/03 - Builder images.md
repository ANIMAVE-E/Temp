# Builder images

*OpenShift › Source-to-Image*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-builder-images

Harsh ran the platform team at a logistics company in Gurugram. Twenty five Python services built on OpenShift with the standard Python builder. Every outgoing connection passed through a corporate proxy that inspected TLS traffic using the company's own root certificate, and the stock builder did not trust that certificate. So `pip install` failed with `CERTIFICATE_VERIFY_FAILED` on the very first build.

Each team found its own way around it. By the time Harsh looked, there were 18 different copies of a custom `.s2i/bin/assemble` script spread across repositories. Some downloaded the certificate at build time, a few simply turned off verification with `trusted-host`. Then security rotated the root certificate on a Saturday and 11 builds broke at once. Harsh spent six hours of a weekend patching scripts in repositories the platform team did not own. On Monday Harsh decided the fix belonged in one place: the builder image itself.

![Map of this topic. A black header node Builder images points to six parts. What a builder is, a runtime plus S2I scripts. From scratch, with s2i create and four scripts. Ready builders, the Red Hat UBI images. Test and publish, with Podman and Quay. Extend a builder, with the company CA and a pip mirror. And interview questions, what they really ask.](../images/openshift-builder-images/1796026616655-278402128.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Builder Image Is

> 💡 **In one line**
> 
> A builder image is a container image that holds a language runtime and build tools plus the S2I scripts assemble and run, with labels that tell S2I where those scripts are, so that it can turn source code of one kind into a runnable application image.

The earlier topics used builders as a black box. Here you open the box. A builder is not a special file format. It is a normal OCI image that follows a few conventions, which means you can inspect it with the usual tools, extend it with a Containerfile, or write one from nothing.

A good builder does three jobs. It installs dependencies the same way for every app. It sets safe defaults, like a non root user. And it carries company specific setup, like certificates and package mirrors, so application repositories do not have to.

> If every repository has the same workaround, the workaround belongs in the builder.

---

## 2. Builders You Already Have

Red Hat publishes S2I builders built on Universal Base Image (UBI). OpenShift installs image streams for many of them in the `openshift` project through the Cluster Samples Operator.

| Builder image | Language | What assemble does |
|---|---|---|
| ubi9/nodejs-20 | Node.js 20 | npm install, optional npm run build |
| ubi9/python-311 | Python 3.11 | pip install from requirements.txt, or Pipenv |
| ubi9/openjdk-21 | Java 21 | Maven build, then copies the JAR to the deployments folder |
| ubi9/go-toolset | Go | go build of the module |
| ubi9/nginx-124 | Static files | Copies files into the web root, applies nginx config |

```bash
oc get is nodejs python -n openshift
```

*Lists two builder image streams. Tags depend on your OpenShift version.*

```plaintext
NAME     IMAGE REPOSITORY                                                     TAGS                                          UPDATED
nodejs   image-registry.openshift-image-registry.svc:5000/openshift/nodejs   20-ubi9,20-ubi8,18-ubi9,18-ubi8 + 1 more...   3 days ago
python   image-registry.openshift-image-registry.svc:5000/openshift/python   3.11-ubi9,3.11-ubi8,3.9-ubi9 + 2 more...      3 days ago
```

Always reference a builder by a versioned tag like `nodejs:20-ubi9`, not `latest`. When the cluster is upgraded, `latest` can move to a new major version and change how every app builds.

---

## 3. Anatomy of a Builder Image

![Layers of a builder image from top to bottom. Labels, shown in black, carry scripts-url, tags and ports. S2I scripts, highlighted in yellow: assemble and run. User 1001 in group 0, with the app root writable by the group. The language runtime, such as Python, Node.js or OpenJDK. At the bottom the base OS layer, UBI 9 or another Linux.](../images/openshift-builder-images/1796026618854-510945622.png)

*Labels point S2I to the scripts. The scripts run as a non root user on top of the runtime.*

```bash
skopeo inspect --config docker://registry.access.redhat.com/ubi9/python-311:1 \
  | jq '.config | {User, WorkingDir, ExposedPorts}'
```

*Reads the image configuration from the registry without pulling the image.*

```plaintext
{
  "User": "1001",
  "WorkingDir": "/opt/app-root/src",
  "ExposedPorts": {
    "8080/tcp": {}
  }
}
```

- **User 1001:** builds and apps run as a non root user. On OpenShift the app actually runs with a random UID from the project's range, but always in group 0.
- **Group 0 permissions:** that is why builders give the root group the same rights as the owner on the app folder, with `chmod -R g=u`. Without it the random UID cannot write anything.
- **Port 8080:** ports below 1024 need extra privileges, so builders and their apps listen on 8080.
- **Working directory:** `/opt/app-root/src` is the convention in Red Hat builders. Your own builder can choose another path, as long as the scripts agree.

---

## 4. Option 1: Extend an Existing Builder

Most of the time you do not need a new builder. You need the official one plus a few company files. This is what Harsh built: the Red Hat Python builder with the company root certificate and the internal Nexus mirror baked in.

```dockerfile
FROM registry.access.redhat.com/ubi9/python-311:1

USER 0
COPY acme-root-ca.crt /etc/pki/ca-trust/source/anchors/acme-root-ca.crt
COPY pip.conf /etc/pip.conf
RUN update-ca-trust extract

LABEL io.openshift.tags="builder,python,python311,acme"
USER 1001
```

*Switch to root only for the system changes, then back to 1001. The parent's S2I labels and scripts are inherited.*

```plaintext
[global]
index-url = https://nexus.acme.internal/repository/pypi/simple
cert = /etc/pki/tls/certs/ca-bundle.crt
```

*pip.conf. `/etc/pip.conf` is pip's site wide config file on Linux.*

`update-ca-trust extract` adds the certificate to the system bundle. The `cert` line makes pip use that system bundle, whatever pip version the image ships, instead of only its own bundled list. Because the parent's `io.openshift.s2i.scripts-url` label is inherited, the Red Hat assemble and run scripts still do the actual work.

---

## 5. Option 2: Write a Builder From Scratch

Sometimes no official builder fits, for example a company standard for Gunicorn apps with fixed worker settings. The `s2i` CLI generates a starting skeleton.

```bash
s2i create acme-gunicorn acme-gunicorn
tree acme-gunicorn
```

```plaintext
acme-gunicorn
├── Dockerfile
├── Makefile
├── README.md
├── s2i
│   └── bin
│       ├── assemble
│       ├── run
│       ├── save-artifacts
│       └── usage
└── test
    ├── run
    └── test-app
        └── index.html
```

Here is the finished Dockerfile. Any Linux base works for a builder; a slim Python image keeps the example short, and teams that want Red Hat support would start from a UBI image instead.

```dockerfile
FROM docker.io/library/python:3.11-slim-bookworm

LABEL io.openshift.s2i.scripts-url="image:///usr/libexec/s2i" \
      io.openshift.tags="builder,python,python311,acme" \
      io.openshift.expose-services="8080:http" \
      io.k8s.description="Acme Python 3.11 builder for Gunicorn apps"

ENV APP_ROOT=/opt/app-root \
    HOME=/opt/app-root/src \
    PATH=/opt/app-root/venv/bin:$PATH

RUN mkdir -p ${APP_ROOT}/src && \
    python -m venv ${APP_ROOT}/venv && \
    chown -R 1001:0 ${APP_ROOT} && \
    chmod -R g=u ${APP_ROOT}

COPY ./s2i/bin/ /usr/libexec/s2i

WORKDIR ${APP_ROOT}/src
USER 1001
EXPOSE 8080
CMD ["/usr/libexec/s2i/usage"]
```

*Labels declare the scripts and ports. The venv and app root belong to 1001 with group 0 rights.*

```bash
#!/bin/bash
set -euo pipefail

if [ -d /tmp/artifacts/venv ]; then
  echo "---> Restoring virtual environment from the previous image"
  rm -rf /opt/app-root/venv
  mv /tmp/artifacts/venv /opt/app-root/venv
fi

echo "---> Copying application source"
cp -Rf /tmp/src/. ./

if [ -f requirements.txt ]; then
  echo "---> Installing Python packages"
  pip install --no-cache-dir -r requirements.txt
fi
```

*s2i/bin/assemble. Restores the previous venv when one is offered, copies the source and installs packages.*

```bash
#!/bin/bash
set -euo pipefail
exec gunicorn --bind 0.0.0.0:8080 --workers "${WEB_CONCURRENCY:-2}" "${APP_MODULE:-app:app}"
```

*s2i/bin/run. `exec` makes Gunicorn PID 1 so it receives stop signals from Kubernetes.*

```bash
#!/bin/bash
set -euo pipefail
tar -cf - -C /opt/app-root venv
```

*s2i/bin/save-artifacts. Streams the venv as a tar archive for incremental builds.*

The `usage` script just prints help. Every script must be executable before you build, so run `chmod +x s2i/bin/*` first.

---

## 6. Test and Publish the Builder

Never hand a builder to 25 teams without testing it. Put a tiny Flask app with `gunicorn` and `flask` in `requirements.txt` into `test/test-app`, then build it the way S2I would. The `s2i` CLI can write a Dockerfile instead of talking to Docker, which Podman then builds.

```bash
podman build -t acme-gunicorn:dev .
s2i build test/test-app acme-gunicorn:dev --as-dockerfile /tmp/acme-test/Containerfile
podman build -t acme-test /tmp/acme-test
podman run --rm -p 8080:8080 acme-test
```

```plaintext
[2026-11-30 10:14:02 +0000] [1] [INFO] Starting gunicorn 23.0.0
[2026-11-30 10:14:02 +0000] [1] [INFO] Listening at: http://0.0.0.0:8080 (1)
[2026-11-30 10:14:02 +0000] [1] [INFO] Using worker: sync
[2026-11-30 10:14:02 +0000] [7] [INFO] Booting worker with pid: 7
[2026-11-30 10:14:02 +0000] [8] [INFO] Booting worker with pid: 8
```

*On a laptop with Podman the run looks like this. Two workers match the WEB_CONCURRENCY default.*

![Publishing a builder in two rows. First row: the Containerfile plus scripts, then podman build makes the builder image, then a local test with s2i and podman run, highlighted in yellow. Second row: push to Quay, then import as a scheduled ImageStream, highlighted in yellow, then BuildConfigs use the new builder, shown in black as the final outcome.](../images/openshift-builder-images/1796026619604-48375819.png)

*Test locally first, then publish through an ImageStream so triggers work.*

Harsh's extended Python builder from section 4 goes out the same way as any builder: build, push to Quay, then import it into OpenShift.

```bash
podman build -t quay.io/acme/acme-python-311:1.0 .
podman push quay.io/acme/acme-python-311:1.0
oc new-project acme-builders
oc import-image acme-python-311:1.0 --from=quay.io/acme/acme-python-311:1.0 --confirm --scheduled=true -n acme-builders
oc policy add-role-to-group system:image-puller system:serviceaccounts -n acme-builders
```

*`--scheduled=true` makes OpenShift check Quay periodically for a new image behind the tag. The role lets builds in other projects pull it.*

Teams then build with `oc new-app acme-builders/acme-python-311:1.0~https://github.com/acme-logistics/route-planner.git`. If the Quay repository is private, the import also needs a pull secret in the `acme-builders` project.

---

## 7. Harsh's Fix, Replayed Properly

1. **Extend, do not fork:** wrote the short Containerfile on top of `ubi9/python-311:1` with the CA and pip.conf.
2. **Test:** ran three real services through it locally with `s2i build --as-dockerfile` and Podman.
3. **Publish:** pushed to Quay and imported it as a scheduled ImageStream in `acme-builders`.
4. **Migrate:** changed each BuildConfig's `sourceStrategy.from` to the new tag and deleted the 18 custom assemble scripts.
5. **Automate rebuilds:** a nightly pipeline rebuilds the builder so Red Hat base fixes flow in, and ImageChange triggers rebuild the apps.

Three months later the root certificate rotated again. Harsh replaced one file, rebuilt one image and pushed it. The scheduled import picked it up, all 25 services rebuilt on their own, and nobody worked on Saturday.

> 💡 **What changed**
> 
> The certificate problem was never about 25 services. It was about one missing file in one image. Moving shared setup into the builder turned 18 fragile scripts into a single Containerfile that the platform team owns and tests.

---

## 8. Common Myths

**✅ Pros**

- Reality: a builder is a normal OCI image that follows a few label and script conventions.
- Reality: extending an official builder with a short Containerfile covers most company needs.
- Reality: builders run as non root and work with the random UIDs OpenShift assigns.
- Reality: any Linux base can become a builder, though UBI brings Red Hat support.

**❌ Cons**

- Myth: builder images are a special format only Red Hat can produce.
- Myth: custom needs always mean writing a builder from scratch.
- Myth: builders need root because they install packages.
- Myth: only UBI images can ever be S2I builders.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting chmod g=u on the app root | Pods with a random UID cannot write files | Give group 0 the owner's rights |
| Leaving USER 0 at the end | assemble and the app run as root, and policies block it | Switch back to USER 1001 |
| Scripts not executable | Builds fail with permission denied on assemble | chmod +x s2i/bin/* before building |
| Using run without exec | The app misses SIGTERM and pods take 30 seconds to stop | exec the server in the run script |
| Importing the builder without --scheduled | New builder pushes never reach BuildConfigs | Use a scheduled import or a pipeline that runs oc import-image |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What makes an image a builder image? | S2I scripts plus the scripts-url label, builder tag, non root user |
| Why chmod g=u in a builder? | OpenShift runs pods with a random UID in group 0 |
| Extend or write from scratch? | Extend for certs and mirrors, from scratch only when no builder fits |
| How do you test a builder? | s2i build with --as-dockerfile and Podman, a sample app, real services |
| How do apps pick up a new builder? | Scheduled ImageStream import plus ImageChange triggers |

#### A weak answer and a strong one

> A builder image is the image OpenShift uses to build your code.

> A builder image is an OCI image with a runtime and the assemble and run scripts, found through the io.openshift.s2i.scripts-url label. It runs as user 1001 with group 0 permissions so random UIDs work. For our TLS proxy I extended ubi9/python-311 with the root CA and a pip mirror, imported it as a scheduled ImageStream, and replaced 18 custom assemble scripts across 25 services.

The strong answer covers the contract, the OpenShift security detail and a real migration with numbers.

---

## 11. Try This Today

- **Install tools:** Podman and the s2i CLI from the `openshift/source-to-image` GitHub releases; both are free.
- **Inspect a builder:** run the `skopeo inspect` command from section 3 and note the user, folder and port.
- **Generate a skeleton:** run `s2i create my-builder my-builder` and read each script.
- **Make it work:** copy the Dockerfile and scripts from section 5, add a small Flask app to test/test-app, and build it with `--as-dockerfile` and Podman.
- **Break it on purpose:** remove `chmod -R g=u`, run with `podman run --user 12345:0`, and watch the write fail.

---

## 12. Key Takeaways

- A builder image is a normal OCI image with a runtime, the assemble and run scripts, and labels that point to them.
- Builders run as user 1001 and give group 0 the owner's rights so OpenShift's random UIDs can write.
- Extending an official builder with a short Containerfile handles certificates, mirrors and other company setup.
- Write from scratch with s2i create only when no builder fits, and test with --as-dockerfile and Podman.
- Publish through a scheduled ImageStream so ImageChange triggers rebuild apps, the way Harsh fixed 25 services at once.
- Next up is **Runtime images**, which shows how to keep build tools out of production by copying only the built app into a smaller image.
