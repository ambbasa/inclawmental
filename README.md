# inCLAWmental

**3D Physics Claw Machine Incremental** built on **Godot 4.7.2 + Jolt Physics**.

## Features & Current Specs
- **3D Arcade Claw Physics**: Jolt 3D claw rig (`ClawStage`, `ClawPhysicsRig`, `ClawPrizeSpawner`, `ClawVisuals`), 8 physical capsule shells (`plush_box`, `vault_heavy`, `gold_bullion`, `bouncy_orb`, `capsule_standard`, `capsule_ring`, `capsule_metal_hex`, `capsule_tumbler`), manual mid-air brake timing (contact-based PERFECT window, 1.45× / 1.65× coins), R cabinet shake + TILT lock.
- **6-Axis × 22-Node Mechanical Upgrade Tree + 5 Prestige Upgrades** (`UpgradeTreeData.gd`): Motor Torque, Prong Geometry (including rubber grip friction), Special Heads, Mobility/Energy, Chute/Payout, Automation/Trophy Shelf.
- **Diegetic Weight Overload Feedback**: Heavy T2/T3 crates and Golden Vaults exceeding current `lift_capacity_kg` glow with pulsing red ground rings and trigger pulley strain sparks + overload warning.
- **3D Trophy Display Shelf** (`TrophyShelf3D.gd`): Real-time illuminated 3D display shelf beside the cabinet showcasing 15 collectible 3D clockwork curios (5 per tier) with Normal / Gold (3×) / Holo (6×) variants, 15-grab guaranteed Gold/Holo pity, tier set bonuses, and passive CPS + mechanical buffs.
- **Seamless Manual ↔ Auto-Claw Toggle** (`AutoClawController.gd`), **T1 → T2 (850 coins) → T3 (9,000 coins + 35 scrap) Cabinet Escalation** (`CabinetTierData.gd`), and **Prestige** at 35,000 run coins.

## Headless Verification
```bash
godot --headless --path godot --import
# Fast CI verification (16-drop real-physics balance sample + unit/contract tests)
godot --headless --path godot --fixed-fps 60 --script res://tests/test_runner.gd
# Full balance & monotonicity verification (80-drop real-physics samples)
godot --headless --path godot --fixed-fps 60 --script res://tests/test_runner.gd -- --full-balance
```
