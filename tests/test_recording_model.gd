class_name TestRecordingModel
extends RefCounted
## Pure unit tests for InputFrame, RunRecording, EchoPlayback, and CharacterMotor.

var passed: int = 0
var failed: int = 0
var failures: Array[String] = []


func _assert_true(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		failures.append("FAIL: %s" % msg)


func _assert_eq(actual: Variant, expected: Variant, msg: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		failures.append("FAIL: %s (expected=%s, actual=%s)" % [msg, str(expected), str(actual)])


func run_all() -> Dictionary:
	test_axis_quantization()
	test_input_frame_roundtrip_and_validation()
	test_run_recording_cap_and_validation()
	test_echo_playback_progression_and_drift()
	test_echo_playback_reset()
	test_character_motor_determinism()
	return {
		"passed": passed,
		"failed": failed,
		"failures": failures,
	}


func test_axis_quantization() -> void:
	_assert_eq(CharacterMotor.quantize_axis(0.9), 1.0, "Positive axis quantizes to +1.0")
	_assert_eq(CharacterMotor.quantize_axis(0.2), 0.0, "Small positive deadzone quantizes to 0.0")
	_assert_eq(CharacterMotor.quantize_axis(-0.2), 0.0, "Small negative deadzone quantizes to 0.0")
	_assert_eq(CharacterMotor.quantize_axis(-0.7), -1.0, "Negative axis quantizes to -1.0")


func test_input_frame_roundtrip_and_validation() -> void:
	var frame: InputFrame = InputFrame.new(
		42, 0.8, true, true, false,
		Vector2(120.5, 598.0), Vector2(260.0, -520.0),
		PackedStringArray(["jump"])
	)
	_assert_eq(frame.move_x, 1.0, "InputFrame quantizes move_x on init")
	var d: Dictionary = frame.to_dict()
	var parsed: Dictionary = InputFrame.from_dict(d)
	_assert_true(bool(parsed["ok"]), "Valid InputFrame dict parses cleanly")
	var f2: InputFrame = parsed["frame"] as InputFrame
	_assert_eq(f2.tick, 42, "Roundtrip tick matches")
	_assert_eq(f2.jump_pressed, true, "Roundtrip jump_pressed matches")
	_assert_eq(f2.position, Vector2(120.5, 598.0), "Roundtrip position matches")
	_assert_eq(f2.semantic_events.size(), 1, "Roundtrip semantic event count matches")

	# Reject malformed inputs
	_assert_true(not bool(InputFrame.from_dict("bad")["ok"]), "Non-dict InputFrame rejected")
	_assert_true(not bool(InputFrame.from_dict({})["ok"]), "Empty dict InputFrame rejected")
	var bad_tick: Dictionary = d.duplicate()
	bad_tick["tick"] = -5
	_assert_true(not bool(InputFrame.from_dict(bad_tick)["ok"]), "Negative tick rejected")
	var bad_num: Dictionary = d.duplicate()
	bad_num["px"] = NAN
	_assert_true(not bool(InputFrame.from_dict(bad_num)["ok"]), "NaN position rejected")
	var bad_bool: Dictionary = d.duplicate()
	bad_bool["jump_pressed"] = "yes"
	_assert_true(not bool(InputFrame.from_dict(bad_bool)["ok"]), "Non-bool jump_pressed rejected")
	var bad_events: Dictionary = d.duplicate()
	bad_events["events"] = [123]
	_assert_true(not bool(InputFrame.from_dict(bad_events)["ok"]), "Non-string semantic event rejected")


func test_run_recording_cap_and_validation() -> void:
	var rec: RunRecording = RunRecording.new(7, Vector2(110, 590), 60, 3)
	_assert_true(rec.add_frame(InputFrame.new(0, 1.0, false, false, false, Vector2(110, 598), Vector2.ZERO)), "Frame 0 added")
	_assert_true(rec.add_frame(InputFrame.new(1, 1.0, false, false, false, Vector2(114, 598), Vector2(260, 0))), "Frame 1 added")
	_assert_true(rec.add_frame(InputFrame.new(2, 0.0, false, false, true, Vector2(118, 598), Vector2.ZERO)), "Frame 2 added")
	_assert_true(not rec.add_frame(InputFrame.new(3, 0.0, false, false, false, Vector2.ZERO, Vector2.ZERO)), "Frame beyond max_ticks rejected")
	_assert_eq(rec.get_total_ticks(), 3, "Recording holds exact max_ticks frames")
	_assert_eq(rec.get_frame_at(99), null, "Out-of-bounds get_frame_at returns null")

	rec.death_reason = "hazard_1"
	var parsed: Dictionary = RunRecording.from_dict(rec.to_dict())
	_assert_true(bool(parsed["ok"]), "Valid RunRecording dict parses cleanly")
	var r2: RunRecording = parsed["recording"] as RunRecording
	_assert_eq(r2.recording_id, 7, "Roundtrip recording_id matches")
	_assert_eq(r2.death_reason, "hazard_1", "Roundtrip death_reason matches")
	_assert_eq(r2.get_total_ticks(), 3, "Roundtrip frame count matches")

	# Reject malformed recordings
	var bad_rate: Dictionary = rec.to_dict()
	bad_rate["tick_rate"] = 5
	_assert_true(not bool(RunRecording.from_dict(bad_rate)["ok"]), "Out-of-range tick_rate rejected")
	var bad_overflow: Dictionary = rec.to_dict()
	bad_overflow["max_ticks"] = 1
	_assert_true(not bool(RunRecording.from_dict(bad_overflow)["ok"]), "Frame overflow rejected")


func test_echo_playback_progression_and_drift() -> void:
	var rec: RunRecording = RunRecording.new(1, Vector2(100, 600), 60, 100)
	rec.add_frame(InputFrame.new(0, 1.0, false, false, false, Vector2(100, 600), Vector2.ZERO))
	rec.add_frame(InputFrame.new(1, 1.0, false, false, false, Vector2(110, 600), Vector2.ZERO))
	rec.add_frame(InputFrame.new(2, 0.0, false, false, false, Vector2(120, 600), Vector2.ZERO))

	var pb: EchoPlayback = EchoPlayback.new(rec)
	var s0: Dictionary = pb.step(Vector2(105, 600)) # 5px drift <= 24px tolerance
	_assert_true(bool(s0["active"]), "Step 0 is active")
	_assert_true(not bool(s0["desynced"]), "5px drift does not trigger desync")
	_assert_true(not bool(s0["completed"]), "Step 0 does not finish recording")

	var s1: Dictionary = pb.step(Vector2(140, 600)) # 30px drift > 24px threshold
	_assert_true(bool(s1["desynced"]), "30px drift triggers desync")
	_assert_true(bool(s1["just_desynced"]), "just_desynced fires on transition")

	var s2: Dictionary = pb.step(Vector2(120, 600))
	_assert_true(bool(s2["completed"]), "Final step reports completed=true")
	_assert_true(not bool(s2["just_desynced"]), "just_desynced only fires once")
	_assert_true(pb.is_finished, "Playback marks finished")
	_assert_eq(pb.get_progress(), 1.0, "Completed progress is 1.0")

	var s3: Dictionary = pb.step(Vector2(120, 600))
	_assert_true(not bool(s3["active"]), "Stepping past end is inactive")


func test_echo_playback_reset() -> void:
	var rec: RunRecording = RunRecording.new(2, Vector2(0, 0), 60, 10)
	rec.add_frame(InputFrame.new(0, 1.0, false, false, false, Vector2(0, 0), Vector2.ZERO))
	var pb: EchoPlayback = EchoPlayback.new(rec)
	pb.step(Vector2(120, 0)) # desync + finish
	_assert_true(pb.is_finished and pb.is_desynced, "Playback finished and desynced before reset")
	pb.reset()
	_assert_true(pb.is_playing and not pb.is_finished and not pb.is_desynced, "Reset restores clean playback state")
	_assert_eq(pb.current_tick, 0, "Reset restores tick to 0")
	_assert_eq(pb.max_drift_px, 0.0, "Reset clears max_drift_px")


func test_character_motor_determinism() -> void:
	var m1: CharacterMotor = CharacterMotor.new()
	var m2: CharacterMotor = CharacterMotor.new()
	var v1: Vector2 = Vector2.ZERO
	var v2: Vector2 = Vector2.ZERO

	for t in range(40):
		var jp: bool = (t == 5)
		var jh: bool = (t >= 5 and t < 20)
		var on_floor: bool = (t <= 5)
		var r1: Dictionary = m1.compute_velocity(v1, on_floor, 1.0, jp, jh)
		var r2: Dictionary = m2.compute_velocity(v2, on_floor, 1.0, jp, jh)
		v1 = r1["velocity"]
		v2 = r2["velocity"]
		_assert_eq(v1, v2, "Motor velocity deterministic at tick %d" % t)
		_assert_eq(bool(r1["jumped"]), bool(r2["jumped"]), "Motor jump flag deterministic at tick %d" % t)
