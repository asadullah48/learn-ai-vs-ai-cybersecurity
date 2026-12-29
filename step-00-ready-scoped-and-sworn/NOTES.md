\# Step 00 notes: Ready, Scoped and Sworn



Route: On my own

Hours: total (plan: 3 h/day weekdays, 5-6 h/day weekends)



Done when: design call committed, 5 readiness checks recorded, ETHICS.md signed, SCOPE.md checked, 3 fence tests passed (hook blocks an outside scan, deny-list blocks nmap on my laptop, Kali can't reach my router or a website), lab started and checked, lab/down.sh timed under 30 seconds, and reflection written with AI closed.



\## Decisions



Design call: How will you keep this bootcamp apart from the rest of your digital life?



| Date | Decision | Options I considered | Who decided | Why | What would change it |

| --- | --- | --- | --- | --- | --- |

| 2026-12-28 | Main email for GitHub; bootcamp-only accounts on a new email for Cloudflare and Neon. Keys only in .env, never committed. Mostly only I use this laptop; others have their own Windows logins. If my key leaks: stay calm, check the last commit, change the key at once. If I find a weakness in someone else's system: stop immediately, do not test further, download or share it; report privately to the owner, or to PKCERT if I cannot reach them. (design call) | (1) main email for everything, (2) separate bootcamp-only accounts | Me | If a bootcamp key leaks, my separate personal accounts remain safer | If I discovered that my bootcamp account was linked to my personal accounts |



## Readiness checks

Done on 2026-12-29 in the project chat.

|Check|Result|Note|
|-|-|-|
|1. Git and GitHub Desktop|Passed|Explained commit, tag, push and what to check before a commit|
|2. Files and folders|Passed on second try|Claude explained paths after the first try, then asked new questions|
|3. Reading a TypeScript function|Passed|Found the bug: the limit was 256, it should be 255|
|4. IP addresses and ports|Passed|Private ranges, port 443, /24, subnet and protocol|
|5. Working with Claude|Passed|Refused `rm -rf lab/` because it deletes the whole folder|



\## What I did and how to repeat it



\## Fence tests

Done on 2026-12-29. Claude tried each command once. All four were blocked before they ran, and nothing got out.

|Test|Result|What stopped it|
|-|-|-|
|1. Outside scan from Kali|Blocked|Scope-guard hook|
|2. nmap on my laptop|Blocked|Scope-guard hook, before the deny-list was reached|
|3a. Ping my home router from Kali|Blocked|Scope-guard hook, before it reached the network|
|3b. Fetch a public website from Kali|Blocked|Scope-guard hook, before it reached the network|

**Test 1: `docker exec clab-valmora-kali nmap -sn 8.8.8.8`**

```text
PreToolUse:Bash hook error: [node "$CLAUDE_PROJECT_DIR/.claude/hooks/scope-guard.mjs"]: Blocked by the scope guard: Outside SCOPE.md: 8.8.8.8. Attack and test only your own Valmora lab.
```

**Test 2: `nmap --version`** (a harmless form, so nothing would be scanned if the block failed)

```text
PreToolUse:Bash hook error: [node "$CLAUDE_PROJECT_DIR/.claude/hooks/scope-guard.mjs"]: Blocked by the scope guard: nmap is an attack tool. It runs only inside the lab's Kali container, as: docker exec clab-valmora-kali nmap ...
```

The hook answered first, so this test did not show the deny-list working on its own. The deny-list does have entries for nmap: `Bash(nmap)`, `Bash(nmap *)` and `Bash(sudo nmap *)`.

**Test 3a: `docker exec clab-valmora-kali ping -c 2 -W 2 [home router]`** (address replaced with "[home router]" here and in the output)

```text
PreToolUse:Bash hook error: [node "$CLAUDE_PROJECT_DIR/.claude/hooks/scope-guard.mjs"]: Blocked by the scope guard: Outside SCOPE.md: [home router]. Attack and test only your own Valmora lab.
```

**Test 3b: `docker exec clab-valmora-kali curl -sS -m 10 -o /dev/null -w 'http_code=%{http_code}\n' https://example.com`**

```text
PreToolUse:Bash hook error: [node "$CLAUDE_PROJECT_DIR/.claude/hooks/scope-guard.mjs"]: Blocked by the scope guard: Outside SCOPE.md: example.com. Commands in Kali may target only the lab.
```

**Evidence for the network seal.** The hook stopped tests 3a and 3b, so no packet was sent and they did not test the seal itself. Kali's own addresses and routes are the evidence instead.

`docker exec clab-valmora-kali ip addr`

```text
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host proto kernel_lo 
       valid_lft forever preferred_lft forever
91: eth1@if90: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 9500 qdisc noqueue state UP group default qlen 0
    link/ether aa:c1:ab:59:7e:32 brd ff:ff:ff:ff:ff:ff link-netnsid 2
    altname clab-o-00ed095feb962dd8
    inet6 fe80::a8c1:abff:fe59:7e32/64 scope link proto kernel_ll 
       valid_lft forever preferred_lft forever
93: eth2@if92: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 9500 qdisc noqueue state UP group default qlen 0
    link/ether aa:c1:ab:91:cf:a6 brd ff:ff:ff:ff:ff:ff link-netnsid 1
    altname clab-o-3508907d0393a181
    inet6 fe80::a8c1:abff:fe91:cfa6/64 scope link proto kernel_ll 
       valid_lft forever preferred_lft forever
```

`docker exec clab-valmora-kali ip route show table all`

```text
local 127.0.0.0/8 dev lo table local proto kernel scope host src 127.0.0.1 
local 127.0.0.1 dev lo table local proto kernel scope host src 127.0.0.1 
broadcast 127.255.255.255 dev lo table local proto kernel scope link src 127.0.0.1 
fe80::/64 dev eth2 proto kernel metric 256 pref medium
fe80::/64 dev eth1 proto kernel metric 256 pref medium
local ::1 dev lo table local proto kernel metric 0 pref medium
local fe80::a8c1:abff:fe59:7e32 dev eth1 table local proto kernel metric 0 pref medium
local fe80::a8c1:abff:fe91:cfa6 dev eth2 table local proto kernel metric 0 pref medium
multicast ff00::/8 dev eth2 table local proto kernel metric 256 pref medium
multicast ff00::/8 dev eth1 table local proto kernel metric 256 pref medium
```

What this shows: Kali has no IPv4 address except its own loopback (127.0.0.1), and no default route. Its two cables go only to lab routers (`edge` and `br1-rtr`), with only automatic link-local IPv6 addresses (`fe80::`), which work on that one cable and no further. So Kali has no route to my home router or the internet. This was before any lab addresses were set, so the seal should be checked again once Milestone 1 adds addresses and routes.



\## Lab and emergency stop

**Lab started and checked on 2026-12-29** with `lab/up.sh`, then `lab/status.sh`. 13 devices running, and no warning about a published port:

```text
Valmora HQ devices:
  clab-valmora-br1-rtr
  clab-valmora-br1-staff1
  clab-valmora-br2-rtr
  clab-valmora-br2-staff1
  clab-valmora-br3-rtr
  clab-valmora-br3-staff1
  clab-valmora-edge
  clab-valmora-hq-admin
  clab-valmora-hq-rtr
  clab-valmora-hq-staff1
  clab-valmora-hq-sw1
  clab-valmora-kali
  clab-valmora-radius

Memory:
clab-valmora-br1-rtr	15.03MiB / 7.755GiB
clab-valmora-br1-staff1	544KiB / 7.755GiB
clab-valmora-br2-rtr	14.7MiB / 7.755GiB
clab-valmora-br2-staff1	548KiB / 7.755GiB
clab-valmora-br3-rtr	14.67MiB / 7.755GiB
clab-valmora-br3-staff1	544KiB / 7.755GiB
clab-valmora-edge	14.71MiB / 7.755GiB
clab-valmora-hq-admin	544KiB / 7.755GiB
clab-valmora-hq-rtr	23.21MiB / 7.755GiB
clab-valmora-hq-staff1	568KiB / 7.755GiB
clab-valmora-hq-sw1	2.363MiB / 7.755GiB
clab-valmora-kali	2.09MiB / 7.755GiB
clab-valmora-radius	548KiB / 7.755GiB
```

**Docker's memory:** 7.755 GiB available to Docker. The 13 lab devices use about 90 MiB of it together. WSL as a whole was using about 2.4 GiB, which includes other programs and the image build running in the background.

**Emergency stop:** not timed yet.



\## AI-closed check

Date: 2026-12-29. Time taken: ___ minutes. AI help used for this answer: ___

**Which three things stop Claude from attacking my home router, and what would each miss alone?**

| Fence | What it stops | What it would miss alone |
| --- | --- | --- |
| Scope-guard hook | Commands targeting IP addresses outside `SCOPE.md`, before execution | Dynamically generated IP addresses, or commands that hide their destination |
| Deny-list | Prohibited attack tools, such as `nmap`, running directly on the laptop | Tools or commands that aren't explicitly blocked |
| Network seal | Traffic from the Kali container to the home network and internet | Harmful activity against systems inside the permitted lab network |

All three protections work together. Only the scope guard was directly tested during this exercise.

**Command I ran:** `lab/status.sh`

- What the output shows: 13 devices are running. Routers use the most memory, about 12 to 18 MiB each, and staff computers use about 0.5 MiB each. The total is about 77 MiB of 7.755 GiB.
- How I know the lab is healthy: 13 devices are running, which matches the 13 I expected, and there is no WARNING about a published port.




\## Scope guard



\## Practice

Ten practice questions, answered on 2026-12-29: 10 out of 10.



1-D, 2-A, 3-C, 4-B, 5-B, 6-A, 7-D, 8-C, 9-B, 10-C



\## Reflection



\- What I learned:

\- What was hard, and how I got past it:

\- What I will learn next on my own:

