# Assemble scripts

*OpenShift › Source-to-Image*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-assemble-scripts

Aanya was the DevOps engineer for the claims team at an insurtech company in Hyderabad. The claims API was a Flask service on OpenShift, built with the Python S2I builder. It needed two things that were not in Git: Python stubs generated from a gRPC `.proto` file, and compiled Hindi and Telugu translation files. A developer had solved this by putting everything into the Deployment's start command: install grpcio-tools, generate stubs, compile translations, then start gunicorn.

It worked, slowly. Each pod took 95 seconds to become ready. Then the monsoon arrived, crop insurance claims tripled in a day, and the autoscaler pushed the API from 4 to 12 pods. The new pods spent a minute and a half doing build work, and three of them went into CrashLoopBackOff because PyPI timed out from inside the cluster. Farmers waited 20 minutes for claim status pages. The fix was not more pods. The fix was to move build work into the build, and that is what the assemble script is for.

![Map of this topic. A black header node reads Assemble scripts and points to six parts. What assemble does, turns source into an app. Writing a wrapper, default first, then extras. Where S2I finds it, in the BuildConfig, .s2i/bin or the image. Testing and debugging with logs, s2i build and from-dir. Default script inside, at /usr/libexec/s2i/assemble. And interview questions, what they really ask.](../images/openshift-assemble-scripts/1796025994642-133411195.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Assemble Script Is

> 💡 **In one line**
> 
> The assemble script is the S2I script that runs inside the builder container during a build, takes the injected source code, installs dependencies and compiles whatever is needed, and leaves a ready to run application that S2I then commits as the new image.

Every S2I builder image ships with a set of scripts. `assemble` is the only required one. It runs once per build, never when a pod starts. Whatever it leaves on the file system ends up in the output image. Whatever it fails to do, the pod has to do at startup, which is exactly the trap Aanya's team fell into.

Think of assemble as the Dockerfile `RUN` steps of S2I, written as a shell script instead. The builder image authors wrote a good default for each language. Your job is mostly to add to it, not to replace it.

---

## 2. Where S2I Finds the Script

S2I looks for assemble in three places and uses the first one it finds. The same order applies to the other scripts like run and save-artifacts.

| Order | Location | Who controls it | Typical use |
|---|---|---|---|
| 1 | scripts URL in BuildConfig sourceStrategy | Platform team | Shared scripts for many apps |
| 2 | .s2i/bin/assemble in the source repo | App developers | Per app customisation |
| 3 | io.openshift.s2i.scripts-url label on the builder image | Image authors | The default, often image:///usr/libexec/s2i |

Option 1 points at a directory that holds the scripts, over HTTPS or inside the image. It is handy when twenty services need the same extra step and nobody wants twenty copies.

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: claims-api
spec:
  source:
    type: Git
    git:
      uri: https://github.com/example/claims-api.git
  strategy:
    type: Source
    sourceStrategy:
      from:
        kind: ImageStreamTag
        namespace: openshift
        name: python:3.11-ubi9
      scripts: https://raw.githubusercontent.com/example/s2i-scripts/main/python
  output:
    to:
      kind: ImageStreamTag
      name: claims-api:latest
```

*The scripts field names a directory. S2I fetches assemble, run and the others from it.*

Most teams use option 2. A file at `.s2i/bin/assemble` in the repo is reviewed with the code, versioned with the code, and easy to test.

---

## 3. What the Default Assemble Does

Before customising anything, know what the default already handles. On Red Hat's UBI builder images the scripts live in `/usr/libexec/s2i`.

![Flow of an S2I build in two rows. Top row: source injected into /tmp/src, then assemble runs as user 1001, highlighted in yellow, then install dependencies with pip, npm or Maven. Bottom row: your extra steps such as code generation, compiling and assets, highlighted in yellow, then the container is committed and becomes the app image, shown in black.](../images/openshift-assemble-scripts/1796025995505-949321870.png)

*Assemble runs once per build. The container it leaves behind becomes your image.*

- **Source injection:** S2I copies your repository into `/tmp/src` inside the builder container before assemble starts.
- **Copy to the app folder:** the Python and Node.js defaults move the source into `/opt/app-root/src`, the working directory of the final image.
- **Dependencies:** Python runs pip on requirements.txt, Node.js runs npm install, the Java image runs Maven and copies the built jar.
- **Incremental builds:** if artifacts from the previous image were saved, they are restored from `/tmp/artifacts` to skip downloads.
- **Non root user:** assemble runs as the image user, UID 1001 on UBI builders, so it cannot install OS packages with dnf.

> **Note**
> 
> The exact steps differ per image and version. To read the real script, run the builder image locally and print it, for example podman run --rm registry.access.redhat.com/ubi9/python-311 cat /usr/libexec/s2i/assemble.

---

## 4. Writing a Wrapper Assemble Script

The safest pattern is a wrapper. Your script calls the default assemble first, so you keep every fix the image authors ship, then adds your own steps. This is Aanya's script, saved as `.s2i/bin/assemble` in the claims API repo.

```bash
#!/bin/bash
set -euo pipefail

echo "---> Running the default Python assemble"
/usr/libexec/s2i/assemble

cd /opt/app-root/src

echo "---> Generating gRPC stubs"
python -m grpc_tools.protoc -I protos --python_out=app/gen --grpc_python_out=app/gen protos/claims.proto

echo "---> Compiling translations"
pybabel compile -d app/translations

echo "---> Assemble finished"
```

*A wrapper: run the image's default, then add the build steps this app needs.*

- **set -euo pipefail:** stops the script at the first failing command. A failed step then fails the build instead of shipping a broken image.
- **/usr/libexec/s2i/assemble:** the default script. Because grpcio-tools and Babel are in requirements.txt, it installs them along with everything else.
- **cd /opt/app-root/src:** moves to where the default put the code, so relative paths work.
- **echo lines:** start with ---> like the default output, which makes your steps easy to spot in build logs.

What an assemble script should never do is start the application, wait for a database, or call production services. It runs in a builder pod that may have no access to them, and a build that depends on a live database fails at random.

---

## 5. Testing and Debugging

The most common failure is boring: the file is not executable. Git stores the executable bit, so set it before committing.

```bash
chmod +x .s2i/bin/assemble
git add .s2i/bin/assemble
git update-index --chmod=+x .s2i/bin/assemble
git commit -m "Add S2I assemble wrapper"
```

*update-index sets the bit in Git even when you commit from Windows.*

You do not have to push to test. `oc start-build --from-dir` uploads your working folder for one build, and the `s2i` command line tool builds the same image on your laptop with Podman or Docker.

```bash
oc start-build claims-api --from-dir=. --follow
s2i build . registry.access.redhat.com/ubi9/python-311 claims-api:dev
```

On Aanya's OpenShift 4.16 cluster the relevant part of the build log looked like this; other lines are trimmed and your output will differ.

```plaintext
---> Running the default Python assemble
---> Installing application source ...
---> Installing dependencies ...
...
---> Generating gRPC stubs
---> Compiling translations
compiling catalog app/translations/hi/LC_MESSAGES/messages.po to app/translations/hi/LC_MESSAGES/messages.mo
compiling catalog app/translations/te/LC_MESSAGES/messages.po to app/translations/te/LC_MESSAGES/messages.mo
---> Assemble finished
...
Push successful
```

If any command exits with a non zero code, the build is marked Failed and the old image keeps running. Read the failure with `oc logs build/claims-api-5`, using the build name from `oc get builds`.

---

## 6. Wrapper, Replacement or Custom Builder

Not every change belongs in assemble. Pick the lightest tool that does the job.

![Decision diagram. A black node asks: what do you need to change? If it is a setting, use an environment variable in .s2i/environment. If it is an extra build step, use a wrapper assemble in .s2i/bin/assemble, highlighted in yellow. If it needs OS packages installed as root, build a custom builder image with a Containerfile that uses dnf.](../images/openshift-assemble-scripts/1796025996259-368856854.png)

*Use the smallest customisation that solves the problem.*

| Approach | Good for | Watch out for |
|---|---|---|
| Environment variable | Mirrors, Maven args, app module names | Only works for options the default script reads |
| Wrapper assemble | Codegen, asset builds, extra checks | Keep the default call first and fail fast |
| Full replacement assemble | A build flow the default cannot express | You lose image fixes and must copy source yourself |
| Custom builder image | System libraries, root installs, company base | You now own patching that image |

---

## 7. Aanya's Fix, Step by Step

1. **Move tools into requirements.txt:** grpcio-tools and Babel were added so the default assemble installs them.
2. **Add the wrapper:** the script above went into `.s2i/bin/assemble` with the executable bit set.
3. **Test once from the laptop:** `oc start-build claims-api --from-dir=. --follow` showed the new steps in the log.
4. **Simplify the Deployment:** the long `sh -c` start command was deleted, so the image's default run script starts gunicorn.
5. **Push and rebuild:** the normal Git webhook built and rolled out the new image.
6. **Measure:** pods now became ready in about 6 seconds instead of 95.

> 💡 **What changed**
> 
> The work was the same. Generating stubs and compiling translations still happen, but once per build instead of once per pod. When the autoscaler adds 8 pods, none of them talk to PyPI or run compilers, so scaling is fast and does not fail when the internet is slow.

---

## 8. Common Myths

**✅ Pros**

- Reality: a wrapper keeps the default and adds steps, so you rarely need to rewrite it.
- Reality: assemble runs once per build; pods never run it.
- Reality: assemble runs as a non root user, so OS packages need a custom builder image.
- Reality: a non zero exit fails the build and the old image keeps serving traffic.

**❌ Cons**

- Myth: customising S2I means writing the whole assemble script yourself.
- Myth: assemble runs every time a pod restarts.
- Myth: you can dnf install anything you need inside assemble.
- Myth: a failed step in assemble still ships a partly built image.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Committing assemble without the executable bit | The build fails with a permission denied error | Use git update-index --chmod=+x |
| Replacing the default instead of wrapping it | Dependencies are never installed and image fixes are lost | Call /usr/libexec/s2i/assemble first |
| Doing build work in the pod start command | Slow startup and failures when the network is slow | Move it into assemble |
| Leaving out set -e | A failed step is ignored and a broken image ships | Start with set -euo pipefail |
| Starting the app or calling a database in assemble | Builds hang or fail at random | Keep assemble to building files only |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does the assemble script do? | Runs at build time, takes source from /tmp/src, installs dependencies, compiles, result is committed as the image |
| How does S2I choose which assemble to run? | BuildConfig scripts URL, then .s2i/bin, then the scripts-url image label |
| How do you add a step without losing the default? | Wrapper script that calls /usr/libexec/s2i/assemble first |
| Why can't assemble install an OS package? | Runs as non root UID 1001; use a custom builder image |
| Pods take 90 seconds to start. What do you check? | Build work in the start command; move it to assemble |

#### A weak answer and a strong one

> Assemble is the script that builds the application in S2I.

> Assemble runs inside the builder container during the build, never at pod start. S2I injects the source into /tmp/src, assemble installs dependencies and compiles, and the container is committed as the app image. I customise it with a wrapper in .s2i/bin/assemble that calls the default first and then adds steps, like generating gRPC stubs. That moved 90 seconds of startup work out of our pods.

The strong answer explains when it runs, how to customise it without breaking the default, and ties it to a measurable result.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift, about 30 minutes.

- **Fork a sample:** fork `https://github.com/sclorg/django-ex` on GitHub.
- **Add a wrapper:** create `.s2i/bin/assemble` that calls `/usr/libexec/s2i/assemble` and then runs `echo "---> Build date: $(date)" > /opt/app-root/src/BUILD_INFO`. Mark it executable and push.
- **Build:** `oc new-app python~https://github.com/YOUR_USER/django-ex.git --name lab`, then `oc logs -f bc/lab` and find your line.
- **Check the image:** `oc rsh deployment/lab cat BUILD_INFO` shows a file made during the build.
- **Clean up:** `oc delete all -l app=lab`.

---

## 12. Key Takeaways

- Assemble runs once per build inside the builder container, and its result becomes the image.
- S2I picks assemble from the BuildConfig scripts URL, then .s2i/bin, then the builder image label.
- Wrap the default script instead of replacing it, and fail fast with set -euo pipefail.
- Move build work out of pod start commands so scaling stays fast.
- Assemble runs as a non root user; system packages need a custom builder image.
- Next up is **Run scripts**, which covers the script that starts your app in every pod and why it must use exec.
