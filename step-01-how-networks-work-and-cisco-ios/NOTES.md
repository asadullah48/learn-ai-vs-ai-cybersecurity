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


Instruction 4: claims I checked in evidence/first.pcap
1. The router changes the MAC addresses and lowers the TTL by 1: true, frames 8 and 9 (TTL 64, then 63).
2. DNS gave 10.66.241.10 for web.valmora.lab: true, question in frame 1, answer in frame 2.
3. The site name is readable although HTTPS is encrypted: true, SNI in frame 14.
4. The server's certificate is readable: false, 0 packets. In TLS 1.3, handshake encryption begins immediately after the ServerHello, so the Certificate message is encrypted.
5. The ping reply crossed two routers: true, frame 43, TTL 62.

Handshake, in my words: Frames 8, 10 and 12 show SYN, SYN-ACK, ACK. The client requests a connection, the server acknowledges it, and the client sends the final acknowledgment. Ack = Seq + 1 because a SYN uses one sequence number. The server sends a SYN as part of its SYN-ACK to synchronize sequence numbers and confirm its willingness to establish a TCP connection. The desktop answers with an ACK in frame 12, completing the three-way handshake. Frame 13 is the forwarded copy of that ACK.

My correction of the agent's explanation: Claude's line 22 was missing something: it stated that the ping reply crossed two routers without explaining the TTL calculation or its assumption. The capture shows ip.ttl=62 in frame 43. A better version is: The ICMP Echo Reply in frame 43 has a TTL of 62. Assuming the sender's initial TTL was 64, the packet crossed two routers because each router decreases the TTL by one (64 - 62 = 2).

### IPv4 and IPv6 side by side

Evidence: evidence/ipv6.pcap (12 frames, br1-staff1 to br1-rtr). IPv4 ping request: frame 3. IPv6 ping request: frame 7. br1-rtr link-local address on eth2: fe80::a8c1:abff:feb5:e56e.

- What replaces ARP: IPv6 uses Neighbor Discovery Protocol (NDP). Frame 5: Neighbor Solicitation (NS), asking for a MAC address. Frame 6: Neighbor Advertisement (NA), providing the MAC address.
- Why no broadcast: IPv6 uses targeted multicast to reach relevant devices instead of broadcasting to everyone.
- TTL: Hop Limit performs the same job as IPv4's TTL. Each router decreases it by 1 to prevent packets from looping forever.
- Missing in IPv6: the IP header checksum. In IPv4, routers must recalculate the header checksum whenever TTL changes. IPv6 has no header checksum, so routers avoid this extra calculation, making packet forwarding more efficient.

### Routers: SSH works, Telnet refused, configuration survives a restart

Instruction 6. Evidence: evidence/ssh-tests.txt. Set-up: lab/configs/step-01-ssh.sh. IOS form: ios/basic-setup.txt.

- Result: SSH as netadmin works on all four routers, Telnet is refused, and wrong, root and empty-password logins are refused. The reminder after login failed first (it showed the FRRouting version) and passed after the fix in vtysh.conf.
- Telnet: an attacker can read the admin's username and password, the commands, and the router configurations and command output.
- SSH: an attacker still sees the source and destination IP addresses, the TCP port number, connection timing and packet sizes, but not the password, commands or command output.
- Why staff PCs reaching SSH is a risk: an attacker who compromises a staff PC could try password guessing, stolen credentials, or vulnerabilities in the router's SSH service. Encryption protects communication, but it does not replace access control.
- Known limits: port 2623 listens on every address, SSH shows its OpenSSH version, and there is no access list yet.

Instruction 7. Evidence: evidence/restart-test.txt.

- Result: the running configuration of br1-rtr was identical before and after the restart. The SSH server stopped and the three lab cables were lost, and the scripts brought them back.
- My prediction was: configuration stays, netadmin lost, SSH server lost. netadmin was the surprise, because it survived.
- Why: docker restart is like switching your laptop off and on. It keeps the same container, so the netadmin user survives. lab/up.sh is like throwing away your laptop and buying a new one. It recreates the container from its original image, so the manually created netadmin user is lost.
- Mistake found: pkill -x sshd did not find the running SSH server, so the script did not really restart it. After the fix, the process ID changed on all four routers.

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
