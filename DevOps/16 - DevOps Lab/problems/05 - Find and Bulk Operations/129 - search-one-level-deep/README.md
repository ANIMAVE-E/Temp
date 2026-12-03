# Search Only One Level Deep

**Topic:** Find and Bulk Operations · **Level 1** (Easy) · **Problem #129** · Full Access

Source: https://algorithmxlr8.io/solve-devops/search-one-level-deep

## Task

List the `.conf` files that sit directly in `~/etc`, not in its subdirectories, as paths relative to your home, sorted, in `~/top-confs.txt`.

## Checks

Your answer passes when all of these are true:

- [ ] `top-confs.txt` lists only the top-level `.conf` files

## Hints

<details><summary>Hint 1</summary>

`-maxdepth 1` stops `find` from going into subdirectories.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `etc` · mode `755`
📁 `etc/nginx` · mode `755`
📄 `etc/nginx/nginx.conf` · mode `644` · 0 bytes
📁 `etc/nginx/sites` · mode `755`
📄 `etc/nginx/sites/default.conf` · mode `644` · 0 bytes
📄 `etc/hosts.conf` · mode `644` · 0 bytes
📄 `etc/resolv.conf` · mode `644` · 0 bytes
📁 `etc/ssh` · mode `755`
📄 `etc/ssh/sshd.conf` · mode `644` · 0 bytes

## Try it

```bash
./lab.sh start search-one-level-deep
```
