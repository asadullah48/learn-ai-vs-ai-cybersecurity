# Step 00 notes: Ready, Scoped and Sworn



Route: On my own

Hours: total about 6 h (estimate), new pace 10 h/day



Done when: design call committed, 5 readiness checks recorded, ETHICS.md signed, SCOPE.md checked, 3 fence tests passed (hook blocks an outside scan, the hook also blocks nmap on my laptop (not the deny-list), Kali can't reach my router or a website), lab started and checked, lab/down.sh timed under 30 seconds, and reflection written with AI closed.



## Decisions
| 2026-12-29 | Consistent generic, authorization-only `banner motd` on every Valmora router: "Authorized access only. Unauthorized access or misuse is prohibited and may be logged and monitored. Disconnect immediately if you are not authorized." Must never reveal: bank name, vendor/model, OS or FRRouting version, router role/site, IPs/VLANs/subnets, admin names/emails, ticket URLs, or credential hints. SSH's own protocol banner is separate and will be checked separately. Strong local users and SSH-only access provide the actual access control. | (1) Generic authorization-only warning, (2) Named Valmora Bank warning with monitoring notice, (3) Friendly "Welcome" message | Me | Clearly warns unauthorized users while minimizing information that helps an attacker confirm ownership or map the network | A legal, audit or regulator (e.g. SBP) requirement to name Valmora Bank, or repeated admin mistakes hitting the wrong router |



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



## What I did and how to repeat it

1. Built the images with `lab/build-images.sh --tools`. It stopped near the end (see "Lab and emergency stop"), so the missing images were pulled one at a time with `docker pull`.
2. Started the lab with `lab/up.sh` and checked it with `lab/status.sh`: 13 devices running.
3. Tested the fences (see "Fence tests").
4. Timed the emergency stop with `lab/down.sh`, then started the lab again with `lab/up.sh` and checked it with `lab/status.sh`.
5. Checked `SCOPE.md`: it lists only the lab, capstone-lab and documentation networks, and no Worker yet.
6. Ran the work-checker skill on this step, which also ran the scope-guard tests.



## Fence tests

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



## Lab and emergency stop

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

**Docker's memory:** 7.755 GiB available to Docker. The 13 lab devices used about 90 MiB of it together, measured on 2026-12-29 at about 14:39, just after the fence tests. The 77 MiB total under "AI-closed check" is from a later `lab/status.sh` the same day, between 14:41 and 14:58, before the emergency-stop drill. WSL as a whole was using about 2.4 GiB, which includes other programs and the image build running in the background.

**Emergency stop:** timed on 2026-12-29, under the 30-second target.

|Command|Time|Check afterwards|
|-|-|-|
|`lab/down.sh`|3.3 seconds|`lab/status.sh` said "Valmora HQ: nothing running."|
|`lab/up.sh`|14.2 seconds|`lab/status.sh` showed all 13 devices running, no warning about a published port|

```text
Lab stopped in 3 seconds.
Valmora HQ: nothing running.

real	0m3.309s
```

**Image build:** `lab/build-images.sh --tools` stopped near the end with a WSL timeout (error 110) while Docker was asking Windows for its saved login:

```text
<3>WSL (94251 - ) ERROR: UtilAcceptVsock:273: accept4 failed 110
error getting credentials - err: exit status 1, out: ``
```

Six images were missing afterwards: `valkey/valkey:8.1-alpine`, `batfish/allinone:latest`, `zeek/zeek:8.0.12`, `wazuh/wazuh-agent:5.0.0`, `postgres:18` and `specterops/bloodhound:latest`. Five have since been downloaded. Only `wazuh/wazuh-agent:5.0.0` is still missing: it failed twice more with the same error 110. It is not needed to run the lab in Step 00.



## AI-closed check

Date: 2026-12-29. Time taken:about 7 minutes. AI help used for this answer: NO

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




## Scope guard

- Guard tests: `node --test .claude/hooks/scope-guard.test.mjs` passed on 2026-12-29.
- The guard raised six blocks in this step: the four fence tests, and two false alarms. One was a search of `.claude/settings.json` for the word "nmap", which was dropped. The other was a script to tidy these notes that named the guard's test file; the edits were made with Claude's normal edit tool instead, which the guard also checks.
- The hook and `.claude/settings.json` were not changed. The work-checker reports the hook as changed, but the only commit that touches it is the bootcamp's own first one.



## Practice

Ten practice questions, answered on 2026-12-29: 10 out of 10.



1-D, 2-A, 3-C, 4-B, 5-B, 6-A, 7-D, 8-C, 9-B, 10-C



## Reflection

- What I learned:

I gained a deeper understanding of how multiple layers of security work together to protect a network. During testing, the scope-guard hook successfully blocked all out-of-scope commands and attempts to run Nmap directly on my laptop before execution. I also observed that Kali had no external IPv4 address or default route, providing initial evidence of network isolation. This helped me understand the importance of layered security and why each protective mechanism must also be verified independently. Additionally, I successfully tested the lab's emergency-stop and recovery procedures. The 13-device lab restarted in 14.2 seconds and shut down in just 3.3 seconds, comfortably meeting the 30-second emergency-stop requirement while consuming approximately 90 MiB of Docker's available 7.755 GiB memory.

- What was hard, and how I got past it:

One of the biggest challenges was organizing my bootcamp accounts and email configurations while resolving uncertainties around the initial design decisions. This required several discussions and adjustments before I could move forward confidently. I also encountered a technical setback when lab/build-images.sh --tools failed with a WSL timeout (error 110), leaving six images missing. Instead of allowing this issue to stop my progress, I approached it systematically by verifying that all nine core lab images had been built successfully, completing the timed emergency-stop drill, and attempting to retrieve the six missing images individually. This experience strengthened my troubleshooting skills, patience, and ability to make progress despite unexpected technical obstacles.

- What I will learn next on my own:

My next priority is to independently verify the deny-list and reassess the network isolation controls once Milestone 1 introduces IP addresses and routing configurations. I also plan to revisit any readiness checks where my understanding needs improvement, ensuring that I can confidently explain both the security principles and their practical implementation. After strengthening these foundations, I will begin Step 01: Networks and Cisco IOS, focusing on developing my networking knowledge through hands-on practice.







