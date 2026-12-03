# CLI plugins

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cli-plugins

Inaya was a site reliability engineer at a logistics company in Hyderabad. The company ran its shipment tracking platform on an OpenShift cluster with 70 projects, and a level two support team of 9 engineers handled the night tickets. Most of those tickets said the same thing: a pod is restarting, please check. About 35 of them came in every week.

Every engineer handled them a little differently. One ran `oc get pods` and `oc logs`. Another forgot `--previous` and read logs from the new container, which said nothing useful. A third copied the wrong pod name and spent ten minutes on a healthy pod. Inaya timed a few tickets and found the first look alone took 15 minutes on average, mostly typing and retyping the same five commands. Nine people were losing close to 9 hours a week to copy and paste.

Inaya did not want a new tool or a dashboard. The team already lived in `oc`. The fix was to teach `oc` one new command, and OpenShift has a simple, official way to do that: CLI plugins.

![Map of this topic. A black header node reads CLI plugins and points to six parts. What a plugin is, an oc- file on PATH. How oc finds it, PATH search and naming. Writing your own, a small bash script. Krew, install plugins by name. Team rollout, Inaya's triage plugin. And interview questions, what they really ask.](../images/openshift-cli-plugins/1796026874601-902089104.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a CLI Plugin Is

> 💡 **In one line**
> 
> An oc CLI plugin is any executable file on your PATH whose name starts with oc- or kubectl-, which oc runs as if it were a built in subcommand, so oc-triage becomes oc triage.

The OpenShift CLI uses the same plugin mechanism as `kubectl`. There is no plugin API to learn, no registration step and nothing to install on the cluster. A plugin is just a program. It can be a bash script, a Python script or a compiled Go binary. If the file is executable, sits in a directory on your PATH and has the right name prefix, `oc` will find it.

Plugins run on your machine, not on the cluster. They use whatever login you already have in your kubeconfig, so a plugin can only do what your own user is allowed to do. That makes them a safe place to package the commands a team repeats every day.

---

## 2. How oc Finds and Runs a Plugin

When you type a command, `oc` first checks its own list of built in commands. Only when the word is unknown does it look on your PATH.

![Flow from top to bottom. You type oc triage api-x2kqp. Oc checks whether triage is a built in command such as get, logs or rollout. If not, it searches PATH for a file named oc-triage or kubectl-triage. It runs that file with the same environment and the same kubeconfig. The plugin output, showing the pod, events and last logs, comes back to your terminal.](../images/openshift-cli-plugins/1796026877260-730097165.png)

*Built in commands always win. A plugin only runs when oc does not know the word.*

- **Arguments:** everything after the plugin name is passed straight to the program. `oc triage api-x2kqp logistics-prod` gives the script two arguments.
- **Environment:** the plugin inherits your shell environment, including `KUBECONFIG`. When the plugin itself calls `oc`, it talks to the same cluster and project you are logged in to.
- **Exit code:** whatever the plugin returns becomes the exit code of the `oc` command, so scripts and CI jobs can rely on it.
- **Prefixes:** both `oc-` and `kubectl-` names work, which is why most plugins written for Kubernetes also work with `oc`.

---

## 3. Writing Your First Plugin

Here is the plugin Inaya wrote. It takes a pod name and an optional project, and prints the four things every restart ticket needs: pod status, restart reason, recent events and the logs of the container that crashed.

```bash
#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 || "$1" == "-h" || "$1" == "--help" ]]; then
  echo "usage: oc triage POD [PROJECT]" >&2
  exit 1
fi

pod="$1"
ns="${2:-$(oc project -q)}"

echo "== Pod"
oc get pod "$pod" -n "$ns" -o wide

echo
echo "== Containers"
oc get pod "$pod" -n "$ns" -o jsonpath='{range .status.containerStatuses[*]}{.name}{"  restarts="}{.restartCount}{"  last="}{.lastState.terminated.reason}{"\n"}{end}'

echo
echo "== Recent events"
oc get events -n "$ns" --field-selector "involvedObject.name=$pod" --sort-by=.lastTimestamp | tail -n 5

echo
echo "== Last 15 log lines before the restart"
oc logs "$pod" -n "$ns" --previous --tail=15 2>/dev/null || echo "no previous container logs"
```

*The file is named `oc-triage`. `oc project -q` prints only the current project name, so the second argument is optional.*

A few details matter. `set -euo pipefail` stops the script on the first real error. The `jsonpath` query reads `lastState.terminated.reason`, which is where OpenShift records why the previous container died. `--previous` reads logs from the crashed container instead of the fresh one. The script passes shellcheck with no warnings, which is worth doing for any plugin a whole team will run.

#### Running it

```bash
oc triage shipment-api-6f9c7d8b5-x2kqp logistics-prod
```

On a cluster running OpenShift 4.18 the output looks like this; your names and numbers will differ.

```plaintext
== Pod
NAME                           READY   STATUS             RESTARTS      AGE   IP            NODE       NOMINATED NODE   READINESS GATES
shipment-api-6f9c7d8b5-x2kqp   0/1     CrashLoopBackOff   7 (2m ago)    41m   10.128.4.37   worker-2   <none>           <none>

== Containers
shipment-api  restarts=7  last=Error

== Recent events
LAST SEEN   TYPE      REASON    OBJECT                             MESSAGE
2m10s       Normal    Pulled    pod/shipment-api-6f9c7d8b5-x2kqp   Container image "image-registry.openshift-image-registry.svc:5000/logistics-prod/shipment-api@sha256:4be1..." already present on machine
2m9s        Normal    Created   pod/shipment-api-6f9c7d8b5-x2kqp   Created container shipment-api
2m9s        Normal    Started   pod/shipment-api-6f9c7d8b5-x2kqp   Started container shipment-api
14s         Warning   BackOff   pod/shipment-api-6f9c7d8b5-x2kqp   Back-off restarting failed container shipment-api in pod shipment-api-6f9c7d8b5-x2kqp_logistics-prod(...)

== Last 15 log lines before the restart
2026-11-30 01:12:44 INFO  Starting ShipmentApiApplication
2026-11-30 01:12:51 ERROR HikariPool-1 - Exception during pool initialization
java.net.UnknownHostException: shipments-db.logistics-prd.svc
```

The last line gives the answer in seconds: someone typed `logistics-prd` instead of `logistics-prod` in the database host. Before the plugin, reaching that line took five commands and a lot of scrolling.

---

## 4. Installing and Listing Plugins

Installing a plugin means putting an executable file in a directory on your PATH. A directory in your home folder avoids needing sudo.

```bash
mkdir -p ~/.local/bin
install -m 0755 oc-triage ~/.local/bin/
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
oc plugin list
```

*`install -m 0755` copies the file and makes it executable in one step.*

`oc plugin list` scans every PATH directory and prints what it finds. It also warns about problems, which makes it the first command to run when a plugin is not working. On a Linux jump host the output can look like this:

```plaintext
The following compatible plugins are available:

/home/inaya/.local/bin/oc-triage
/home/inaya/.local/bin/oc-get
  - warning: oc-get overwrites existing command: "oc get"
/usr/local/bin/oc-triage
  - warning: /usr/local/bin/oc-triage is overshadowed by a similarly named plugin: /home/inaya/.local/bin/oc-triage
error: 2 plugin warnings were found
```

Two warnings appear here. A file called `oc-get` will never run, because `get` is a built in command. And an older copy of `oc-triage` in `/usr/local/bin` is hidden by the newer one, because the directory listed first in PATH wins.

---

## 5. Naming Rules That Decide What Runs

The file name is the whole interface, so the naming rules are worth learning once.

| File name on PATH | Command you type | Why |
|---|---|---|
| oc-triage | oc triage | Prefix removed, the rest becomes the command |
| kubectl-neat | oc neat | kubectl- plugins work with oc as well |
| oc-triage-pod | oc triage pod | Each dash becomes a space, giving a subcommand |
| oc-view_secret | oc view-secret | An underscore lets you type a dash in the command |
| oc-logs | never runs | Built in commands cannot be replaced |
| oc-triage without execute bit | never runs | oc plugin list warns that it is not executable |

When both `oc-triage` and `oc-triage-pod` exist, typing `oc triage pod web-1` runs the longer match, `oc-triage-pod`, with `web-1` as its argument. Keep plugin names short and specific so these rules never surprise anyone.

---

## 6. Krew: Installing Plugins by Name

Writing small plugins is easy, but hundreds of good ones already exist. **Krew** is the plugin manager from the Kubernetes SIG CLI community. It keeps an index of plugins, downloads the right build for your system, checks the file hash and puts a link in `~/.krew/bin`. Red Hat documents using Krew with `oc`; check the docs for your OpenShift version, because Red Hat has listed this as a Technology Preview feature.

![Krew flow in two rows. First row: the Krew index, a Git repo of plugin manifests. Then oc krew install neat downloads and verifies the plugin. It lands in ~/.krew/bin as a kubectl-neat link. Second row: PATH includes that folder through an export line in ~/.bashrc. Finally oc neat works and prints clean YAML.](../images/openshift-cli-plugins/1796026878758-130113540.png)

*Krew only manages files in ~/.krew/bin. oc still finds the plugins the normal way, through PATH.*

After installing Krew with the steps on its official site, add its folder to PATH and install plugins by name:

```bash
export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"
oc krew update
oc krew search neat
oc krew install neat tree
oc krew list
```

Krew installs plugins with the `kubectl-` prefix, which `oc` accepts. The list output looks like this; your versions will differ.

```plaintext
PLUGIN  VERSION
krew    v0.4.5
neat    v2.0.4
tree    v0.4.6
```

#### Plugins worth knowing

| Plugin | What it does | Example |
|---|---|---|
| neat | Strips managed fields, status and defaults from YAML | oc get deploy api -o yaml \| oc neat |
| tree | Shows owner chains like Deployment to ReplicaSet to Pod | oc tree deployment api |
| view-secret | Decodes a secret key without manual base64 | oc view-secret db-creds password |
| resource-capacity | Sums requests and limits per node | oc resource-capacity --util |
| stern | Tails logs from many pods at once | oc stern shipment-api |

> **Note**
> 
> Krew plugins come from the community and are not security audited by Krew, Kubernetes or Red Hat. A plugin runs with your token, so read the source or stick to well known plugins before installing anything on a jump host that can reach production.

---

## 7. Inaya's Team Rollout

A plugin on one laptop helps one person. Inaya wanted all 9 engineers on the same version, so the plugin went through the same steps as any other piece of team tooling.

1. **Put it in Git:** a small `ops-plugins` repo holds `oc-triage` and a README with usage.
2. **Lint on every change:** a CI job runs `shellcheck` on every file in the repo before merge.
3. **Install from one place:** the shared jump host gets the plugin in `/usr/local/bin`, and laptops copy it to `~/.local/bin`.
4. **Check the install:** each engineer runs `oc plugin list` and confirms there are no warnings.
5. **Use it in the runbook:** the restart ticket runbook now starts with `oc triage POD PROJECT` and asks for its output in the ticket.

Within two weeks the average first look on a restart ticket dropped from 15 minutes to about 3. The bigger win was consistency: every ticket now carried the same four sections, so the day team could pick up a night ticket without asking what had already been checked.

> 💡 **Why plugins and not a web tool**
> 
> The team already knew oc, already had logins and already had the right permissions. A plugin added one command and needed no server, no new access and no training beyond a single line in the runbook.

---

## 8. Common Myths

**✅ Pros**

- Reality: a plugin is any executable named oc- or kubectl- on PATH, in any language.
- Reality: plugins run locally with your own login, so they cannot do more than you can.
- Reality: most kubectl plugins work unchanged with oc.
- Reality: built in commands always win, so a plugin cannot replace oc get.

**❌ Cons**

- Myth: plugins must be written in Go against a special SDK.
- Myth: a plugin gets cluster admin powers or runs inside the cluster.
- Myth: kubectl plugins need to be rewritten for OpenShift.
- Myth: you can override a built in command with your own version.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Forgetting chmod +x | oc says the command is unknown | Use install -m 0755 and check oc plugin list |
| Naming a plugin oc-logs | It never runs because logs is built in | Pick a new name such as oc-lastlogs |
| Two copies in different PATH folders | An old version keeps running | Read the overshadowed warning and delete one |
| Hardcoding a project name | The plugin hits the wrong project | Take the project as an argument or use oc project -q |
| Installing random Krew plugins on a prod jump host | Unreviewed code runs with your token | Review the source and keep an approved list |

---

## 10. Interview Questions on This Topic

Plugins come up when interviewers want to see whether you automate repetitive work or just type faster.

| Question | What a strong answer includes |
|---|---|
| How does oc discover plugins? | Executable files named oc- or kubectl- found on PATH, checked with oc plugin list |
| Can a plugin override oc get? | No, built in commands always win and oc plugin list warns about it |
| How do you make a subcommand? | Dashes in the file name, so oc-triage-pod becomes oc triage pod |
| What is Krew? | A plugin manager with an index, installs into ~/.krew/bin, needs PATH set |
| What permissions does a plugin have? | Exactly the user's own, because it uses the same kubeconfig |

#### A weak answer and a strong one

> Plugins are extra commands you can add to oc to make it do more things.

> A plugin is any executable on PATH named oc- or kubectl-, and oc runs it when the command is not built in, passing the arguments and the environment through. It uses my own kubeconfig, so it has my permissions and nothing more. On my last team I wrote an oc-triage bash plugin that gathers pod status, restart reason, events and previous logs, linted it with shellcheck in CI, and cut our first look on restart tickets from 15 minutes to 3.

The strong answer explains discovery, mentions the security boundary and ends with a measured result from real work.

---

## 11. Try This Today

This takes about 20 minutes on any Linux or Mac machine. You do not even need a cluster to test discovery, because `kubectl` uses the same rules.

- **Write:** a file called `oc-hello` containing `#!/usr/bin/env bash` and `echo "hello, args: $*"`.
- **Install:** `install -m 0755 oc-hello ~/.local/bin/` and make sure `~/.local/bin` is on PATH.
- **Check:** run `oc plugin list` (or `kubectl plugin list` after renaming to `kubectl-hello`) and confirm it appears.
- **Run:** `oc hello one two` and see both arguments printed.
- **Extend:** if you have a free Developer Sandbox for Red Hat OpenShift, turn it into the triage script from section 3 and run it on one of your pods.

---

## 12. Key Takeaways

- An oc plugin is any executable on PATH whose name starts with oc- or kubectl-.
- oc runs a plugin only when the command is not built in, and passes arguments and environment straight through.
- Plugins use your own kubeconfig, so they have your permissions and no more.
- Dashes in the file name make subcommands, and the first match on PATH wins.
- oc plugin list finds plugins and warns about shadowing, overwrites and missing execute bits.
- Krew installs community plugins like neat and tree into ~/.krew/bin; review them before use.
- Next up is **Projects**, which explains how OpenShift wraps a namespace with ownership, display names and self service so teams can safely share one cluster.
