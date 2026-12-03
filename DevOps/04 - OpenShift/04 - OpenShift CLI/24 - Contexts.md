# Contexts

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-contexts

Agastya is an SRE at a logistics company in Chennai that tracks about 40,000 parcels a day. The team has two OpenShift clusters, dev and prod, and Agastya logs in to both from the same laptop. One Thursday at 4:40 PM, while cleaning up a broken test release, Agastya typed `oc delete deployment tracking-api`. The command worked instantly. A minute later the support channel lit up: the parcel tracking page was down for every customer.

Earlier that afternoon Agastya had logged in to prod to read a log file. That login had quietly switched the CLI to prod, and nothing on the screen said so. Rolling the Deployment back from Git took 22 minutes, and about 9,000 customers saw an error page in that time. In the post incident review nobody blamed Agastya, but the question on the whiteboard was simple: how do we make it impossible to not know which cluster we are on? The answer was learning contexts properly.

![Map of this topic. A black header node reads Contexts and points to six parts. What a context is, a cluster, a user and a namespace. Short, clear names, using rename and set-context. Listing and switching, with get-contexts and use-context. Agastya's prod scare, guard rails that work. The --context flag, one command and one target. Interview questions, what they really ask.](../images/openshift-contexts/1796027149220-414201601.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Context Is

> 💡 **In one line**
> 
> A context is a named entry in your kubeconfig that joins one cluster, one user and one default namespace, and the current-context decides where every `oc` command goes unless you say otherwise.

In the previous topic you saw the three lists inside a kubeconfig. Clusters say where, users say who, and contexts tie them together under a name. When you run `oc get pods` with no extra flags, `oc` looks up the current-context, takes its cluster URL, its credentials and its namespace, and sends the request.

That means one word in one file decides whether your next delete hits dev or prod. Contexts are not a convenience feature. They are a safety feature, and they only protect you if you can see them.

> The most dangerous command in OpenShift is a correct command sent to the wrong cluster.

---

## 2. Seeing Your Contexts

```bash
oc config get-contexts
```

*Lists every context. The star marks the current one.*

On Agastya's laptop on the day of the incident, the output looked like this; your names will differ.

```plaintext
CURRENT   NAME                                                CLUSTER                        AUTHINFO                               NAMESPACE
          shipments-dev/api-dev-ocp-example-in:6443/agastya   api-dev-ocp-example-in:6443    agastya/api-dev-ocp-example-in:6443    shipments-dev
*         shipments/api-prod-ocp-example-in:6443/agastya      api-prod-ocp-example-in:6443   agastya/api-prod-ocp-example-in:6443   shipments
```

The star was on prod. The names are long because `oc login` builds them as *project/cluster/user*, and the two lines differ only in a few characters in the middle. That is exactly the kind of difference a tired person misses.

| Command | What it shows |
|---|---|
| oc config current-context | Just the current context name |
| oc config get-contexts -o name | Only the names, one per line, handy in scripts |
| oc whoami --show-context | Current context, from the oc side |
| oc whoami --show-server | The API URL behind the current context |
| oc project | The current project and the server it is on |

---

## 3. How oc Picks Its Target

Every command goes through the same small decision. Knowing it lets you predict where any command will land.

![Target selection from top to bottom. A black node shows the command oc delete deployment tracking-api. A yellow decision asks whether a --context flag was given. If yes, oc uses the named context. If no, it uses current-context from the kubeconfig. Both lead into a dashed group with three parts: the cluster entry with the API server URL, the user entry with a token or certificate, and the namespace, highlighted in yellow, which applies unless -n is passed. The group leads to a black node: the request is sent to that API server.](../images/openshift-contexts/1796027150256-726641348.png)

*A context supplies the server, the credentials and the namespace. Flags on the command override them for that one command.*

- **--context:** picks a different context for one command only. The current-context in the file does not change.
- **-n or --namespace:** overrides the namespace for one command only.
- **--kubeconfig or KUBECONFIG:** changes which file the contexts come from in the first place.

---

## 4. Switching Between Contexts

```bash
oc config use-context dev
```

*Moves the star. Every later command in every terminal that reads this file now goes to dev.*

```plaintext
Switched to context "dev".
```

Notice the last part of that caption. `use-context` edits the kubeconfig file itself, so it affects every terminal window using that file, not just the one you typed in. If you have a prod tab and a dev tab open, switching in one switches both.

#### Target a context for one command

```bash
oc --context=prod get pods -n shipments
oc --context=dev delete deployment tracking-api -n shipments-dev
```

*The safest habit for anything that changes state: name the target on the command itself.*

#### Switching the project

```bash
oc project tracking
```

```plaintext
Now using project "tracking" on server "https://api.prod.ocp.example.in:6443".
```

`oc project` changes the project for the cluster and user you are already on. To do that it may switch you to a context named *project/cluster/user*, creating it if needed, which is why heavy users end up with dozens of long names. To change the namespace of the current context and keep its name, use `set-context` instead, shown in the next section.

---

## 5. Giving Contexts Short, Clear Names

Long generated names are unique but hard to read. Rename them to something a human checks at a glance.

```bash
oc config rename-context shipments/api-prod-ocp-example-in:6443/agastya prod
oc config rename-context shipments-dev/api-dev-ocp-example-in:6443/agastya dev
oc config set-context --current --namespace=shipments
oc config get-contexts
```

```plaintext
Context "shipments/api-prod-ocp-example-in:6443/agastya" renamed to "prod".
Context "shipments-dev/api-dev-ocp-example-in:6443/agastya" renamed to "dev".
Context "prod" modified.
CURRENT   NAME   CLUSTER                        AUTHINFO                               NAMESPACE
          dev    api-dev-ocp-example-in:6443    agastya/api-dev-ocp-example-in:6443    shipments-dev
*         prod   api-prod-ocp-example-in:6443   agastya/api-prod-ocp-example-in:6443   shipments
```

A renamed context still points to the same user entry, so when your token expires and you run `oc login` again, the fresh token lands in that user entry and `prod` keeps working. The login may add a long named context back, which is harmless; delete it with `oc config delete-context` if it bothers you.

#### Create a context by hand

```bash
oc config set-context prod-tracking --cluster=api-prod-ocp-example-in:6443 --user=agastya/api-prod-ocp-example-in:6443 --namespace=tracking
```

*Same cluster and user, different default namespace. Useful when you spend all day in one project.*

> **Note**
> 
> Deleting a context only removes the name. The cluster and user entries stay in the file until you remove them with `delete-cluster` and `delete-user`.

---

## 6. Agastya's Guard Rails

After the incident Agastya wrote a one page guide for the team. Nothing in it costs money or needs new tools.

![Guard rails in two rows. First row: oc login creates long context names, then rename them to dev, uat and prod, then make the prompt show the context with prod in red. Second row: keep a separate prod file that goes into KUBECONFIG only on purpose, then scripts pass --context every time, then a black node shows no more wrong cluster deletes.](../images/openshift-contexts/1796027151328-369617647.png)

*Each step makes the current target more visible or makes the wrong target harder to reach.*

1. **Rename:** every context gets a short name: `dev`, `uat` or `prod`.
2. **Show it:** the shell prompt prints the current context, with prod on a red background.
3. **Separate prod:** prod lives in `~/.kube/prod`, added to `KUBECONFIG` only in a terminal opened for prod work.
4. **Be explicit:** every script and runbook command that changes state passes `--context` and `-n`.
5. **Read before write:** run `oc whoami --show-server` before any delete, scale or patch by hand.

```bash
#!/usr/bin/env bash
set_oc_prompt() {
  local ctx
  ctx=$(oc config current-context 2>/dev/null || echo "no-context")
  if [[ "$ctx" == prod* ]]; then
    PS1="\[\e[41;97m\][${ctx}]\[\e[0m\] \w > "
  else
    PS1="[${ctx}] \w > "
  fi
}
PROMPT_COMMAND=set_oc_prompt
```

*Add to ~/.bashrc. The prompt is rebuilt before every new line, so a switch shows up at once. Checked with shellcheck.*

> 💡 **Make the wrong thing hard**
> 
> People will always get tired. Good guard rails do not depend on attention: a red prompt you cannot miss, a prod file that is not loaded by default, and scripts that name their target.

Three months later the team had zero wrong cluster incidents, and two near misses were caught because someone noticed red in the prompt before pressing Enter.

---

## 7. Ways to Point oc at a Cluster

| Method | Scope | Risk | Best for |
|---|---|---|---|
| oc config use-context | Every terminal using that file | High, it is easy to forget | Interactive work on one cluster |
| oc --context=name | One command | Low, the target is visible | Scripts and any change to prod |
| export KUBECONFIG=file | One shell session | Medium, it lasts until you close it | A dedicated prod terminal |
| oc --kubeconfig=file | One command | Low | Rarely used clusters |
| oc project name | Current cluster and user | Medium, may add contexts | Moving between projects |

---

## 8. Common Myths

**✅ Pros**

- Reality: use-context changes the file, so every terminal reading it follows.
- Reality: oc login switches current-context to the cluster you just logged in to.
- Reality: deleting a context leaves its cluster and user entries in the file.
- Reality: --context affects only the one command it is on.

**❌ Cons**

- Myth: switching context in one tab leaves other tabs alone.
- Myth: logging in to another cluster keeps you where you were.
- Myth: delete-context removes the cluster and the credentials too.
- Myth: --context changes your default for later commands.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trusting memory about the current cluster | Changes land on prod by surprise | Show the context in the prompt |
| Keeping the long generated names | dev and prod look almost the same | Rename to dev, uat and prod |
| Scripts that rely on current-context | The script follows whatever you last used | Pass --context and -n in scripts |
| Logging in to prod for a quick look | The login moves current-context to prod | Use oc --context or a separate prod file |
| One kubeconfig for everything | Prod is always one switch away | Keep prod in its own file |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a context? | A named cluster, user and namespace; current-context picks the default |
| use-context vs --context? | use-context edits the file for all terminals; --context is one command only |
| How do you avoid running a command on the wrong cluster? | Short names, prompt shows context, separate prod file, explicit --context |
| What does oc project change? | The project for the current cluster and user, possibly via a new context |
| Why might your script hit the wrong cluster? | It relied on current-context, which someone changed |

#### A weak answer and a strong one

> A context is how you switch between clusters with oc config use-context.

> A context is a named mix of cluster, user and default namespace in the kubeconfig, and current-context sets the default target. use-context edits the file, so every terminal follows it, while --context only affects one command. After a wrong cluster delete on my team we renamed contexts to dev and prod, put the context in the prompt with prod in red, moved prod into its own kubeconfig, and made every script pass --context. We have had no repeat since.

The strong answer explains the mechanism, the trap with use-context and the habits that actually prevent mistakes.

---

## 11. Try This Today

You can do this with the free Red Hat Developer Sandbox or OpenShift Local in about 15 minutes:

- **Look:** log in, then run `oc config get-contexts` and `oc config current-context`.
- **Rename:** `oc config rename-context "$(oc config current-context)" sandbox` and list the contexts again.
- **Make a second one:** `oc config set-context sandbox-other --cluster=CLUSTER --user=USER --namespace=default`, copying the cluster and user names from the list.
- **Compare:** run `oc --context=sandbox-other get pods`, then `oc config current-context` to prove the default did not move.
- **Prompt:** add the prompt function above to `~/.bashrc`, open a new terminal and switch contexts to watch it change.

---

## 12. Key Takeaways

- A context joins a cluster, a user and a default namespace under one name.
- current-context is the default target, and oc login and use-context both change it in the file.
- --context and -n override the target for one command only, which makes them the safest choice for changes.
- Rename contexts to short names and show the current one in your prompt.
- Keep prod in its own kubeconfig and make scripts name their target.
- Next up is **CLI plugins**, which shows how to extend oc with your own commands and with plugins from the community.
