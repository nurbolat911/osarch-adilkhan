# Ticket 3 — The intern cannot see the shared folder

Pair: Nurbolat Adilkhan (Windows machine) and Temirlan Bostan (Linux machine).
Both of us can explain every row of both transcripts.

## 1. What was asked

From: Madina S. (Accounts)
Subject: internet not working on the new machines

> "The intern cannot open the shared folder and says the internet is broken. I checked on my machine and everything is fine. Both new computers have the problem. It was working on Friday. Please fix today, we have reporting."

## 2. What was actually needed

The message says "the internet is broken", but that is only what the intern sees. Two things in it point somewhere else. "My machine is fine" means the office network and the internet connection work, so the problem is inside the two new computers. "It was working on Friday" means something on those computers changed, so we compared each machine with its state before the fault.

What the message leaves out: which shared folder, on which server, and what error the intern saw. We had no server name, so we took "the shared folder" to mean any resource on the network, and the goal became: each machine reaches the gateway, the internet by address and by name again, and still does after a restart. We also assumed that both machines might have different faults, because "both have the problem" does not mean the same problem, and that turned out to be true.

## 3. What I did

**Windows (Nurbolat)**, full table in [transcript-windows.md](transcript-windows.md). I worked from the bottom up. The adapter was connected and the address, gateway and DNS server were the same as before the fault (I compared the ipconfig and route output with the files I saved before the fault). Every ping, even to the gateway, ended with "General failure", which means Windows did not even send the packet, so the block was on the machine itself. The firewall default policy was normal, but the list of outbound rules had one block rule called "Delivery Optimization (Outbound)". It looks like a Windows rule, but real Windows rules have a group, and this one did not, and it blocked all outgoing traffic on all profiles.

Root cause: that rule. I proved it by switching it on (the network broke again) and off (it worked). The fix was to delete the rule, not only switch it off, and then I restarted the machine. After the restart the rule was gone and the gateway, 8.8.8.8 and google.com all answered.

Decision: I deleted the rule instead of only disabling it. A disabled rule can be switched on again by anyone or any script, while deleting it removes the fault from the configuration. The risk of deleting is removing a real Windows rule, so before deleting I checked that there was only one rule with this name and that it had no Windows group. Turning the whole firewall off would also have made the network work, but it would only hide the fault and leave the machine unprotected, so I used it only as a one-minute test and turned the firewall back on.

**Linux (Temirlan)**, full table in [transcript-linux.md](transcript-linux.md). I also worked from the bottom up, in the VM console, because SSH from the host did not work while the network was down. `ip link` showed that the adapter `enp0s3` was there but switched off (state DOWN, no `UP` flag). Because of that it had no address, no routes, and `ping` to the gateway failed with "Network is unreachable". So the fault was on the lowest layer, and checking DNS or the internet first would have told me nothing. `networkctl` showed that systemd-networkd was managing the adapter but never finished setting it up, and `networkctl status enp0s3` showed `Activation Policy: always-down` and a log where the link went UP at boot and DOWN right after the netplan config was applied. The generated file in `/run/systemd/network/` had `ActivationPolicy=always-down`, and the only netplan file, `/etc/netplan/00-installer-config.yaml`, had been changed at the time of the fault and contained `activation-mode: off`.

Root cause: the line `activation-mode: off` in the netplan config, which made networkd switch the adapter off at every boot. A temporary fix by hand (`sudo ip link set enp0s3 up`) did not work, because networkd put the link straight back down; that was a dead end, but it showed that the config was what kept the adapter off.

Fix: I removed that one line, ran `sudo netplan apply`, and the adapter came up with `10.0.2.3/24` from DHCP. The gateway, 8.8.8.8 and google.com answered. Then I rebooted: the adapter came up by itself, `networkctl` showed `routable (configured)`, and the gateway, 8.8.8.8 and google.com answered again.

Decision: I fixed the YAML file in `/etc/netplan/` and not the generated file in `/run/systemd/network/`. The file in `/run` is rebuilt from the YAML at every boot, so a change there would be lost after a restart. I removed only the faulty line and kept `dhcp4: true`, so the machine gets its address the same way as before the fault. Changing the VirtualBox network settings or restoring the snapshot would also have brought the network back, but would not have found or repaired the fault.

**Which shell made the search easier.** On Linux, bash was faster because one command, `networkctl status enp0s3`, showed the state, the exact config file being used and a log of the link going down, and that pointed straight at the netplan file and the faulty line. `sudo` worked in the same window, and `tee` saved each output to a file while I read it. On Windows, in Command Prompt, I had to save the long firewall rule list to a file and search it with `findstr`, and changing the firewall needed a separate Administrator window. Bash was not perfect either: in the VM console I could not paste, so every command was typed by hand, and `tee` did not save error messages until I added `2>&1`.

## 4. Evidence

Windows:

- [evidence/windows-before-fault.txt](evidence/windows-before-fault.txt): ping to 8.8.8.8 and google.com before the fault; proves the machine worked ("it was working on Friday").
- [evidence/windows-interfaces-before-fault.txt](evidence/windows-interfaces-before-fault.txt), [evidence/windows-ipconfig-before-fault.txt](evidence/windows-ipconfig-before-fault.txt), [evidence/windows-route-before-fault.txt](evidence/windows-route-before-fault.txt): the adapter, address settings and routes before the fault; used to compare with the state after the fault.
- [evidence/windows-ipconfig-after-fault.txt](evidence/windows-ipconfig-after-fault.txt), [evidence/windows-route-after-fault.txt](evidence/windows-route-after-fault.txt): the same after the fault; prove the address, DNS and routes were not changed.
- [evidence/windows-out-rules-after-fault.txt](evidence/windows-out-rules-after-fault.txt): all outbound firewall rules after the fault; proves the "Delivery Optimization (Outbound)" block rule was there.
- [evidence/windows-after-reboot.txt](evidence/windows-after-reboot.txt): after the fix and a restart, the rule is gone and the gateway, 8.8.8.8 and google.com answer; proves the fix survives a restart.

Linux:

- [evidence/linux-before-fault.txt](evidence/linux-before-fault.txt): address, routes, DNS and pings to 8.8.8.8 and google.com before the fault; proves the machine worked and gives the normal state to compare with.
- [evidence/01-ip-link.txt](evidence/01-ip-link.txt): `enp0s3` is DOWN without the `UP` flag; proves the adapter was switched off.
- [evidence/02-ip-addr.txt](evidence/02-ip-addr.txt): no address on `enp0s3`.
- [evidence/03-ip-route.txt](evidence/03-ip-route.txt): empty routing table.
- [evidence/04-ping-gateway.txt](evidence/04-ping-gateway.txt): "Network is unreachable" for the gateway; proves nothing left the machine.
- [evidence/05-networkctl.txt](evidence/05-networkctl.txt): `enp0s3` is `off` / `configuring`; proves networkd manages the adapter but never finishes.
- [evidence/06-networkctl-status.txt](evidence/06-networkctl-status.txt): `Activation Policy: always-down` and the log where the link goes down after the netplan config is applied; points to the cause.
- [evidence/07-generated-network.txt](evidence/07-generated-network.txt): the generated networkd file with `ActivationPolicy=always-down`.
- [evidence/08-netplan-ls.txt](evidence/08-netplan-ls.txt): the only netplan file, changed at the time of the fault.
- [evidence/09-netplan-yaml.txt](evidence/09-netplan-yaml.txt): the netplan file with `activation-mode: off`; proves the root cause.
- [evidence/10-temp-fix.txt](evidence/10-temp-fix.txt): the adapter stays DOWN after `ip link set up`; proves a manual fix is undone by the config.
- [evidence/11-netplan-fixed.txt](evidence/11-netplan-fixed.txt): the netplan file after removing the line.
- [evidence/12-after-apply.txt](evidence/12-after-apply.txt): `enp0s3` UP with `10.0.2.3/24` after `netplan apply`; proves the fix works.
- [evidence/13-route-after-fix.txt](evidence/13-route-after-fix.txt), [evidence/14-gw-after-fix.txt](evidence/14-gw-after-fix.txt), [evidence/15-ip-after-fix.txt](evidence/15-ip-after-fix.txt), [evidence/16-dns-after-fix.txt](evidence/16-dns-after-fix.txt): routes, gateway, internet by IP and by name work after the fix.
- [evidence/17-reboot-addr.txt](evidence/17-reboot-addr.txt), [evidence/18-reboot-networkctl.txt](evidence/18-reboot-networkctl.txt), [evidence/19-reboot-gw.txt](evidence/19-reboot-gw.txt), [evidence/20-reboot-ip.txt](evidence/20-reboot-ip.txt), [evidence/21-reboot-dns.txt](evidence/21-reboot-dns.txt): after a reboot the adapter comes up by itself, is `routable (configured)`, and the gateway, internet by IP and by name work; proves the fix survives a restart.

## 5. What I would do differently

On Windows I switched the suspicious rule off, and the pings right after still failed, so I decided it was not the cause and spent time on routes, IPsec, scheduled tasks and the filtering layer. A minute later the same pings worked. Next time, after changing a firewall rule I would wait a few seconds and test again before ruling it out, and I would prove the cause by switching it on and off at once, which is what finally settled it.

On Linux I tried a temporary fix by hand (`ip link set enp0s3 up`) after `networkctl status` had already shown `Activation Policy: always-down`. That policy means networkd will always put the link back down, so the manual fix could not work. Next time, when the adapter is down, I would run `networkctl status <adapter>` first, read the policy and the config file it names, and go straight to that file. I would also add `2>&1` to every saved command from the start: the first saved ping file was empty because the error went to stderr.
