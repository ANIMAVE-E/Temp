# Find the Most Recently Modified Config

**Topic:** Find and Bulk Operations · **Level 3** (Hard) · **Problem #142** · Full Access

Source: https://algorithmxlr8.io/solve-devops/most-recently-modified-file

## Task

Something changed on this server an hour ago. Find the most recently modified file under `~/etc-copy` and write its path relative to your home (for example `etc-copy/hosts`) to `~/answer.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `answer.txt` holds the newest file

## Hints

<details><summary>Hint 1</summary>

`find -printf '%T@ %p\n'` prints the modification time as a number, then the path.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `etc-copy` · mode `755`
📁 `etc-copy/nginx` · mode `755`
📄 `etc-copy/nginx/nginx.conf` · mode `644` · 0 bytes
📄 `etc-copy/nginx/site.conf` · mode `644` · 0 bytes
📄 `etc-copy/hosts` · mode `644` · 0 bytes
📁 `etc-copy/ssh` · mode `755`
📄 `etc-copy/ssh/sshd_config` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start most-recently-modified-file
```
