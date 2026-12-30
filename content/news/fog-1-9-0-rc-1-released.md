---
title: "FOG 1.9.0-RC-1 Released"
slug: "fog-1-9-0-rc-1-released"
date: "2026-12-30T18:59:03Z"
authors: ["FOG Project"]
release: "1.9.0-RC-1"
---
The first release candidate for FOG 1.9.0 is available on the `rc-1.9.0` branch. It reports version `1.9.0-RC-1`.

Test it on a lab or non-production server first. The upgrade from 1.8 to 1.9 is one-way: it changes the database, and there is no way back without a backup.

**New in 1.9**

- **Windows images as WIM files.** Capture and deploy Windows through WinPE, or import an `install.wim` and choose an edition.
- **Deploy by Hardware Model.** A computer that is not registered can get the image of its model from the boot menu, with no login. It is off until you add an image to a model.
- **Storage.** Use a NAS that runs no FOG software as a storage node. Give a storage node more than one image disk, and move images between them.
- **Older captures.** Deploy or multicast an earlier capture of an image, and keep the current one.
- **Firmware.** Update firmware on a server with no internet, or on a computer that is not registered. A report finds the slow computers of a model.
- **Several FOG servers.** One FOG server can now take over hosts, groups and printers from another, not only images. It can do this on a schedule.
- **Recently Deleted.** Restore a deleted item of almost every type. FOG now also keeps the files of a deleted image or snapin for a while.
- **Everyday work.** A dashboard card shows what needs attention. Start a deploy, a capture or a multicast from the host list. Group a list by any column.
- **API version 2**, more webhook events, and Prometheus metrics.
- **Stored passwords are encrypted** with a key on your server.

All new features and all changes in behavior: https://docs.fogproject.org/en/latest/1.9/

**Before you upgrade**

- Back up your database and `/opt/fog/.fogsettings`.
- Do you use the **Capone**, **Location** or **OU** plugin? Turn it on before you upgrade. FOG 1.9 replaces these plugins, and converts their data only while they are on.
- Update the FOG server first. Then update each storage node.
- Read the release notes: https://github.com/FOGProject/fogproject/blob/rc-1.9.0/docs/release/1.9.0-release-notes.md

**After you upgrade**

- Back up the file `/etc/fog/pki/secrets/stored.key`, in a different place from your database backup. Without it, a restored database cannot use its stored passwords.

**Install or update (as root)**

- A 1.8 server, or a 1.9 beta server, installed from git: run `bin/updatefog.sh --channel rc` from your FOG checkout.
- A new server:
  `curl -fsSL https://raw.githubusercontent.com/FOGProject/fogproject/stable/bin/bootstrap.sh | bash -s -- --channel rc`

The version page shows when the next candidate, or the final release, is available. If this server installs updates automatically, it follows the candidates from now on.

**Known problem**

- A Firmware Update task can end as Complete when no update was installed. The screen of the computer shows the reason. ([#4245](https://github.com/FOGProject/fogproject/issues/4245))

**Report problems**

Open an issue at https://github.com/FOGProject/fogproject/issues. Include your FOG version, your OS, and the installer log from `bin/error_logs/`. Report a security problem through "Report a vulnerability" on the same repository, not in a public issue.

Thank you to everyone who tested the beta, reported problems and sent code.


Full release notes: <https://github.com/FOGProject/fogproject/releases/tag/1.9.0-RC-1>

