---
title: "FOG 1.9.0-RC-2 Released"
slug: "fog-1-9-0-rc-2-released"
date: "2026-12-31T18:10:32Z"
authors: ["FOG Project"]
release: "1.9.0-RC-2"
---
The second release candidate for FOG 1.9.0 is available on the `rc-1.9.0` branch. It reports version `1.9.0-RC-2`. It fixes problems that testers found in RC-1. Thank you for the reports.

Test it on a lab or non-production server first. The upgrade from 1.8 to 1.9 is one-way: it changes the database, and there is no way back without a backup.

**Fixed since RC-1**

- **Computers that share a network adapter**, such as a USB adapter or a dock. A computer could be taken for the owner of the adapter, and get its image. FOG now also uses the serial number and the UUID of the computer. A new computer stays "not registered" until you register it. ([#4550](https://github.com/FOGProject/fogproject/issues/4550), [#4563](https://github.com/FOGProject/fogproject/issues/4563))
- **Firmware Update** ends as Failed when it installed nothing, with the reason in the task log. ([#4245](https://github.com/FOGProject/fogproject/issues/4245))
- **Database faults.** A page, a delete or a capture now stops and says so when FOG cannot read its database. Before, some showed a wrong reason or saved a wrong result.
- **Registration Profiles** can shut the computer down after the deployment. ([#4609](https://github.com/FOGProject/fogproject/issues/4609))

**Read this first when you update from RC-1**

- **Do computers share a network adapter? Do these three things.** Set **FOG_HOST_IDENTIFY_SMBIOS** to `register`: the default, `log`, does not separate them. Update the FOG Agent on Windows computers to v0.1.58: an older agent can still start the WIM task of the wrong computer. Look at old requests in **Pending Agents** before you approve them. See [Many computers on one network adapter](https://docs.fogproject.org/en/latest/kb/reference/host-identity/#many-computers-on-one-network-adapter).
- **Start no capture or deploy during the update.** Update the FOG server first, then each storage node.
- **A storage group can have only one enabled master node.** The API and an import refuse a second one. When a group already has two, its page shows a warning, and new captures do not replace older copies until you keep one. See [how to keep the right one](https://docs.fogproject.org/en/latest/kb/troubleshooting/storage-group-two-master-nodes/).
- **FOS and WinPE stop, and leave the disk alone,** when the server does not confirm that the task is for this computer, or when the task was canceled or replaced. The screen shows the reason.
- **A host needs a usable MAC address** to start a task from the network. If it has none, the task stays in the queue and the screen says what to do.
- **A hook or an event file of your own** in the web folder with `$active = true` can start to run now. Remove it before the update if you do not want it.

All changes in behavior: https://docs.fogproject.org/en/latest/1.9/#behavior-changes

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

**Before you upgrade from 1.8**

- Back up your database and `/opt/fog/.fogsettings`.
- Do you use the **Capone**, **Location** or **OU** plugin? Turn it on before you upgrade. FOG 1.9 replaces these plugins, and converts their data only while they are on.
- Update the FOG server first. Then update each storage node.
- Read the release notes: https://github.com/FOGProject/fogproject/blob/rc-1.9.0/docs/release/1.9.0-release-notes.md

**After you upgrade**

- Back up the file `/etc/fog/pki/secrets/stored.key`, in a different place from your database backup. Without it, a restored database cannot use its stored passwords.

**Install or update (as root)**

- An RC-1, 1.9 beta or 1.8 server, installed from git: run `bin/updatefog.sh --channel rc` from your FOG checkout.
- A new server:
  `curl -fsSL https://raw.githubusercontent.com/FOGProject/fogproject/stable/bin/bootstrap.sh | bash -s -- --channel rc`

The version page shows when the next candidate, or the final release, is available. If this server installs updates automatically, it follows the candidates from now on.

**Known problem**

- When FOG refuses a task, the message can show a user the name of an image, a snapin or a storage group that the user may not see. It gives no access. The fix comes in the next candidate. ([#4647](https://github.com/FOGProject/fogproject/issues/4647))

**Report problems**

Open an issue at https://github.com/FOGProject/fogproject/issues. Include your FOG version, your OS, and the installer log from `bin/error_logs/`. Report a security problem through "Report a vulnerability" on the same repository, not in a public issue.

Thank you to everyone who tested the beta, reported problems and sent code.


---

FOG is free and built in Tom Elliott's own time. If this release helps you,
[sponsor Tom's work](https://github.com/sponsors/mastacontrola).
Sponsorships go to Tom personally, not to FOG Project.


Full release notes: <https://github.com/FOGProject/fogproject/releases/tag/1.9.0-RC-2>

