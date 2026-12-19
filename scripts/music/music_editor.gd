extends Control

const GRID_X := 250.0
const GRID_Y := 155.0
const CELL_W := 39.0
const CELL_H := 21.0
const VISIBLE_STEPS := 16
const LOW_PITCH := 48
const VISIBLE_PITCHES := 24
const SONG_DIR := "user://songs"
const AUDIO_DIR := "user://imported_audio"

var project: MusicProject
var track: TrackData
var synth: Node
var bpm_spin: SpinBox
var title_edit: LineEdit
var status_label: Label
var play_button: Button
var playing := false
var playback_beat := 0.0
var playback_accumulator := 0.0
var playback_tracks: Array[TrackData] = []
var selected_instrument := "synthesizer"
var track_select: OptionButton
var audio_player: AudioStreamPlayer
var imported_audio: Array[Dictionary] = []
var audio_list: ItemList
var file_dialog: FileDialog
var song_path := ""

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	project = MusicProject.new("New composition")
	track = project.add_midi_track("Main synth", selected_instrument)
	synth = preload("res://scripts/music/simple_synth.gd").new()
	add_child(synth)
	audio_player = AudioStreamPlayer.new()
	add_child(audio_player)
	_build_interface()
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("171c25"))
	if project == null or track == null:
		return
	draw_rect(Rect2(Vector2(GRID_X - 4, GRID_Y - 4), Vector2(VISIBLE_STEPS * CELL_W + 8, VISIBLE_PITCHES * CELL_H + 8)), Color("222b38"))
	for row in range(VISIBLE_PITCHES):
		var pitch: int = LOW_PITCH + VISIBLE_PITCHES - 1 - row
		var y: float = GRID_Y + row * CELL_H
		draw_rect(Rect2(Vector2(18, y), Vector2(GRID_X - 28, CELL_H)), Color("252e3b") if pitch % 12 != 0 else Color("344052"))
		draw_string(ThemeDB.fallback_font, Vector2(190, y + 15), _pitch_name(pitch), HORIZONTAL_ALIGNMENT_RIGHT, 42, 11, Color("d5deeb"))
		for col in range(VISIBLE_STEPS):
			var x: float = GRID_X + col * CELL_W
			draw_rect(Rect2(Vector2(x, y), Vector2(CELL_W - 1, CELL_H - 1)), Color("303a49") if col % 4 == 0 else Color("252e3b"))
	for note in track.midi_notes:
		var col: int = int(floor(note.start_beat))
		var row: int = VISIBLE_PITCHES - 1 - (note.pitch - LOW_PITCH)
		if col >= 0 and col < VISIBLE_STEPS and row >= 0 and row < VISIBLE_PITCHES:
			var rect := Rect2(Vector2(GRID_X + col * CELL_W + 2, GRID_Y + row * CELL_H + 2), Vector2(maxf(8.0, note.length_beats * CELL_W - 4), CELL_H - 4))
			draw_rect(rect, Color("58b6a6"))
			draw_rect(rect, Color("a7eee0"), false, 1.0)
	for col in range(VISIBLE_STEPS):
		draw_string(ThemeDB.fallback_font, Vector2(GRID_X + col * CELL_W + 3, GRID_Y - 9), str(col + 1), HORIZONTAL_ALIGNMENT_LEFT, 30, 10, Color("aab6c8"))

func _build_interface() -> void:
	var header := HBoxContainer.new()
	header.position = Vector2(16, 12)
	header.size = Vector2(1240, 38)
	add_child(header)
	title_edit = LineEdit.new()
	title_edit.text = project.song.title
	title_edit.custom_minimum_size = Vector2(190, 34)
	header.add_child(title_edit)
	var bpm_label := Label.new(); bpm_label.text = "BPM"; header.add_child(bpm_label)
	bpm_spin = SpinBox.new(); bpm_spin.min_value = 40; bpm_spin.max_value = 240; bpm_spin.value = project.song.bpm; bpm_spin.custom_minimum_size = Vector2(78, 34)
	bpm_spin.value_changed.connect(func(v: float): project.song.bpm = int(v))
	header.add_child(bpm_spin)
	track_select = OptionButton.new(); track_select.custom_minimum_size = Vector2(150, 34); track_select.item_selected.connect(_on_track_selected); header.add_child(track_select)
	_refresh_track_selector()
	var add_track_button := Button.new(); add_track_button.text = "+ MIDI track"; add_track_button.pressed.connect(_add_midi_track); header.add_child(add_track_button)
	var instrument_select := OptionButton.new(); instrument_select.add_item("Synth", 0); instrument_select.add_item("Electric piano", 1); instrument_select.add_item("Bass synth", 2); instrument_select.item_selected.connect(_on_instrument_selected); header.add_child(instrument_select)
	play_button = Button.new(); play_button.text = "Play"; play_button.pressed.connect(_toggle_playback); header.add_child(play_button)
	var save_button := Button.new(); save_button.text = "Save song"; save_button.pressed.connect(_save_song); header.add_child(save_button)
	var load_button := Button.new(); load_button.text = "Load song"; load_button.pressed.connect(_open_song_dialog); header.add_child(load_button)
	var close_button := Button.new(); close_button.text = "Close"; close_button.pressed.connect(_close_editor); header.add_child(close_button)
	status_label = Label.new(); status_label.position = Vector2(18, 61); status_label.size = Vector2(1200, 24); status_label.text = "Piano roll · click a cell to add/remove a note"; add_child(status_label)
	var help := Label.new(); help.position = Vector2(18, 91); help.text = "16-beat view · each column = one beat · supported import: uncompressed PCM WAV (8/16-bit)"; add_child(help)
	var audio_heading := Label.new(); audio_heading.text = "Imported WAV audio"; audio_heading.position = Vector2(920, 125); add_child(audio_heading)
	audio_list = ItemList.new(); audio_list.position = Vector2(920, 150); audio_list.size = Vector2(330, 390); audio_list.item_selected.connect(_preview_imported_audio); add_child(audio_list)
	var import_button := Button.new(); import_button.text = "Import WAV"; import_button.position = Vector2(920, 550); import_button.size = Vector2(150, 36); import_button.pressed.connect(_open_audio_dialog); add_child(import_button)
	file_dialog = FileDialog.new(); file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE; file_dialog.access = FileDialog.ACCESS_FILESYSTEM; file_dialog.add_filter("*.wav", "PCM WAV audio"); file_dialog.file_selected.connect(_import_audio_file); add_child(file_dialog)

func _refresh_track_selector() -> void:
	if track_select == null: return
	track_select.clear()
	for i in range(project.song.tracks.size()):
		track_select.add_item(project.song.tracks[i].track_name, i)
	var idx := project.song.tracks.find(track)
	if idx >= 0: track_select.select(idx)

func _add_midi_track() -> void:
	track = project.add_midi_track("MIDI %d" % (project.song.tracks.size() + 1), selected_instrument)
	_refresh_track_selector(); status_label.text = "Created %s" % track.track_name; queue_redraw()

func _on_track_selected(index: int) -> void:
	if index >= 0 and index < project.song.tracks.size():
		track = project.song.tracks[index]; queue_redraw()

func _on_instrument_selected(index: int) -> void:
	match index:
		0: selected_instrument = "synthesizer"
		1: selected_instrument = "electric_piano"
		2: selected_instrument = "bass_synth"
	if track.track_type == "midi": track.instrument_id = selected_instrument
	status_label.text = "Instrument preset assigned: %s (prototype synth timbre remains basic)." % selected_instrument

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var local_position: Vector2 = event.position
		var col := int(floor((local_position.x - GRID_X) / CELL_W))
		var row := int(floor((local_position.y - GRID_Y) / CELL_H))
		if col >= 0 and col < VISIBLE_STEPS and row >= 0 and row < VISIBLE_PITCHES and track.track_type == "midi":
			_toggle_note(LOW_PITCH + VISIBLE_PITCHES - 1 - row, col); queue_redraw()

func _toggle_note(pitch: int, beat: int) -> void:
	for i in range(track.midi_notes.size()):
		var existing: MidiNote = track.midi_notes[i]
		if existing.pitch == pitch and int(existing.start_beat) == beat:
			track.midi_notes.remove_at(i); return
	var note := MidiNote.new(); note.pitch = pitch; note.start_beat = float(beat); note.length_beats = 1.0; note.velocity = 0.75
	track.midi_notes.append(note); status_label.text = "Added %s at beat %d" % [_pitch_name(pitch), beat + 1]

func _toggle_playback() -> void:
	if playing:
		playing = false; play_button.text = "Play"; status_label.text = "Playback stopped."; return
	playback_tracks.clear()
	var has_solo := false
	for candidate in project.song.tracks:
		if candidate.track_type == "midi" and candidate.solo:
			has_solo = true
	for candidate in project.song.tracks:
		if candidate.track_type != "midi" or candidate.muted:
			continue
		if has_solo and not candidate.solo:
			continue
		if not candidate.midi_notes.is_empty():
			playback_tracks.append(candidate)
	if playback_tracks.is_empty(): status_label.text = "No unmuted MIDI tracks contain notes."; return
	playing = true; playback_beat = 0.0; playback_accumulator = 0.0; play_button.text = "Stop"; status_label.text = "Playing all active MIDI tracks..."

func _process(delta: float) -> void:
	if not playing: return
	var beat_duration := 60.0 / float(project.song.bpm)
	playback_accumulator += delta
	while playback_accumulator >= beat_duration:
		playback_accumulator -= beat_duration
		for midi_track in playback_tracks:
			for note in midi_track.midi_notes:
				if int(round(note.start_beat)) == int(round(playback_beat)):
					synth.play_midi_note(note.pitch, beat_duration * note.length_beats, note.velocity)
		playback_beat += 1.0
		if playback_beat >= VISIBLE_STEPS:
			playing = false; play_button.text = "Play"; status_label.text = "Preview finished."; break

func _open_audio_dialog() -> void: file_dialog.popup_centered_ratio(0.7)

func _import_audio_file(source_path: String) -> void:
	var stream := _load_pcm_wav(source_path)
	if stream == null:
		status_label.text = "Unsupported WAV. Use uncompressed PCM, 8-bit or 16-bit."; return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(AUDIO_DIR))
	var destination := AUDIO_DIR.path_join("%d_%s" % [int(Time.get_unix_time_from_system()), source_path.get_file().validate_filename()])
	var err := DirAccess.copy_absolute(source_path, ProjectSettings.globalize_path(destination))
	if err != OK: status_label.text = "Could not copy WAV (error %d)." % err; return
	var audio_track := TrackData.new(); audio_track.track_id = "audio_%d" % imported_audio.size(); audio_track.track_name = source_path.get_file(); audio_track.track_type = "audio"; audio_track.audio_path = destination
	project.song.tracks.append(audio_track); imported_audio.append({"name": source_path.get_file(), "path": destination, "stream": stream}); audio_list.add_item(source_path.get_file()); _refresh_track_selector()
	status_label.text = "Imported WAV and added it as an audio track. Save the song to keep its arrangement."

func _load_pcm_wav(path: String) -> AudioStreamWAV:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null: return null
	var bytes := f.get_buffer(f.get_length()); f.close()
	if bytes.size() < 44 or bytes.slice(0, 4).get_string_from_ascii() != "RIFF" or bytes.slice(8, 12).get_string_from_ascii() != "WAVE": return null
	var pos := 12; var channels := 0; var sample_rate := 0; var bits := 0; var format := 0; var pcm := PackedByteArray()
	while pos + 8 <= bytes.size():
		var chunk_id := bytes.slice(pos, pos + 4).get_string_from_ascii(); var chunk_size := int(bytes.decode_u32(pos + 4)); var start := pos + 8
		if start + chunk_size > bytes.size(): return null
		if chunk_id == "fmt ":
			if chunk_size < 16: return null
			format = int(bytes.decode_u16(start)); channels = int(bytes.decode_u16(start + 2)); sample_rate = int(bytes.decode_u32(start + 4)); bits = int(bytes.decode_u16(start + 14))
		elif chunk_id == "data": pcm = bytes.slice(start, start + chunk_size)
		pos = start + chunk_size + (chunk_size % 2)
	if format != 1 or channels not in [1, 2] or bits not in [8, 16] or sample_rate <= 0 or pcm.is_empty(): return null
	if bits == 8:
		var signed_pcm := PackedByteArray()
		signed_pcm.resize(pcm.size())
		for i in range(pcm.size()):
			signed_pcm[i] = (int(pcm[i]) - 128) & 0xff
		pcm = signed_pcm
	var stream := AudioStreamWAV.new(); stream.format = AudioStreamWAV.FORMAT_8_BITS if bits == 8 else AudioStreamWAV.FORMAT_16_BITS; stream.mix_rate = sample_rate; stream.stereo = channels == 2; stream.data = pcm
	return stream

func _preview_imported_audio(index: int) -> void:
	if index < 0 or index >= imported_audio.size(): return
	audio_player.stop(); audio_player.stream = imported_audio[index]["stream"]; audio_player.play(); status_label.text = "Previewing %s" % imported_audio[index]["name"]

func _save_song() -> void:
	project.song.title = title_edit.text.strip_edges(); project.song.bpm = int(bpm_spin.value)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SONG_DIR))
	if song_path.is_empty(): song_path = SONG_DIR.path_join(project.song.song_id + ".json")
	var payload := _song_to_dict(); var file := FileAccess.open(song_path, FileAccess.WRITE)
	if file == null: status_label.text = "Could not save song."; return
	file.store_string(JSON.stringify(payload, "\t")); file.close(); status_label.text = "Saved: %s" % project.song.title

func _song_to_dict() -> Dictionary:
	var tracks_data: Array = []
	for t in project.song.tracks:
		var notes: Array = []
		for n in t.midi_notes: notes.append({"pitch":n.pitch,"start":n.start_beat,"length":n.length_beats,"velocity":n.velocity})
		tracks_data.append({"id":t.track_id,"name":t.track_name,"type":t.track_type,"instrument":t.instrument_id,"audio_path":t.audio_path,"notes":notes})
	return {"version":1,"id":project.song.song_id,"title":project.song.title,"bpm":project.song.bpm,"tracks":tracks_data}

func _open_song_dialog() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SONG_DIR))
	var dialog := FileDialog.new()
	dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.current_dir = ProjectSettings.globalize_path(SONG_DIR)
	dialog.add_filter("*.json", "Song project")
	add_child(dialog)
	dialog.file_selected.connect(_on_song_file_selected.bind(dialog))
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered_ratio(0.7)

func _on_song_file_selected(path: String, dialog: FileDialog) -> void:
	_load_song(path)
	dialog.queue_free()

func _load_song(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null: status_label.text = "Could not open song."; return
	var parsed: Variant = JSON.parse_string(file.get_as_text()); file.close()
	if typeof(parsed) != TYPE_DICTIONARY or int(parsed.get("version", 0)) != 1: status_label.text = "Invalid or unsupported song file."; return
	var data: Dictionary = parsed; project = MusicProject.new(str(data.get("title", "Loaded song"))); project.song.song_id = str(data.get("id", project.song.song_id)); project.song.bpm = clampi(int(data.get("bpm", 120)), 40, 240); project.song.tracks.clear(); imported_audio.clear(); audio_list.clear()
	for td in data.get("tracks", []):
		var t := TrackData.new(); t.track_id = str(td.get("id", "track")); t.track_name = str(td.get("name", "Track")); t.track_type = str(td.get("type", "midi")); t.instrument_id = str(td.get("instrument", "synthesizer")); t.audio_path = str(td.get("audio_path", ""))
		for nd in td.get("notes", []):
			var n := MidiNote.new(); n.pitch = int(nd.get("pitch", 60)); n.start_beat = float(nd.get("start", 0)); n.length_beats = float(nd.get("length", 1)); n.velocity = float(nd.get("velocity", 0.8)); t.midi_notes.append(n)
		project.song.tracks.append(t)
		if t.track_type == "audio" and FileAccess.file_exists(t.audio_path):
			var wav := _load_pcm_wav(t.audio_path)
			if wav != null: imported_audio.append({"name":t.track_name,"path":t.audio_path,"stream":wav}); audio_list.add_item(t.track_name)
	if project.song.tracks.is_empty(): project.add_midi_track("Main synth", "synthesizer")
	track = project.song.tracks[0]; title_edit.text = project.song.title; bpm_spin.value = project.song.bpm; song_path = path; _refresh_track_selector(); queue_redraw(); status_label.text = "Loaded %s" % project.song.title

func _close_editor() -> void:
	playing = false; audio_player.stop(); queue_free()

func _pitch_name(pitch: int) -> String:
	var names := ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
	return "%s%d" % [names[pitch % 12], int(floor(float(pitch) / 12.0)) - 1]
