#!/usr/bin/env bash
# Step 01, instruction 6: hostname, banner, a named admin user and SSH-only management on the four routers.
# Run after "lab/up.sh --servers" and step-01-temporary.sh, and again each time the lab is rebuilt or a router restarts:
#   bash lab/configs/step-01-ssh.sh
# Safe to run again: it reuses the passwords and host keys already in lab/secrets/step-01-ssh/ (git-ignored).
# Never prints a password, a hash or a private key.
# Known limits: FRRouting's mgmtd listens on port 2623; no access list yet, so any lab network with a route can try port 22.
set -euo pipefail
umask 077                      # files made here are readable only by you
cd "$(dirname "$0")/.."        # work from lab/

ADMIN=netadmin
SEC=secrets/step-01-ssh
ROUTERS="hq-rtr:10.66.240.1 br1-rtr:10.66.255.2 br2-rtr:10.66.255.6 br3-rtr:10.66.255.10"   # router:its SSH address
BANNER='WARNING: AUTHORIZED ACCESS ONLY. This system belongs to Valmora Bank. Access is restricted to personnel explicitly authorized by Valmora Bank. Unauthorized access is prohibited. Access attempts may be logged and monitored. If you are not authorized, disconnect immediately.'

stop() { echo "STOPPED: $*" >&2; exit 1; }

# 1. Safety checks, before anything changes: git ignores the secrets, and every router has its SSH address.
git check-ignore -q "$SEC/test" || stop "git does not ignore lab/$SEC."
docker exec clab-valmora-hq-admin test -e /sys/class/net/eth1 || stop "hq-admin is not ready. Run lab/up.sh --servers."
for entry in $ROUTERS; do
  r=${entry%%:*}; ip=${entry#*:}
  docker exec "clab-valmora-$r" ip -4 -o addr show | grep -qF " $ip/" ||
    stop "$r does not have $ip. Run lab/up.sh --servers, then step-01-temporary.sh."
done

# 2. The admin desktop: one address, and a route to the lab's own block only.
docker exec clab-valmora-hq-admin sh -c \
  'ip link set eth1 up && ip addr replace 10.66.240.20/24 dev eth1 && ip route replace 10.66.0.0/16 via 10.66.240.1'

KNOWN=""                       # the routers' PUBLIC keys, for the admin desktop
for entry in $ROUTERS; do
  r=${entry%%:*}; ip=${entry#*:}; c="clab-valmora-$r"
  pw="$SEC/$r/$ADMIN.password"; key="$SEC/$r/ssh_host_ed25519_key"
  mkdir -p "$SEC/$r"

  # 3. Secrets: made once per router, written straight to a file, then reused.
  if [ ! -s "$pw" ]; then      # 24 random bytes, written as 32 characters
    head -c 24 /dev/urandom | base64 > "$pw.new"
    mv "$pw.new" "$pw"
  fi
  if [ ! -s "$key" ]; then     # the router's own SSH key, instead of the one every router shares from the image
    docker exec "$c" sh -c 'umask 077; d=$(mktemp -d); ssh-keygen -q -t ed25519 -N "" -C "" -f "$d/k" && cat "$d/k"; s=$?; rm -rf "$d"; exit $s' > "$key.new"
    mv "$key.new" "$key"
  fi

  # 4. Linux: the admin user. Logging in opens vtysh, and the frrvty group lets the user talk to FRRouting.
  docker exec "$c" sh -c '
    id "$1" >/dev/null 2>&1 || adduser -D -s /usr/bin/vtysh "$1"
    id -nG "$1" | grep -qw frrvty || addgroup "$1" frrvty' sh "$ADMIN"
  # The password goes in through a pipe, so it is never in a command. The router keeps only a SHA-512 hash.
  { printf '%s:' "$ADMIN"; cat "$pw"; } | docker exec -i "$c" chpasswd -c sha512 >/dev/null

  # 5. Linux: the host key, the banner shown before login, and the SSH settings.
  docker exec -i "$c" sh -c 'umask 077; cat > /etc/ssh/step-01_host_key' < "$key"
  printf '%s\n' "$BANNER" | docker exec -i "$c" sh -c 'cat > /etc/ssh/step-01-banner; chmod 644 /etc/ssh/step-01-banner'
  docker exec -i "$c" sh -c 'cat > /etc/ssh/sshd_config.d/step-01.conf' <<EOF
ListenAddress $ip
HostKey /etc/ssh/step-01_host_key
Banner /etc/ssh/step-01-banner
# Off, because the image's own message names the operating system
PrintMotd no
AllowUsers $ADMIN
PermitRootLogin no
PasswordAuthentication yes
PermitEmptyPasswords no
KbdInteractiveAuthentication no
PubkeyAuthentication no
MaxAuthTries 3
LoginGraceTime 30
DisableForwarding yes
EOF

  # 6. FRRouting: the reminder after login, the hostname, and save to lab/configs/<router>/frr.conf.
  # vtysh reads the reminder from its own file, vtysh.conf, and never writes that file itself. So keep every other line
  # and replace any old reminder: running this again never adds it twice.
  conf="configs/$r/vtysh.conf"
  others=$(grep -v '^banner motd' "$conf" || true)
  printf '%s\n' "$others" "banner motd line $BANNER" > "$conf"
  docker exec "$c" vtysh -c 'configure terminal' -c "hostname $r"
  docker exec "$c" vtysh -c 'write file'
  docker exec "$c" chmod 644 /etc/frr/frr.conf

  # 7. Check the SSH settings first, then start (or restart) the SSH server. No Telnet server is installed or started.
  # The main server is found by its program name in /proc: this image's pkill compares the displayed title and misses it.
  docker exec "$c" sh -c '
    /usr/sbin/sshd -t || exit 1
    main() { for p in /proc/[0-9]*; do [ "$(cat "$p/comm" 2>/dev/null)" = sshd ] && echo "${p#/proc/}"; done; true; }
    for p in $(main); do kill "$p"; done
    for i in 1 2 3 4 5 6 7 8 9 10; do [ -z "$(main)" ] && break; sleep 0.5; done
    [ -z "$(main)" ] || { echo "the old SSH server did not stop" >&2; exit 1; }
    /usr/sbin/sshd
    for i in 1 2 3 4 5 6 7 8 9 10; do ss -ltnH | grep -qF " $1:22 " && exit 0; sleep 0.5; done
    echo "nothing is listening on $1:22" >&2; exit 1' sh "$ip" || stop "$r: SSH did not restart properly."

  pub=$(docker exec "$c" ssh-keygen -y -f /etc/ssh/step-01_host_key)   # -y prints the PUBLIC half only
  KNOWN="$KNOWN$ip $pub"$'\n'
  echo "$r: SSH is set up on $ip"
done

# 8. The admin desktop learns each router's public key, so it can tell the real router from an impostor.
printf '%s' "$KNOWN" | docker exec -i clab-valmora-hq-admin sh -c 'cat > /etc/ssh/ssh_known_hosts; chmod 644 /etc/ssh/ssh_known_hosts'

# 9. Last check: git ignores every secret file, and only you can read them. Shows names and permissions, never contents.
while IFS= read -r f; do
  git check-ignore -q "$f" || stop "git does not ignore lab/$f. Don't commit."
  [ "$(stat -c %a "$f")" = 600 ] || stop "lab/$f can be read by others."
  echo "private and ignored by git: lab/$f"
done < <(find "$SEC" -type f | sort)

echo "Done. Now run the tests, one at a time."
