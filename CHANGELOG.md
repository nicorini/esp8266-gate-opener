# Changelog

## [2.2] - 2026-12-07

Enclosure only, firmware unchanged from 2.1 (it still reports 2.1). STL files attached to the
release; measure your parts and check every value marked MEASURE before printing.

- Enclosure: dimensions measured with a caliper. The lid no longer snaps on: its lip only
  locates it, one nylon M2 screw holds the front-left corner and the antenna clamps the SMA
  corner.
- Enclosure: designed for FDM without supports (PETG or ASA); resin still works. The CC1101
  wall pegs and the button pillar are self-supporting, the bed edges are chamfered and the inner
  corners rounded. The button pillar is solid by default (`btn_pillar_hollow` for resin).

## [2.1] - 2026-11-19

Tested on the barrier.

- `gate_opener`: optional 0.96" I2C OLED on D3/D4. With the display, the button opens after a
  1 s hold, with a filling bar, and a short click shows status pages (state, WiFi, openings,
  system). Boot, WiFi and HomeKit pairing messages; lasting faults stay on as small moving text.
  Without a display, or with it unplugged, every press opens at once as in 2.0.
- `oled_test`: I2C scan and display test pages.
- 3D-printed enclosure in `hardware/enclosure.scad`, not printed yet: check the measurements first.

## [2.0] - 2026-11-16

- `gate_opener`: optional HomeKit switch. Turning it on in the Home app or with Siri, also from a
  HomePod, transmits for 1 s. WiFi and the pairing code go in `secrets.h`; with no WiFi
  configured it stays button-only, WiFi off, as in 1.0.
- Radio, button and transmit timing moved into `lib/gate_remote/`, with native unit tests.

## [1.0] - 2026-11-14

First release, tested on the barrier.

- `gate_opener`: replays the remote's code while the button is held, from 0.5 s up to 10 s.
- `sniffer`: decodes a remote and prints code, protocol, pulse length and RSSI.
- `rf_tx_test` and `rf_rx_test`: radio link test between two boards.
