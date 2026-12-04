# Comments

*Bash › 17: Best Practices*

Source: https://algorithmxlr8.io/software-engineer/cs-core/bash/comments

A comment starts with `#` and runs to the end of the line. What goes in it is the part worth thinking about.

---

## 1. Explain the Why

![Code showing what happens and a comment showing why](../images/comments/1785574693443-619798361.png)

```bash
# increment the counter
(( count++ ))

# the API rate limits at 10 requests per second
sleep 0.1
```

The first comment repeats the code and will go stale. The second holds information that exists nowhere else in the file.

---

## 2. A Real-Life Analogy

A note left on a machine at a factory.

Pull the lever is written on the lever already. Pull it twice, the first one does not catch is the note that saves the next person twenty minutes.

---

## 3. Header Comments

```bash
#!/bin/bash
#
# backup.sh - nightly database backup
#
# Runs from cron at 02:00. Writes to /var/backups and
# keeps 7 days. Requires the postgres client.
#
# Exit codes: 0 ok, 1 backup failed, 2 upload failed
```

Anyone finding this script at three in the morning gets what it does, when it runs and what the codes mean without reading a line of it.

---

## 4. Commenting Functions

```bash
# Rotate logs older than the given number of days.
# Arguments:
#   $1 - log directory
#   $2 - age in days
# Returns:
#   0 on success, 1 if the directory is missing
rotate_logs() {
    ...
}
```

Bash has no type signature, so a comment is the only place the contract can live. On any function taking more than one argument it is worth writing.

---

## 5. Marking Workarounds

```bash
# Sleep before the retry. The load balancer keeps the old
# connection for up to 5 seconds after a deploy.
# See INFRA-2291.
sleep 6
```

An unexplained `sleep 6` gets removed by the next person as obviously unnecessary, and the bug comes back. The comment is what stops that.

---

## 6. Commenting Out Code

```bash
# old_function "$arg"

: <<'DISABLED'
long_block_of_code
more_code
DISABLED
```

A here document that goes nowhere is the usual way to disable a block. Dead code left behind for months is better deleted, since the version history already has it.

---

## 7. Not Inside Quotes

```bash
echo "this # is not a comment"        # this one is
url="https://example.com/#section"    # the # is part of the string

echo hello# not a comment either
```

A `#` only starts a comment at the beginning of a word. Attached to the end of a word it is an ordinary character, which is occasionally confusing to read.

---

