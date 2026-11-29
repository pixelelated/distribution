browse() { timeout 15 avahi-browse -a -t -r -p 2>/dev/null | grep -E '^=;.*;(_ssh._tcp|_sftp-ssh._tcp);' | cut -d';' -f2,4,5 | sort -u | tr '\n' ' '; echo; }
systemctl start sshd.service; systemctl restart avahi-daemon; sleep 3
echo "4 ssh $(systemctl is-active sshd.service), avahi restarted after it: [$(browse)]"
