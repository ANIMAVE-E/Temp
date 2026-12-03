# Custom S2I images

*OpenShift › Source-to-Image*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-custom-s2i-images

Agastya joined the platform team of a logistics company in Chennai that ran 14 Python services on OpenShift. Every one of them was built with S2I from the Red Hat `ubi9/python-312` builder image, and every one of them had its own copy of a `.s2i` folder, a `pip.conf` and a few lines of shell that someone had copied from an old wiki page.

The trouble started with an audit. The company's internal Nexus mirror used a certificate signed by the company's own root CA, and the Red Hat builder did not trust it. So 11 of the 14 repos had quietly added `--trusted-host` to pip, which switched off certificate checks for the mirror. Three repos skipped the mirror altogether and downloaded from public PyPI through the proxy, which made their builds take about 9 minutes instead of 3. The fix the auditors asked for was simple to say: one approved way to build Python, used by every team. Agastya decided to make a custom S2I builder image.

![Map of this topic. A black header node reads Custom S2I images and points to six parts. When you need one, and when you do not. Anatomy of a builder: labels, user, paths. The Dockerfile: CA, mirror, scripts URL. The S2I scripts: assemble, run, usage. Sharing it: BuildConfig and image puller. Interview questions: what they really ask.](../images/openshift-custom-s2i-images/1796025963395-315912629.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Custom S2I Image Actually Is

> 💡 **In one line**
> 
> A custom S2I image is a builder image your own team creates, usually on top of a Red Hat UBI image, that bakes in your company's build setup and ships its own assemble and run scripts, so any application repo can be built with it through normal Source-to-Image.

A builder image is just a container image with two extra things: S2I scripts that know how to turn source code into a runnable app, and labels that tell S2I where those scripts live. Red Hat ships builders for Java, Node.js, Python, PHP, Ruby, .NET and more. A custom builder is the same idea, made by you.

Most teams do not write one from nothing. They start from a Red Hat builder or from `ubi9/s2i-base`, add what their company needs, and replace or wrap the scripts.

---

## 2. When You Need One, and When You Do Not

A custom builder is a product your team must maintain, so reach for it only when the lighter options stop working.

| Option | Good for | Limits |
|---|---|---|
| Red Hat builder as is | Standard apps with public dependencies | No company CA, no root level setup |
| App level .s2i/bin and .s2i/environment | One repo needs a tweak to assemble or a few variables | Copied into every repo, runs as user 1001 only |
| Extend a Red Hat builder | Company CA, mirrors, shared scripts across many repos | You rebuild it when the base is patched |
| Build from ubi9/s2i-base | A language or toolchain Red Hat does not ship | You own the whole toolchain and its updates |

Agastya's case had a clear signal: the CA certificate has to go into the system trust store, and `update-ca-trust` needs root. App level scripts run as a non root user during the build, so they cannot do it. A builder image can, once, at image build time.

---

## 3. Anatomy of a Builder Image

![Layers of the custom builder from top to bottom. The base image is ubi9/python-312. Then company setup done as root: the CA certificate and the PyPI mirror, highlighted in yellow. Then the S2I scripts in /opt/acme/s2i: assemble, run and usage, highlighted in yellow. Then labels for the scripts URL, tags and ports. At the bottom, in black, the image switches to USER 1001 and is ready for any app repo.](../images/openshift-custom-s2i-images/1796025964154-543124299.png)

*Root level setup happens once in the builder. Every app build after that runs as a normal user.*

- **io.openshift.s2i.scripts-url:** the label that tells S2I where the scripts are, for example `image:///opt/acme/s2i`. Without it S2I cannot find assemble and run.
- **io.openshift.tags:** should include `builder` so tools and people know it is a builder image.
- **io.openshift.expose-services:** documents the port the app listens on, such as `8080:http`.
- **A non root user:** Red Hat builders use UID 1001 and work in `/opt/app-root/src`. OpenShift runs pods with a random UID in group 0, so files must be group writable.
- **Source location:** S2I places the application source in `/tmp/src` inside the build, and assemble copies it into place.

If you start from scratch, the standalone `s2i create` command generates a skeleton for you.

```bash
s2i create acme-python-312 acme-python-312
find acme-python-312 -type f | sort
```

```plaintext
acme-python-312/Dockerfile
acme-python-312/Makefile
acme-python-312/README.md
acme-python-312/s2i/bin/assemble
acme-python-312/s2i/bin/run
acme-python-312/s2i/bin/save-artifacts
acme-python-312/s2i/bin/usage
acme-python-312/test/run
acme-python-312/test/test-app/index.html
```

---

## 4. Writing the Dockerfile

Agastya extended the Red Hat Python builder, so Python, pip, the virtual environment in `/opt/app-root` and helper tools like `fix-permissions` were already there.

```dockerfile
FROM registry.access.redhat.com/ubi9/python-312:1

LABEL io.k8s.description="Acme Python 3.12 builder with the internal CA and PyPI mirror" \
      io.k8s.display-name="Acme Python 3.12" \
      io.openshift.expose-services="8080:http" \
      io.openshift.tags="builder,python,acme" \
      io.openshift.s2i.scripts-url="image:///opt/acme/s2i"

ENV PIP_INDEX_URL=https://nexus.acme.internal/repository/pypi/simple \
    PIP_CERT=/etc/pki/tls/certs/ca-bundle.crt \
    REQUESTS_CA_BUNDLE=/etc/pki/tls/certs/ca-bundle.crt

USER 0
COPY certs/acme-root-ca.pem /etc/pki/ca-trust/source/anchors/
RUN update-ca-trust
COPY s2i/bin/ /opt/acme/s2i/
RUN chmod -R 755 /opt/acme/s2i
USER 1001

CMD ["/opt/acme/s2i/usage"]
```

*Dockerfile for the custom builder. Root is used only for the CA step, then the image goes back to UID 1001.*

- **update-ca-trust:** adds the company root CA to the system bundle at `/etc/pki/tls/certs/ca-bundle.crt`.
- **PIP_CERT and REQUESTS_CA_BUNDLE:** point pip and the requests library at that bundle, so no repo needs `--trusted-host` again.
- **PIP_INDEX_URL:** sends every install to the internal mirror.
- **Scripts in a new folder:** keeping them in `/opt/acme/s2i` and pointing the label there leaves the original Red Hat scripts untouched.

---

## 5. Writing the S2I Scripts

#### assemble: build the app

```bash
#!/bin/bash
set -euo pipefail

echo "---> Installing application source"
cp -Rf /tmp/src/. ./

echo "---> Installing dependencies from the internal mirror"
pip install -r requirements.txt

if [ -f manage.py ] && [ -z "${DISABLE_COLLECTSTATIC:-}" ]; then
  echo "---> Collecting Django static files"
  python manage.py collectstatic --noinput
fi

fix-permissions /opt/app-root -P
```

*s2i/bin/assemble runs once during the build, in /opt/app-root/src, as UID 1001.*

#### run: start the app

```bash
#!/bin/bash
set -euo pipefail

APP_MODULE="${APP_MODULE:-wsgi:application}"
echo "---> Starting gunicorn for ${APP_MODULE}"
exec gunicorn "${APP_MODULE}" \
  --bind 0.0.0.0:8080 \
  --workers "${WEB_CONCURRENCY:-2}" \
  --access-logfile -
```

*s2i/bin/run becomes the container command. exec makes gunicorn PID 1 so it receives SIGTERM on shutdown.*

#### usage: help text

```bash
#!/bin/bash
cat <<USAGE
Acme Python 3.12 builder
Build:  oc new-app acme-builders/acme-python-312:1.0~<git url>
Needs:  requirements.txt that includes gunicorn
Env:    APP_MODULE (default wsgi:application), WEB_CONCURRENCY (default 2)
USAGE
```

All three scripts pass `shellcheck`. The `set -euo pipefail` line matters: without it, a failed `pip install` can still produce a green build and a broken image.

---

## 6. Building and Sharing It on OpenShift

The builder lives in its own Git repo and its own project, `acme-builders`. A Docker strategy BuildConfig builds it, and an ImageChange trigger rebuilds it whenever Red Hat publishes a patched base.

```bash
oc new-project acme-builders
oc import-image python-312:1 --from=registry.access.redhat.com/ubi9/python-312:1 --confirm --scheduled
oc create imagestream acme-python-312
oc apply -f builder-bc.yaml
```

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: acme-python-312
  namespace: acme-builders
spec:
  source:
    git:
      uri: https://git.acme.internal/platform/acme-python-312.git
      ref: main
  strategy:
    dockerStrategy:
      dockerfilePath: Dockerfile
      from:
        kind: ImageStreamTag
        name: python-312:1
  output:
    to:
      kind: ImageStreamTag
      name: acme-python-312:1.0
  triggers:
    - type: ConfigChange
    - type: ImageChange
      imageChange: {}
```

*builder-bc.yaml. The scheduled import checks the Red Hat tag regularly, and the ImageChange trigger rebuilds the builder when it moves.*

![Sharing flow in two rows. Top row: the builder repo with the Dockerfile and s2i/bin goes into a Docker build in the acme-builders project, which writes the image stream acme-python-312:1.0. That leads to the bottom row: a team project that has the image-puller role, an S2I app build that runs the custom assemble script, and the app image, with the same setup everywhere.](../images/openshift-custom-s2i-images/1796025964878-294435687.png)

*One builder, built once in a shared project, used by every team's S2I builds.*

Other projects need permission to pull from `acme-builders`. Then any team can use the builder with the usual `~` syntax.

```bash
oc policy add-role-to-group system:image-puller system:serviceaccounts:refunds -n acme-builders
oc project refunds
oc new-app acme-builders/acme-python-312:1.0~https://git.acme.internal/payments/refunds-api.git --name refunds-api
oc logs -f bc/refunds-api
```

On an OpenShift 4.16 cluster the build log shows the custom scripts at work; this is trimmed, and your package list will differ.

```plaintext
---> Installing application source
---> Installing dependencies from the internal mirror
Looking in indexes: https://nexus.acme.internal/repository/pypi/simple
Collecting flask==3.0.3
Collecting gunicorn==23.0.0
Successfully installed flask-3.0.3 gunicorn-23.0.0 ...
Successfully pushed image-registry.openshift-image-registry.svc:5000/refunds/refunds-api@sha256:4be1...
Push successful
```

---

## 7. Agastya's Rollout, Done Properly

1. **List what every repo was copying:** CA workarounds, pip settings, start commands.
2. **Build the image once:** Dockerfile and scripts in a `platform/acme-python-312` repo with code review.
3. **Test it:** build two real services in a test project and run their smoke tests.
4. **Share it:** grant `system:image-puller` to each team's service accounts.
5. **Migrate repo by repo:** switch the BuildConfig's `sourceStrategy.from` and delete the old `.s2i` copies and `--trusted-host` flags.
6. **Version it:** breaking changes go to `acme-python-312:2.0`, never silently into `1.0`.

Within three weeks all 14 services built from the same image. No repo disabled certificate checks any more, every build used the mirror, and the slow three dropped from about 9 minutes to about 3. When the CA certificate was renewed the next year, Agastya changed one file in one repo instead of opening 14 pull requests.

> 💡 **What changed**
> 
> The apps did not change and S2I did not change. The shared setup moved out of 14 repos and into one image that a team owns, reviews and patches, which is exactly what auditors and on call engineers want.

---

## 8. Common Myths

**✅ Pros**

- Reality: most custom builders are a short Dockerfile on top of a Red Hat builder.
- Reality: .s2i overrides suit one repo; a custom builder suits the same need across many.
- Reality: with a scheduled import and an ImageChange trigger, patches flow in automatically.
- Reality: root is only needed at image build time, never in app builds or pods.

**❌ Cons**

- Myth: a custom S2I image means writing a whole language toolchain.
- Myth: .s2i folders in every repo are just as good.
- Myth: once you build your own image you stop getting Red Hat security fixes.
- Myth: a builder that installs certificates must run as root.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No io.openshift.s2i.scripts-url label | The build fails because no assemble script is found | Set the label to the folder that holds your scripts |
| Leaving the image on USER 0 | The image assumes root, which the restricted SCC will not give it | Switch back to UID 1001 at the end |
| Scripts without execute permission | assemble fails with permission denied | chmod 755 the scripts in the Dockerfile |
| No set -e in assemble | Failed installs still produce a green build | Use set -euo pipefail |
| Changing the 1.0 tag in place | Every team's next build changes without warning | Publish breaking changes as a new tag |

---

## 10. Interview Questions on This Topic

Platform engineering interviews like this topic because it tests S2I, image building and governance together.

| Question | What a strong answer includes |
|---|---|
| What makes an image an S2I builder? | S2I scripts plus the io.openshift.s2i.scripts-url label |
| When would you build a custom builder? | Root level company setup or shared logic across many repos |
| Custom builder vs .s2i overrides? | Overrides are per repo and run as 1001; a builder is shared and can do root setup once |
| How do you keep it patched? | Scheduled image import, ImageChange trigger, versioned tags |
| How do other projects use it? | system:image-puller role, then namespace/image:tag~repo |

#### A weak answer and a strong one

> A custom S2I image is when you write your own Dockerfile for your app instead of using S2I.

> It is a builder image our platform team owns. We extended ubi9/python-312, added the company root CA with update-ca-trust, set the internal PyPI mirror and shipped our own assemble and run scripts through the scripts-url label. It lives in a shared project with an ImageChange trigger on the Red Hat base, and teams pull it with the image-puller role. It removed --trusted-host from 11 repos and cut slow builds from 9 minutes to 3.

The strong answer separates a builder from an app Dockerfile, names the label that makes S2I work and shows how the image is kept patched and shared.

---

## 11. Try This Today

This works on a laptop and on the free Developer Sandbox for Red Hat OpenShift.

- **Build it:** copy the Dockerfile and the three scripts from this lesson, drop the CA lines, and run `podman build -t my-python-builder:1.0 .`.
- **Check it:** run `podman run --rm my-python-builder:1.0` and confirm the usage text prints.
- **Inspect it:** run `podman inspect my-python-builder:1.0 --format '{{ index .Config.Labels "io.openshift.s2i.scripts-url" }}'`.
- **Use it:** push it to a free Quay.io repository, then in the sandbox run `oc new-app quay.io/<you>/my-python-builder:1.0~https://github.com/<you>/<flask-app>.git`.

---

## 12. Key Takeaways

- A custom S2I image is a builder your team owns: S2I scripts plus the scripts-url label on a base image.
- Build one when many repos need the same setup, especially setup that needs root, like a company CA.
- Do root work once in the Dockerfile and end the image as UID 1001.
- Keep it patched with a scheduled import and an ImageChange trigger, and version breaking changes with new tags.
- Share it from one project with the system:image-puller role.
- Next up is **.s2i configuration**, which covers the per repo .s2i folder for scripts and environment files when a full custom builder is more than you need.
