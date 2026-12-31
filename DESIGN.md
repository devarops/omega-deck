# Omega Deck — Assembly and Service Manual

| Block | Status | Evidence |
| --- | --- | --- |
| Design inputs and bill of materials | planned | no artifact yet |
| Enclosure preparation | planned | no artifact yet |
| Display and front-panel assembly | planned | no artifact yet |
| Keyboard, power, and compute assembly | planned | no artifact yet |
| Software provisioning and first boot | planned | no artifact yet |
| Testing and release checks | planned | no artifact yet |
| Writing session and shutdown | planned | no artifact yet |
| Disassembly and repair | planned | no artifact yet |

This manual is the hardware-side companion to `README.md` and `AGENTS.md`. `README.md` states the writer's experience; `AGENTS.md` states the environment contract and developer workflow. This file states how the physical Omega Deck is selected, assembled, provisioned, tested, used, and repaired.

This edition covers Model A. Future models may change the keyboard, display, compute module, or OS and software stack; each model documents those inputs in the Design inputs block and updates the affected assembly and service blocks.

## Design inputs and bill of materials

Assembly starts from the Model A design in the Onshape document linked under `README.md` Resources and from an exported enclosure mesh. Record every part, quantity, connector, fastener, and cable in a bill of materials before ordering.

Model A baselines the build with 60 keys arranged as 5 rows × 6 columns × 2 splits in a split ortholinear layout, a display with a 108.00 × 64.80 mm active area, and Ubuntu, Neovim, and journalot as the software stack. The enclosure also provides hot-swappable Cherry MX-style switches, an integrated wrist rest, the display between the keyboard halves, a rechargeable battery pack, and a Raspberry Pi Zero 2 W as the physical compute target.

Future models may change any of these inputs: the keyboard layout, display, compute module, or OS and software. Record the selected inputs for the model being built, and update the display, keyboard, and software blocks when they differ from Model A. Select and record the exact keyboard controllers, battery chemistry and capacity, charger, power switch, microSD card, micro-USB OTG hub, fasteners, and wiring before assembly.

Rationale: the CAD model defines the layout, but fasteners, battery, controllers, and cabling must be fixed in a BOM so the build and later repairs use the same parts.

## Enclosure preparation

Prepare the enclosure from the current Onshape revision or its STL export. The current `Part Studio 1.stl` export measures 425.73 × 194.20 × 27.00 mm overall.

Inspect the two keyboard bays, the central top-face screen opening, and the bottom-face handle opening. The current exported screen opening is 119.232 × 88.320 mm, centered at X ≈ 199.741 mm and Y ≈ 56.440 mm. The intended screen opening is 6 mm larger than the 108.00 × 64.80 mm active display area in each dimension: 114.00 × 70.80 mm, centered at the same point, giving 3 mm clearance on the top, bottom, left, and right of the active area. Update the CAD model and export before fabricating if the exported opening still measures 119.232 × 88.320 mm.

The bottom-face opening of 119.232 × 40.000 mm at X 140.125–259.357 mm and Y −53.600 to −13.600 mm is the handle, not a screen opening. Check that no support material, burrs, or print artifacts obstruct the screen opening, keyboard bays, handle, or mounting holes.

Rationale: the enclosure locates the display, keyboard halves, wrist rest, and compute board, so its dimensions and openings must match the latest design before parts are mounted.

## Display and front-panel assembly

Use the [Waveshare 5inch HDMI LCD (H) V4](https://www.waveshare.com/5inch-hdmi-lcd-h-v4.htm) ([wiki and drawings](https://www.waveshare.com/wiki/5inch_HDMI_LCD_(H)_V4)) (SKU 20109): 5-inch 800×480 capacitive panel, 121.00 × 89.48 mm overall outline, 108.00 × 64.80 mm active area, 5 V micro-USB power, and HDMI input.

Place the panel behind the top plate from the inside. The panel outline is larger than the opening in both directions, so it cannot pass through the front; the top plate acts as the bezel. Center the active area in the opening, check that the opening does not cover any active pixels, and attach the panel to the underside of the top plate with thin perimeter tape or foam that stays outside the active area. Check that the panel glass is not under bending stress and that the cavity below the top plate clears the panel's rear components and connectors.

Connect the display's HDMI input to the compute module with a mini-HDMI to HDMI cable or adapter; the adapter included with the display is Micro-HDMI and does not fit the Pi Zero 2 W. Connect 5 V micro-USB power to the display. Touch is optional for the Omega Deck; if used, connect the touch USB cable through a micro-USB OTG adapter or hub. Leave the single micro-USB data path available for the keyboard.

Rationale: mounting the panel from behind lets the top plate form a slim front bezel while the larger panel outline prevents it from pushing through the opening.

## Keyboard, power, and compute assembly

Mount the left and right keyboard halves in their enclosure bays with the hot-swappable switches seated fully and the keycaps clear of the screen opening. Fit the integrated wrist rest. Verify that the display sits flush between the halves and does not foul any keycap or switch socket.

Mount the Raspberry Pi Zero 2 W on its standoffs with access to the microSD slot and connectors. Connect the keyboard halves through the micro-USB OTG hub, keeping the display's HDMI and power cables separated from moving or pinched areas. Install the rechargeable battery pack, charger, power switch, and wiring per the BOM. Check polarity, strain relief, and insulation before applying power; protect the battery from puncture, crushing, and heat.

Rationale: the compute board, keyboard controllers, battery, and display share a small cavity, so mechanical clearances and cable routing must be settled before the enclosure is closed.

## Software provisioning and first boot

Install Ubuntu Server 26.04 LTS on the microSD card and set the system to `multi-user.target`. Apply the environment contract in `AGENTS.md`: locale `en_US.UTF-8`, timezone `America/Los_Angeles`, keyboard `us` with `altgr-intl`, git identity, Neovim, git, journalot, the `omega` user, and the target-side files from `target/`.

Configure the display with the 800×480 timing required by this panel, including `hdmi_cvt 800 480 60 6 0 0 0` in the boot configuration, and confirm the console uses 800×480. Configure tty1 auto-login for `omega`; `.bash_profile` starts `omega-journal-session` on tty1. Disable screen blanking and sleep; the Omega Deck is either on or off.

For the physical build, standalone GitHub authentication is still unresolved in v1: the existing VM workflow forwards the laptop SSH agent, while per-device deploy keys remain an open `TODO.md` item. Until that is decided, record how the physical device authenticates for journal sync. Provisioning and checking a physical Omega over SSH are deferred in v1; apply the files in `target/` manually until a physical provisioning path exists.

Rationale: the writer should reach the same writing session as the verified VM environment, with no desktop, no sleep state, and no hidden session setup.

## Testing and release checks

After assembly, inspect the enclosure for cracks, loose fasteners, exposed conductors, and pinched cables. Power on and verify that the display shows the console cleanly, every key registers, the wrist rest is secure, and the device boots to today's journal entry without manual login.

Exit Neovim and verify that journalot commits and pushes the entry, that the helper confirms a clean worktree and a local HEAD matching GitHub, and that the device powers off. Repeat with sync deliberately unavailable to confirm that the helper warns and drops to an `omega` shell instead of silently powering off or losing the entry. Confirm that nothing blanks the screen or enters sleep while the session is open.

Until automated evidence exists, record these checks as manual results against the physical unit. Add acceptance tests for observable criteria and cite them here rather than restating their scenarios.

Rationale: the build is only releasable when both the writing session and the safe-shutdown guard have been exercised on the physical unit, not only in the VM.

## Writing session and shutdown

Power on the Omega Deck. tty1 logs in as `omega` and `.bash_profile` runs `omega-journal-session`, which runs `journal` and opens the journal repository in Neovim through journalot.

When the writer exits, `omega-journal-session` checks that the journal worktree is clean and that local HEAD matches the GitHub branch. On success it powers off the device. On failure it prints a warning and leaves an interactive shell on the TTY so the writer can resolve the sync issue or cut power manually.

Rationale: one entry point starts the writing session and one exit path proves the work is safely pushed before removing power.

## Disassembly and repair

Before opening the enclosure, power off and disconnect external power and the battery. Work on a grounded, padded surface and avoid stressing the display glass or puncturing the battery pack.

Remove the enclosure fasteners and open the shell. Disconnect the battery first, then disconnect the compute module, keyboard, and display cables. Remove the compute module, keyboard halves, and display in that order; reverse the order for reassembly. When replacing the display, transfer the perimeter tape or foam, recheck centering in the opening, and confirm the active area is not obscured.

Use the following service checks before replacing a part:

- **No display:** confirm 5 V on the display's micro-USB power input, confirm the mini-HDMI cable is seated at both ends, and confirm the 800×480 timing in the boot configuration.
- **No keyboard input:** confirm the micro-USB OTG hub and keyboard controller cables, and confirm the keyboard controller powers up.
- **Sync failure:** read the warning from `omega-journal-session`, check network access, GitHub authentication, the journal worktree status, and whether local HEAD matches the remote branch. Preserve the entry before clearing the fault.
- **No power:** check the battery charge, charger, power switch, and wiring before replacing the compute module or display.
- **Damaged enclosure or handle:** replace the affected printed or machined part using the current CAD revision; do not route cables through the handle opening.

Rationale: disconnecting power before handling the display and battery prevents damage, and separating electrical, display, and sync faults avoids replacing parts unnecessarily.

## Decisions and rejected alternatives

We titled `DESIGN.md` the Assembly and Service Manual because one document covers the whole hardware lifecycle: sourcing, assembly, provisioning, testing, operation, troubleshooting, and repair. We rejected separate Assembly, Repair, and Service manuals because they would duplicate shared steps and drift apart. We scope this edition to Model A; a future model must declare its own keyboard, display, compute, and OS/software inputs and adjust the corresponding blocks rather than inheriting Model A's dimensions silently.

We chose the Waveshare 5inch HDMI LCD (H) V4 over the original 5inch HDMI LCD (H). Both share the same 121 × 89.48 mm outline and 800×480 panel, but the V4 is the current slimmed-down, HDMI-only, low-power revision; the original H's VGA and audio outputs are unnecessary for a writing device. We accepted the V4's rear backlight switch and lack of OSD brightness controls in exchange for simpler hardware.

We mount the display behind the top plate rather than passing it through the opening. The panel outline is larger than the opening in both dimensions, so this avoids a larger hole and lets the top plate serve as the front bezel. We treat the bottom-face 119.232 × 40.000 mm opening as the handle and keep it free of electronics and cables.
