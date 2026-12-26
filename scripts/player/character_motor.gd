class_name CharacterMotor
extends RefCounted
## Shared fixed-tick kinematic motor used by both the live Player and Echo actors.
## Uses integer tick counters for coyote time and jump buffering to avoid float drift.

const MOVE_SPEED: float = 260.0
const GRAVITY: float = 1200.0
const JUMP_VELOCITY: float = -520.0
const MAX_FALL_SPEED: float = 780.0
const JUMP_CUT_MULTIPLIER: float = 0.55
const JUMP_CUT_THRESHOLD: float = -180.0
const COYOTE_TICKS: int = 6
const JUMP_BUFFER_TICKS: int = 6
const FIXED_DT: float = 1.0 / 60.0

var coyote_ticks_remaining: int = 0
var jump_buffer_ticks_remaining: int = 0
var was_on_floor: bool = false
var facing: float = 1.0


static func quantize_axis(value: float) -> float:
	if value > 0.25:
		return 1.0
	if value < -0.25:
		return -1.0
	return 0.0


func reset() -> void:
	coyote_ticks_remaining = 0
	jump_buffer_ticks_remaining = 0
	was_on_floor = false
	facing = 1.0


func compute_velocity(current_velocity: Vector2, on_floor: bool, move_x: float, jump_pressed: bool, jump_held: bool) -> Dictionary:
	var qx: float = quantize_axis(move_x)
	var vel: Vector2 = current_velocity
	var jumped: bool = false

	if qx != 0.0:
		facing = qx

	if on_floor:
		coyote_ticks_remaining = COYOTE_TICKS
	elif coyote_ticks_remaining > 0:
		coyote_ticks_remaining -= 1

	if jump_pressed:
		jump_buffer_ticks_remaining = JUMP_BUFFER_TICKS
	elif jump_buffer_ticks_remaining > 0:
		jump_buffer_ticks_remaining -= 1

	vel.x = qx * MOVE_SPEED

	if not on_floor:
		vel.y = minf(vel.y + GRAVITY * FIXED_DT, MAX_FALL_SPEED)
	elif vel.y > 0.0:
		vel.y = 0.0

	if jump_buffer_ticks_remaining > 0 and coyote_ticks_remaining > 0:
		vel.y = JUMP_VELOCITY
		coyote_ticks_remaining = 0
		jump_buffer_ticks_remaining = 0
		jumped = true
	elif not jump_held and vel.y < JUMP_CUT_THRESHOLD:
		vel.y *= JUMP_CUT_MULTIPLIER

	return {
		"velocity": vel,
		"jumped": jumped,
		"facing": facing,
	}


func step_physics(body: CharacterBody2D, move_x: float, jump_pressed: bool, jump_held: bool) -> Dictionary:
	var on_floor_before: bool = body.is_on_floor()
	var result: Dictionary = compute_velocity(body.velocity, on_floor_before, move_x, jump_pressed, jump_held)
	body.velocity = result["velocity"]
	body.move_and_slide()

	var on_floor_after: bool = body.is_on_floor()
	var landed: bool = (not was_on_floor) and on_floor_after and (not result["jumped"])
	was_on_floor = on_floor_after

	return {
		"jumped": bool(result["jumped"]),
		"landed": landed,
		"on_floor": on_floor_after,
		"facing": float(result["facing"]),
	}
