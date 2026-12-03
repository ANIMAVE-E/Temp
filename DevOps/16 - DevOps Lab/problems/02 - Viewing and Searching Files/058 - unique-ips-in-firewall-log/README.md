# List Every IP in a Firewall Log

**Topic:** Viewing and Searching Files · **Level 3** (Hard) · **Problem #58** · Full Access

Source: https://algorithmxlr8.io/solve-devops/unique-ips-in-firewall-log

## Task

`~/logs/firewall.log` has a source and a destination IP on every line. Extract every IPv4 address that appears anywhere in the log, without duplicates, sorted as plain text (the default `sort` order), one per line, to `~/ips.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `ips.txt` has every unique IP, sorted

## Hints

<details><summary>Hint 1</summary>

`grep -oE` with a pattern for four groups of digits pulls out each IP.

</details>

<details><summary>Hint 2</summary>

`sort -u` sorts and removes duplicates.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/firewall.log` · mode `644` · 364 bytes

## Try it

```bash
./lab.sh start unique-ips-in-firewall-log
```
