# oc project

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-project

Ishaan was one of three DevOps engineers at an edtech company in Hyderabad that ran online mock exams for engineering colleges. Their OpenShift cluster held a project for each stage: `exams-dev`, `exams-qa` and `exams-staging`. Staging was not a toy. Partner colleges used it for practice tests before the real exam, and one Thursday evening 1,800 students from a college in Warangal were halfway through a mock paper on it.

Ishaan had two terminal tabs open. In the first, an hour earlier, Ishaan had run `oc project exams-staging` to read some logs. In the second tab, Ishaan was cleaning up a broken test release and ran `oc delete all -l app=exam-api`, fully sure that tab was still in `exams-dev`. It was not. Both tabs shared one kubeconfig file, so the switch in the first tab had moved the second one too. The staging exam API vanished, and students saw a blank screen for 25 minutes while Ishaan redeployed it.

Nothing was wrong with OpenShift. The command did exactly what it was told. The gap was in how Ishaan understood `oc project`: where the current project lives, who shares it, and how to work safely across several projects.

![Map of this topic. A black header node, oc project, points to six parts: projects and namespaces, what you switch between. Seeing where you are, oc project and oc projects. Switching and the -n flag, one file for every terminal. Creating projects with oc new-project. Guard rails, a prompt and safe scripts. And interview questions, what they really ask.](../images/openshift-oc-project/1796027306123-132306017.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Project Is and What oc project Does

> 💡 **In one line**
> 
> `oc project` shows or changes the default project for your `oc` commands, by updating the namespace in your current kubeconfig context, so every command without `-n` lands there.

An OpenShift **project** is a Kubernetes **namespace** with a few extras. It carries a display name and a description, it is created through a request that sets up permissions for whoever asked, and the list of projects you see is filtered to the ones you are allowed to access. Pods, Services, Routes, Secrets and almost everything else you deploy live inside one project.

Most `oc` commands work on one project at a time. If you do not name one with `-n`, `oc` uses the **current project** stored in kubeconfig. `oc project` is the command that reads and changes that value. It does not move anything on the cluster and it does not change what you are allowed to do. It only changes where your next command points.

---

## 2. Seeing Where You Are

With no arguments, `oc project` tells you the current project and the server. This should be the first thing you type in any terminal you have not looked at for a while.

```bash
oc project
```

*Prints the current project and the cluster it belongs to.*

```plaintext
Using project "exams-staging" on server "https://api.ocp.example.com:6443".
```

Scripts and shell prompts need just the name, without the sentence around it. The `-q` flag does that.

```bash
oc project -q
```

```plaintext
exams-staging
```

To see every project you can switch to, use `oc projects`. The star marks the current one. For a table with display names and status, use `oc get projects`. The outputs below are from Ishaan's login; yours will list your own projects.

```bash
oc projects
```

```plaintext
You have access to the following projects and can switch between them with 'oc project <projectname>':

    exams-dev
    exams-qa
  * exams-staging

Using project "exams-staging" on server "https://api.ocp.example.com:6443".
```

```bash
oc get projects
```

```plaintext
NAME            DISPLAY NAME          STATUS
exams-dev       Exams Development     Active
exams-qa        Exams QA              Active
exams-staging   Exams Staging         Active
```

> **Note**
> 
> A normal developer usually cannot run `oc get namespaces`, because that needs cluster wide list rights. `oc get projects` works for everyone because it only returns the projects you have access to.

---

## 3. Switching Projects, and Who Else Moves With You

Give `oc project` a name and it switches.

```bash
oc project exams-dev
```

```plaintext
Now using project "exams-dev" on server "https://api.ocp.example.com:6443".
```

Behind that line, `oc` first checks with the API server that you can actually see `exams-dev`. Then it changes the namespace in your kubeconfig context. On a fresh login it creates or selects a context named in the form `project/server/user`, such as `exams-dev/api-ocp-example-com:6443/ishaan`.

![How a project switch spreads, from top to bottom. A white node, oc project exams-qa typed in terminal 1, leads to a yellow API check that asks whether this user can see the project. That leads to a yellow node, ~/.kube/config updated, where the context namespace changes. From there three black nodes branch out side by side: terminal 1 is now in exams-qa, terminal 2 is also in exams-qa, and a script run later is also in exams-qa.](../images/openshift-oc-project/1796027307439-865391415.png)

*The current project lives in a file, not in your terminal tab.*

That is the whole story of Ishaan's incident. The current project is not stored per tab or per window. It sits in `~/.kube/config`, and every terminal that reads that file sees the change the moment one of them switches. Run `oc project exams-staging` in one tab and the other ten tabs are in staging too.

If you really need two tabs pointed at two projects, give one of them its own file:

```bash
cp ~/.kube/config ~/.kube/staging
export KUBECONFIG=~/.kube/staging
oc project exams-staging
```

*Only this tab reads the staging file, so switching here no longer moves your other tabs.*

---

## 4. The -n Flag: Work Without Switching

Often you do not need to switch at all. Every namespaced `oc` command accepts `-n`, short for `--namespace`, which overrides the current project for that one command and leaves kubeconfig alone.

```bash
oc get pods -n exams-qa
oc logs deployment/exam-api -n exams-staging --tail=20
```

*Read from two projects without changing your current one.*

| Way to choose a project | How long it lasts | Changes kubeconfig? | Best for |
|---|---|---|---|
| `oc project NAME` | Until you switch again | Yes | Long interactive work in one project |
| `-n NAME` on a command | That one command | No | Scripts, quick reads, anything risky |
| `oc config set-context --current --namespace=NAME` | Until changed | Yes | Same effect as oc project, kubectl style |
| Separate `KUBECONFIG` file | That terminal session | Only its own file | Two projects or clusters side by side |
| `oc new-project NAME` | Until you switch again | Yes, unless `--skip-config-write` | Creating and entering a new project |

A simple rule many teams follow: interactive reading can rely on `oc project`, but anything that deletes, scales or applies in a shared project should spell out `-n`. A script should never depend on whatever project the person running it happened to be in.

---

## 5. Creating and Deleting Projects

`oc new-project` asks the cluster for a new project and, by default, switches you into it.

```bash
oc new-project exams-ishaan --display-name="Exams sandbox for Ishaan" --description="Personal sandbox for load test scripts"
```

```plaintext
Now using project "exams-ishaan" on server "https://api.ocp.example.com:6443".

You can add applications to this project with the 'new-app' command. For example, try:
```

The output continues with a few sample commands. Project names must be lowercase DNS labels: letters, digits and hyphens, at most 63 characters. Names that start with `openshift-` or `kube-` are reserved for the platform and are refused.

Under the hood, `oc new-project` creates a **ProjectRequest**. The cluster runs it through the project request template and builds the real objects for you.

![What oc new-project creates. A black node, oc new-project sends a ProjectRequest, points to a yellow node, the project request template, default or custom. The template produces three white nodes side by side: the namespace with display name and description, an admin RoleBinding for the requester, and service accounts, default and friends. All three lead to a black final node: you are switched in, and oc prints Now using project.](../images/openshift-oc-project/1796027308554-303115569.png)

*One request, several objects. The requester becomes admin of the new project.*

You can send the same request from a file, which is handy in onboarding scripts. A ProjectRequest can only be created, not applied or updated:

```yaml
apiVersion: project.openshift.io/v1
kind: ProjectRequest
metadata:
  name: exams-ishaan
displayName: Exams sandbox for Ishaan
description: Personal sandbox for load test scripts
```

*Create it with oc create -f projectrequest.yaml.*

Deleting a project deletes everything in it: pods, routes, secrets, persistent volume claims and their data, depending on the storage reclaim policy.

```bash
oc delete project exams-ishaan
oc get project exams-ishaan
```

```plaintext
project.project.openshift.io "exams-ishaan" deleted
NAME           DISPLAY NAME               STATUS
exams-ishaan   Exams sandbox for Ishaan   Terminating
```

The project shows `Terminating` for a short while as finalizers clean up, then disappears. If you deleted your current project, run `oc project` with another name before doing anything else.

---

## 6. Who Can Create Projects

On a default cluster, every user who logs in through OAuth can create projects. That right comes from the `self-provisioner` cluster role, bound to the `system:authenticated:oauth` group by the `self-provisioners` ClusterRoleBinding.

- **Locking it down:** many companies remove that binding so only a platform team or an onboarding pipeline creates projects. Users then see a forbidden error and a message from the cluster admins.
- **Custom templates:** admins can point the cluster at their own project request template to add a ResourceQuota, a LimitRange or NetworkPolicies to every new project automatically.
- **Admin creation:** `oc adm new-project` lets a cluster admin create a project for someone else, for example with a node selector, without becoming its admin.
- **Giving access:** a project admin shares it with `oc adm policy add-role-to-user edit priya -n exams-qa`, after which it shows up in Priya's `oc projects` list.

---

## 7. Guard Rails: Always Know Where You Are

The cheapest fix for Ishaan's problem is to make the current project impossible to miss. Add this to `~/.bashrc` so the prompt always shows it:

```bash
oc_ps1() {
  local p
  p="$(oc project -q 2>/dev/null)" || return 0
  printf '[%s] ' "${p}"
}
PS1='$(oc_ps1)\u@\h:\w\$ '
```

*The single quotes are on purpose, so the function runs again every time the prompt is drawn.*

A prompt then looks like `[exams-staging] ishaan@jumpbox:~$`. On a slow network the extra call can add a small delay to each prompt, which most people accept for the safety.

The second guard is a small wrapper that asks you to type the project name before risky verbs in staging or prod projects:

```bash
#!/usr/bin/env bash
set -euo pipefail

project="$(oc project -q)"
server="$(oc whoami --show-server)"

case "${1:-}" in
  delete|scale|patch|apply|rollout)
    if [[ "${project}" == *-staging || "${project}" == *-prod ]]; then
      read -r -p "Run 'oc $*' in ${project} on ${server}? Type the project name: " answer
      if [[ "${answer}" != "${project}" ]]; then
        echo "Cancelled." >&2
        exit 1
      fi
    fi
    ;;
esac

exec oc "$@"
```

*ocsafe: saved in ~/bin and used instead of oc for day to day work.*

---

## 8. Ishaan's Thursday, Replayed Properly

After the incident review, Ishaan changed a handful of habits. Here is how the same cleanup goes now.

1. **Look first:** the prompt reads `[exams-staging]`, so Ishaan notices before typing anything.
2. **Name the target:** the cleanup becomes `oc delete all -l app=exam-api -n exams-dev`, which cannot touch staging whatever the current project is.
3. **Separate risky tabs:** a staging tab uses its own `KUBECONFIG` file, so switching there never moves other tabs.
4. **Use the wrapper:** `ocsafe delete` in a staging project asks for the project name to be typed.
5. **Experiment in a sandbox:** load test scripts now run in `exams-ishaan`, created with `oc new-project`.
6. **Reduce access:** the team lead changed engineers to the `view` role on staging, with deploys done only by the pipeline.

> 💡 **What changed**
> 
> The commands were never dangerous by themselves. The risk came from an invisible piece of shared state, the current project in kubeconfig. Once it was visible in the prompt and destructive commands always named their project with -n, a slip like Thursday's became very hard to make. In the next four months the team had no wrong project incidents.

---

## 9. Myths and Beginner Mistakes

**✅ Pros**

- Reality: the current project lives in kubeconfig, so all terminals sharing that file move together.
- Reality: oc project changes only where commands point, never your permissions.
- Reality: a project is a namespace with extra metadata and a permission setup on creation.
- Reality: -n gives a one command override that scripts can rely on.

**❌ Cons**

- Myth: each terminal tab remembers its own project.
- Myth: switching into a project gives you access to it.
- Myth: projects and namespaces are unrelated things.
- Myth: scripts can safely use whatever project is current.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trusting memory about the current project | Deletes or scales land in the wrong project | Show `oc project -q` in the prompt |
| Switching in one tab, working in another | Both tabs share kubeconfig and move together | Use a separate `KUBECONFIG` per risky tab |
| Scripts without `-n` | Behaviour depends on who runs them | Pass the project explicitly every time |
| Deleting the current project, then carrying on | Commands fail or hit nothing | Run `oc project NAME` right after |
| Testing in shared projects | Experiments disturb other teams | Create a personal project with `oc new-project` |

---

## 10. Interview Questions on This Topic

Interviewers use this topic to check whether you understand how `oc` keeps state, which matters a lot on call.

| Question | What a strong answer includes |
|---|---|
| Project versus namespace? | Project is a namespace plus display name, description, request flow and filtered listing |
| Where is the current project stored? | Namespace field of the current kubeconfig context |
| How do you run a command in another project without switching? | The -n or --namespace flag |
| What happens on oc new-project? | ProjectRequest, template, namespace, admin RoleBinding, service accounts, switch |
| How do you stop users creating projects? | Remove the self-provisioners binding or use an onboarding pipeline |

#### A weak answer and a strong one

> oc project is used to change the project you are working in.

> oc project reads or sets the namespace in my current kubeconfig context, so it only changes where commands point, not my permissions. Because that context is shared by every terminal using the file, I keep the project in my prompt, use -n for anything destructive and give risky tabs their own KUBECONFIG. We adopted that after a delete in the wrong project took down a staging exam for 25 minutes.

The strong answer explains where the state lives, shows awareness of the shared file and backs it with a real lesson learned.

---

## 11. Try This Today

Practise on the free Developer Sandbox for Red Hat OpenShift or on OpenShift Local. The sandbox gives you ready made projects; OpenShift Local also lets you create your own.

- **Look around:** run `oc project`, `oc project -q`, `oc projects` and `oc get projects`.
- **See the shared file:** open two terminals, switch project in one, then run `oc project` in the other.
- **Use -n:** run `oc get pods -n` with another project and confirm your current project did not change.
- **Create and delete:** on OpenShift Local run `oc new-project lab-yourname`, then `oc delete project lab-yourname` and watch it go to Terminating.
- **Add the prompt:** paste the `oc_ps1` function into `~/.bashrc` and open a new terminal.

---

## 12. Key Takeaways

- A project is a namespace with a display name, a description and permissions set up when it is created.
- `oc project` reads or changes the namespace in your current kubeconfig context, nothing more.
- All terminals that share a kubeconfig file share the current project.
- Use `-n` in scripts and for anything destructive, and show the project in your prompt.
- `oc new-project` sends a ProjectRequest and makes you admin of the new project.
- Next up is **oc get**, which shows how to list and inspect any resource in a project with filters and output formats.
