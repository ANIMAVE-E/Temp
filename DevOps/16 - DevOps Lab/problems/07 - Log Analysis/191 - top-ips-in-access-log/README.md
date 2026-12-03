# Top 5 IPs by Request Count

**Topic:** Log Analysis · **Level 2** (Medium) · **Problem #191** · Full Access

Source: https://algorithmxlr8.io/solve-devops/top-ips-in-access-log

## Task

Traffic to the shop spiked last night and the on-call engineer wants to know who sent it. `~/logs/access.log` is the Nginx access log for that window. Every line looks like this, and the first field is the client IP:

```
203.0.113.9 - - [07/Oct/2026:10:00:17 +0000] "POST /api/cart HTTP/1.1" 201 237 0.325
```

Find the 5 IP addresses that sent the most requests and write them to `~/top-ips.txt`, one per line, in the form `<ip> <count>`, most requests first. When two IPs have the same count, the one that sorts first as text comes first.

Do not edit `logs/access.log`.

## Checks

Your answer passes when all of these are true:

- [ ] `top-ips.txt` exists
- [ ] `top-ips.txt` has exactly 5 lines
- [ ] Each line is `<ip> <count>`, most requests first, ties broken by IP
- [ ] `logs/access.log` was not modified

## Hints

<details><summary>Hint 1</summary>

`awk '{print $1}' file` prints only the first field of every line.

</details>

<details><summary>Hint 2</summary>

`sort | uniq -c` counts how many times each value appears. `uniq` only merges lines that sit next to each other, so sort first.

</details>

<details><summary>Hint 3</summary>

`sort -k1,1nr -k2,2` sorts by the count, highest first, and then by the IP.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/access.log` · mode `644` · 17211 bytes

## Try it

```bash
./lab.sh start top-ips-in-access-log
```
