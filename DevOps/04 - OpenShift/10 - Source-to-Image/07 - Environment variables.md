# Environment variables

*OpenShift › Source-to-Image*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-environment-variables

Dev worked as a platform engineer at an edtech company in Pune that ran an exam portal for about 18,000 students. The team had just moved the React frontend, built with Vite, from a single VM to OpenShift using Source-to-Image. The move went smoothly in staging, so on result day Dev pointed production at the new pods. Before switching, Dev ran `oc set env deployment/portal VITE_API_URL=https://api.portal.example.com` to point the frontend at the production API.

The login page loaded fine. Then every API call went to `http://localhost:8080`, the default the developers used on their laptops. For 35 minutes students saw a blank dashboard while the support inbox filled with 600 emails. The value was set on the Deployment, and `oc rsh` even showed it inside the pod. Yet the JavaScript bundle ignored it completely. On top of that, every build took 14 minutes because npm pulled packages from the public registry through a slow office proxy. Both problems came from the same gap: not knowing when S2I reads environment variables and where each one should live.

![Map of this topic. A black header node reads Environment variables in S2I and points to six parts. Build time vs run time, when a value is read. Builder image variables such as NPM_MIRROR and APP_MODULE. The .s2i/environment file, values kept with the code. Secrets stay out, using build input secrets. BuildConfig env, set with oc set env bc/portal. And interview questions, what they really ask.](../images/openshift-environment-variables/1796025739645-50598469.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Environment Variables Mean in an S2I Build

> 💡 **In one line**
> 
> In Source-to-Image, environment variables are key and value pairs passed to the builder image while it runs the assemble script, and S2I also saves them into the output image so the run script and the application see them when the pod starts.

S2I adds a second moment when variables matter. A normal container reads its variables only when it starts. An S2I image is *built* by running scripts inside a builder container, so variables can change how the image is built: which npm mirror to use, which Maven arguments to pass, which Python module to serve, or which API URL a frontend bundler should bake into its files.

There are two places you set build variables for S2I in OpenShift: a file called `.s2i/environment` in your Git repository, and the `env` list inside the BuildConfig's `sourceStrategy`. Variables set on a Deployment are a third place, but they only reach the running pod. That difference is exactly what bit Dev.

---

## 2. Build Time Versus Run Time

Picture the life of an S2I image in two stages. In the build stage, OpenShift starts the builder image, injects your source, and runs `assemble`. In the run stage, a pod starts from the finished image and runs the `run` script. Each source of variables reaches a different set of stages.

![Flow of environment variables through an S2I build, in two rows. Top row: the .s2i/environment file in the Git repo and the BuildConfig env from the sourceStrategy env list both feed the assemble script, which reads the values while building, highlighted in yellow. Bottom row: the assemble script produces the output image, where the values are saved as image ENV. The output image and the Deployment env, set with oc set env deployment/portal, both feed the running pod, shown in black, which sees image ENV plus pod env.](../images/openshift-environment-variables/1796025740420-943120569.png)

*Build variables reach assemble and the image. Deployment variables reach only the running pod.*

| Where you set it | Seen by assemble | Saved in the output image | Seen by the running pod | Best for |
|---|---|---|---|---|
| .s2i/environment in Git | Yes | Yes | Yes, unless the pod overrides it | Values that travel with the code |
| BuildConfig sourceStrategy.env | Yes | Yes | Yes, unless the pod overrides it | Values that differ per cluster or project |
| oc start-build --env | Yes, for that one build | Yes, for that one image | Yes, for pods from that image | One off experiments |
| Deployment env or ConfigMap | No | No | Yes, and it wins over image ENV | Runtime settings like log level or DB host |

When the same name exists in the image and in the pod spec, the pod spec value wins at run time. That helps a server side app, but not a frontend bundle, which stopped reading variables when the build finished.

---

## 3. The .s2i/environment File

The simplest way to set build variables is a plain text file at `.s2i/environment` in the root of your repository. Each line is one `KEY=VALUE` pair. There is no `export` keyword and no shell logic; S2I reads the file, it does not run it.

```plaintext
VITE_API_URL=https://api.portal.example.com
NPM_MIRROR=https://nexus.corp.example.com/repository/npm-group/
```

*Contents of .s2i/environment in the portal repository.*

Because the file lives in Git, every build gets the same values and code review shows every change. It is a poor home for values that differ between your staging and production clusters, since you would need a different commit for each.

---

## 4. Variables in the BuildConfig

For values that change per cluster, put them in the BuildConfig. They sit under `spec.strategy.sourceStrategy.env` and use the same name and value format as a pod spec.

```yaml
apiVersion: build.openshift.io/v1
kind: BuildConfig
metadata:
  name: portal
spec:
  source:
    type: Git
    git:
      uri: https://github.com/example/portal.git
      ref: main
  strategy:
    type: Source
    sourceStrategy:
      from:
        kind: ImageStreamTag
        namespace: openshift
        name: nodejs:20-ubi9
      env:
        - name: VITE_API_URL
          value: https://api.portal.example.com
        - name: NPM_MIRROR
          value: https://nexus.corp.example.com/repository/npm-group/
  output:
    to:
      kind: ImageStreamTag
      name: portal:latest
```

*The env list lives inside sourceStrategy, next to the builder image reference.*

The `oc` client edits it for you.

```bash
oc new-app nodejs:20-ubi9~https://github.com/example/portal.git --build-env VITE_API_URL=https://api.portal.example.com --env TZ=Asia/Kolkata
oc set env bc/portal VITE_API_URL=https://api.portal.example.com
oc set env bc/portal NPM_MIRROR-
oc start-build portal --env NPM_MIRROR=https://nexus.corp.example.com/repository/npm-group/
```

*Create an app with build and runtime variables, set one on the BuildConfig, remove one with a trailing dash, and pass one to a single build.*

- **--build-env:** on `oc new-app` goes into the BuildConfig. Plain `--env` goes into the Deployment. Mixing them up is the most common slip.
- **oc set env bc/NAME:** edits the BuildConfig. It does not start a build, so run `oc start-build` afterwards.
- **KEY-:** with a trailing dash removes the variable.

To check what the BuildConfig holds, ask for the env list directly. The output below is from an OpenShift 4.16 cluster after the commands above.

```bash
oc get bc portal -o jsonpath='{range .spec.strategy.sourceStrategy.env[*]}{.name}={.value}{"\n"}{end}'
```

```plaintext
VITE_API_URL=https://api.portal.example.com
```

Cluster administrators have one more lever: the cluster wide build settings in `build.config.openshift.io/cluster`. Its `spec.buildDefaults` can add environment variables and proxy settings to every build in the cluster, which is how many Indian enterprises with a mandatory corporate proxy keep builds working without touching each BuildConfig.

```yaml
apiVersion: config.openshift.io/v1
kind: Build
metadata:
  name: cluster
spec:
  buildDefaults:
    defaultProxy:
      httpProxy: http://proxy.corp.example.com:3128
      httpsProxy: http://proxy.corp.example.com:3128
      noProxy: .cluster.local,.svc,.corp.example.com
    env:
      - name: TZ
        value: Asia/Kolkata
```

*Cluster wide build defaults. Only a cluster admin can edit this object.*

---

## 5. Variables the Builder Images Understand

Red Hat's builder images read their own set of variables to change what assemble and run do. These names come from the image documentation, and each language image has its own list. A few that teams use all the time:

| Builder image | Variable | What it changes |
|---|---|---|
| Node.js | NPM_MIRROR | Registry npm installs packages from, such as an internal Nexus |
| Node.js | NPM_RUN | Which package.json script the run script starts, start by default |
| Node.js | NODE_ENV | Production or development behaviour of npm and many frameworks |
| Python | PIP_INDEX_URL | Package index pip installs from |
| Python | APP_MODULE | The WSGI module and callable that gunicorn serves, such as app:app |
| Python | DISABLE_COLLECTSTATIC | Skips Django collectstatic during assemble |
| Java (OpenJDK) | MAVEN_MIRROR_URL | Maven repository mirror for the build |
| Java (OpenJDK) | MAVEN_ARGS_APPEND | Extra Maven arguments, such as -DskipTests |

The list shifts between image versions, so check the README for your tag. Dev's 14 minute builds came down to one missing line: `NPM_MIRROR` pointing at the company Nexus, which sits inside the same data centre as the cluster.

---

## 6. Keep Secrets Out of Build Variables

Values from `.s2i/environment` and the BuildConfig env list are written into the output image's configuration. Anyone who can pull the image can read them with `skopeo inspect --config` or by running `env` in a pod. An npm token or a database password set this way leaks to every developer with pull access.

![Decision flow for where a variable belongs. A black node asks: is the value a secret, such as a token, password or key? If yes, use a build input secret or a runtime Secret, shown in yellow. If no, the next question is: is it needed while building, for the bundler, a mirror or build flags? If yes, use .s2i/environment or BuildConfig env, shown in yellow. If no, use Deployment env or a ConfigMap.](../images/openshift-environment-variables/1796025741379-233299824.png)

*Ask two questions before you add any variable.*

For credentials the build needs, such as a private registry token, use a build input secret. OpenShift places the secret files in the build working directory, and for Source builds it truncates them to zero bytes after assemble finishes, so the content does not survive in the image.

```bash
oc create secret generic npm-auth --from-file=.npmrc=./ci.npmrc
```

*Create a secret whose key is the file name npm looks for.*

```yaml
spec:
  source:
    type: Git
    git:
      uri: https://github.com/example/portal.git
    secrets:
      - secret:
          name: npm-auth
```

*Attach it to the BuildConfig under spec.source.secrets.*

For runtime secrets, use a normal Kubernetes Secret on the Deployment with `oc set env deployment/portal --from=secret/db-creds`. Those values never touch the image at all.

---

## 7. Dev's Fix, Step by Step

After the incident Dev wrote down a clean setup.

1. **Move the API URL to build time:** `VITE_API_URL` went into the BuildConfig in each cluster, because staging and production use different APIs.
2. **Add the mirror to Git:** `NPM_MIRROR` went into `.s2i/environment`, since every cluster can reach the same Nexus.
3. **Move the token out:** the private package token moved from the BuildConfig env list into a build input secret holding `.npmrc`.
4. **Rebuild:** `oc start-build portal --follow` produced a new image and triggered a rollout.
5. **Verify the bundle, not the pod:** search the built files for the production URL.
6. **Clean up:** remove the useless `VITE_API_URL` from the Deployment so nobody is fooled by it again.

```bash
oc start-build portal --follow
oc rsh deployment/portal grep -rl "api.portal.example.com" dist/
oc set env deployment/portal VITE_API_URL-
```

On Dev's cluster the end of the build log and the search looked like this; your hashes and names will differ.

```plaintext
build.build.openshift.io/portal-7 started
...
Successfully pushed image-registry.openshift-image-registry.svc:5000/exam-prod/portal@sha256:4f1c9b2e7a
Push successful
dist/assets/index-BX3k9aQe.js
```

The build itself dropped from 14 minutes to just under 4, because packages now came from the local mirror instead of crossing the proxy to the public registry.

> 💡 **What changed**
> 
> The values did not change at all. Dev only moved each one to the stage that actually reads it: bundler settings to the build, server settings to the pod, and secrets to places that never end up in an image.

---

## 8. Common Myths

**✅ Pros**

- Reality: Deployment variables reach only the running pod; a bundler that ran at build time never sees them.
- Reality: build variables are saved in the image config and anyone with pull access can read them.
- Reality: oc set env bc only edits the BuildConfig; you still need oc start-build.
- Reality: each builder image documents its own variables, and names change between versions.

**❌ Cons**

- Myth: setting a variable on the Deployment changes how the image was built.
- Myth: build variables disappear once the build finishes.
- Myth: changing a BuildConfig variable rebuilds the app automatically.
- Myth: every language image understands the same variable names.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using --env instead of --build-env on oc new-app | The value lands on the Deployment, not the build | Use --build-env for anything assemble needs |
| Putting tokens in .s2i/environment | The token is committed to Git and baked into the image | Use a build input secret |
| Setting per cluster URLs in .s2i/environment | Staging and production get the same value | Keep per cluster values in the BuildConfig |
| Forgetting to rebuild after oc set env bc | The old image keeps running with old values | Run oc start-build and watch the rollout |
| Checking env in the pod to debug a frontend | The pod shows the right value but the bundle is wrong | Search the built files in dist/ |

---

## 10. Interview Questions on This Topic

Platform interviews often ask about S2I variables as a debugging scenario.

| Question | What a strong answer includes |
|---|---|
| Where can you set environment variables for an S2I build? | .s2i/environment, BuildConfig sourceStrategy.env, oc start-build --env, cluster build defaults |
| Do build variables reach the running container? | Yes, they are saved as image ENV; pod spec values override them |
| Why did a Deployment variable not change a React or Vite app? | Bundlers read variables at build time and write them into static files |
| How do you give a build a private token safely? | Build input secret, truncated after assemble for Source builds |
| How do you speed up slow S2I dependency installs? | Point NPM_MIRROR, PIP_INDEX_URL or MAVEN_MIRROR_URL at an internal mirror |

#### A weak answer and a strong one

> You can set environment variables with oc set env and the app will pick them up.

> It depends on when the value is read. For S2I, build variables go in .s2i/environment or the BuildConfig env list. They reach assemble and are saved in the image, and the pod spec can override them at run time. A Vite frontend reads its variables only at build time, so a Deployment variable does nothing. Secrets go in build input secrets, never in build env, because the image config is readable by anyone who can pull it.

The strong answer separates build time from run time and spots the security issue unprompted.

---

## 11. Try This Today

You can do this in about 30 minutes on the free Developer Sandbox for Red Hat OpenShift.

- **Create the app:** `oc new-app nodejs:20-ubi9~https://github.com/sclorg/nodejs-ex.git --name lab --build-env GREETING=from-build`. If the sandbox lists a different Node.js tag, use that one.
- **Check the build side:** `oc get bc lab -o yaml` and find GREETING under sourceStrategy.env.
- **Check the image side:** once the pod runs, `oc rsh deployment/lab env | grep GREETING` shows the value saved in the image.
- **Override at run time:** `oc set env deployment/lab GREETING=from-pod`, wait for the new pod, and run the same check. Notice the pod value wins.
- **Clean up:** `oc delete all -l app=lab`.

---

## 12. Key Takeaways

- S2I reads variables at build time through .s2i/environment and the BuildConfig env list, and saves them into the output image.
- Deployment variables reach only the running pod, and they override image ENV with the same name.
- Frontend bundlers bake variables into static files, so they must be set at build time.
- Builder images read their own variables like NPM_MIRROR, APP_MODULE and MAVEN_MIRROR_URL; check the image README.
- Never put secrets in build variables; use build input secrets and runtime Secrets.
- Next up is **Assemble scripts**, which opens up the script that actually reads these variables and shows how to customise it safely.
