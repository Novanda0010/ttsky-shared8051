# Shared8051 SKY130 Core

## How it works

This project wraps the `shared8051` SKY130 gate-level core (extracted from verified `design_with_masters.cdl`, matching `shared8051_patched.gds`) inside a Tiny Tapeout `4x2` tile template with `RT_MAX_LAYER: "met4"`.

Because Tiny Tapeout provides 24 digital I/O pins (`ui[7:0]`, `uo[7:0]`, `uio[7:0]`), the wrapper `tt_um_novanda0010_shared8051` maps:
- `ui_in[7:0]` -> `host_wdata[7:0]`
- `uio_in[6:0]` -> `host_addr[6:0]` (all `uio` kept in input mode to avoid contention)
- `uio_in[7]` -> `host_we` (gated by `ena`)
- `ena` -> `run`
- `rst_n` -> active-low reset (`rst = ~rst_n`)
- `uo_out[7:0]` -> multiplexed debug output selected by writing `ui_in[2:0]` to address `7'h7F` with `host_we=1`:
  - `000`: `dbg_a[7:0]`
  - `001`: `dbg_b[7:0]`
  - `010`: `dbg_pc[7:0]`
  - `011`: `dbg_pc[15:8]`
  - `100`: `dbg_psw[7:0]`
  - `101`: `host_rdata[7:0]`
  - `110`: `{5'b0, retire, fault, done}`
  - `111`: `dbg_a[7:0]`

## How to test

1. Apply active-low reset (`rst_n = 0`) for several clock cycles with `ena = 1`, then release `rst_n = 1`.
2. Write debug selector `0..6` by driving `uio_in = 8'hFF` (`host_we=1, host_addr=7'h7F`) and `ui_in = selector`.
3. Read `uo_out` to inspect `dbg_a`, `dbg_b`, `dbg_pc`, `dbg_psw`, `host_rdata`, or status flags `{retire, fault, done}`.

## Status

Preparation package only. **Not tapeout-ready** until official Tiny Tapeout GitHub Actions `gds` workflow passes (`met4`-only hardening, DRC, LVS, density, fill, and STA).
