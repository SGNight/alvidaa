# 55M650ME — V0000.09.09C.P0930 (VIDAA U09.09) — fingerprint + write proof

![The 55M650ME running the alvidaa native Home: the wallpaper across the whole screen, the network pill with the address painted out, the clock, and the app row along the bottom](img/tvos-desktop.jpg)

**Status (2026-12-08, later the same day):** fingerprint, bridge read/write
primitives, the **root chain**, the **firmware dump** and the **resolver
change** are all **verified on the owner's own unit**. The staged hook ran as
uid 0 after a power cycle, the whole eMMC (42 partitions, 3.61 GiB) was
dumped and hashed, the **ad/telemetry file edits are applied**, a **DNS
filter now runs on the TV**, and the **repo's own launcher is installed as
the TV's main launcher** (install → rollback → install all verified). See
[findings/06-root-daemon-dns-lane-and-native-home.md](findings/06-root-daemon-dns-lane-and-native-home.md).

> **Applies to `55M650ME` (Toshiba, brand `TOSHIBA`) running
> `V0000.09.09C.P0930`, VIDAA `U09.09`, SoC **MTK9602** (armv7l), kernel
> `4.19.79+` built 2025-09-30.** The firmware string is identical to the
> [43A6K](../../43A6K/V0000.09.09C.P0930/README.md) — same `09.09x.P0930`
> build family — but a different model, so the two rows are kept apart by
> the inventory id qualifier.

Owner-confirmed measurements live in
[findings/01-fingerprint-and-write-proof.md](findings/01-fingerprint-and-write-proof.md) and
[findings/04-mounts-partitions-and-lanes.md](findings/04-mounts-partitions-and-lanes.md).
The root-method triage — the cited exploit-db entry, the public VIDAA
exploit survey, and the per-method verdict for this unit — is in
[findings/03-root-method-triage.md](findings/03-root-method-triage.md).

The **firmware map**, the ad/telemetry surface and the launcher-install lane
are in
[findings/05-firmware-map-and-debloat.md](findings/05-firmware-map-and-debloat.md),
with the machine-readable partition table in
[firmware-map.json](firmware-map.json).

What was **built, applied and verified** on this unit afterwards — the DNS
filter that runs on the TV, the debloat in place, the root daemon's
adb-shaped command lane, the SSH-free host transport, and the native Home
install with its rollback cycle — is in
[findings/06-root-daemon-dns-lane-and-native-home.md](findings/06-root-daemon-dns-lane-and-native-home.md).

The **DNS policy** — merging a general upstream list with the curated one,
the allowlist that keeps the TV's own services out of it, and what a list of
88 472 hosts costs a filter that used to walk its set linearly — is in
[findings/07-dns-blocklist-merge-and-lookup-cost.md](findings/07-dns-blocklist-merge-and-lookup-cost.md).
The **web engine** — starting the CEF/Odin browser by hand, its user-script
injector, and the ad blocker it already carries — is in
[findings/08-web-engine-and-user-script-injector.md](findings/08-web-engine-and-user-script-injector.md).

The **YouTube app** — that it is a Starboard/Cobalt hosted app and not an
Android app at all, the Cobalt trust-store rules, the RDLENGTH bug in our own
DNS filter and the ad lane that is actually reachable — is in
[findings/09-cobalt-hosted-app-and-ad-lane.md](findings/09-cobalt-hosted-app-and-ad-lane.md).

The **tvOS Home variant** — the new lane-3 component built and installed on
this unit, the two defects the switch script had (one of them an install
lockout, one a black Home after a rollback), what the Cobalt engine can
actually do in CSS, and this build's key map and network contract — is in
[findings/10-tvos-home-variant-and-switch-defects.md](findings/10-tvos-home-variant-and-switch-defects.md).

The **single firmware image** — the 42-partition dump assembled into one
file at the device's true offsets, the contiguous layout behind it, and the
owner-run restore lane that puts a partition back — is in
[findings/11-single-image-and-restore-lane.md](findings/11-single-image-and-restore-lane.md).

The **YouTube ad lane, rebuilt** — the TV's own DNS log showing that the app
fetches the player API from `www.youtube.com` and never from
`youtubei.googleapis.com`, the uid-scoped interception that keeps the
platform's app-service out of it, the two dead lanes (the proxy switch and
the user script), and the relay that keeps the upstream request on the TV's
address — is in
[findings/12-app-scoped-interception-and-the-po-token-address.md](findings/12-app-scoped-interception-and-the-po-token-address.md).

The **trust store and the ad itself** — that the app's trust store is a
hash table (our CA has to be named `cfb74bbe.0`, and the app has to be
restarted for it to be seen), that the ad is negotiated in the **media
session** and not in a JSON structure, what the DNS blocker can and cannot
do, and the cache that replays the ad schedule — is in
[findings/13-the-trust-store-is-a-hash-table-and-where-the-ad-lives.md](findings/13-the-trust-store-is-a-hash-table-and-where-the-ad-lives.md).

The **call site that accepts the ad** — that the player itself asks for
the ad in its own JavaScript, that the pattern has to survive a line
break and the minifier's renaming, and that the app keeps its own copy of
the bundle — is in
[findings/14-the-ad-is-accepted-in-the-players-javascript.md](findings/14-the-ad-is-accepted-in-the-players-javascript.md).
**Its premise about the patch is wrong and it says so**: the patch *is*
applied to the live bundle (the minifier renamed the function, the
patch does not care about names) — what never fired was the *diagnostic
beacon*, which was wired to the old function name.

The **app manager's command pipe, the launch wall and where the ad
really comes from** — the pipe the platform reads app commands from
and its format, why the app cannot be started from the host yet, that
the host can drive the TV's keys, and the measurement that the ad is
inserted by the server for the TV client and disappears for a client
that is not monetised — is in
[findings/15-the-app-managers-fifo-and-where-the-ad-really-comes-from.md](findings/15-the-app-managers-fifo-and-where-the-ad-really-comes-from.md).

The **app after a reboot, and the player answer with no ad in it** —
what wedged the app manager, how the app is started from the host, and
the measurement that the ad is not in the answer the app plays from — is
in
[findings/16-the-app-runs-after-a-reboot-and-the-player-answer-has-no-ad.md](findings/16-the-app-runs-after-a-reboot-and-the-player-answer-has-no-ad.md).

The **ad's URL** — the pre-roll named and dated, the twelve creatives
one session played, the media URL of the ad the app served, and the
proof that the ad and the content are the same kind of bytes on the
same CDN — is in
[findings/18-the-ad-url-and-what-is-in-the-manifest.md](findings/18-the-ad-url-and-what-is-in-the-manifest.md).

The **session the app plays from, and the limits of the strip** — that the
app takes its media session from the **HTML preload page**, that the
ad parameters and the client declaration are **not** the lever (both
measured), and that the pre-roll is negotiated by the media server in
the **manifest on googlevideo** — is in
[findings/19-the-session-comes-from-the-preload-page.md](findings/19-the-session-comes-from-the-preload-page.md).

The **two TLS stacks and the googlevideo wall** — that the app speaks
**two** TLS stacks (the Cobalt/Chromium one for the page and the API,
the vendor's libcurl + OpenSSL 1.1.1 one for the media), that this
firmware has **no OpenSSL CA store at all** and how the lane hands the
media stack one (`SSL_CERT_FILE` + a bundle of the stock roots and our
CA), the on-device proof that the trust path works, and the wall that
does not move — the media clients refuse our leaf anyway — is in
[findings/20-two-tls-stacks-and-the-googlevideo-wall.md](findings/20-two-tls-stacks-and-the-googlevideo-wall.md).
**The googlevideo lane was rolled back and the simple DNS blocking is
the delivered state.**  The owner confirmed it on the unit: playback is
normal again and the pre-roll plays - the DNS lane takes the ad outbound
reporting away, not the ad (finding 20 section 6).

The **ad hosts the app asks for, and the policy that follows** — that
the app-scoped resolver's log names exactly six ad hosts, that the
curated policy now covers all six by two **domain** rules (so the app
needs no separate ad list any more, and both resolvers read one policy
file), that the resolvers' logs were growing at 2 MB a day into a
partition with 106 MB free, and that the daemon now caps its own log at
256 KB — is in
[findings/21-the-ad-hosts-the-app-asks-for-and-the-policy-that-follows.md](findings/21-the-ad-hosts-the-app-asks-for-and-the-policy-that-follows.md).

The **wider tier and what it costs** — that the hagezi `pro` tier
(230 791 hosts) answers at the **same 0.750 ms of CPU per query** as
`light` (the lookup is a label walk, so the list size does not enter
it), that the tier costs 9.4 MB of RSS and 730 ms of parse instead,
and that the parse no longer stops the resolver (it happened under the
write lock: a DNS query waited **1.297 s** for it; now it is built
outside the lock) — is in
[findings/22-the-pro-tier-and-what-it-costs.md](findings/22-the-pro-tier-and-what-it-costs.md).

The **VIDAA vendor list** — that the blocklist made for VIDAA (the
ipanalytics Hisense-VIDAA-DNS-Clean-TV-Blocklist, 148 hosts) is
**inert on this TV** (the TV's own map holds no `hismarttv.com` at all,
and the resolver logs name none of its hosts), that it is merged anyway
as a **second pinned layer** because it is the only public list that
knows the `hismarttv.com` family the EU/EM/NA models use, that **two
of its hosts are services** on other models by this repo's own findings
and are subtracted, and that the mirrors of the TV's own services (the
store, the accounts, the voice, the launcher, the messaging) are
protected as well — is in
[findings/23-the-vidaa-list-and-what-it-changes.md](findings/23-the-vidaa-list-and-what-it-changes.md).

The **DNS manager, audited** — that a blocked host got `::` for AAAA
while the host-side lane and the redirect path answered NODATA, that a
redirect file written *after* the daemon started was never read (and a
command-line redirect died with the first reload), that any peer on the
LAN could answer a query, that the query threads were unbounded, and
that the host-side lane never re-read the policy it shares with the TV —
what was fixed and what was left alone — is in
[findings/24-the-dns-manager-audited.md](findings/24-the-dns-manager-audited.md).

The **"network error", and the lane that caused it** — that the
YouTube app's "network error" was **not** the DNS filter (the merged policy
has no entry for any playback host, and the resolver answers the real video
path while blocking the ad hosts) but the **ad lane's MITM redirect into a
refused port on the workstation**, whose server has no service unit and did
not come back after the workstation rebooted — what was retired on the unit
(the mount, the CA, the app-scoped resolver, the NAT rules, the staged tree)
and the traps it took to see it — is in
[findings/25-the-network-error-and-the-lane-retirement.md](findings/25-the-network-error-and-the-lane-retirement.md).

The **clock and the timezone** — that the TV's home screen showed the wall
clock an hour ahead of the workstation's because the factory timezone file is
the **Myanmar-market** one (BURT, UTC+06:30) and not because the clock was
wrong (the UTC clock was exact to the second), that **NTP cannot fix an
offset** but keeps the clock honest all the same, and that the zone is now
**detected from the TV's own public IP** (the keyless `ipapi.is` answer is a
flat JSON with one `timezone` field, and the TV's own zoneinfo file is put in
place) with a daily lookup budget so the API is never leaned on — is in
[findings/26-the-clock-and-the-timezone.md](findings/26-the-clock-and-the-timezone.md).
The **Home's clock** — that the Home screen was an hour out even after the
system zone was right, because it read the **vendor SDK's** clock, which
answers with the TV's **market** zone (Myanmar, +06:30) stamped as if it
were UTC, while the engine's own Date follows the system zone; that busybox's
`ntpd -q` returns *without* setting the clock, so the sync runs the form that
does, detached and capped; and how the Home's source is bundled, swapped and
measured — is in
[findings/27-the-home-clock-was-the-market-clock.md](findings/27-the-home-clock-was-the-market-clock.md).
The **TV at idle** — what the vendor's services and our own daemons cost,
the two leftover app processes that were eating more CPU than the engine
and the 152MB they held, the services that are not to be touched, and the
load average that means nothing on this SoC — is in
[findings/17-what-runs-on-this-tv-and-what-can-be-taken-away.md](findings/17-what-runs-on-this-tv-and-what-can-be-taken-away.md).

## What the chain rests on

1. **The stock TV Browser exposes a file bridge that escapes `/APPS/` with
   `../`.** `HiUtils_createRequest("fileRead"/"fileWrite", {mode: 6})`
   from an ordinary page reaches `/etc`, `/proc`, `/sys` and
   `/var/local`. **Verified** on this unit: `../proc/version` returns the
   real kernel string, `../etc/rc.d/rc.local` returns 4189 bytes, and
   `../var/local/<scratch>` was written and read back byte-identical.
2. **The write primitive works under `/var/local`.** **Verified**: write →
   read-back → byte-identical compare → teardown-to-empty → re-verify. The
   bridge does **not** create parent directories, so a write must target a
   directory that already exists (`../var/local/` does; a made-up
   subdirectory does not).
3. **The stock `rc.local` executes `/var/local/otaTest.sh` as root.**
   **Verified and exercised**: the hook was staged through the bridge, the
   owner power-cycled the set, and it ran as uid 0 at ~45 s of uptime
   (`Uid: 0 0 0 0`, `CapEff: 0000003fffffffff`, `Seccomp: 0`).
   It opens three channels: a reverse `/bin/sh` over bash `/dev/tcp`, a
   file-bridge command slot, and the **vidaa-su** daemon on TCP 2323
   (LAN-scoped, static armv7 musl Rust, 439 660 bytes).
4. **SELinux is not enforcing.** **Verified**: `../sys/fs/selinux/enforce`
   reads `0`, and the bridge process context is
   `user_u:object_r:unconfined_process`.

Preconditions 1-4 are the same set the 43A6K / 43E7HQ chains rest on, all
four measure true here, and the chain has **now run on this unit**.

## What was measured

| Claim | Evidence | Source |
| --- | --- | --- |
| Firmware `V0000.09.09C.P0930`, VIDAA `U09.09`, MTK9602, model `55M650ME`, brand `TOSHIBA` | verified | `Hisense_Get*` from the read-only fingerprint page |
| `../` traversal, read | verified | `fileRead` of `../etc/rc.d/rc.local`, `../proc/version` |
| `../` traversal, **write** under `/var/local` | verified | write → read-back → compare → teardown; see findings §4 |
| `fileWrite` does **not** create parent directories | verified | first probe: `ENOENT` on `/APPS/../var/local/<new-dir>/<file>` |
| `rc.local` runs `/var/local/otaTest.sh` as uid 0 | **verified** — hook staged, owner power cycle, uid 0 at ~45 s uptime | TV report `recon-20261208-140321.json`; over the channel: `Uid: 0 0 0 0` |
| SELinux not enforcing | verified | `enforce` = `0`, context `unconfined_process` |
| No `fileDelete` / `fileRename` | verified | bridge API exposes only read/write; a scratch file can be emptied, not unlinked |
| RemoteNow pairing | **not tested** | mTLS enforced at the TLS layer; the genuine `CN=VidaaAppAndroidV01` cert is not in `server/keys/`. Not needed for the file-bridge lane |
| SSDP `transport_protocol` | **not read** | this unit's `dd.xml` carries no such field |
| `/var/local` mount flags | **verified** | `rw,seclabel,relatime` — **no `noexec`**, so the stock hook exec works (findings 04) |
| eMMC partition table | **verified** | `mmcblk0` = 3866624 blocks (~3.69 GiB), 42 partitions `mmcblk0p1`…`p42` + 6 `dm-*` (findings 04) |
| Partition → mount map | **verified** | 19 of 42 partitions mounted; `/` = `mmcblk0p20` (squashfs), `/APPS` = `p41`, `/var/local` = `p39`, `/OAD` = `p42` (findings 05) |
| Superwatch socket / root `ipk_install.sh` / `/var/local/etc` | **verified present** | `ENXIO` (socket), script readable with a `#!/bin/bash` shebang, dir exists — fallback lanes + rootless DNS write (findings 04) |
| Root at boot | **achieved** | hook v8 staged at `/var/local/otaTest.sh`; runs as uid 0 every boot; it calls the two services' own boot files (`vidaa-su-service.sh`, `vidaa-adblocker-service.sh`) |
| Firmware dump | **done** | 42 partitions, 3 873 572 352 bytes (3.61 GiB), sha256 per image, 183 s |
| YouTube app "network error" | **root cause found** — the ad lane's MITM redirect to a **refused** port on the workstation, not the DNS filter; the lane is retired and playback is verified | findings 25 |

## Teardown

| Residue | Teardown |
| --- | --- |
| Root hook | empty `/var/local/otaTest.sh`; a non-empty `/var/local/hook.off` disarms it without editing the script |
| su daemon | kill the pid in `/var/local/vidaa-su.pid`; delete `/var/local/vidaa-su` |
| Resolver | rewrite `/var/local/etc/resolv.conf` to the vendor default |
| iptables | `iptables -D OUTPUT …` for the four REJECT rules |
| Domain map | restore `/var/local/alvidaa/backup/domain_list.json.orig` |
| Native Home | `MODE=rollback` in `switch-home-55m650me.sh` restores the stock `app.js` and **clears** the JS cache — the engine regenerates it. Restoring the pristine cache instead left the vendor Home black (findings 10 §3) |
| Bridge scratch | none left — the 0-byte probe file was deleted from a root shell during the cutover (findings 25) |
| Ad lane | nothing left on the TV — the bind mount over `/opt/youtube`, our CA in the app's trust store, the app-scoped resolver, the four NAT rules and the staged tree are all gone (findings 25). The **tooling stays** in `tools/alvidaa-dead/`, so the lane can be re-applied deliberately |
| The dump | nothing on the TV — it was a read |
| The single image | `firmware/55m650me/55m650me-V0000.09.09C.P0930.img` (gitignored) — delete freely, but it is the only copy of this unit's firmware and it carries the device identity |

## Next steps

1. **Debloat the writable layers** — the map, the ads app, the ad API and
   the log service (findings 05 §4). The firmware images themselves are
   never written: dm-verity would fail and the boot would break.
2. **The native Home is installed** — over the root channel, not SSH:
   this unit has no OpenSSH, so the install runs through the su transport
   (`native-install.cjs … --transport su --no-watcher`). The **tvOS**
   variant is the one on the TV; see findings 10. The first run still needs
   `--force` — a variant pairing is only listed as verified after a real
   install/rollback cycle.
3. **Decide the OTA posture** before touching any UI bundle, per the
   repo rule that OTA endpoints are frozen first.

The per-lane verdicts, the traps inherited from the sibling build, and the
teardown path are in
[findings/03-root-method-triage.md](findings/03-root-method-triage.md).

## Launcher scope

The **RemoteNow pairing** lane is not tested on this unit: it needs the
genuine VIDAA app certificate, which is absent from `server/keys/` — see
findings §7.

The **native Home** lane needs no pairing and is **installed on this unit**:
`tools/launcher-host/models.json` has a `55m650me` profile with the pinned
stock bundle hashes, `tools/launcher-host/switch-home-55m650me.sh` is the
switch script for this build, and the candidates build against the pinned
stock bundle. This unit has **no OpenSSH**, so the transport is the root
channel (`--transport su`); see findings 05 §5 and findings 10.

**The switch script has to be pushed by hand after any edit.** The TV's copy
is only refreshed by `bootstrap`, so a repo-side fix does not reach the TV
until it is pushed — that is how the install lockout in findings 10 §2
survived the first fix attempt.
