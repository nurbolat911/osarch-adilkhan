# Ticket 3: The intern cannot see the shared folder

Pair: Nurbolat Adilkhan (Windows machine) and Temirlan Bostan (Linux machine).
Both of us can explain every row of both transcripts.

## 1. What was asked

From: Madina S. (Accounts)
Subject: internet not working on the new machines

"The intern cannot open the shared folder and says the internet is broken. I checked on my machine and everything is fine. Both new computers have the problem. It was working on Friday. Please fix today, we have reporting."

## 2. What was actually needed

The message says "the internet is broken", but that is only what the intern sees. Two things in it point somewhere else. "My machine is fine" means the office network and the internet connection work, so the problem is inside the two new computers. "It was working on Friday" means something on those computers changed, so we compared each machine with its state before the fault.

What the message leaves out: which shared folder, on which server, and what error the intern saw. We had no server name, so we took "the shared folder" to mean any resource on the network, and the goal became: each machine reaches the gateway, the internet by address and by name again, and still does after a restart. We also assumed that both machines might have different faults, because "both have the problem" does not mean the same problem, and that turned out to be true.

## 3. What I did

Windows (Nurbolat), full table in [transcript-windows.md](transcript-windows.md). I worked from the bottom up. The adapter was connected and the address, gateway and DNS server were the same as before the fault (I compared the ipconfig and route output with the files I saved before the fault). Every ping, even to the gateway, ended with "General failure", which means Windows did not even send the packet, so the block was on the machine itself. The firewall default policy was normal, but the list of outbound rules had one block rule called "Delivery Optimization (Outbound)". It looks like a Windows rule, but real Windows rules have a group, and this one did not, and it blocked all outgoing traffic on all profiles.

Root cause: that rule. I proved it by switching it on (the network broke again) and off (it worked). The fix was to delete the rule, not only switch it off, and then I restarted the machine. After the restart the rule was gone and the gateway, 8.8.8.8 and google.com all answered.

Decision: I deleted the rule instead of only disabling it. A disabled rule can be switched on again by anyone or any script, while deleting it removes the fault from the configuration. The risk of deleting is removing a real Windows rule, so before deleting I checked that there was only one rule with this name and that it had no Windows group. Turning the whole firewall off would also have made the network work, but it would only hide the fault and leave the machine unprotected, so I used it only as a one-minute test and turned the firewall back on.

Linux (Temirlan), full table in [transcript-linux.md](transcript-linux.md). The adapter enp0s3 was down, with no address and no routes, so even the gateway was "Network is unreachable". networkctl showed that systemd-networkd itself kept the link down: its activation policy was always-down, and the generated network file in /run came from netplan. In /etc/netplan/00-installer-config.yaml, changed right after the fault was injected, there was an extra line `activation-mode: off`. A temporary `ip link set enp0s3 up` did not hold, because networkd put the link down again, which also showed that the configuration was the cause.

Root cause: the line `activation-mode: off` in the netplan file. The fix was to remove that line and run `sudo netplan apply`; the adapter came up and got 10.0.2.3 again. After a reboot the link was routable and the gateway, 8.8.8.8 and google.com all answered.

Decision: Temirlan fixed it in the netplan YAML, not with `ip link set up`. The command is quick but does not survive a reboot and here did not even hold, while netplan is where Ubuntu keeps the network settings, so the change stays after a restart.

Which shell made the search easier: bash. On Linux one command, `networkctl status enp0s3`, showed the state of the adapter, the file that configures it and the log line where it went down, and `sudo` worked in the same window. In Command Prompt the error was only "General failure", I had to save the long list of firewall rules to a file and search it with findstr, and every change to the firewall needed a separate Administrator window.

## 4. Evidence

- evidence/windows-before-fault.txt: ping to 8.8.8.8 and google.com before the fault; proves the machine worked ("it was working on Friday").
- evidence/windows-interfaces-before-fault.txt, evidence/windows-ipconfig-before-fault.txt, evidence/windows-route-before-fault.txt: the adapter, address settings and routes before the fault; used to compare with the state after the fault.
- evidence/windows-ipconfig-after-fault.txt, evidence/windows-route-after-fault.txt: the same after the fault; prove the address, DNS and routes were not changed.
- evidence/windows-out-rules-after-fault.txt: all outbound firewall rules after the fault; proves the "Delivery Optimization (Outbound)" block rule was there.
- evidence/windows-after-reboot.txt: after the fix and a restart, the rule is gone and the gateway, 8.8.8.8 and google.com answer; proves the fix survives a restart.
- evidence/linux-before-fault.txt: ping to 8.8.8.8 and google.com on Linux before the fault; proves it worked.
- evidence/01-ip-link.txt to evidence/06-networkctl-status.txt: the adapter down, no address, no routes, the gateway unreachable, and networkd keeping the link down with the policy always-down.
- evidence/07-generated-network.txt, evidence/08-netplan-ls.txt, evidence/09-netplan-yaml.txt: the generated network file with ActivationPolicy=always-down, the netplan file changed at the time of the fault, and the line `activation-mode: off` in it; prove the root cause.
- evidence/10-temp-fix.txt: `ip link set up` did not hold; proves the configuration kept the link down.
- evidence/11-netplan-fixed.txt to evidence/16-dns-after-fix.txt: the fixed netplan file and, after `netplan apply`, the address, routes, gateway, internet and names working again.
- evidence/17-reboot-addr.txt to evidence/21-reboot-dns.txt: after a reboot the link is up and routable, and the gateway, 8.8.8.8 and google.com answer; prove the fix survives a restart.

## 5. What I would do differently

On Windows (Nurbolat) I switched the suspicious rule off, and the pings right after still failed, so I decided it was not the cause and spent time on routes, IPsec, scheduled tasks and the filtering layer. A minute later the same pings worked. Next time, after changing a firewall rule I would wait a few seconds and test again before ruling it out, and I would prove the cause by switching it on and off at once, which is what finally settled it.

On Linux (Temirlan) the login banner still showed the address 10.0.2.3 although the adapter was down, so the banner was misleading; next time he would trust `ip link` and `networkctl` first and not the banner.
