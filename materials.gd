extends RefCounted
signal changed
var pitches := {}
var rhythms := {}

func collect(index: int, rhythm: String):
	pitches[index] = pitches.get(index, 0) + 1
	rhythms[rhythm] = rhythms.get(rhythm, 0) + 1
	changed.emit()
