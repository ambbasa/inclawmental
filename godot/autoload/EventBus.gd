extends Node

## Global decoupled signal bus for Inclawmental (ClawStage, TrophyShelf3D, AutoClawController, IncrementalHUD).

signal phase_changed(new_phase: String, prev_phase: String)

# Claw arcade events
signal claw_drop_started()
signal claw_clamp_started()
signal prize_captured(capsule_spec: Dictionary)
signal claw_turn_finished(captured: bool)
signal claw_turn_timer_updated(time_left: float, max_time: float)
signal claw_shake_requested()
signal claw_reroll_requested()
signal claw_tilt_state_changed(strikes: int, locked_time: float)
signal claw_voltage_updated(is_low: bool, weak_prong_idx: int, voltage_ratio: float)
signal claw_overload_triggered(capsule_mass: float, capacity_kg: float, world_pos: Vector3)

# Incremental economy & progression
signal resources_changed()
signal shift_state_changed()
signal shift_summary_requested(summary: Dictionary)
signal upgrade_purchased(upgrade_id: String, new_level: int)
signal prestige_completed(prestige_count: int, tokens_earned: int)
signal prestige_upgrade_purchased(upgrade_id: String, new_level: int)
signal mods_changed()
signal evolution_unlocked(evo_id: String, evo_def: Dictionary)
signal milestone_unlocked(milestone_id: String, milestone_def: Dictionary)
signal cabinet_tier_changed(tier_id: int)
signal trophy_discovered(prize_id: String, variant: String, is_new: bool)
signal trophy_inspected(prize_id: String)
signal trophy_hovered(prize_id: String, screen_pos: Vector2)
signal auto_claw_toggled(enabled: bool)
signal fever_state_changed(active: bool, time_left: float, gauge: float)
signal offline_earnings_ready(report: Dictionary)

# Feel & FX
signal camera_shake_requested(trauma: float)
signal camera_zoom_punch_requested(fov_delta: float, duration: float)
signal toast_requested(message: String, accent: Color)
signal profile_changed(profile: RenderProfile)
signal settings_changed()
signal feedback_triggered(tier: String, world_pos: Vector3, meta: Dictionary)
