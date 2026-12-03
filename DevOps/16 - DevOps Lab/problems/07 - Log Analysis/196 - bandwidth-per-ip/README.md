# Top 3 IPs by Bandwidth

**Topic:** Log Analysis · **Level 2** (Medium) · **Problem #196** · Full Access

Source: https://algorithmxlr8.io/solve-devops/bandwidth-per-ip

## Task

`~/logs/access.log` is an Nginx access log. Every line looks like this:

```
203.0.113.9 - - [07/Oct/2026:10:00:17 +0000] "POST /api/cart HTTP/1.1" 201 237 0.325
```

The fields are: client IP, two dashes, the timestamp, the request (method, path, protocol), the status code, the response size in bytes and the response time in seconds.

Which 3 IPs downloaded the most bytes in total? Write them to `~/bandwidth.txt` as `<ip> <bytes>`, biggest first.

## Checks

Your answer passes when all of these are true:

- [ ] `bandwidth.txt` has the 3 heaviest IPs

## Hints

<details><summary>Hint 1</summary>

Sum the size per IP in an `awk` array, then sort on the totals.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/access.log` · mode `644` · 17211 bytes

## Try it

```bash
./lab.sh start bandwidth-per-ip
```
