# inCLAWmental

**3D Physics Claw Machine Incremental** built on **Godot 4.7.2 + Jolt Physics**.

## Phase 1 Vertical Slice (Implemented & Verified)
- **3D Arcade Claw Physics**: Transplanted & decoupled Jolt 3D claw rig (`ClawStage`, `ClawPhysicsRig`, `ClawPrizeSpawner`, `ClawVisuals`), 4 physical capsule shells (`standard`, `ring`, `metal_hex`, `tumbler`), R cabinet shake + TILT lock.
- **6-Axis × 18-Node Mechanical Upgrade Tree** (`UpgradeTreeData.gd`): Motor Torque, Prong Geometry, Special Heads, Mobility/Energy, Chute/Payout, Automation/Trophy Shelf — every node directly modifies 3D physics or economy.
- **Diegetic Weight Overload Feedback**: Heavy T2/T3 crates exceeding current `lift_capacity_kg` glow with pulsing red ground rings and trigger pulley strain sparks + overload warning.
- **3D Trophy Display Shelf** (`TrophyShelf3D.gd`): Real-time illuminated 3D display shelf beside the cabinet showcasing 13 collectible 3D figurines with Normal / Gold (3×) / Holo (6×) variants generating passive CPS + mechanical buffs.
- **Seamless Manual ↔ Auto-Claw Toggle** (`AutoClawController.gd`) & **T1 → T2 → T3 Cabinet Escalation** (`CabinetTierData.gd`).

## Headless Verification
```bash
godot --headless --path godot --import
godot --headless --path godot --script res://tests/test_runner.gd
```
