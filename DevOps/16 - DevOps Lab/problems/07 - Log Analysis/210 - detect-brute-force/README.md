# Detect a Brute-Force Attack

**Topic:** Log Analysis · **Level 3** (Hard) · **Problem #210** · Full Access

Source: https://algorithmxlr8.io/solve-devops/detect-brute-force

## Task

`~/logs/auth.log` has SSH failures like:

```
Oct 07 09:10:00 sshd[811]: Failed password for root from 203.0.113.9 port 40000 ssh2
```

Any IP with 5 or more failed passwords should be blocked. Write those IPs, sorted, one per line, to `~/block.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `block.txt` lists the IPs with 5 or more failures

## Hints

<details><summary>Hint 1</summary>

The IP is the word right after `from`.

</details>

<details><summary>Hint 2</summary>

Count per IP, then keep the ones with a count of at least 5.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/auth.log` · mode `644` · 2130 bytes

## Try it

```bash
./lab.sh start detect-brute-force
```
