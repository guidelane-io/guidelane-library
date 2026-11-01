# Networking

## Ports

Devices and the admin page connect to the server on TCP port 7443. Allow this port through the
host's firewall, and through your VPN for users who work remotely. The Windows service adds its
own firewall rule. On Linux and macOS, you need to add the rule yourself.

To use a different port, set `listen` in the config file, such as `listen = "0.0.0.0:8443"`, and
restart the server. See [Configuration and commands](configuration.md).

By default, the server listens on all of the host's network addresses. To limit it to one
network, set its address on that network, such as `listen = "192.168.1.20:7443"`.

## Finding the server with mDNS

The server announces itself on the local network over mDNS (multicast DNS, UDP port 5353) as
`_guidelane-lib._tcp`, under its name. Guidelane Studio lists the servers it finds on its Join
page.

mDNS only works within a local network segment. It doesn't pass through:

- routers between subnets, unless they relay mDNS
- a VPN
- Docker's own networks, Docker Desktop on macOS and Windows, or a Kubernetes pod network

This is not a problem, because the announcement is only a convenience. Devices that don't see it
can join with the server's address, a join link or managed settings. The Server tab of the admin
page shows whether the announcement is working.

Devices don't trust a server because of its announcement. A device verifies the server when it
joins.

## Host name

Devices connect to the server by its IP address unless you give the server a host name. To use a
name such as `library.example.com`:

1. In your company's DNS, create a record for the name that points to the server's host. On a
   single network, the host's `.local` name also works.
2. On the Server tab of the admin page, enter the name under "Address" and save. The server looks
   up the name and tells you whether it points to this server.

Devices can get different DNS results than the server, so the server saves the name even if the
check fails. The server includes the name in every invitation and join link, and sends it to
devices that find the server on the network.

The name doesn't need a certificate. Guidelane Studio verifies the server by its key, whatever
name it uses to connect. If you use a certificate from your company's certificate authority, it
must include the name. See [Certificates](certificates.md).

## Load balancers and proxies

The server handles TLS itself, and devices verify its key. Anything in front of the server must
pass the TLS connection through unchanged: a plain TCP load balancer, port forwarding or TLS
passthrough. A reverse proxy that terminates TLS and opens a new connection to the server
doesn't work, because devices would see the proxy's key instead of the server's.

## VPNs

Users who work remotely connect to the server through your VPN. The VPN must route the server's
address into the tunnel. Guidelane Studio uses the address from the Server tab of the admin page,
so use an IP address or a DNS name that devices can also resolve over the VPN. When the tunnel
comes up, Guidelane Studio reconnects within about 30 seconds.

A common problem is a remote network that uses the same address range as your office network.
Many home and ISP routers use `192.168.0.x`, `192.168.1.x` or `192.168.100.x`. If the remote
network has the same range, the device sends traffic for the server to the local network instead
of into the tunnel, even when the VPN routes all traffic (`0.0.0.0/0`). To check, run
`route -n get <server address>` on a Mac or `Find-NetRoute -RemoteIPAddress <server address>` in
PowerShell. If the interface shown is the Wi-Fi or Ethernet adapter instead of the VPN, the ranges
overlap.

To fix this, add a route for the server's address alone (a `/32` route, such as
`192.168.1.20/32`) to the routes your VPN sends through the tunnel. A route for a single address
is more specific than any local network, so traffic to the server always goes into the tunnel.
Most VPNs let you add this route in the client's configuration or push it to clients from the VPN
server. In the long run, an office network in a less common range, such as `10.42.0.0/24`, avoids
the overlap for every service.

## The internet

Never expose the server to the internet. The server has no user accounts, and every connected
device can read, replace and delete every guide. Keep it on your network, and give remote users
access through your VPN.
