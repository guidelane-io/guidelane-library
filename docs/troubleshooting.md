# Troubleshooting

## Guidelane Studio doesn't list the server

The server's mDNS announcement only reaches its own network segment. It doesn't pass through
routers, VPNs, Docker's own networks or Kubernetes pod networks. Join with the server's address
instead: on the Join page, choose "Other server…". [Networking](networking.md) explains where mDNS
works.

The Server tab of the admin page shows whether devices on the network can find the server. If
they can't, check that UDP port 5353 is allowed on the server's host.

## A device can't connect to the server

- Check that the server is running: `guidelane-library --config <config file> health`.
- Check that TCP port 7443 is open in the host's firewall and on the VPN.
- Over a VPN, check that the remote network doesn't use the same address range as the server's
  network. See [VPNs](networking.md#vpns).
- On the device, open `https://<address>:7443/admin` in a browser. If the page doesn't load, the
  problem is the network, not Guidelane Studio.
- If the server's address changed, enter the new one on the Server tab under "Address", or give
  the server a DNS name that always points to its current address.

## "Guidelane Library needs a Business license"

The device has a Personal license, or its trial or license has expired. The server refuses the
device until it has a Business license. See [Licenses](licenses.md).

## "Guidelane Studio can’t confirm this is the same server you joined"

The server presents a different key from the one the device stored when it joined. This happens
when the server was set up again with a new certificate, restored without its `tls` folder, or
given a new certificate with a new key. The user chooses "Leave" and then joins again. To avoid
this for everyone, keep the server's key. See [Certificates](certificates.md).

## Documents don't appear on a device

On the device, open Settings, then Sage. The device downloads the library's documents only while
"Model" isn't set to "Off" and "Document Intelligence" is on. Sage needs a Business license or an
active trial.

If the server's disk is full, the log shows `PUT /v1/documents/{id} 500` when a device tries to
upload a document. Free some space. Devices try again by themselves, after a minute at first and
then at longer intervals, up to an hour apart.

## "Update the Library server to keep documents in it."

The server runs a version from before documents. [Upgrade](operations.md#upgrade) it to version
1.1.0 or later. Until then, users can't add documents to the server's library.

## "The Library server didn't accept this file, so it's only on this Mac."

On Windows, the message says "this PC" instead of "this Mac". The server keeps a document
only if it is 100 MB or smaller, its name ends with a supported file extension, and its first
bytes match that file type. For example, a file whose name ends with `.pdf` must be a PDF. The
document stays on the device that added it.

## The join request doesn't appear on the admin page

A request expires after 10 minutes, and the server discards all requests when it restarts. Ask
the user to choose "Ask to join" again. If the device connected to a different server at that
address, the six-digit codes won't match, so reject that request.

## "This Mac tried too many times" or "This PC tried too many times"

The server limits join and sign-in attempts per IP address. Wait a minute and try again. On
Kubernetes, keep `service.externalTrafficPolicy: Local` so that the server sees each device's own
IP address instead of the node's.

## The admin password is lost

Stop the server, run `guidelane-library --config <config file> admin-reset` as the server's user,
and start the server again. It prints a new setup code. Devices stay connected.

## The service doesn't start

Check its log (see [Backups, upgrades and removal](operations.md#logs)). These are the most
common causes:

- **"The config file at … could not be used"**: the file contains an error, or the server's user
  can't read it.
- **"Nothing was made, because the data folder could not be made (permission denied)"**: the
  server's user doesn't own the data folder. With Docker and a folder on the host, run
  `chown 65532:65532` on that folder.
- **Address already in use**: another program is using port 7443. Stop it, or set a different
  port with `listen` in the config file.
- **"documents/documents.json in the data folder cannot be read"** or **"documents/documents.json
  in the data folder is missing, but the documents folder holds documents"**: the list of
  documents is damaged or missing, for example after an incomplete restore. Restore the whole
  `documents` folder, including `documents.json`, from the same backup as the rest of the data
  folder. Never delete the file or the folder to get the server to start. Guidelane Studio devices
  delete their copy of every document the server stops listing. See
  [Restore](operations.md#restore).
- **"the documents folder in the data folder could not be opened (permission denied)"**: the
  server's user doesn't own the `documents` folder, for example after another user restored it.
  Make the server's user the owner of the folder and its files again, for example with
  `chown -R`.
- **In a Proxmox VE container, systemd reports `status=226/NAMESPACE`**: turn on the container's
  "Nesting" feature under Options, then Features, and restart the container.

## Still having problems?

Open an issue in this repository with your platform, the server's version (shown under the
server's name on the admin page) and the log lines around the problem. Don't include codes, keys
or passwords.
