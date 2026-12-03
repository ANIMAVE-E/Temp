# Validation

*Scripting › Error Handling & Debugging*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/scripting-validation

Siddhant was the SRE at an edtech company in Hyderabad whose live classes peak at 7 PM, when about 40,000 students join from their phones. Releases went out through a small script, `deploy.sh`, that took an environment and a version and swapped the Docker container on each API server. It was seven lines long and had worked for a year.

At 6:52 PM one Tuesday a teammate ran `./deploy.sh prod` and forgot the version. The script happily built the image name `registry.example.in/learn-api:` with nothing after the colon. Docker refused it with *invalid reference format*, but the script had no `set -e`, so it carried on, stopped the running container, removed it, and then failed to start a new one. The API was down for 22 minutes during peak class time, and support logged about 1,300 tickets before Siddhant had the old version running again.

Nothing was wrong with Docker or the servers. The script simply trusted its input. This lesson is about the few lines at the top of a script that refuse bad input before anything is touched.

![Map of this topic. A black header node says Validation and points to a dashed box with six parts. Checking arguments: count, order and usage, in yellow. Report every problem: collect, then exit 2, in yellow. Checking values: allowlists, regex and ranges. Validation at work: Siddhant's 22 minute outage. Checking the server: files, tools, variables and disk. Interview questions, what they really ask, in grey.](../images/scripting-validation/1796026338886-547004014.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Validation Means in a Script

> 💡 **In one line**
> 
> Validation is checking every input and precondition a script depends on, its arguments, values, files, tools, variables and free space, right at the start, and stopping with a clear message and a non zero exit code before any real change is made.

This topic pulls together the rest of the module. `set -u` catches variables that were never set, `set -e` stops on a failed command, and exit codes tell the caller what happened. Validation goes one step further: it catches input that is *present but wrong*, like a missing version, a swapped argument or `production` where the script expects `prod`.

The principle is called **fail fast**. A script that fails in the first 100 milliseconds with "version must look like 2.14.0" costs nothing. A script that fails at step four, after stopping a container, costs an outage.

---

## 2. Checking Arguments With $# and a Usage Function

Start with the count. `$#` holds the number of arguments, and a `usage` function explains the correct call.

```bash
#!/usr/bin/env bash
usage() {
  echo "Usage: $0 <dev|staging|prod> <version>" >&2
  echo "Example: $0 staging 2.14.0" >&2
  exit 2
}

[[ $# -eq 2 ]] || usage
env="$1"
version="$2"
echo "$env $version"
```

*`$0` is the script's own name as it was called, so the message is always accurate.*

```bash
./deploy.sh prod
echo $?
```

```plaintext
Usage: ./deploy.sh <dev|staging|prod> <version>
Example: ./deploy.sh staging 2.14.0
2
```

- **Messages go to stderr:** so they show up even when stdout is piped or captured.
- **Exit code 2:** is the common convention for wrong usage. Bash builtins use it, and many tools follow. Some teams use 64 from `sysexits.h`. Pick one and stay consistent.
- **A real example:** in the usage text saves people from guessing the format.

---

## 3. Checking Values: Allowlists, Regex and Ranges

The right number of arguments can still hold the wrong values. Check each one against what you expect, and prefer an **allowlist** of good values over trying to list bad ones.

```bash
#!/usr/bin/env bash
env="$1"
version="$2"
replicas="$3"

case "$env" in
  dev|staging|prod) ;;
  *) echo "ERROR: environment must be dev, staging or prod, got '$env'" >&2; exit 2 ;;
esac

if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "ERROR: version must look like 2.14.0, got '$version'" >&2
  exit 2
fi

if [[ ! "$replicas" =~ ^[0-9]+$ ]] || (( replicas < 1 || replicas > 10 )); then
  echo "ERROR: replicas must be a whole number from 1 to 10, got '$replicas'" >&2
  exit 2
fi
```

*A `case` allowlist for fixed choices, a regex for formats, and a digits check before any arithmetic.*

Running it with a few bad inputs gives these messages:

```bash
./values.sh production 2.14.0 3
./values.sh prod v2.14 3
./values.sh prod 2.14.0 abc
```

```plaintext
ERROR: environment must be dev, staging or prod, got 'production'
ERROR: version must look like 2.14.0, got 'v2.14'
ERROR: replicas must be a whole number from 1 to 10, got 'abc'
```

Two details are easy to miss. In `[[ =~ ]]` the regex must stay *unquoted*, or bash treats it as a plain string. And always check for digits before using a value inside `(( ))`: bash arithmetic evaluates the text it is given, so a crafted value can do far more than fail a comparison.

---

## 4. Checking Files, Tools and Variables

Inputs are not only arguments. A script also depends on files, commands and environment variables being in place.

| Check | What it confirms | Typical use |
|---|---|---|
| `[[ -f path ]]` | A regular file exists | A dump file before a restore |
| `[[ -d path ]]` | A directory exists | The backup target before writing |
| `[[ -r path ]]` / `-w` / `-x` | Readable, writable, executable by this user | A config file you will source |
| `[[ -s path ]]` | File exists and is not empty | An archive that should hold data |
| `[[ -z "$v" ]]` / `-n` | String is empty or not empty | Optional flags |
| `${VAR:?message}` | Variable is set and not empty, else exit | Secrets and endpoints from the environment |
| `command -v tool` | A command is on the PATH | docker, curl, jq before use |
| `(( EUID == 0 ))` | Running as root | Refuse or require root |

```bash
#!/usr/bin/env bash
: "${REGISTRY:?must be set, for example registry.example.in}"
: "${DB_PASSWORD:?must be set in the environment, never on the command line}"

for cmd in docker curl jq; do
  if ! command -v "$cmd" >/dev/null; then
    echo "ERROR: required command not found: $cmd" >&2
    exit 1
  fi
done

if (( EUID == 0 )); then
  echo "ERROR: run this as the deploy user, not root" >&2
  exit 1
fi
```

*The `:` builtin does nothing, which makes it a neat way to trigger the `:?` check on its own line.*

With `REGISTRY` unset, bash stops the script immediately with exit code 1 and this message:

```plaintext
./env.sh: line 2: REGISTRY: must be set, for example registry.example.in
```

> **Note**
> 
> Use command -v rather than which. command -v is a shell builtin defined by POSIX, works the same on every distribution, and also finds functions and builtins.

---

## 5. Collecting Every Problem at Once

A script that stops at the first problem makes people fix one thing, rerun, hit the next problem, and rerun again. Collecting errors into an array and reporting them together is kinder and faster.

![Validation flow from top to bottom. A white node, script starts with ./deploy.sh prod 2.14.0. Then three yellow checks in order: arguments, right count or else usage. Values, allowlist, regex and ranges. Environment, files, tools, variables and disk. From the environment check, an edge labelled all pass leads to a black node, real work starts: pull, stop, run. An edge labelled any fail leads to a grey node, stop before changes: print errors and exit 2.](../images/scripting-validation/1796026339874-495459628.png)

*Every check runs before the first real change. Only a clean pass reaches the work.*

The pattern is simple: start with `errors=()`, append with `errors+=("message")`, and after the last check print them all with one `printf`. The full version is in the next section. On a server where the config file for the wrong environment does not exist, one bad call reports three problems at once:

```bash
REGISTRY=registry.example.in ./deploy.sh production v2.14
```

```plaintext
ERROR: environment must be dev, staging or prod, got 'production'
ERROR: version must look like 2.14.0, got 'v2.14'
ERROR: config file not readable: /etc/learn-api/production.env
Usage: ./deploy.sh <dev|staging|prod> <version>
Example: ./deploy.sh staging 2.14.0
```

---

## 6. Checking the Server and the Order of Work

Validation is also about the order of steps. The old script stopped the running container *before* it knew the new image existed. Siddhant's fix pulls the new image first, so a bad tag fails while the old container is still serving.

![Safe deploy order in two rows. First row, left to right: a yellow node, validate inputs, nothing touched yet. A white node, pull new image, which fails here if the tag is bad. A white node, the old container is still serving students. Second row: a white node, swap containers, stop old and run new. A yellow node, health check with curl and retries. A black final node, deployed, or a loud failure.](../images/scripting-validation/1796026340991-645916264.png)

*Anything that can fail without side effects runs before the first destructive step.*

- **Free space:** `df --output=avail /var` prints available space in 1K blocks, so 2097152 means 2 GB. A pull that fills the disk can take other services down.
- **Production guard:** require an explicit `CONFIRM=yes` for prod, so a stray command from shell history cannot deploy by accident.
- **Check after, too:** a `curl` health check with `--retry` validates the result, not just the input.

---

## 7. Siddhant's Deploy Script, Fixed Properly

Here is the version that replaced the seven line script. Everything above is in it, and it runs on Ubuntu 24.04 with Docker and GNU coreutils.

```bash
#!/usr/bin/env bash
set -euo pipefail

readonly APP="learn-api"
readonly REGISTRY="${REGISTRY:?must be set, for example registry.example.in}"

usage() {
  echo "Usage: $0 <dev|staging|prod> <version>" >&2
  echo "Example: $0 staging 2.14.0" >&2
  exit 2
}

[[ $# -eq 2 ]] || usage
env="$1"
version="$2"
errors=()

case "$env" in
  dev|staging|prod) ;;
  *) errors+=("environment must be dev, staging or prod, got '$env'") ;;
esac

if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  errors+=("version must look like 2.14.0, got '$version'")
fi

for cmd in docker curl; do
  command -v "$cmd" >/dev/null || errors+=("required command not found: $cmd")
done

config="/etc/learn-api/${env}.env"
[[ -r "$config" ]] || errors+=("config file not readable: $config")

avail_kb=$(df --output=avail /var | tail -1)
(( avail_kb >= 2097152 )) || errors+=("need 2 GB free in /var, have $(( avail_kb / 1024 )) MB")

if (( ${#errors[@]} > 0 )); then
  printf 'ERROR: %s\n' "${errors[@]}" >&2
  usage
fi

if [[ "$env" == "prod" && "${CONFIRM:-}" != "yes" ]]; then
  echo "Refusing to deploy to prod without CONFIRM=yes" >&2
  exit 2
fi

image="${REGISTRY}/${APP}:${version}"
docker pull "$image"
docker stop "$APP"
docker rm "$APP"
docker run -d --name "$APP" --env-file "$config" -p 8080:8080 --restart unless-stopped "$image"
curl -fsS --retry 10 --retry-connrefused --retry-delay 3 -o /dev/null http://localhost:8080/health
echo "deployed $image to $env"
```

*Argument count, value checks, tools, config, disk space and a prod guard, all before the first docker command.*

1. **Add `set -euo pipefail`** so any unexpected failure stops the script.
2. **Check the argument count** and print usage with exit code 2.
3. **Check each value** against an allowlist or regex, collecting errors.
4. **Check the server:** tools, config file, environment variables and free space.
5. **Reorder the work** so the image pull happens before the old container is stopped.
6. **Validate the result** with a health check that retries.

> 💡 **What changed**
> 
> A month later the same teammate typed `./deploy.sh prod 2.15` at 6:58 PM. The script answered in a fraction of a second with "version must look like 2.14.0, got '2.15'" and exit code 2. Nothing was stopped and no student noticed. The teammate fixed the tag to 2.15.0, the deploy went through, and Siddhant only heard about it in standup the next morning.

---

## 8. Common Myths

**✅ Pros**

- Reality: set -e only reacts to failed commands; a wrong but valid looking value sails through.
- Reality: the person running your script at 7 PM may be tired, new or in a hurry.
- Reality: an allowlist is shorter and safer than guessing every bad input.
- Reality: ten lines of checks are cheaper than one outage.

**❌ Cons**

- Myth: set -euo pipefail already validates everything.
- Myth: only I run this script, so I know the arguments.
- Myth: blocking a few known bad values is enough.
- Myth: validation makes scripts slow and bloated.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Validating in the middle of the script | Half the work is done when it fails | Check everything before the first change |
| Quoting the regex in [[ =~ ]] | The pattern becomes a literal string and never matches | Keep the regex unquoted, or store it in a variable |
| Error message without the bad value | People cannot see what they typed wrong | Print what you expected and what you got |
| Errors on stdout | Messages vanish into pipes and captured output | Send them to stderr |
| Using which to find tools | Behaviour differs between systems | Use command -v |
| Destructive step before a safe one | A bad input causes an outage | Pull, download and check first, then stop or delete |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do you validate script arguments? | $# count, usage to stderr, exit 2, allowlist with case, regex with [[ =~ ]] |
| How do you make sure an env variable is set? | ${VAR:?message}, and why set -u alone gives a less helpful message |
| How do you check a tool is installed? | command -v, not which |
| Why fail fast? | Errors appear before any change, with the cause right next to the message |
| Validation versus set -e? | set -e reacts to failures; validation catches wrong input that would not fail |

#### A weak answer and a strong one

> I use set -e so the script stops if something goes wrong.

> At the top of the script I check the argument count and print usage with exit code 2. Each value goes through an allowlist or a regex, and required variables use ${VAR:?}. I check tools with command -v, plus config files and free space, and collect all errors so the user sees them together. Then I order the work so nothing destructive runs before the risky steps succeed. That stopped a missing version tag from taking down our API during peak hours.

The weak answer confuses error handling with validation. The strong one covers arguments, values, environment, ordering and a real result.

---

## 11. Try This Today

This works in any Linux shell, including WSL, a Multipass VM or Google Cloud Shell, and takes about 20 minutes.

- **Write:** `greet.sh` that takes a team name (dev, qa or ops) and a count from 1 to 5.
- **Validate:** the argument count with usage, the team with `case` and the count with a digits regex plus a range check.
- **Collect:** errors into an array so `./greet.sh sales 9` reports both problems at once.
- **Test:** every bad input you can think of and print `echo $?` after each run to confirm exit code 2.

---

## 12. Key Takeaways

- Validate arguments, values, files, tools, variables and free space before the first real change.
- Use $# with a usage function, an allowlist with case and an unquoted regex with [[ =~ ]].
- Use ${VAR:?message} for required variables and command -v for required tools.
- Collect all errors, print them to stderr with the bad value and exit with code 2.
- Order the work so safe, failable steps run before destructive ones.
- Next up is **Backup Script**, which opens the real world automation module by building a nightly backup that is validated, logged, verified and cleaned up on a schedule.
