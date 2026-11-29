# #1526 PL-024 on a build 29 guest: the fix's links and sshd hooks, with /tmp/pl024/src standing in for the
# read-only /usr/share/avahi-ssh. Prints the advertised SSH records at each step.
browse() { timeout 15 avahi-browse -a -t -r -p 2>/dev/null | grep -E '^=;.*;(_ssh._tcp|_sftp-ssh._tcp);' | cut -d';' -f2,4,5 | sort -u | tr '\n' ' '; echo; }
mkdir -p /tmp/pl024/src /tmp/pl024/svc /run/systemd/system/sshd.service.d || exit 1
cp /etc/avahi/services/ssh.service /etc/avahi/services/sftp-ssh.service /tmp/pl024/src/ || exit 1
ln -sf /run/avahi-ssh/ssh.service /tmp/pl024/svc/ssh.service; ln -sf /run/avahi-ssh/sftp-ssh.service /tmp/pl024/svc/sftp-ssh.service
mount --bind /tmp/pl024/svc /etc/avahi/services || exit 1
cat > /run/systemd/system/sshd.service.d/pl024.conf <<'X'
[Service]
ExecStartPost=-/bin/sh -c '[ -d /tmp/pl024/src ] || exit 0; mkdir -p /run/avahi-ssh && cp /tmp/pl024/src/*.service /run/avahi-ssh/ && /usr/sbin/avahi-daemon -r'
ExecStopPost=-/bin/sh -c 'rm -f /run/avahi-ssh/*.service; /usr/sbin/avahi-daemon -r'
X
systemctl daemon-reload
/usr/sbin/avahi-daemon -r; sleep 2
echo "1 ssh $(systemctl is-active sshd.service): [$(browse)]"
systemctl start sshd.service; sleep 2
echo "2 ssh $(systemctl is-active sshd.service): [$(browse)]"
systemctl stop sshd.service; sleep 2
echo "3 ssh $(systemctl is-active sshd.service): [$(browse)]"
journalctl -u avahi-daemon -b --no-pager -o cat | grep -E 'ssh.service' | tail -6
