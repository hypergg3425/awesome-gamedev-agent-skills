class_name DiagLogger
extends Logger
## Captures engine and GDScript errors / warnings (every thread) into a memory queue; Diag drains it into the log file on the main thread,
## so nothing here touches the file system from inside the engine's logging path.

const MAX_PENDING := 400

var _mutex := Mutex.new()
var _pending: PackedStringArray = PackedStringArray()
var dropped := 0

func _log_error(function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
	var kind := "ERROR"
	match error_type:
		Logger.ERROR_TYPE_WARNING:
			kind = "WARNING"
		Logger.ERROR_TYPE_SCRIPT:
			kind = "SCRIPT ERROR"
		Logger.ERROR_TYPE_SHADER:
			kind = "SHADER ERROR"
	var msg := rationale if rationale != "" else code
	push("%s %s (%s:%d in %s)" % [kind, msg, file.get_file(), line, function])

func _log_message(message: String, error: bool) -> void:
	if error:
		push("STDERR " + message.strip_edges())

func push(text: String) -> void:
	_mutex.lock()
	if _pending.size() >= MAX_PENDING:
		dropped += 1
	else:
		_pending.append(text)
	_mutex.unlock()

## Returns and clears the queued lines.
func drain() -> PackedStringArray:
	_mutex.lock()
	var out := _pending
	_pending = PackedStringArray()
	var d := dropped
	dropped = 0
	_mutex.unlock()
	if d > 0:
		out.append("... %d more messages dropped (queue full)" % d)
	return out
