extends Node

# 音频管理器 - 处理所有游戏音频

# 音频总线名称
const BUS_MASTER = "Master"
const BUS_MUSIC = "Music"
const BUS_SFX = "SFX"
const BUS_AMBIENT = "Ambient"

# 音频设置
var master_volume: float = 0.8
var music_volume: float = 0.6
var sfx_volume: float = 0.8
var ambient_volume: float = 0.5

# 音频状态
var is_music_muted: bool = false
var is_sfx_muted: bool = false
var is_ambient_muted: bool = false

# 当前播放的音频
var current_music: AudioStreamPlayer
var ambient_sounds: Array[AudioStreamPlayer] = []
var sfx_pool: Array[AudioStreamPlayer] = []
var music_fade_tween: Tween

# 音频资源缓存
var sound_cache: Dictionary = {}
var music_cache: Dictionary = {}

# 音频池配置
const SFX_POOL_SIZE: int = 10
const MAX_CONCURRENT_SFX: int = 5

# 音频设置文件
const SETTINGS_FILE = "user://audio_settings.cfg"

# 音频事件信号
signal music_volume_changed(volume)
signal sfx_volume_changed(volume)
signal master_volume_changed(volume)
signal audio_settings_changed(settings)

func _ready():
    # 初始化音频总线
    _initialize_audio_buses()
    
    # 创建音频池
    _create_audio_pool()
    
    # 加载音频设置
    load_audio_settings()
    
    # 设置音频总线音量
    _apply_audio_settings()
    
    print("音频管理器初始化完成")

func _initialize_audio_buses():
    # 确保音频总线存在
    if not AudioServer.has_bus(BUS_MUSIC):
        AudioServer.add_bus(AudioServer.get_bus_count())
        AudioServer.set_bus_name(AudioServer.get_bus_count() - 1, BUS_MUSIC)
    
    if not AudioServer.has_bus(BUS_SFX):
        AudioServer.add_bus(AudioServer.get_bus_count())
        AudioServer.set_bus_name(AudioServer.get_bus_count() - 1, BUS_SFX)
    
    if not AudioServer.has_bus(BUS_AMBIENT):
        AudioServer.add_bus(AudioServer.get_bus_count())
        AudioServer.set_bus_name(AudioServer.get_bus_count() - 1, BUS_AMBIENT)

func _create_audio_pool():
    # 创建SFX音频池
    for i in range(SFX_POOL_SIZE):
        var sfx_player = AudioStreamPlayer.new()
        sfx_player.bus = BUS_SFX
        add_child(sfx_player)
        sfx_pool.append(sfx_player)

func play_music(music_path: String, fade_in: bool = true, fade_duration: float = 1.0):
    if is_music_muted:
        return
    
    # 停止当前音乐
    stop_music(fade_duration)
    
    # 加载音乐资源
    var music_stream = _load_music(music_path)
    if not music_stream:
        print("无法加载音乐: " + music_path)
        return
    
    # 创建新的音乐播放器
    current_music = AudioStreamPlayer.new()
    current_music.stream = music_stream
    current_music.bus = BUS_MUSIC
    current_music.volume_db = linear_to_db(0.0) if fade_in else linear_to_db(music_volume)
    add_child(current_music)
    
    # 播放音乐
    current_music.play()
    
    # 淡入效果
    if fade_in:
        music_fade_tween = create_tween()
        music_fade_tween.tween_property(current_music, "volume_db", linear_to_db(music_volume), fade_duration)
    
    print("播放音乐: " + music_path)

func stop_music(fade_out: bool = true, fade_duration: float = 1.0):
    if not current_music:
        return
    
    if fade_out and current_music.playing:
        # 淡出效果
        music_fade_tween = create_tween()
        music_fade_tween.tween_property(current_music, "volume_db", linear_to_db(0.0), fade_duration)
        await music_fade_tween.finished
    
    # 停止并移除音乐播放器
    current_music.stop()
    current_music.queue_free()
    current_music = null

func play_sfx(sound_path: String, position: Vector2 = Vector2.ZERO, pitch_variation: float = 0.1):
    if is_sfx_muted:
        return
    
    # 获取可用的SFX播放器
    var sfx_player = _get_available_sfx_player()
    if not sfx_player:
        print("没有可用的SFX播放器")
        return
    
    # 加载音效资源
    var sfx_stream = _load_sound(sound_path)
    if not sfx_stream:
        print("无法加载音效: " + sound_path)
        return
    
    # 设置音效参数
    sfx_player.stream = sfx_stream
    sfx_player.volume_db = linear_to_db(sfx_volume)
    
    # 添加音高变化
    if pitch_variation > 0:
        sfx_player.pitch_scale = randf_range(1.0 - pitch_variation, 1.0 + pitch_variation)
    
    # 播放音效
    sfx_player.play()
    
    print("播放音效: " + sound_path)

func play_ambient(ambient_path: String, loop: bool = true, volume: float = 1.0):
    if is_ambient_muted:
        return
    
    # 加载环境音效
    var ambient_stream = _load_sound(ambient_path)
    if not ambient_stream:
        print("无法加载环境音效: " + ambient_path)
        return
    
    # 创建环境音效播放器
    var ambient_player = AudioStreamPlayer.new()
    ambient_player.stream = ambient_stream
    ambient_player.bus = BUS_AMBIENT
    ambient_player.volume_db = linear_to_db(ambient_volume * volume)
    ambient_player.finished.connect(_on_ambient_finished.bind(ambient_player))
    add_child(ambient_player)
    
    # 添加到环境音效列表
    ambient_sounds.append(ambient_player)
    
    # 播放
    ambient_player.play()
    
    print("播放环境音效: " + ambient_path)

func stop_all_ambient():
    for ambient_player in ambient_sounds:
        if ambient_player and is_instance_valid(ambient_player):
            ambient_player.stop()
            ambient_player.queue_free()
    ambient_sounds.clear()

func stop_ambient_by_path(ambient_path: String):
    for i in range(ambient_sounds.size() - 1, -1, -1):
        var ambient_player = ambient_sounds[i]
        if ambient_player and is_instance_valid(ambient_player):
            if ambient_player.stream and ambient_player.stream.resource_path == ambient_path:
                ambient_player.stop()
                ambient_player.queue_free()
                ambient_sounds.remove_at(i)

func set_master_volume(volume: float):
    master_volume = clampf(volume, 0.0, 1.0)
    AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BUS_MASTER), linear_to_db(master_volume))
    emit_signal("master_volume_changed", master_volume)
    save_audio_settings()

func set_music_volume(volume: float):
    music_volume = clampf(volume, 0.0, 1.0)
    AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BUS_MUSIC), linear_to_db(music_volume))
    emit_signal("music_volume_changed", music_volume)
    save_audio_settings()

func set_sfx_volume(volume: float):
    sfx_volume = clampf(volume, 0.0, 1.0)
    AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BUS_SFX), linear_to_db(sfx_volume))
    emit_signal("sfx_volume_changed", sfx_volume)
    save_audio_settings()

func set_ambient_volume(volume: float):
    ambient_volume = clampf(volume, 0.0, 1.0)
    AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BUS_AMBIENT), linear_to_db(ambient_volume))
    save_audio_settings()

func toggle_music_mute():
    is_music_muted = !is_music_muted
    AudioServer.set_bus_mute(AudioServer.get_bus_index(BUS_MUSIC), is_music_muted)
    save_audio_settings()

func toggle_sfx_mute():
    is_sfx_muted = !is_sfx_muted
    AudioServer.set_bus_mute(AudioServer.get_bus_index(BUS_SFX), is_sfx_muted)
    save_audio_settings()

func toggle_ambient_mute():
    is_ambient_muted = !is_ambient_muted
    AudioServer.set_bus_mute(AudioServer.get_bus_index(BUS_AMBIENT), is_ambient_muted)
    save_audio_settings()

func preload_sound(sound_path: String):
    # 预加载音效到缓存
    if not sound_cache.has(sound_path):
        var sound = load(sound_path)
        if sound:
            sound_cache[sound_path] = sound
            print("预加载音效: " + sound_path)

func preload_music(music_path: String):
    # 预加载音乐到缓存
    if not music_cache.has(music_path):
        var music = load(music_path)
        if music:
            music_cache[music_path] = music
            print("预加载音乐: " + music_path)

func clear_cache():
    # 清除音频缓存
    sound_cache.clear()
    music_cache.clear()
    print("音频缓存已清除")

func save_audio_settings():
    # 保存音频设置到文件
    var settings = {
        "master_volume": master_volume,
        "music_volume": music_volume,
        "sfx_volume": sfx_volume,
        "ambient_volume": ambient_volume,
        "is_music_muted": is_music_muted,
        "is_sfx_muted": is_sfx_muted,
        "is_ambient_muted": is_ambient_muted
    }
    
    var file = FileAccess.open(SETTINGS_FILE, FileAccess.WRITE)
    if file:
        file.store_var(settings)
        file.close()
        emit_signal("audio_settings_changed", settings)
        print("音频设置已保存")

func load_audio_settings():
    # 从文件加载音频设置
    if not FileAccess.file_exists(SETTINGS_FILE):
        return
    
    var file = FileAccess.open(SETTINGS_FILE, FileAccess.READ)
    if file:
        var settings = file.get_var()
        file.close()
        
        if settings is Dictionary:
            master_volume = settings.get("master_volume", 0.8)
            music_volume = settings.get("music_volume", 0.6)
            sfx_volume = settings.get("sfx_volume", 0.8)
            ambient_volume = settings.get("ambient_volume", 0.5)
            is_music_muted = settings.get("is_music_muted", false)
            is_sfx_muted = settings.get("is_sfx_muted", false)
            is_ambient_muted = settings.get("is_ambient_muted", false)
            
            _apply_audio_settings()
            print("音频设置已加载")

func _apply_audio_settings():
    # 应用音频设置
    set_master_volume(master_volume)
    set_music_volume(music_volume)
    set_sfx_volume(sfx_volume)
    set_ambient_volume(ambient_volume)
    
    AudioServer.set_bus_mute(AudioServer.get_bus_index(BUS_MUSIC), is_music_muted)
    AudioServer.set_bus_mute(AudioServer.get_bus_index(BUS_SFX), is_sfx_muted)
    AudioServer.set_bus_mute(AudioServer.get_bus_index(BUS_AMBIENT), is_ambient_muted)

func _load_sound(sound_path: String) -> AudioStream:
    # 从缓存或文件加载音效
    if sound_cache.has(sound_path):
        return sound_cache[sound_path]
    
    var sound = load(sound_path)
    if sound:
        sound_cache[sound_path] = sound
    
    return sound

func _load_music(music_path: String) -> AudioStream:
    # 从缓存或文件加载音乐
    if music_cache.has(music_path):
        return music_cache[music_path]
    
    var music = load(music_path)
    if music:
        music_cache[music_path] = music
    
    return music

func _get_available_sfx_player() -> AudioStreamPlayer:
    # 获取可用的SFX播放器
    for sfx_player in sfx_pool:
        if sfx_player and not sfx_player.playing:
            return sfx_player
    
    return null

func _on_ambient_finished(ambient_player: AudioStreamPlayer):
    # 环境音效播放完成
    if ambient_player and is_instance_valid(ambient_player):
        ambient_sounds.erase(ambient_player)
        ambient_player.queue_free()

func get_audio_statistics():
    # 获取音频统计信息
    var active_sfx = 0
    for sfx_player in sfx_pool:
        if sfx_player and sfx_player.playing:
            active_sfx += 1
    
    return {
        "current_music": current_music.resource_path if current_music else "none",
        "active_sfx_count": active_sfx,
        "ambient_sounds_count": ambient_sounds.size(),
        "sound_cache_size": sound_cache.size(),
        "music_cache_size": music_cache.size(),
        "master_volume": master_volume,
        "music_volume": music_volume,
        "sfx_volume": sfx_volume,
        "ambient_volume": ambient_volume,
        "is_music_muted": is_music_muted,
        "is_sfx_muted": is_sfx_muted,
        "is_ambient_muted": is_ambient_muted
    }