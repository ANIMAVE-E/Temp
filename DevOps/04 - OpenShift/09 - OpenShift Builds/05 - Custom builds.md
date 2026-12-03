# Custom builds

*OpenShift › OpenShift Builds*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-custom-builds

Siya was a platform engineer at the technology centre of a private bank in Pune. The bank ran about 140 microservices on OpenShift, and every team built its own images with the Docker strategy. Each team wrote its own Dockerfile, picked its own base image and pushed whatever came out. Nobody noticed the problem until an internal security audit landed on Siya's desk with a list of 23 images built on unapproved base images pulled straight from Docker Hub.

The audit team wanted three rules enforced for every image: only Red Hat UBI 9 base images, a label recording the Git commit, and no image shipped with a critical vulnerability. Checking this by hand took the security reviewers about 3 days per release train. Siya was asked to make the rules impossible to skip, not just written in a wiki page. The answer turned out to be a build strategy most OpenShift users never touch: the custom build.

![Map of this topic. A black header node reads Custom builds and points to six parts. What it is, your image runs the build. The BuildConfig, customStrategy in YAML. How it runs, a privileged builder pod. Who may use it, build strategy roles. The builder image, script, env vars and push secret. Interview questions, what they really ask.](../images/openshift-custom-builds/1796026107923-497903272.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Custom Build Is

> 💡 **In one line**
> 
> A custom build is an OpenShift build strategy where you supply your own builder image, and OpenShift simply runs that image as a privileged pod with the build details passed in, leaving every step of producing and pushing the image to your code.

With the **Source** (S2I) strategy, OpenShift decides how source becomes an image. With the **Docker** strategy, your Dockerfile decides, but OpenShift still runs the build engine. With the **Custom** strategy, OpenShift steps back almost completely. It starts your builder image, hands it the source location, the output image name and the push credentials, and waits for the container to exit.

Whatever happens inside is up to you. The builder can run Buildah, a vulnerability scanner, a licence checker, a signing tool or a shell script that calls all of them. If the container exits with code 0, the build is marked *Complete*. Any other exit code marks it *Failed*.

> A custom build is not a smarter build. It is an empty stage where your own builder image does all the acting.

---

## 2. How a Custom Build Runs

Under the hood, a custom build follows the same path as any other build. The difference is what runs inside the pod.

![Flow of a custom build in three rows. First row: a BuildConfig with strategy type Custom creates a Build object named loans-api-7. Second row: the build starts a builder pod that runs your image with privileges, highlighted in yellow, and inputs are injected into it, such as the SOURCE_URI and OUTPUT_IMAGE environment variables. Third row: your script, highlighted in yellow, clones, checks, builds and scans. Finally the image is pushed and the ImageStreamTag is updated, shown in black.](../images/openshift-custom-builds/1796026108788-674650332.png)

*OpenShift supplies the inputs and the credentials. Your builder image does everything else.*

OpenShift injects these environment variables into the builder container. Your script reads them instead of hard coding anything.

| Variable | What it holds |
|---|---|
| BUILD | The whole Build object serialised as JSON, for anything not covered below |
| SOURCE_URI | The Git URL from the BuildConfig source section |
| SOURCE_REF | The branch, tag or commit to build |
| SOURCE_CONTEXT_DIR | The subfolder inside the repository, if one is set |
| OUTPUT_REGISTRY | The registry host to push to, such as the internal image registry service |
| OUTPUT_IMAGE | The repository and tag to push, such as loans/loans-api:latest |
| PUSH_DOCKERCFG_PATH | Where the push secret of the builder service account is mounted |

The push credentials come from the `builder` service account of the project, mounted at `/var/run/secrets/openshift.io/push`. Your script has to use them itself, because OpenShift does not push anything for you in this strategy.

---

## 3. The Builder Image

Siya's builder image is a small Buildah image with Git and the Trivy scanner added, plus one script as the entrypoint.

```dockerfile
FROM quay.io/buildah/stable:v1.38.0
RUN dnf install -y git-core && dnf clean all
COPY --from=docker.io/aquasec/trivy:0.58.1 /usr/local/bin/trivy /usr/local/bin/trivy
COPY build.sh /usr/bin/build.sh
RUN chmod +x /usr/bin/build.sh
ENTRYPOINT ["/usr/bin/build.sh"]
```

*The builder image. Pin both base images to exact versions so every build uses the same tools.*

The script is where the bank's three rules live. It clones the source, rejects unapproved base images, builds with a commit label, scans the result and only then pushes.

```bash
#!/bin/bash
set -euo pipefail

TAG="${OUTPUT_REGISTRY}/${OUTPUT_IMAGE}"
SRC=/tmp/src

git clone --depth 1 --branch "${SOURCE_REF:-main}" "${SOURCE_URI}" "${SRC}"
cd "${SRC}/${SOURCE_CONTEXT_DIR:-.}"

base=$(awk 'toupper($1)=="FROM" {print $2; exit}' Dockerfile)
case "${base}" in
  registry.access.redhat.com/ubi9/*) echo "Base image ${base} is approved" ;;
  *) echo "Base image ${base} is not on the approved list"; exit 1 ;;
esac

buildah --storage-driver vfs bud --isolation chroot \
  --label "built-by=bank-builder" \
  --label "git-commit=$(git rev-parse --short HEAD)" \
  -t "${TAG}" .

buildah --storage-driver vfs push "${TAG}" docker-archive:/tmp/image.tar
trivy image --input /tmp/image.tar --exit-code 1 \
  --severity "${SCAN_SEVERITY:-CRITICAL}" --no-progress

(echo '{ "auths": '; cat /var/run/secrets/openshift.io/push/.dockercfg; echo '}') > /tmp/auth.json
buildah --storage-driver vfs push --authfile /tmp/auth.json \
  --cert-dir /var/run/secrets/kubernetes.io/serviceaccount "${TAG}"
```

*build.sh, the entrypoint. It passes shellcheck cleanly.*

- **set -euo pipefail:** stops the build at the first failed command, so a failed scan really fails the build.
- **The case block:** reads the first FROM line and exits with code 1 if the base image is not UBI 9.
- **--storage-driver vfs and --isolation chroot:** let Buildah work inside a container without needing overlay mounts on the node.
- **docker-archive:/tmp/image.tar:** writes the image to a local file so Trivy can scan it before anything reaches the registry.
- **The auth.json wrapper:** the mounted `.dockercfg` has no `auths` key, so the script wraps it in the format Buildah expects.
- **--cert-dir:** points Buildah at the service account folder, which holds the cluster CA files, so the push to the internal registry keeps TLS checks on.

> **Note**
> 
> The Trivy scanner downloads its vulnerability database at run time. In a bank network with no internet access, mirror that database internally and point Trivy at the mirror, or the scan step will fail every build.

---

## 4. The BuildConfig

The builder image lives in a shared `build-tools` project. Each application team points its BuildConfig at it.

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: loans-api
  namespace: loans
spec:
  runPolicy: Serial
  source:
    type: Git
    git:
      uri: https://git.bank.internal/loans/loans-api.git
      ref: main
  strategy:
    type: Custom
    customStrategy:
      from:
        kind: ImageStreamTag
        name: bank-builder:1.4
        namespace: build-tools
      forcePull: true
      env:
        - name: SCAN_SEVERITY
          value: CRITICAL
  output:
    to:
      kind: ImageStreamTag
      name: loans-api:latest
```

*A BuildConfig using the Custom strategy. It passes kubeconform and yamllint.*

- **strategy.type: Custom:** selects the custom strategy.
- **customStrategy.from:** names the builder image, here an ImageStreamTag in another project. It can also be `kind: DockerImage` with a full registry path.
- **forcePull: true:** pulls the builder image fresh every time, so a fixed builder version reaches every team immediately.
- **env:** extra variables for the script. Siya uses one to choose the scan severity.
- **output.to:** decides the values of OUTPUT_REGISTRY and OUTPUT_IMAGE inside the pod.

`customStrategy` also accepts `pullSecret` for a private builder registry and `secrets`, a list of extra secrets to mount at a path you choose, such as a signing key.

---

## 5. Who Is Allowed to Run Custom Builds

Because the builder pod runs privileged, a custom build is effectively root access to a node for the length of the build. OpenShift therefore does not give this strategy to ordinary users. The Source and Docker strategies are allowed for authenticated users by default; Custom is not.

![Permission check for a custom build, top to bottom. A user or CI account runs oc start-build. The API server checks, highlighted in yellow, whether the caller may create builds/custom. If yes, the build starts and the builder pod is scheduled, shown in black. If no, the request is refused with strategy Custom not allowed, shown in grey.](../images/openshift-custom-builds/1796026109557-50384267.png)

*Every custom build is checked against the builds/custom permission before any pod starts.*

```bash
oc auth can-i create builds/custom -n loans
oc adm policy add-role-to-user system:build-strategy-custom -z loans-ci -n loans
oc auth can-i create builds/custom -n loans --as=system:serviceaccount:loans:loans-ci
```

*Check the permission, grant the build strategy role to the loans-ci service account in one project, then confirm it. Granting needs a cluster administrator.*

```plaintext
no
clusterrole.rbac.authorization.k8s.io/system:build-strategy-custom added: "loans-ci"
yes
```

Siya granted the role only to the CI account in each application project, never to developers directly. Developers could change their Dockerfile, but nobody could change the builder or skip its checks.

---

## 6. Running and Watching a Custom Build

Starting a custom build is the same as starting any build. The outputs below are from an OpenShift 4.17 cluster in a lab project; your names and timings will differ.

```bash
oc start-build loans-api --follow
oc get builds -n loans
```

*Start a build and stream the logs from the builder pod, then list the builds.*

```plaintext
build.build.openshift.io/loans-api-7 started
Cloning into '/tmp/src'...
Base image registry.access.redhat.com/ubi9/openjdk-21-runtime:1.21 is approved
STEP 1/4: FROM registry.access.redhat.com/ubi9/openjdk-21-runtime:1.21
STEP 2/4: WORKDIR /deployments
STEP 3/4: COPY target/loans-api.jar app.jar
STEP 4/4: CMD ["java", "-jar", "app.jar"]
COMMIT image-registry.openshift-image-registry.svc:5000/loans/loans-api:latest
...
Total: 0 (CRITICAL: 0)
Writing manifest to image destination

NAME          TYPE     FROM          STATUS     STARTED         DURATION
loans-api-6   Custom   Git@a41d07e   Failed     2 hours ago     1m52s
loans-api-7   Custom   Git@3f9c2ab   Complete   3 minutes ago   2m41s
```

The TYPE column confirms the strategy. Build 6 failed because Trivy found a critical vulnerability, and the team saw the CVE number straight in `oc logs build/loans-api-6`.

---

## 7. Custom Compared With the Other Strategies

|  | Source (S2I) | Docker | Custom |
|---|---|---|---|
| Who controls the steps | The builder image scripts | Your Dockerfile | Your own builder image, completely |
| Who pushes the image | OpenShift | OpenShift | Your script |
| Allowed by default | Yes | Yes | No, needs build-strategy-custom |
| Runs privileged | No | No | Yes |
| Typical use | App code with a language builder | Teams that own a Dockerfile | Org wide rules, unusual tools, signing |
| Effort to maintain | Low | Medium | High, you own the whole builder |

Many teams that once needed custom builds now run the same checks as steps in OpenShift Pipelines instead. That avoids a privileged pod and makes each step visible. Custom builds still make sense when the rules must live inside the build itself and you want one BuildConfig per app with no pipeline to manage.

---

## 8. Common Myths

**✅ Pros**

- Reality: custom builds are a narrow tool for central control, and most apps are better served by S2I or Docker builds.
- Reality: OpenShift does not push for you; your script must push using the mounted credentials.
- Reality: the builder runs privileged, so access is limited by the system:build-strategy-custom role.
- Reality: any exit code other than 0 fails the build, so checks in the script are real gates.

**❌ Cons**

- Myth: custom builds are the advanced option every serious team should move to.
- Myth: OpenShift pushes the image automatically after the builder finishes.
- Myth: any developer can switch a BuildConfig to Custom whenever they like.
- Myth: a failed scan inside the builder only prints a warning.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting the push step in the script | Build shows Complete but no new image appears | Push to OUTPUT_REGISTRY/OUTPUT_IMAGE yourself |
| No set -e in the script | A failed scan is ignored and the image ships | Use set -euo pipefail and check exit codes |
| Granting the custom role cluster wide to all developers | Anyone gets a privileged pod on a node | Grant it per project to a CI account |
| Using a latest tag for the builder image | A builder change silently alters every build | Pin versions and roll out with forcePull |
| Hard coding the registry and image name | Builds push to the wrong place in other projects | Read OUTPUT_REGISTRY and OUTPUT_IMAGE |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the Custom build strategy? | Your own builder image runs the whole build in a privileged pod and pushes the result |
| Why is it restricted? | Privileged pod, so it needs the system:build-strategy-custom role |
| How does the builder know what to build? | Injected env vars such as SOURCE_URI, OUTPUT_IMAGE and the BUILD JSON |
| How does it push to the internal registry? | The builder service account push secret mounted in the pod |
| When would you avoid it? | When S2I, Docker builds or a pipeline can do the job with less privilege |

#### A weak answer and a strong one

> Custom builds let you customise the build. You can do anything you want in them.

> In a custom build I provide the builder image. OpenShift starts it as a privileged pod, injects SOURCE_URI, OUTPUT_IMAGE and the push secret, and my script builds and pushes. Because it is privileged, only accounts with system:build-strategy-custom can use it. At a bank I used one to enforce UBI base images, a commit label and a Trivy gate for 140 services.

> 💡 **What changed for Siya**
> 
> The rules did not move into a document. They moved into the one builder image every BuildConfig used. Over the next quarter the security team found zero images on unapproved base images, and the 3 day manual review shrank to reading a short report of build failures.

---

## 11. Try This Today

Practise the permission side for free on the Red Hat Developer Sandbox, then the script side on your laptop.

1. Sign up for the free Developer Sandbox for Red Hat OpenShift and log in with `oc login` using the token from the web console.
2. Run `oc auth can-i create builds/custom` and `oc auth can-i create builds/docker`. Note which strategy you are allowed to use and why.
3. Run `oc explain buildconfig.spec.strategy.customStrategy` and read every field.
4. On your laptop, copy the build.sh above, run `shellcheck build.sh` and change the approved base image rule to match your own team.
5. Write a BuildConfig using the Custom strategy and try `oc apply`. Read the error you get and connect it to the role from section 5.

---

## 12. Key Takeaways

- A custom build runs your own builder image, and your script does every step including the push.
- OpenShift injects SOURCE_URI, SOURCE_REF, OUTPUT_REGISTRY, OUTPUT_IMAGE, BUILD and mounts the push secret.
- The builder pod is privileged, so only accounts with system:build-strategy-custom can run it.
- Exit code 0 means Complete; anything else means Failed, which makes script checks real gates.
- Use it for central rules or unusual tools; prefer S2I, Docker builds or pipelines otherwise.
- Next up is **Pipeline builds**, which shows how OpenShift moved from Jenkins pipeline builds to OpenShift Pipelines for multi step build and deploy flows.
