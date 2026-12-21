# panel-n6-41/n6-42 LHBM fixes (B109, B115)

Stock `vendor_ramdisk/panel-n6-41-02-0b-dsc-vdo.ko` and `panel-n6-42-0d-0a-dsc-vdo.ko`
are binary-patched in place (stock originals remain in git history).

**Symptom (2.25.1, 19.12):** waking the screen with the fingerprint reader sometimes leaves
the display black (1000-nit LHBM flash then dark) while touch works; power button fixes it.

**Cause:** stock module `lcm_setbacklight_cmdq()` stores `last_bl_level = 0` on screen-off
(level 0). On FOD wake, the `mi_disp` LHBM thread runs `panel_set_lhbm_fod()` before the
backlight update and picks `bl_level = last_bl_level` (still 0), sending
`0x51 0x00 0x00` via `local_hbm_normal_off` after the new backlight command. The open 5.10
n6-41 source has the same bug (`last_non_zero_bl_level` is maintained but never used).

**Patch:** in `lcm_setbacklight_cmdq` the store of `last_bl_level` is skipped when the new
level is 0 (`cbz w19` before `str w19,[x24]`); both the normal path and the
`lhbm_flag`/calibration skip path were merged into this store. `last_bl_level` therefore keeps
the last non-zero brightness across screen-off, and the wake LHBM-off sequence sends the
previous (correct) brightness. `panel_set_lhbm_fod` and all other code/data are unchanged;
the dropped skip-printk block's relocation is turned into `R_AARCH64_NONE`.

**Second fix (B115, n6-42 only):** with `last_bl_level > 326` (`normal_max_bl`)
`panel_set_lhbm_fod()` took the `bl_level > normal_max_bl` branch and sent
`lhbm_enter_1200nit_max` — five DDIC commands **without** the `0x51 01 47` local-HBM
enable command, so the fingerprint area stayed dark and the HAL returned
`GF_ERROR_PREPROCESS_FAILED` (works only when the screen went off below ~8% brightness;
the n6-41 code always uses the white branch). Patch: turn the `cmp w19,#0x147; b.lt`
at `0x2b20` into an unconditional `b` to the `0x51` + `local_hbm_normal_white_1200nit`
path, so FOD always enables local HBM.

`patch_panel.py` reproduces the patched modules from the stock originals and verifies
sha256 (n6-41 `da483dc9…` -> `5da6f932…`, n6-42 `dcab4fb5…` -> `94e25232…`):

    python3 patch_panel.py <dir with stock .ko> <output dir>

Verify with `llvm-objdump -d` around `lcm_setbacklight_cmdq`: `cbz w19` + `str w19,[x24]`
followed by `mov w0,wzr` + `b epilogue`; KMI/imports/vermagic/kCFI hashes unchanged.
