# Step 01 notes: How Networks Work, and Cisco IOS

Lab: lab/up.sh <flags used> · Docker memory at peak: ___ GB
Agent and model: Claude Code · Claude Opus 5.6
Route: Semester edition / On my own / Fast track   (keep one)
Hours: in class ___ · at home ___ · total ___

Done when: <one sentence, written before you start>

## Decisions

Design call: What should every Valmora router's login banner say, and what must it never reveal?

| Date | Decision | Options I considered | Who decided | Why | What would change it |
| --- | --- | --- | --- | --- | --- |
| 2026-12-29 | Consistent generic, authorization-only `banner motd` on every Valmora router: "Authorized access only. Unauthorized access or misuse is prohibited and may be logged and monitored. Disconnect immediately if you are not authorized." Must never reveal: bank name, vendor/model, OS or FRRouting version, router role/site, IPs/VLANs/subnets, admin names/emails, ticket URLs, or credential hints. SSH's own protocol banner is separate and will be checked separately. Strong local users and SSH-only access provide the actual access control. | (1) Generic authorization-only warning, (2) Named Valmora Bank warning with monitoring notice, (3) Friendly "Welcome" message | Me | Clearly warns unauthorized users while minimizing information that helps an attacker confirm ownership or map the network | A legal, audit or regulator (e.g. SBP) requirement to name Valmora Bank, or repeated admin mistakes hitting the wrong router |
| 2026-12-29 | Revised: Pre-login SSH `Banner` (plus post-login reminder) naming Valmora Bank: "WARNING: AUTHORIZED ACCESS ONLY. This system belongs to Valmora Bank. Access is restricted to personnel explicitly authorized by Valmora Bank. Unauthorized access is prohibited. Access attempts may be logged and monitored. If you are not authorized, disconnect immediately." Still excludes model, OS/FRRouting version, IPs, VLANs, roles, admin names, and credentials. Verify pre-login display in Instruction 6. | (1) Generic authorization-only warning (original), (2) Named Valmora Bank pre-login warning (chosen), (3) Friendly greeting | Me | Clear ownership and legal notice before authentication outweigh the limited security gain of hiding the bank's name. "May be logged and monitored" stays accurate until logging is verified. I accept that naming Valmora is matchable across routers because ownership notice matters more and SSH must stay off public networks. | A regulator/legal rule demanding different wording, verified logging enabling "is logged and monitored", or SSH ever needing public exposure where banner enumeration is a higher risk |

## What I did and how to repeat it

<in your words: what you built or changed, the commands your agent ran that matter (you approved each), and how someone repeats it>

### Captures: my five checks and corrections

<instruction 4: five claims you found in the packets, and anything that was wrong, vague or missing>

### IPv4 and IPv6 side by side

<instruction 5>

### Routers: SSH works, Telnet refused, configuration survives a restart

<instructions 6 and 7, linking the files in evidence/>

## AI-closed check

<branch 3's router set up from blank: what you ran, what you found, how long it took; no AI help>

## What was stopped

<any block the scope guard raised, and what you did (from .claude/scope-guard.log), or "none">

## Practice

Practice: ___ of 10
Missed: ___

## Reflection

- What I learned:
- What was hard, and how I got past it:
- What I will learn next on my own:

## Submission checklist

- [ ] **Captures:** three conversations captured and explained, with at least one correction of your own.
- [ ] **IPv6:** one IPv6 packet explained next to an IPv4 one.
- [ ] **Routers:** hostname, banner, local users, SSH only, saved, on all four.
- [ ] **IOS:** `ios/basic-setup.txt` complete.
- [ ] **AI-closed:** branch 3 set up from blank with your commands, recorded in `NOTES.md`.
- [ ] **Rails:** nothing in this step aimed outside `SCOPE.md`, no real data, and no block ignored or worked around. `NOTES.md` lists what was stopped: the scope guard's blocks (Claude Code), and the commands you refused or your settings denied (OpenCode), or "none".
- [ ] **Decisions:** this step's design call in the Decisions table, marked **Me**, committed before the work that builds it.
- [ ] **Reflection:** three lines in `NOTES.md`: what I learned, what was hard and how I got past it, and what I will learn next on my own.
- [ ] Tagged `step-01-done` and pushed to your fork.
