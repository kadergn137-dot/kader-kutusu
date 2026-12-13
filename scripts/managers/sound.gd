extends Node
## Sesler kodla üretilir (geçici); sonra gerçek kayıtlarla değiştirilebilir.

const RATE := 22050

var _player := AudioStreamPlayer.new()
var _streams := {}


func _ready() -> void:
	add_child(_player)
	_streams["ring"] = _make(2.4, _ring)
	_streams["cheer"] = _make(1.8, _cheer)
	_streams["aww"] = _make(1.4, _aww)


func play(sound: String) -> void:
	_player.stream = _streams[sound]
	_player.play()


func _make(seconds: float, wave: Callable) -> AudioStreamWAV:
	var count := int(seconds * RATE)
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		var t := float(i) / RATE
		data.encode_s16(i * 2, int(clampf(wave.call(t, t / seconds), -1.0, 1.0) * 32000))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = data
	return stream


## İki kez çalan eski tip telefon zili.
func _ring(t: float, _progress: float) -> float:
	if fmod(t, 1.3) > 0.9:
		return 0.0
	var bell := sin(TAU * 1300.0 * t) + sin(TAU * 1650.0 * t)
	return bell * 0.18 * (0.6 + 0.4 * signf(sin(TAU * 22.0 * t)))


## Alkış: yükselip sönen rastgele çıtırtılar.
func _cheer(_t: float, progress: float) -> float:
	var clap := randf_range(-1.0, 1.0) * (1.0 if randf() < 0.12 else 0.15)
	return clap * sin(PI * progress) * 0.7


## Kalabalığın "ooo" sesi: alçalan birkaç ton.
func _aww(t: float, progress: float) -> float:
	var sum := 0.0
	for base: float in [196.0, 220.0, 247.0, 294.0]:
		var phase := base * (t - 0.11 * t * t)
		sum += sin(TAU * phase) + 0.4 * sin(TAU * phase * 2.0)
	return sum * 0.11 * sin(PI * progress)
