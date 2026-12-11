# tools/alvidaa-tv

The TV-side lane for the **55M650ME** (`V0000.09.09C.P0930`, VIDAA
`U09.09`, MTK9602): the supervisor loop, the timezone detector, the
casting switch and the two service launchers. Everything here runs **on
the TV**, as uid 0, out of the stock `rc.local` hook.

| File | What it does |
| --- | --- |
| `alvidaa-hardening.sh` | the supervisor loop — it re-applies the RAM-only rules (the firewall ACCEPT for the su lanes, the DoH REJECT rules), re-pins the resolver, restarts the two daemons if they died, keeps the timezone file in place, syncs the clock, keeps the casting entries out of the Home and kills the log reporter |
| `cast-switch.sh` | the casting switch: AirPlay and screen sharing are out of the Home's input list, and `airplay on` / `screencast on` put them back |
| `tv-cpu.sh` | the meter: what each process costs over a window, the process and thread counts, the D-state threads and the load average |
| `otaTest-hook.sh` | the boot hook — the copy of `/var/local/otaTest.sh` that runs as uid 0 from the stock `rc.local` at every boot: it starts the two services and the hardening loop, re-pins the resolver and re-applies the firewall rules. The copy here carries scrubbed addresses; the live one on the TV carries the real ones |
| `vidaa-su-service.sh` | starts the `vidaa-su` daemon — the root shell on 2323 and the command lane on 2324 |
| `vidaa-adblocker-service.sh` | starts the `vidaa-adblocker` filter on 127.0.0.1:53 |

The two service launchers are **the same files** as
`vidaa-su/scripts/tv-service.sh` and `vidaa-adblocker/scripts/tv-service.sh`
in the two project repositories — they are shipped here as well, so the TV
can be provisioned from one place.

The boot hook (`/var/local/otaTest.sh`) calls the two service files, and
the supervisor loop calls them too, so the boot path and the supervision
cannot drift apart.

## The casting switch

The Home ships with the casting entries out of its input list. The policy
is one file, `/var/local/alvidaa_cast.flags`, which the Home reads through
the engine's own file API (`hisense.file.read("local/alvidaa_cast.flags",
8)` — root 8 is `/var`). It is read every five seconds, so the switch
needs no bundle swap and no reboot.

The vendor's side is the script:

```sh
sh /var/local/alvidaa/cast-switch.sh status
sh /var/local/alvidaa/cast-switch.sh airplay on      # AirPlay back in the Home
sh /var/local/alvidaa/cast-switch.sh airplay off
sh /var/local/alvidaa/cast-switch.sh screencast on   # Screen Sharing back in the Home
sh /var/local/alvidaa/cast-switch.sh all off         # the shipped default
```

`airplay on` removes the vendor's own marker
(`/var/local/disable_airplay`), starts the receiver and restarts the
AirPlay bridge: the bridge is what registers the AirPlay input, and it
reads the marker when it starts — so a marker change alone changes
nothing. `enforce` is what the supervisor loop calls; it makes the TV
match the flag file and only touches the bridge when the state changed.

The DLNA renderer (content sharing) has its own vendor marker,
`/var/local/upnpstack/dlna_off`, and the loop restores it when it drifts.

## Measuring

`tv-cpu.sh [seconds]` only reads `/proc`: it prints what each process
cost over the window as a percentage of one core, then the process and
thread counts, the number of threads in D state and the load average.

The load average on this TV is around 49 while the machine is idle —
because 48 of the threads sit in D state, waiting on the display and the
decoder. That is the load average, not CPU: the whole TV uses about 7 %
of the machine while idle.

The lane's own research notes are not published: the model guide refers to
them by number.