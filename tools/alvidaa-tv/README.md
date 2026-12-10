# tools/alvidaa-tv

The TV-side lane for the **55M650ME** (`V0000.09.09C.P0930`, VIDAA
`U09.09`, MTK9602): the supervisor loop, the timezone detector and the two
service launchers. Everything here runs **on the TV**, as uid 0, out of the
stock `rc.local` hook.

| File | What it does |
| --- | --- |
| `alvidaa-hardening.sh` | the supervisor loop — it re-applies the RAM-only rules (the firewall ACCEPT for the su lanes, the DoH REJECT rules), re-pins the resolver, restarts the two daemons if they died, keeps the timezone file in place and syncs the clock |
| `tv-timezone.sh` | the timezone detector: `detect` looks the zone up from the TV's own public IP, `ensure` puts the file in place without the network |
| `vidaa-su-service.sh` | starts the `vidaa-su` daemon — the root shell on 2323 and the command lane on 2324 |
| `vidaa-adblocker-service.sh` | starts the `vidaa-adblocker` filter on 127.0.0.1:53 |

The two service launchers are **the same files** as
`vidaa-su/scripts/tv-service.sh` and `vidaa-adblocker/scripts/tv-service.sh`
in the two project repositories — they are shipped here as well, so the TV
can be provisioned from one place.

The boot hook (`/var/local/otaTest.sh`) calls the two service files, and
the supervisor loop calls them too, so the boot path and the supervision
cannot drift apart.

The lane's own research notes are not published: the model guide refers to
them by number.
