
extends Node2D

@onready var chest_closed = $ChestClosed
@onready var chest_open_full = $ChestOpenFull
@onready var chest_open_empty = $ChestOpenEmpty
@onready var chest_area = $ChestArea2D
@onready var opening_particles = $openingParticles

var opened: bool = false

func _ready():
	# connect area signal
	if chest_area:
		chest_area.body_entered.connect(_on_body_entered)
	else:
		push_warning("ChestArea2D not found in chest scene")

func _on_body_entered(body: Node) -> void:
	# only react to the player and only once
	if opened:
		return
	# Prefer GameData.player reference if available
	if body != GameData.player:
		return

	opened = true
	_open_chest_visuals()

	# after 0.5s, show level-up UI with chest choices
	await get_tree().create_timer(0.5).timeout

	# Try to use the LevelUpManager's CardPool to request a chest event
	if LevelUpManager and LevelUpManager.CardPool:
		# LevelUpManager holds a CardPool instance at script-level named CardPool
		# Use its get_event_cards(...) to force chest mode and then show the UI
		var cards = []
		cards = LevelUpManager.CardPool.get_event_cards(3, "chest")
		print("[Chest] Retrieved ", cards.size(), " chest cards from CardPool")
		if LevelUpManager.level_up_ui:
			# connect to selection_done (preferred) and visibility_changed (fallback)
			print("[Chest] Connecting to LevelUpUI signals")
			if not LevelUpManager.level_up_ui.is_connected("selection_done", Callable(self, "_on_levelup_selection_done")):
				LevelUpManager.level_up_ui.connect("selection_done", Callable(self, "_on_levelup_selection_done"))
			if not LevelUpManager.level_up_ui.is_connected("visibility_changed", Callable(self, "_on_levelup_visibility_changed")):
				LevelUpManager.level_up_ui.connect("visibility_changed", Callable(self, "_on_levelup_visibility_changed"))
			LevelUpManager.level_up_ui.show_level_up(cards, "chest")
		else:
			# fallback: call trigger_level_up to request a chest-mode event
			print("[Chest] LevelUpManager.level_up_ui not available, calling trigger_level_up('chest')")
			LevelUpManager.trigger_level_up("chest")
			# Prefer listening for the LevelUpManager.ui_ready signal instead of busy-polling.
			# Connect once and wait up to 2s for the ui_ready emit.
			if not LevelUpManager.is_connected("ui_ready", Callable(self, "_on_levelup_ui_ready")):
				LevelUpManager.connect("ui_ready", Callable(self, "_on_levelup_ui_ready"))
			# Wait up to 2s for the signal handler to run which will connect UI signals
			var waited := 0.0
			while not LevelUpManager.level_up_ui and waited < 2.0:
				await get_tree().create_timer(0.05).timeout
				waited += 0.05
			if LevelUpManager.level_up_ui:
				print("[Chest] level_up_ui appeared after trigger; connecting signals")
				# ensure connections are present (in case ui_ready handler didn't run for some reason)
				if not LevelUpManager.level_up_ui.is_connected("selection_done", Callable(self, "_on_levelup_selection_done")):
					LevelUpManager.level_up_ui.connect("selection_done", Callable(self, "_on_levelup_selection_done"))
				if not LevelUpManager.level_up_ui.is_connected("visibility_changed", Callable(self, "_on_levelup_visibility_changed")):
					LevelUpManager.level_up_ui.connect("visibility_changed", Callable(self, "_on_levelup_visibility_changed"))
			else:
				print("[Chest] level_up_ui did not appear after trigger_level_up()")
	else:
		# Fallback if LevelUpManager is not available as an autoload (shouldn't happen)
		print("[Chest] LevelUpManager or CardPool not available, calling trigger_level_up('chest')")
		LevelUpManager.trigger_level_up("chest")

func _on_levelup_visibility_changed() -> void:
	# Called when the level-up UI visibility changes — we care when it becomes hidden
	var ui = LevelUpManager.level_up_ui
	print("[Chest] _on_levelup_visibility_changed called; ui=", ui, " visible=", ui and ui.visible)
	if ui and ui.visible:
		# still visible, ignore
		print("[Chest] UI still visible, ignoring")
		return

	# Disconnect so we don't respond multiple times
	if ui:
		if ui.is_connected("visibility_changed", Callable(self, "_on_levelup_visibility_changed")):
			ui.disconnect("visibility_changed", Callable(self, "_on_levelup_visibility_changed"))
		if ui.is_connected("selection_done", Callable(self, "_on_levelup_selection_done")):
			ui.disconnect("selection_done", Callable(self, "_on_levelup_selection_done"))
		print("[Chest] Disconnected UI signals")

	# Show closed chest sprite, then remove after 2 seconds
	print("[Chest] LevelUp UI closed — closing chest")
	_empty_and_schedule_remove()

func _on_levelup_selection_done(index, card_id) -> void:
	print("[Chest] _on_levelup_selection_done index=", index, " card_id=", card_id)
	# When selection is made, disconnect signals and close the chest immediately
	var ui = LevelUpManager.level_up_ui
	if ui:
		if ui.is_connected("selection_done", Callable(self, "_on_levelup_selection_done")):
			ui.disconnect("selection_done", Callable(self, "_on_levelup_selection_done"))
		if ui.is_connected("visibility_changed", Callable(self, "_on_levelup_visibility_changed")):
			ui.disconnect("visibility_changed", Callable(self, "_on_levelup_visibility_changed"))
		print("[Chest] Disconnected UI signals (selection_done handler)")
	# Close chest
	print("[Chest] Closing chest due to selection")
	_empty_and_schedule_remove()

func _on_levelup_ui_ready() -> void:
	# Called when LevelUpManager emits ui_ready — connect UI signals if needed
	if LevelUpManager.level_up_ui:
		# disconnect the ui_ready listener to avoid duplicate handling
		if LevelUpManager.is_connected("ui_ready", Callable(self, "_on_levelup_ui_ready")):
			LevelUpManager.disconnect("ui_ready", Callable(self, "_on_levelup_ui_ready"))

		if not LevelUpManager.level_up_ui.is_connected("selection_done", Callable(self, "_on_levelup_selection_done")):
			LevelUpManager.level_up_ui.connect("selection_done", Callable(self, "_on_levelup_selection_done"))
		if not LevelUpManager.level_up_ui.is_connected("visibility_changed", Callable(self, "_on_levelup_visibility_changed")):
			LevelUpManager.level_up_ui.connect("visibility_changed", Callable(self, "_on_levelup_visibility_changed"))
		print("[Chest] ui_ready handler connected UI signals")

func _open_chest_visuals() -> void:
	chest_closed.visible = false
	chest_open_full.visible = true
	chest_open_empty.visible = false

	# Trigger opening particles (coins-like burst). The particle material is authored in the scene.
	if opening_particles and opening_particles is CPUParticles2D:
		opening_particles.emitting = true

func _empty_and_schedule_remove() -> void:
	# show the empty/opened chest state (or whichever sprite you prefer)
	chest_open_full.visible = false
	chest_open_empty.visible = true
	chest_closed.visible = false

	# Ensure node starts fully opaque
	self.modulate.a = 1.0

	# Fade the whole chest (Node2D / CanvasItem) alpha to 0 over 2 seconds, then remove
	var tw = create_tween()
	# linear fade
	tw.tween_property(self, "modulate:a", 0.0, 2.0)
	await tw.finished
	queue_free()
