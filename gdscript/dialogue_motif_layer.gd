extends Control

var _style: DialogueStyle
var _rng     := RandomNumberGenerator.new()
var _squares: Array = []

const BRIDSON_ATTEMPTS: int = 30


func set_style(style: DialogueStyle) -> void:
	_style = style
	call_deferred("_init_squares")


func _ready() -> void:
	resized.connect(_on_resized)


func _on_resized() -> void:
	_init_squares()


func _init_squares() -> void:
	if _style == null or size.x <= 0.0 or size.y <= 0.0:
		return
	_squares.clear()
	_rng.seed = 12345

	var sq       := _style.motif_size
	var spd      := _style.motif_speed
	var min_dist := sq * 1.8
	var max_dist := min_dist * 2.0

	# --- Spatial grid setup ---
	# Cell size guarantees that any two points in the same or adjacent cells
	# that are within the 5x5 neighbourhood are within 2*cell_size < 2*min_dist,
	# so checking only that neighbourhood is sufficient.
	var cell := min_dist / sqrt(2.0)
	var cols: int = int(ceil(size.x / cell))
	var rows: int = int(ceil(size.y / cell))
	# grid stores the index into _squares, or -1 for empty.
	var grid: Array = []
	grid.resize(cols * rows)
	grid.fill(-1)

	var _grid_col := func(x: float) -> int:
		return int(x / cell)
	var _grid_row := func(y: float) -> int:
		return int(y / cell)
	var _grid_idx := func(col: int, row: int) -> int:
		return row * cols + col

	var _too_close_grid := func(cx: float, cy: float) -> bool:
		var gc: int = _grid_col.call(cx)
		var gr: int = _grid_row.call(cy)
		var min_dist_sq := min_dist * min_dist
		for r in range(max(0, gr - 2), min(rows, gr + 3)):
			for c in range(max(0, gc - 2), min(cols, gc + 3)):
				var si: int = grid[_grid_idx.call(c, r)]
				if si == -1:
					continue
				var dx: float = _squares[si]["x"] - cx
				var dy: float = _squares[si]["y"] - cy
				if dx * dx + dy * dy < min_dist_sq:
					return true
		return false

	var _place := func(cx: float, cy: float) -> void:
		var si := _squares.size()
		_squares.append({
			"x": cx,
			"y": cy,
			"speed": _rng.randf_range(spd * 0.5, spd * 1.5),
		})
		grid[_grid_idx.call(_grid_col.call(cx), _grid_row.call(cy))] = si

	# Seed with one point near the centre.
	_place.call(size.x * 0.5 - sq * 0.5, size.y * 0.5 - sq * 0.5)

	var active: Array = [0]

	while not active.is_empty() and _squares.size() < _style.motif_count:
		var idx: int   = active[_rng.randi() % active.size()]
		var ox: float  = _squares[idx]["x"]
		var oy: float  = _squares[idx]["y"]
		var found := false

		for _attempt in BRIDSON_ATTEMPTS:
			var angle  := _rng.randf_range(0.0, TAU)
			var radius := _rng.randf_range(min_dist, max_dist)
			var cx := ox + cos(angle) * radius
			var cy := oy + sin(angle) * radius

			if cx < 0.0 or cx > size.x - sq or cy < 0.0 or cy > size.y - sq:
				continue
			if _too_close_grid.call(cx, cy):
				continue

			_place.call(cx, cy)
			active.append(_squares.size() - 1)
			found = true
			break

		if not found:
			active.erase(idx)

	queue_redraw()


func _process(delta: float) -> void:
	if _style == null or _squares.is_empty():
		return
	var sq  := _style.motif_size
	var spd := _style.motif_speed
	for s in _squares:
		s["y"] -= s["speed"] * delta
		if s["y"] + sq < 0.0:
			s["x"] = _rng.randf_range(0.0, size.x - sq)
			s["y"] = size.y
			s["speed"] = _rng.randf_range(spd * 0.5, spd * 1.5)
	queue_redraw()


func _draw() -> void:
	if _style == null or _squares.is_empty():
		return
	var sq := _style.motif_size
	var colour := Color(
		_style.motif_colour.r,
		_style.motif_colour.g,
		_style.motif_colour.b,
		_style.motif_opacity
	)
	for s in _squares:
		draw_rect(Rect2(s["x"], s["y"], sq, sq), colour, false, 2.0)
