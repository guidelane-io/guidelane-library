# AGENTS.md

Instructions for AI agents that help an administrator install, run or troubleshoot Guidelane
Library, or that edit this repository. For a quick index of the documentation, see
[`llms.txt`](llms.txt). For all of it in one file, see [`llms-full.txt`](llms-full.txt).

## What Guidelane Library is

A lightweight, self-hosted server that hosts one shared library of Guidelane Studio guides and
documents inside the customer's own network. Guidelane Studio (a desktop app for macOS and
Windows) connects to it. The server is a single binary with no external dependencies: no
database, no cloud account and no internet access are needed. It is part of the Guidelane Studio
Business plan.

## Key facts

| | |
|---|---|
| Port | TCP 7443 (HTTPS). UDP 5353 for the optional mDNS announcement. |
| Admin page | `https://<address>:7443/admin`. All management after the first start happens here. |
| Certificate | Self-generated on first start. A certificate from the company's certificate authority is optional. |
| State | One data folder. No database. Back up the folder to back up everything. |
| Documents | `documents/` in the data folder, listed in `documents/documents.json`. The server creates the folder, and documents need no setup. |
| Config | `library.toml` in the data folder. |
| Health check | `guidelane-library --config <config file> health` exits with 0 when the server is up. |
| Image | `ghcr.io/guidelane-io/guidelane-library` (`linux/amd64`, `linux/arm64`), runs as user 65532. |
| Helm chart | `oci://ghcr.io/guidelane-io/charts/guidelane-library`. Keep one replica. |
| Downloads | `https://downloads.guidelane.io/library/latest.json` lists the current version. |

| Install | Data folder | Log with the setup code |
|---|---|---|
| Docker | volume at `/data` | `docker logs guidelane-library` |
| Kubernetes | `library` folder on the StatefulSet's volume | `kubectl logs statefulset/<release>-guidelane-library` |
| Linux installer | `/var/lib/guidelane-library` | `journalctl -u guidelane-library` |
| Proxmox VE container | `/var/lib/guidelane-library` in the container | `pct exec <ctid> -- journalctl -u guidelane-library` |
| macOS installer | `/var/lib/guidelane-library` | `/var/log/guidelane-library.log` |
| Homebrew | `$(brew --prefix)/var/guidelane-library` | `$(brew --prefix)/var/log/guidelane-library.log` |
| Windows service | `C:\ProgramData\Guidelane\Library` | `C:\ProgramData\Guidelane\Library\library.log` |

## Choosing an install method

Ask the administrator what they already run, then pick the matching guide:

- Proxmox VE host: [docs/install-proxmox.md](docs/install-proxmox.md) (one script creates a Debian
  container).
- Docker host or NAS: [docs/install-docker.md](docs/install-docker.md). Use `--network host` on
  Linux if devices should find the server over mDNS.
- Kubernetes: [docs/install-kubernetes.md](docs/install-kubernetes.md). Needs a LoadBalancer or a
  NodePort. An Ingress that terminates TLS does not work.
- A Linux server with systemd: [docs/install-linux.md](docs/install-linux.md).
- A Mac: [docs/install-macos.md](docs/install-macos.md). A Windows server:
  [docs/install-windows.md](docs/install-windows.md).

## First install, step by step

1. Check [docs/requirements.md](docs/requirements.md): one core and 512 MB of memory are enough,
   plus about 1.5 MB of disk per 20-step guide and the size of each document (up to 100 MB).
2. Install with the chosen guide.
3. Read the log for the admin page's address and the one-time setup code. Show the setup code to
   the administrator only.
4. Have the administrator open the admin page and compare the key fingerprint in the log with the
   certificate's SHA-256 public key fingerprint in the browser before they continue.
5. The administrator creates the admin password, then sets the server's name and address on the
   Server tab ([docs/first-start.md](docs/first-start.md)).
6. Connect devices: [docs/joining-devices.md](docs/joining-devices.md), or for company-managed
   devices, [docs/managed-devices.md](docs/managed-devices.md).

## Rules

- Never expose port 7443 to the internet, and never suggest port forwarding from the internet.
  The server has no user accounts, and every connected device can read and change every guide and
  document. Remote users connect through a VPN.
- Don't put a TLS-terminating reverse proxy or Ingress in front of the server. Devices verify the
  server's own key. Use TCP passthrough instead.
- Ask before you run anything that deletes data or disconnects devices: `--uninstall --purge`,
  `docker volume rm`, deleting the data folder, deleting a PersistentVolumeClaim, `revoke`,
  `admin-reset`, or replacing the `tls` folder. A new key forces every device to join again.
- Never delete `documents/documents.json` or move the `documents` folder away, even when the
  server refuses to start because of them. Devices delete their copy of every document the server
  stops listing. Restore the `documents` folder from the same backup as the rest of the data
  folder ([docs/operations.md](docs/operations.md#restore)).
- Before an upgrade, back up the data folder. Upgrades keep the data and every connected device
  ([docs/operations.md](docs/operations.md)).
- Run the server's commands as the server's user (`guidelane`, `_guidelane`, or 65532 in
  containers), so the server can still read the files they create.
- Treat setup codes, invitation codes, enrollment codes, deployment keys and the admin password as
  secrets. Don't write them to shared logs, tickets or chat history.
- Only one server may use a data folder. Never scale the StatefulSet above one replica.
- The download server retains the three newest versions. To pin an older version, use the image or
  the chart, which keep every version.

## Licensing questions

The server itself needs no license. Each device needs a Guidelane Studio Business license or an
active trial ([docs/licenses.md](docs/licenses.md)). Seats and deployment keys are managed in the
license portal at `https://studio.guidelane.io/license`. For license problems, the administrator
writes to support@guidelane.io.

## Editing this repository

- The documentation, the Helm chart, the Compose files and the Proxmox script are edited here. The
  release process overwrites `install.sh`, `EULA.txt` and the chart's version, so don't edit
  those by hand.
- Write in plain English, in short sentences. Say "devices", not "computers" or "machines", and
  "users", not "people". Quote on-screen labels exactly as the app shows them.
- After you change `README.md` or anything in `docs/`, regenerate `llms-full.txt` with
  `sh scripts/llms-full.sh`. CI fails if it is out of date. If you add a doc, add it to
  `llms.txt` and to the list in `scripts/llms-full.sh`.
- Checks that CI runs: `helm lint charts/guidelane-library`, `shellcheck install.sh
  deploy/proxmox/create-lxc.sh scripts/llms-full.sh`, `docker compose -f deploy/docker/compose.yaml
  config --quiet`, and `sh scripts/llms-full.sh --check`.
