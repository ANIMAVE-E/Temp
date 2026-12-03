# CLI configuration

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-cli-configuration

Meher is a platform engineer at a stock broking firm in Hyderabad. The firm runs three OpenShift clusters: dev, UAT and prod. Every new joiner followed the same onboarding page, which said: run `oc login`, and when it asks about an insecure connection, type `y`. It took about two hours per person, mostly spent copying tokens around on chat.

Then the yearly security audit arrived. The auditors found 14 laptops whose config files had `insecure-skip-tls-verify: true` for the prod API server. Worse, the shared Jenkins agent used a config file holding the personal token of an engineer who had left the company 23 days earlier, and that token still worked. The audit gave the team 30 days to fix both findings. Meher volunteered, mostly because nobody on the team could explain where `oc` actually stored any of this.

![Map of this topic. A black header node reads CLI configuration and points to six parts. The kubeconfig file, with clusters, users and contexts. TLS done properly, a CA file and never insecure. Load order, the flag, KUBECONFIG and the home file. A kubeconfig for CI, Meher's audit fix. What oc login writes, and what oc whoami reads. Interview questions, what they really ask.](../images/openshift-cli-configuration/1796027006870-971958.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What CLI Configuration Means

> 💡 **In one line**
> 
> CLI configuration is the kubeconfig file, plus a few environment variables and global flags, that tells `oc` which API server to call, how to trust its certificate, which credentials to send and which project to use by default.

`oc` keeps no secret database of its own. Every time you run a command it reads a plain YAML file called a **kubeconfig**. It is the same format kubectl uses, so one file works for both tools. When something feels like magic, such as `oc get pods` knowing your cluster and project, the answer is always in that file.

> If you cannot read your kubeconfig, you do not really know which cluster you are talking to.

---

## 2. Where oc Looks for Its Settings

`oc` decides which file to load using a fixed order. Learn it once and most "why is it using that cluster?" questions answer themselves.

![Load order from top to bottom. A black node reads oc runs a command. A yellow decision asks whether the --kubeconfig flag is set. If yes, oc loads only that file with no merging. If no, a second yellow decision asks whether the KUBECONFIG variable is set. If yes, oc merges every listed file and the first value wins. If no, it uses ~/.kube/config, the default file. All three paths lead to a black node: pick the context from --context or current-context.](../images/openshift-cli-configuration/1796027007647-638177331.png)

*The flag beats the environment variable, and the environment variable beats the default file.*

- **--kubeconfig flag:** loads exactly one file. Good for one off commands against a cluster you rarely touch.
- **KUBECONFIG variable:** a list of files separated by colons on Linux and macOS, or semicolons on Windows. oc merges them in memory.
- **~/.kube/config:** the default when nothing else is set. On Windows it is under your user profile folder.

> **Note**
> 
> When files are merged, the first file that sets a value wins. Changes are written back to the file that defined that entry, and brand new entries go into the first file in the list that exists.

---

## 3. Inside a kubeconfig File

A kubeconfig has three lists and one pointer. **clusters** say where the API server is and how to trust it. **users** hold credentials. **contexts** join one cluster, one user and a default namespace under a name. **current-context** picks the context `oc` uses when you do not say otherwise.

```bash
oc config view --minify
```

*`--minify` shows only the entries the current context uses. Secrets are hidden.*

On Meher's laptop after logging in to prod, the output looks like this; your names will differ.

```plaintext
apiVersion: v1
clusters:
- cluster:
    certificate-authority-data: DATA+OMITTED
    server: https://api.prod.ocp.example.in:6443
  name: api-prod-ocp-example-in:6443
contexts:
- context:
    cluster: api-prod-ocp-example-in:6443
    namespace: payments
    user: meher/api-prod-ocp-example-in:6443
  name: payments/api-prod-ocp-example-in:6443/meher
current-context: payments/api-prod-ocp-example-in:6443/meher
kind: Config
users:
- name: meher/api-prod-ocp-example-in:6443
  user:
    token: REDACTED
```

Notice the naming. `oc login` names the cluster after the API host with dots turned into dashes, the user as *user/cluster*, and the context as *project/cluster/user*. Those long names are ugly but unique, which is why logging in to three clusters never overwrites anything. The next topic shows how to give them friendlier names.

---

## 4. What oc login Writes and oc whoami Reads

```bash
oc login --server=https://api.prod.ocp.example.in:6443 --token="$OCP_TOKEN" --certificate-authority="$HOME/.kube/certs/prod-api-ca.crt"
```

*Copy the token from *Copy login command* in the web console user menu. Never paste it into chat or tickets.*

```plaintext
Logged into "https://api.prod.ocp.example.in:6443" as "meher" using the token provided.

You have access to 41 projects, the list has been suppressed. You can list all projects with 'oc projects'

Using project "payments".
```

That single command added or updated a cluster entry, a user entry with the token, and a context, and moved current-context to it. To check what the CLI is using right now, ask `oc whoami`:

| Command | What it prints |
|---|---|
| oc whoami | Your user name on the current cluster |
| oc whoami --show-server | The API server URL from the current context |
| oc whoami --show-context | The name of the current context |
| oc whoami --show-console | The web console URL |
| oc whoami --show-token | The token itself, so only use it in scripts, never on screen shares |

---

## 5. TLS Done Properly

The insecure prompt exists because the cluster's API certificate was signed by the company's own certificate authority, which the laptops did not trust. On a cluster like that, `oc login` without a CA file asks this:

```plaintext
The server uses a certificate signed by an unknown authority.
You can bypass the certificate check, but any data you send to the server could be intercepted by others.
Use insecure connections? (y/n):
```

Typing `y` stores `insecure-skip-tls-verify: true` in the cluster entry. From then on, anyone who can sit in the middle of the network, such as a rogue Wi Fi hotspot at a client site, can read the token as it goes by. The fix is to trust the right CA, not to switch off checking.

- **Per cluster:** pass `--certificate-authority=/path/ca.crt` to `oc login`. The CA data is then stored in the cluster entry.
- **Machine wide on RHEL or Fedora:** copy the CA to `/etc/pki/ca-trust/source/anchors/` and run `sudo update-ca-trust`; oc uses the system trust store.
- **Where the CA comes from:** the platform team, published on an internal page or in Git. Do not trust a certificate you just pulled from the server itself.

> 💡 **Why this matters**
> 
> A token is a password that never asks twice. TLS checking is the only thing stopping someone on the network from copying it. Skipping verification saves ten seconds once and leaves a hole for months.

---

## 6. A kubeconfig for CI, Built Fresh Every Run

For the Jenkins finding, Meher stopped sharing anyone's personal login. A service account called `deployer` was created in the payments project with only the edit role there, and its token and the CA file went into Jenkins as credentials. Each pipeline run builds its own kubeconfig in the workspace, uses it, and throws it away.

![CI flow in two rows. First row: a service account named deployer in the payments project, then a pipeline secret holding the token and CA file, then a fresh kubeconfig built for each job. Second row: oc apply runs with KUBECONFIG set, then the job ends and the file is deleted, then a black node shows no shared tokens and the audit passes.](../images/openshift-cli-configuration/1796027008425-621243385.png)

*No personal token ever touches the build agent, and nothing survives after the job.*

```bash
#!/usr/bin/env bash
set -euo pipefail

export KUBECONFIG="${WORKSPACE}/kubeconfig"
trap 'rm -f "$KUBECONFIG"' EXIT

oc config set-cluster prod \
  --server=https://api.prod.ocp.example.in:6443 \
  --certificate-authority="${PROD_CA_FILE}" \
  --embed-certs=true
oc config set-credentials deployer --token="${DEPLOYER_TOKEN}"
oc config set-context deploy --cluster=prod --user=deployer --namespace=payments
oc config use-context deploy

oc whoami
oc apply -k overlays/prod
```

*ci-login.sh, checked with shellcheck. The trap deletes the file even if a step fails.*

```plaintext
Cluster "prod" set.
User "deployer" set.
Context "deploy" created.
Switched to context "deploy".
system:serviceaccount:payments:deployer
```

The steps Meher rolled out across the team were:

1. **Publish the CA:** put each cluster's API CA file in the platform Git repo.
2. **Fix laptops:** remove the old entries with `oc config delete-cluster`, then log in again with `--certificate-authority`.
3. **Split files:** one file per cluster under `~/.kube/`, joined with `KUBECONFIG` in the shell profile.
4. **Lock them down:** `chmod 600` on every kubeconfig, because tokens sit inside in plain text.
5. **Fix CI:** service account token plus the script above, and revoke the leaver's sessions.

The second audit found zero insecure entries, and onboarding dropped from two hours to about 15 minutes, because the new page is three commands long.

---

## 7. Everyday Settings Worth Knowing

| Setting | Example | What it does |
|---|---|---|
| KUBECONFIG | export KUBECONFIG=~/.kube/dev:~/.kube/prod | Merges several files for this shell |
| --kubeconfig | oc --kubeconfig=~/.kube/prod get nodes | Uses one file for one command |
| --loglevel | oc get pods --loglevel=6 | Shows the config file loaded and each HTTP call; 8 adds bodies |
| --request-timeout | oc get pods --request-timeout=10s | Fails fast instead of hanging on a dead API |
| HTTPS_PROXY and NO_PROXY | export NO_PROXY=.ocp.example.in | Routes or skips the corporate proxy |
| Shell completion | source <(oc completion bash) | Tab completes commands, resources and names |

`--loglevel=6` is the fastest way to answer "which file is it using?". The first line names the file, and later lines show each request with its status code and time, like `GET https://api.prod.ocp.example.in:6443/api/v1/namespaces/payments/pods?limit=500 200 OK in 84 milliseconds`.

---

## 8. Common Myths

**✅ Pros**

- Reality: oc and kubectl read the same kubeconfig format and the same default file.
- Reality: oc login only adds or updates entries; other clusters stay in the file.
- Reality: tokens sit in the file as plain text, so file permissions matter.
- Reality: trusting the right CA file is a one time step per cluster.

**❌ Cons**

- Myth: oc keeps its own private settings separate from kubectl.
- Myth: logging in to a new cluster wipes out the old ones.
- Myth: the kubeconfig is encrypted, so it is safe to share.
- Myth: insecure-skip-tls-verify is fine because the cluster is internal.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Answering y to the insecure prompt | Tokens can be read on a hostile network | Log in with --certificate-authority |
| Sharing a kubeconfig on chat | Your token now lives in someone else's history | Share the login steps, never the file |
| Personal tokens on CI agents | Access survives after people leave | Service account token, built per job |
| World readable kubeconfig | Any local user can copy your token | chmod 600 on every kubeconfig |
| Forgetting KUBECONFIG is set | Commands go to an unexpected cluster | Check with oc whoami --show-server |
| Editing the YAML by hand | Indentation slips break every command | Use oc config set and delete subcommands |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Where does oc store login details? | The kubeconfig: clusters, users, contexts, current-context |
| In what order does oc find its config? | --kubeconfig flag, then KUBECONFIG list merged, then ~/.kube/config |
| How do you log a pipeline into OpenShift? | Service account token as a CI secret, fresh kubeconfig per run |
| Why avoid insecure-skip-tls-verify? | Token exposure to interception; trust the CA instead |
| How do you debug which cluster oc talks to? | oc whoami --show-server, oc config view --minify, --loglevel=6 |

#### A weak answer and a strong one

> oc saves the login in a config file in the home folder, and you can use oc login to change it.

> oc reads a kubeconfig with clusters, users and contexts. It uses the --kubeconfig flag first, then merges the files in KUBECONFIG, then falls back to ~/.kube/config. oc login adds a cluster, user and context and sets current-context. I always log in with the cluster CA instead of skipping TLS, keep the files at 600, and in CI I build a throwaway kubeconfig from a service account token. That is how we closed an audit finding on shared tokens.

The strong answer shows the file's structure, the load order and the security habits, and ends with a real result.

---

## 11. Try This Today

This works with the free Red Hat Developer Sandbox or OpenShift Local, in about 20 minutes:

- **Log in:** use *Copy login command* from the console, then run `oc whoami --show-server` and `oc whoami --show-context`.
- **Read the file:** `oc config view --minify` and match each line to clusters, users and contexts.
- **Isolate a session:** `export KUBECONFIG=$HOME/.kube/sandbox`, log in again, and check that `~/.kube/config` did not change.
- **Watch the calls:** run `oc get pods --loglevel=6` and find the config file path and the GET request in the output.
- **Lock it:** `chmod 600 ~/.kube/*` and confirm with `ls -l ~/.kube`.

---

## 12. Key Takeaways

- oc reads a kubeconfig file with clusters, users, contexts and a current-context.
- Load order is the --kubeconfig flag, then the merged KUBECONFIG list, then ~/.kube/config.
- oc login writes all three entries; oc whoami and oc config view --minify show what is in use.
- Trust the cluster CA instead of skipping TLS, and keep kubeconfig files at mode 600.
- In CI, build a fresh kubeconfig from a service account token and delete it after the job.
- Next up is **Contexts**, which shows how to switch safely between clusters and projects and how to stop running a dev command on prod.
