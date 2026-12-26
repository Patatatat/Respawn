extends SceneTree
## Headless CLI runner for unit tests.
## Run with: godot --headless --path . --script res://tests/run_unit_tests.gd

func _init() -> void:
	var suite: TestRecordingModel = TestRecordingModel.new()
	var result: Dictionary = suite.run_all()
	var passed: int = int(result["passed"])
	var failed: int = int(result["failed"])
	var failures: Array = result["failures"]

	for msg in failures:
		push_error(String(msg))
		print(String(msg))

	print("UNIT TESTS SUMMARY: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)
