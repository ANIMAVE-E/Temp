# Run scripts

*OpenShift › Source-to-Image*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-run-scripts

Rishi was a site reliability engineer at a logistics company in Chennai. The tracking service received live location updates from about 4,000 delivery partners through the driver app, and it ran as 8 pods on OpenShift, built with the Node.js S2I builder. The team shipped small changes six times a day. Every single rollout took about four minutes, and every time, a few hundred driver connections were cut mid update and reconnected in a storm.

The Deployment used the default 30 second grace period, and the Node.js code had a proper SIGTERM handler that closed the server cleanly. Yet the logs never showed the shutdown message. Each old pod sat for exactly 30 seconds and then vanished. Rishi finally opened the custom `.s2i/bin/run` file a former teammate had written. The last line read `node server.js`. One missing word, `exec`, was costing the company 25 minutes of slow rollouts a day and a stream of support tickets from drivers.

![Map of this topic. A black header node reads Run scripts and points to six parts. What run does, starts the app in each pod. Writing your own, as a wrapper or a replacement. When it runs, as the image CMD at pod start. Checking a live pod, PID 1 and rollout time. Why exec matters, so signals reach the app. And interview questions, what they really ask.](../images/openshift-run-scripts/1796026147351-837875611.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Run Script Is

> 💡 **In one line**
> 
> The run script is the S2I script that becomes the default command of the output image, so it runs every time a container starts, reads runtime environment variables, and starts the application process.

The assemble script you met in the previous topic runs once, during the build. The run script runs in every pod, on every start and every restart. Its job is small: prepare a few runtime settings, choose how to launch the app, and hand control to the app process. It should never install packages or compile code, because that work would then repeat in every pod.

Like assemble, every builder image ships a default run script, and most teams never touch it. You write your own only when the default cannot start your app the way you need.

---

## 2. Where It Comes From and When It Runs

S2I finds the run script in the same order as assemble: a scripts URL in the BuildConfig first, then `.s2i/bin/run` in your repository, then the location in the builder image's `io.openshift.s2i.scripts-url` label, usually `/usr/libexec/s2i`. Whichever it finds becomes the image's default command.

![Life of a run script in two rows. Top row: the pod starts with the image default command, then the run script reads environment variables and picks the server, highlighted in yellow, then exec replaces the shell with the app, also yellow. Bottom row: the app is PID 1 and serves on port 8080, then on a rollout SIGTERM arrives and the app drains and exits, shown in black.](../images/openshift-run-scripts/1796026148508-358290756.png)

*The run script should end by turning into the app, not by waiting for it.*

One rule catches people out. If the Deployment sets `command` or `args` for the container, those replace the image's default start command, and the run script never runs. A quick check shows whether a Deployment overrides it.

```bash
oc get deployment tracking -o jsonpath='{.spec.template.spec.containers[0].command}'
```

*Empty output means no override, so the image's run script starts the app.*

---

## 3. What the Default Run Scripts Do

The defaults are smarter than they look. Each reads environment variables at run time, so you can change behaviour without a rebuild.

| Builder image | What the default run does | Variables it reads |
|---|---|---|
| Node.js | Starts a package.json script through npm | NPM_RUN (start by default), NODE_ENV, DEV_MODE |
| Python | Uses gunicorn when installed, else runs an app script or app file | APP_MODULE, APP_SCRIPT, APP_FILE, WEB_CONCURRENCY |
| Java (OpenJDK) | Launches the built jar with a tuned java command | JAVA_OPTS_APPEND, JAVA_MAX_MEM_RATIO, JAVA_ARGS |

Names and defaults vary between image versions, so check the README of the exact tag you build from. Because these are read at run time, a Deployment variable works here, unlike the build time variables from the environment variables topic.

> **Note**
> 
> OpenShift runs pods with a random user ID by default. A run script must not assume it is user 1001 or root, and should write only to folders the image made group writable, such as /opt/app-root/src or /tmp.

---

## 4. Why exec Matters

When a pod is deleted during a rollout, the kubelet sends `SIGTERM` to process ID 1 in the container, waits for the grace period (30 seconds by default), and then sends `SIGKILL`. Whether your app ever hears that SIGTERM depends on the last line of the run script.

![Decision diagram of what happens on SIGTERM. A black node: the kubelet sends SIGTERM to PID 1 in the container. If the run script did not use exec, PID 1 is bash and the signal is ignored, which leads to a grey node: SIGKILL after 30 seconds and connections are cut. If the run script used exec, PID 1 is node and the shutdown handler runs, highlighted in yellow, which leads to a clean exit in 2 seconds where requests finish.](../images/openshift-run-scripts/1796026149364-852605264.png)

*Without exec the app never hears SIGTERM. With exec it does.*

- **Without exec:** bash starts node as a child and waits. Bash is PID 1. A PID 1 process without its own handler does not act on SIGTERM, and bash does not forward it, so node never hears it.
- **With exec:** bash replaces itself with node. Node becomes PID 1, receives SIGTERM directly, and its handler closes connections cleanly.

> A run script should end with exec. Anything after that line never runs, and that is exactly the point.

---

## 5. Writing a Custom Run Script

#### The wrapper pattern

Most of the time, keep the default and add a check in front of it. This wrapper refuses to start without a database URL, then hands over with exec.

```bash
#!/bin/bash
set -euo pipefail
if [ -z "${DATABASE_URL:-}" ]; then
  echo "---> DATABASE_URL is not set, refusing to start" >&2
  exit 1
fi
echo "---> Config looks fine, handing over to the default run script"
exec /usr/libexec/s2i/run
```

*Saved as .s2i/bin/run. A missing setting fails fast with a clear log line instead of a confusing crash later.*

#### The full replacement

Rishi's service needed to start node directly, not through npm, so the team replaced the script. This is the old version that caused the trouble.

```bash
#!/bin/bash
cd /opt/app-root/src || exit 1
echo "---> Starting tracking service"
node server.js
```

*The broken version: bash stays as PID 1 and waits for node.*

And the fixed one. The only change that matters for signals is the last line.

```bash
#!/bin/bash
set -euo pipefail
cd /opt/app-root/src
echo "---> Starting tracking service on port ${PORT:-8080}"
exec node server.js
```

*The fixed version: exec turns the script into the node process.*

Remember to set the executable bit with `git update-index --chmod=+x .s2i/bin/run`, exactly as for assemble. The script also must not start the app in the background with a trailing ampersand; if the script exits, the container exits.

---

## 6. Checking a Running Pod

You can see which process is PID 1 without any extra tools, because Linux exposes it under `/proc`.

```bash
oc exec deployment/tracking -- cat /proc/1/comm
```

On Rishi's cluster the output was this before the fix, and `node` after it.

```plaintext
bash
```

Then time a rollout. The output below is from after the fix on an OpenShift 4.16 cluster; your timing will differ.

```bash
oc rollout restart deployment/tracking
time oc rollout status deployment/tracking
```

```plaintext
deployment.apps/tracking restarted
Waiting for deployment "tracking" rollout to finish: 2 out of 8 new replicas have been updated...
...
deployment "tracking" successfully rolled out

real    0m48.211s
```

---

## 7. Rishi's Fix, Step by Step

1. **Confirm the symptom:** old pods always took exactly the grace period to disappear, and the app's shutdown log line never appeared.
2. **Check PID 1:** `cat /proc/1/comm` printed bash, not node.
3. **Fix the script:** add `exec` before `node server.js` and `set -euo pipefail` at the top.
4. **Check for overrides:** the Deployment had no command or args, so the run script was really in use.
5. **Rebuild and roll out:** a normal `oc start-build tracking` produced the new image.
6. **Verify:** PID 1 became node, the shutdown log line appeared, and a full rollout dropped from about 4 minutes to under 1.

> 💡 **What changed**
> 
> The app code was already correct. It had a SIGTERM handler the whole time, it just never received the signal. One word in the run script let the platform and the app finally talk to each other, and driver reconnect storms after deploys stopped.

---

## 8. Common Myths

**✅ Pros**

- Reality: the run script runs on every container start, including restarts after a crash.
- Reality: a command or args in the Deployment replaces it completely.
- Reality: without exec, bash is PID 1 and the app never sees SIGTERM.
- Reality: run reads variables at start, so Deployment env changes take effect after a rollout.

**❌ Cons**

- Myth: the run script runs once, when the image is built.
- Myth: the run script always runs, whatever the Deployment says.
- Myth: a good SIGTERM handler in the app is enough on its own.
- Myth: changing APP_MODULE or NPM_RUN needs a new build.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Starting the app without exec | SIGTERM is lost, pods wait for SIGKILL | End the script with exec |
| Installing packages in run | Slow starts and failures when the network is down | Move that work into assemble |
| Starting the app in the background with & | The script exits and the container stops | Run the app in the foreground with exec |
| Assuming a fixed user ID | Permission denied on random UID clusters | Write only to group writable folders |
| Setting command in the Deployment for a small tweak | The run script and its defaults are skipped | Use run script variables or a wrapper |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is the S2I run script? | Default image command, runs at every container start, reads runtime env, starts the app |
| Assemble versus run? | Assemble once per build, run on every start; build work never belongs in run |
| Why use exec in a run script? | Makes the app PID 1 so it gets SIGTERM and shuts down gracefully |
| Pods always take 30 seconds to terminate. Why? | SIGTERM not reaching the app, often a shell as PID 1; check /proc/1/comm |
| When does the run script not run at all? | When the Deployment sets command or args |

#### A weak answer and a strong one

> The run script starts the application when the container starts.

> The run script becomes the image's default command, so it runs on every container start. It reads runtime variables like APP_MODULE or NPM_RUN and should end with exec so the app becomes PID 1 and receives SIGTERM. I once found pods taking the full 30 second grace period on every rollout; /proc/1/comm showed bash, and adding exec brought the rollout under a minute.

The strong answer explains when the script runs, why exec matters, and proves it with a real debugging story.

---

## 11. Try This Today

This takes about 30 minutes on the free Developer Sandbox for Red Hat OpenShift.

- **Fork a sample:** fork `https://github.com/sclorg/nodejs-ex` and add `.s2i/bin/run` containing `npm start` without exec. Mark it executable and push.
- **Build it:** `oc new-app nodejs~https://github.com/YOUR_USER/nodejs-ex.git --name lab`.
- **Look at PID 1:** `oc exec deployment/lab -- cat /proc/1/comm` should print bash.
- **Time a delete:** `time oc delete pod -l deployment=lab` and note how long it takes.
- **Fix and repeat:** change the line to `exec npm start`, push, rebuild, and run both checks again. Then clean up with `oc delete all -l app=lab`.

---

## 12. Key Takeaways

- The run script is the image's default command and runs on every container start.
- S2I picks it from the BuildConfig scripts URL, then .s2i/bin/run, then the builder image.
- Always end it with exec so the app is PID 1 and receives SIGTERM.
- A command or args in the Deployment skips the run script entirely.
- Keep build work in assemble; run should only read settings and start the app.
- Next up is **Save-artifacts**, which shows how S2I keeps downloaded dependencies from one build to speed up the next.
