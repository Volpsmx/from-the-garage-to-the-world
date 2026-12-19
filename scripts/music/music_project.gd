class_name MusicProject
extends RefCounted

var song: SongData

func _init(new_title: String = "New Song") -> void:
	song = SongData.new()
	song.song_id = "song_%d" % Time.get_unix_time_from_system()
	song.title = new_title

func add_midi_track(track_name: String, instrument_id: String) -> TrackData:
	var track := TrackData.new()
	track.track_id = "track_%d" % song.tracks.size()
	track.track_name = track_name
	track.instrument_id = instrument_id
	track.track_type = "midi"
	song.tracks.append(track)
	return track

func add_note(track: TrackData, pitch: int, start_beat: float, length_beats: float, velocity: float = 0.8) -> void:
	var note := MidiNote.new()
	note.pitch = clampi(pitch, 0, 127)
	note.start_beat = maxf(0.0, start_beat)
	note.length_beats = maxf(0.01, length_beats)
	note.velocity = clampf(velocity, 0.0, 1.0)
	track.midi_notes.append(note)
