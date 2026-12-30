# Lesson progress (the teacher's bookmark, not graded)

- **Step:** 01, How Networks Work, and Cisco IOS
- **Last piece finished:** instruction 6: routers set up, reminder fixed in `vtysh.conf`, tests pass (`evidence/ssh-tests.txt`), `ios/basic-setup.txt` written
- **Next:** the learner writes the routers section of `NOTES.md` in their own words and commits
- **After that:** instruction 7 (restart branch 1; it may lose its cables, and `sshd` won't start by itself)
- **Known limits to record:** mgmtd on port 2623, SSH announces its version, br1-staff1 can reach port 22 on 10.66.255.2
- **Still blank in NOTES.md:** lab flags and memory, route, hours, "Done when"
- **After a rebuild or a restart loop:** `lab/up.sh --servers`, then `step-01-temporary.sh`, then `step-01-ssh.sh`
- **Ideas to check again:** what an attacker can read with Telnet compared with SSH (asked, not answered yet)
