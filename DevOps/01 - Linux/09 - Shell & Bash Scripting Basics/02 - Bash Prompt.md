# Bash Prompt

*Linux › Shell & Bash Scripting Basics*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/linux-bash-prompt

Charvi was an SRE at a food delivery company in Chennai, on call during a Saturday dinner rush. A cache directory on a staging server had grown to 9 GB of stale files, and the plan was simple: clear it on staging, check, then decide about production. Charvi had eight terminal tabs open. Every one of them showed almost the same prompt: `ubuntu@ip-10-0-1-23:~$` in one tab, `ubuntu@ip-10-0-2-41:~$` in another.

The cleanup command went into the wrong tab. It ran on a production app server, the app rebuilt its cache from the database all at once, and checkout slowed to a crawl for 12 minutes while around 30,000 people were trying to order dinner. Nothing was lost, but the postmortem asked one uncomfortable question: how was anyone supposed to tell those two tabs apart? The answer turned out to be a few lines of prompt configuration, and this lesson builds them.

![Map of this topic. A black header node labelled Bash Prompt points to a dashed box with six parts. What the prompt is, the PS1 variable. Reading the default, user, host and folder. PS1 to PS4 and PROMPT_COMMAND. Colours safely, by wrapping codes in brackets. Charvi's prompt, a red PROD label on 40 servers. And interview questions, what they really ask.](../images/linux-bash-prompt/1796021682832-345963149.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What the Bash Prompt Actually Is

> 💡 **In one line**
> 
> The bash prompt is the text bash prints before each command, built from the PS1 variable, which bash expands every time using special escapes like \u for user and \h for host, plus any variables or commands you put in it.

The prompt is not decoration. It is the only thing on screen that tells you *who* you are, *which machine* you are on and *where* you are before you press Enter. On a laptop that matters a little. On a fleet of servers where staging and production look identical, it matters a lot.

Because PS1 is just a shell variable, you can read it, change it for the current session, or make the change permanent in a startup file. Nothing needs to be installed.

> A good prompt answers three questions before every command: which user, which server, which environment.

---

## 2. Reading the Default Prompt

Here is what the default looks like on two common server images.

| System | Default prompt as you see it | What PS1 contains (simplified) |
|---|---|---|
| Ubuntu 24.04 on AWS | ubuntu@ip-10-0-1-23:~$ | \u@\h:\w\$ with green and blue colours |
| Amazon Linux 2023, RHEL 9 | [ec2-user@ip-10-0-1-23 ~]$ | [\u@\h \W]\$  |
| Any system as root | root@ip-10-0-1-23:~# | Same PS1; \$ turns into # |

Read it left to right: user, then host, then the current folder, where `~` means your home directory. The last character is the most important one. `$` means a normal user. `#` means root, so every command has full power over the machine.

```bash
echo "$PS1"
```

*Prints the raw PS1 template. Run it on an Ubuntu 24.04 server over SSH from a colour terminal.*

```plaintext
\[\e]0;\u@\h: \w\a\]${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ 
```

It looks scary, but most of it is colour codes. The first part sets your terminal window title. Then comes green `\u@\h`, a colon, blue `\w`, and `\$`. Ubuntu sets this in `~/.bashrc`, which every new user gets from `/etc/skel`.

---

## 3. The Escapes You Will Use

bash replaces these backslash escapes every time it prints the prompt.

| Escape | Shows | Example output |
|---|---|---|
| \u | Your user name | charvi |
| \h | Host name up to the first dot | pay-app-03 |
| \H | Full host name | pay-app-03.prod.internal |
| \w | Full current folder, with ~ for home | /var/lib/app/cache |
| \W | Only the last part of the folder | cache |
| \$ | # for root, $ for everyone else | $ |
| \t / \A | Time as HH:MM:SS / HH:MM, 24 hour | 21:14:07 / 21:14 |
| \j | Number of background jobs | 1 |
| \n | New line | puts the input on its own line |
| \[ and \] | Wrap characters that take no space | needed around colour codes |

Try one without touching any file. The change lasts only until you close the session.

```bash
PS1='\t \u@\H:\w\$ '
```

*Single quotes keep the escapes intact so bash expands them at each prompt.*

```plaintext
21:14:07 charvi@pay-app-03.prod.internal:/var/lib/app$
```

---

## 4. PS1 to PS4 and PROMPT_COMMAND

PS1 has three siblings, and one hook runs just before the prompt appears.

- **PS1:** the main prompt before each command.
- **PS2:** the continuation prompt, default `> `, shown when a line is incomplete, such as an open quote or a trailing backslash.
- **PS3:** the prompt for a `select` menu in scripts, default `#? `.
- **PS4:** printed before each line traced by `set -x`, default `+ `. Very useful for debugging scripts.
- **PROMPT_COMMAND:** a command bash runs right before printing PS1. This is where a dynamic prompt gets rebuilt.

![The prompt cycle in two rows. First row: a command ends and its status is kept in dollar question mark, then the hook PROMPT_COMMAND runs, highlighted in yellow, then PS1 is expanded with escapes and variables, highlighted in yellow. Second row: the prompt is printed and you type, then on an incomplete line PS2 is shown, in grey, and finally the command runs and the loop repeats, shown in black.](../images/linux-bash-prompt/1796021683633-863121899.png)

*Every prompt is rebuilt fresh, which is why it can show the last exit code or the current git branch.*

PS4 deserves a special mention. With a richer PS4, a `set -x` trace tells you the file and line number of every command.

```bash
export PS4='+ ${BASH_SOURCE}:${LINENO}: '
bash -x ./clear-cache.sh
```

*Single quotes make bash expand the variables at trace time. Exporting PS4 passes it to the child bash, except when running as root, where bash ignores an inherited PS4.*

```plaintext
+ ./clear-cache.sh:4: cache_dir=/var/lib/app/cache
+ ./clear-cache.sh:5: find /var/lib/app/cache -type f -mmin +60 -delete
```

---

## 5. Adding Colour Without Breaking the Line

Colours come from ANSI escape codes such as `\e[31m` for red and `\e[0m` to reset. Common ones: 31 red, 32 green, 33 yellow, 34 blue, 1 bold, 41 red background, 97 bright white text.

The catch: bash counts every character in PS1 to know where your cursor is. Colour codes print nothing, so you must wrap them in `\[` and `\]`. If you forget, long commands wrap onto the same line and history editing goes visibly wrong.

```bash
PS1='\[\e[1;32m\]\u@\h\[\e[0m\]:\[\e[1;34m\]\w\[\e[0m\]\$ '
```

*Green user and host, blue folder, every colour code wrapped in brackets.*

> **Note**
> 
> Use colour to carry meaning, not decoration. Green for normal, a red background for production, a red number for a failed command. If everything is colourful, nothing stands out.

---

## 6. Charvi's Prompt, Built Properly

After the postmortem, Charvi wrote a prompt function that every engineer would see on every server. It shows the environment as a label, turns it red on production, adds the git branch when there is one, and prints the last exit code when a command fails.

```bash
__prompt() {
  local status=$?
  local env_tag="${APP_ENV:-dev}"
  local color='\[\e[1;30;42m\]'
  local reset='\[\e[0m\]'
  local branch
  if [[ "$env_tag" == "prod" ]]; then
    color='\[\e[1;97;41m\]'
  fi
  branch=$(git branch --show-current 2>/dev/null)
  PS1="${color} ${env_tag^^} ${reset} \u@\h:\w"
  if [[ -n "$branch" ]]; then
    PS1+=" (${branch})"
  fi
  if (( status != 0 )); then
    PS1+=" \[\e[31m\]${status}${reset}"
  fi
  PS1+='\$ '
}
PROMPT_COMMAND=__prompt
```

*Saved as /etc/profile.d/prompt.sh. The function runs before every prompt and saves $? first, before anything else changes it.*

On a production server, after a failed command, the prompt now reads like this, with PROD on a red background:

```plaintext
 PROD  charvi@pay-app-03:/var/lib/app 1$
```

The label needs to know the environment. Charvi did not hardcode it per server. An Ansible play copies the function and writes one tiny tag file to all 40 servers, using a variable set per inventory group.

```yaml
- name: Tag shells with the environment
  hosts: all
  become: true
  tasks:
    - name: Install the prompt function
      ansible.builtin.copy:
        src: prompt.sh
        dest: /etc/profile.d/prompt.sh
        owner: root
        group: root
        mode: "0644"
    - name: Write the environment tag
      ansible.builtin.copy:
        dest: /etc/profile.d/env-tag.sh
        content: "export APP_ENV={{ app_env }}\n"
        owner: root
        group: root
        mode: "0644"
```

*app_env is prod in group_vars/prod.yml and staging in group_vars/staging.yml.*

![How the environment label reaches the prompt, in two rows. First row: an Ansible play with app_env set per group writes env-tag.sh into /etc/profile.d, then an SSH login starts a login shell that reads it, highlighted in yellow. Second row: APP_ENV equals prod is exported in the shell, then the __prompt function runs before every prompt, highlighted in yellow, and the result is a red PROD label that is impossible to miss, shown in black.](../images/linux-bash-prompt/1796021684220-497186658.png)

*The environment is set once per group in Ansible and shown on every prompt automatically.*

Files in `/etc/profile.d` are read by login shells, which is exactly what an SSH session starts. Charvi rolled it out in the following order.

1. **Test locally:** paste the function into a shell, run `APP_ENV=prod` and `false`, and check the label and the red 1.
2. **Lint:** `shellcheck -s bash prompt.sh` before it goes anywhere.
3. **Roll out to staging:** run the play with `--limit staging` and open a fresh SSH session to check.
4. **Roll out to production:** run the play for the prod group, then log in to one server and confirm the red label.
5. **Write it down:** the runbook now says any destructive command starts with a glance at the label.

Three weeks later, during another cache cleanup, Charvi's teammate stopped halfway through typing `find ... -delete` because the tab had turned red. That pause was the whole point.

> 💡 **What changed**
> 
> Nobody became more careful overnight. The prompt started carrying the information that a tired engineer at 9 PM needs: which server, which environment, and whether the last command failed. Good prompts turn a memory test into something you can see.

---

## 7. Common Myths

**✅ Pros**

- Reality: the prompt is a safety tool; environment labels prevent real incidents.
- Reality: a few lines of PS1 or PROMPT_COMMAND need no extra software.
- Reality: colour codes must be wrapped in \[ and \] or line editing breaks.
- Reality: a prompt function must save $? first, or it shows its own status.

**❌ Cons**

- Myth: customising the prompt is just for making the terminal look cool.
- Myth: you need a framework like Oh My Zsh to get a useful prompt.
- Myth: colour codes can go into PS1 as they are.
- Myth: $? inside a prompt function always shows your last command's code.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving every server on the default prompt | Staging and production tabs look the same | Show the environment, in red for production |
| Forgetting \[ \] around colours | Long commands overwrite the prompt line | Wrap every non printing sequence |
| Using double quotes around a static PS1 | Variables freeze at the value they had when set | Use single quotes, or rebuild PS1 in PROMPT_COMMAND |
| Slow commands in PROMPT_COMMAND | Every Enter key press lags | Keep the hook fast; avoid network calls |
| Editing PS1 only in the live session | It is gone at the next login | Put it in ~/.bashrc or /etc/profile.d |
| Using \h when hosts share a short name | Two different servers look the same | Use \H or an explicit label |

---

## 9. Interview Questions on This Topic

Prompt questions are usually short, but they reveal whether you have actually lived in a terminal on real servers.

| Question | What a strong answer includes |
|---|---|
| What is PS1? | The main prompt variable, expanded before each command, with escapes like \u, \h, \w and \$ |
| What is the difference between PS1, PS2 and PS4? | Main prompt, continuation prompt, and set -x trace prefix |
| Why wrap colour codes in \[ \]? | So bash does not count invisible characters in the prompt length |
| How do you show the git branch or last exit code? | PROMPT_COMMAND function that saves $? first and rebuilds PS1 |
| How would you stop people running commands on the wrong server? | Environment label in the prompt, red for prod, rolled out by config management |

#### A weak answer and a strong one

> PS1 is the variable that controls how the terminal looks. You can change colours with it.

> PS1 is the main bash prompt, expanded before every command, so escapes like \u, \h and \w always show the current user, host and folder. For anything dynamic I use a PROMPT_COMMAND function that saves $? first, then rebuilds PS1 with the git branch and a red exit code on failure. On servers I add an environment label from /etc/profile.d, red on production, rolled out with Ansible. It came out of an incident where someone ran a cleanup in the wrong tab.

The strong answer explains how PS1 works, shows the PROMPT_COMMAND pattern and ties the prompt to production safety.

---

## 10. Try This Today

Any free Linux shell works: WSL, a Multipass VM, a free tier cloud instance, or Git Bash on Windows.

- **Read yours:** run `echo "$PS1"`, `echo "$PS2"` and `echo "$PS4"`, and name every escape you see.
- **Change it live:** run `PS1='\A \u@\h:\W\$ '`, then type `echo 'unfinished` and press Enter to see PS2.
- **Build the function:** paste the `__prompt` function, then try `APP_ENV=prod`, `false` and a folder inside a git repo.
- **Make it stick:** add the function to `~/.bashrc`, open a new terminal and confirm it loads.

---

## 11. Key Takeaways

- The prompt comes from PS1, which bash expands fresh before every command.
- \u, \h, \w and \$ show user, host, folder and whether you are root.
- PS2 continues lines, PS3 drives select menus, and PS4 prefixes set -x traces.
- Wrap colour codes in \[ \], and save $? first inside a PROMPT_COMMAND function.
- An environment label, red on production and rolled out by config management, prevents wrong server mistakes.
- Next up is **Shell Variables**, which explains how variables like PS1 are created, read, quoted and scoped inside the shell.
