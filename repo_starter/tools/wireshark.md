# Wireshark

Tool of the Week, week 11 (8 December).
Presented by Temirlan B. and Nurbolat A.

Slides: [wireshark.pdf](wireshark.pdf)

## The problem it solves

Something is wrong on the network and you cannot see what the computer is
really sending. Wireshark catches the packets and shows what is inside each one.

It answers questions like "which servers is my laptop talking to?" and "did this
login form send my password in plain text?".

## Install

Ubuntu or Debian:

```bash
sudo apt update
sudo apt install wireshark
sudo usermod -aG wireshark $USER
```

Then log out and log in again.

Windows: download the installer from wireshark.org and keep "Install Npcap"
checked. Npcap is the driver that captures the packets.

## How to use it

1. Choose the interface, for example Wi-Fi.
2. Press the blue fin to start and the red square to stop.
3. Type a filter.

To get some traffic, run `ping google.com` (filter `icmp`) or
`nslookup google.com` (filter `dns`).

| Filter | Shows |
|---|---|
| `http` | web pages without encryption |
| `dns` | name lookups |
| `ip.addr == 192.168.1.10` | one device |
| `tcp.port == 443` | HTTPS traffic |
| `frame contains "pass"` | packets with this word |

Follow > TCP Stream puts a whole conversation back together as text.
Statistics > Protocol Hierarchy shows what the capture is made of.

## What you cannot see

HTTPS is encrypted. You can see who talks to whom and when, but not the content.
HTTP, FTP and Telnet are plain text, so passwords can be read there.

## CTF use

Many forensics tasks give a .pcap file with a flag inside. Open it, check the
protocol hierarchy, look at plain text protocols first, search with
`frame contains "flag{"`, follow the stream, and export files with
File > Export Objects > HTTP.

## Rule

Capture only your own network or files made for practice. Sniffing other
people's traffic without permission is illegal.
