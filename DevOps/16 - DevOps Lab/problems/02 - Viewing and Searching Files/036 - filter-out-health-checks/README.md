# Filter Out Health Checks

**Topic:** Viewing and Searching Files · **Level 1** (Easy) · **Problem #36** · Full Access

Source: https://algorithmxlr8.io/solve-devops/filter-out-health-checks

## Task

The load balancer hits `/health` every few seconds, which buries real traffic in `~/logs/access.log`. Save every line that does **not** contain `/health` to `~/real-traffic.txt`, in order.

## Checks

Your answer passes when all of these are true:

- [ ] `real-traffic.txt` has every non-health line in order
- [ ] No `/health` line is left

## Hints

<details><summary>Hint 1</summary>

`grep -v` inverts the match and prints the lines that do not match.

</details>


## Starting files

Home folder on the site: `/tmp/home`

📁 `logs` · mode `755`
📄 `logs/access.log` · mode `644` · 1137 bytes

## Try it

```bash
./lab.sh start filter-out-health-checks
```
