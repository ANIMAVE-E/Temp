# How do you diagnose intermittent network packet loss on a Linux host

*Linux › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-diagnose-intermittent-network-packet-loss-on-a-linux-host

#### **Interviewer:**

A host is experiencing intermittent packet loss. How would you diagnose it?

#### **Himanshu:**

Mtr which combines ping and traceroute run continuously over time is usually my starting point.

It shows loss percentage at every hop along the path not just at the final destination.

#### **Interviewer:**

What if mtr shows loss at an intermediate hop but the final destination looks fine?

#### **Himanshu:**

That is common and can be misleading. Some routers deprioritize ICMP traffic used for these hops showing loss that does not reflect real traffic loss.

The number that matters most is loss at the final destination since that reflects what your actual traffic experiences.

#### **Interviewer:**

What would you check locally on the host itself beyond the network path?

#### **Himanshu:**

- Ip -s link showing interface level errors drops and overruns
- Ethtool -S on the interface for driver level statistics like buffer overruns
- Dmesg checking for NIC driver errors or link flapping messages
- Netstat -s showing protocol level statistics including retransmits

#### **Interviewer:**

How would you tell whether the loss is on your host versus somewhere upstream in the network?

#### **Himanshu:**

If local interface statistics show clean growing error and drop counters correlating with the reported loss the problem is local.

A bad cable a failing NIC or a driver issue.

If local stats are clean but mtr consistently shows loss at the same specific hop the problem is more likely upstream.

#### **Interviewer:**

Can you describe an actual case where you tracked down intermittent packet loss like this?

#### **Himanshu:**

Yes a server had intermittent loss that correlated suspiciously with times of high traffic.

Ethtool showed rx_missed_errors climbing specifically during those high traffic windows.

That pointed at the NIC's receive buffer being too small for the burst rate the server was seeing.

Increasing the ring buffer size with ethtool -G resolved it.
