#!/usr/bin/env bash
# Step 01, instruction 3 only: TEMPORARY addresses, routes, DNS and HTTPS.
# Replaced by the address plan (step 2), VLANs (step 3) and real DNS (step 6).
# Run after "lab/up.sh --servers", and again each time the lab is rebuilt: bash lab/configs/step-01-temporary.sh
# Sets no banner, user or SSH (instruction 6). Adds no default route, NAT or published port.
set -euo pipefail
umask 077                      # files made here (the key) are readable only by you
cd "$(dirname "$0")/.."        # work from lab/

KEY=secrets/step-01-web.key
CRT=secrets/step-01-web.crt

# 1. Safety check: stop if the cables or the web server are missing.
for n in hq-rtr br1-rtr br2-rtr br3-rtr hq-staff1 br1-staff1 br2-staff1 br3-staff1 web; do
  docker exec "clab-valmora-$n" test -e /sys/class/net/eth1 ||
    { echo "$n is not running or has no eth1 cable. Run lab/up.sh --servers first."; exit 1; }
done

# 2. HQ router: a staff and a server gateway on eth1, three WAN links, and a route to each branch.
docker exec clab-valmora-hq-rtr vtysh \
  -c 'configure terminal' \
  -c 'interface eth1' -c 'ip address 10.66.240.1/24' -c 'ip address 10.66.241.1/24' -c 'exit' \
  -c 'interface eth2' -c 'ip address 10.66.255.1/30' -c 'exit' \
  -c 'interface eth3' -c 'ip address 10.66.255.5/30' -c 'exit' \
  -c 'interface eth4' -c 'ip address 10.66.255.9/30' -c 'exit' \
  -c 'ip route 10.66.242.0/24 10.66.255.2' \
  -c 'ip route 10.66.243.0/24 10.66.255.6' \
  -c 'ip route 10.66.244.0/24 10.66.255.10'

# 3. Branch routers: one WAN address, one LAN gateway, and a route to the lab's own block only.
branch() {  # branch <router> <WAN address> <LAN gateway> <HQ's end of the WAN link>
  docker exec "clab-valmora-$1" vtysh \
    -c 'configure terminal' \
    -c 'interface eth1' -c "ip address $2" -c 'exit' \
    -c 'interface eth2' -c "ip address $3" -c 'exit' \
    -c "ip route 10.66.0.0/16 $4"
}
branch br1-rtr 10.66.255.2/30  10.66.242.1/24 10.66.255.1
branch br2-rtr 10.66.255.6/30  10.66.243.1/24 10.66.255.5
branch br3-rtr 10.66.255.10/30 10.66.244.1/24 10.66.255.9

# 4. Save each router's configuration to lab/configs/<router>/frr.conf, readable so you can review and commit it.
for r in hq-rtr br1-rtr br2-rtr br3-rtr; do
  docker exec "clab-valmora-$r" vtysh -c 'write file'
  docker exec "clab-valmora-$r" chmod 644 /etc/frr/frr.conf
done

# 5. No ICMP redirects from HQ's router, so staff-to-web traffic keeps crossing it and the capture sees it.
docker exec clab-valmora-hq-rtr sysctl -w net.ipv4.conf.all.send_redirects=0 net.ipv4.conf.eth1.send_redirects=0

# 6. Desktops and web server: one address each, and a route to the lab's own block only.
host() {  # host <node> <address> <gateway>
  docker exec "clab-valmora-$1" sh -c \
    "ip link set eth1 up && ip -4 addr flush dev eth1 && ip addr add $2 dev eth1 && ip route add 10.66.0.0/16 via $3"
}
host hq-staff1  10.66.240.10/24 10.66.240.1
host web        10.66.241.10/24 10.66.241.1
host br1-staff1 10.66.242.10/24 10.66.242.1
host br2-staff1 10.66.243.10/24 10.66.243.1
host br3-staff1 10.66.244.10/24 10.66.244.1

# 7. DNS on HQ's router: answers for web.valmora.lab only, and has no upstream server to ask.
docker exec clab-valmora-hq-rtr sh -c 'pkill dnsmasq && sleep 1 || true
  dnsmasq --conf-file=/dev/null --no-resolv --no-hosts --bind-dynamic --listen-address=10.66.240.1 \
    --local=/valmora.lab/ --host-record=web.valmora.lab,10.66.241.10'
docker exec clab-valmora-hq-staff1 sh -c 'echo "nameserver 10.66.240.1" > /etc/resolv.conf'

# 8. Lab certificate: made once by OpenSSL on hq-admin; key and certificate are stored in lab/secrets/ (git-ignored).
if [ ! -s "$KEY" ] || [ ! -s "$CRT" ]; then
  docker exec clab-valmora-hq-admin openssl genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 > "$KEY"
  docker exec -i clab-valmora-hq-admin openssl req -x509 -new -key /dev/stdin -days 90 \
    -subj '/CN=web.valmora.lab' -addext 'subjectAltName=DNS:web.valmora.lab' < "$KEY" > "$CRT"
fi
chmod 600 "$KEY"               # only you can read or change the key
stat -c 'Key file permissions: %a, owner %U' "$KEY"

# 9. HTTPS on the web server: give nginx the key and certificate, check its settings, then reload it.
docker exec -i clab-valmora-web sh -c 'umask 077; cat > /etc/nginx/step-01.key' < "$KEY"
docker exec -i clab-valmora-web sh -c 'cat > /etc/nginx/step-01.crt' < "$CRT"
docker exec -i clab-valmora-web sh -c 'cat > /etc/nginx/conf.d/step-01-https.conf' <<'EOF'
server {
    listen 443 ssl;
    server_name web.valmora.lab;
    ssl_certificate     /etc/nginx/step-01.crt;
    ssl_certificate_key /etc/nginx/step-01.key;
    root /usr/share/nginx/html;
}
EOF
docker exec clab-valmora-web sh -c 'nginx -t && nginx -s reload'

# 10. The staff desktop gets the certificate only (never the key), so it can verify the web server.
docker exec -i clab-valmora-hq-staff1 sh -c 'cat > /tmp/step-01-web.crt' < "$CRT"

echo "Temporary step 01 set-up applied. Now test DNS, HTTPS and the branch ping, one at a time."
