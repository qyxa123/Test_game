extends Node2D

@export var gravity = 980
@export var jump_force = -400
@export var move_speed = 200

var player: CharacterBody2D

func _ready():
    create_background()
    create_ground()
    create_player()
    create_camera()
    create_echo_particles()
    create_welcome_label()

func create_background():
    var bg = ColorRect.new()
    bg.anchor_right = 1.0
    bg.anchor_bottom = 1.0
    bg.color = Color(0.15, 0.05, 0.3)  # 深紫虚空
    add_child(bg)
    
    # 星空噪点（用 Shader 模拟）
    var noise = ShaderMaterial.new()
    noise.shader = Shader.new()
    noise.shader.code = """
    shader_type canvas_item;
    uniform float time;
    void fragment() {
        COLOR = vec4(0.1, 0.0, 0.3, 1.0) + 
                0.05 * sin(TIME * 10.0 + UV.x * 20.0) * 
                sin(TIME * 12.0 + UV.y * 20.0);
    }
    """
    bg.material = noise
    # 简化实现，移除动态更新以避免错误

func create_ground():
    var ground = StaticBody2D.new()
    ground.position = Vector2(512, 550)
    add_child(ground)
    
    var shape = RectangleShape2D.new()
    shape.size = Vector2(2000, 100)
    var collider = CollisionShape2D.new()
    collider.shape = shape
    ground.add_child(collider)
    
    # 发光地面
    var sprite = Sprite2D.new()
    sprite.texture = GradientTexture2D.new()
    sprite.texture.gradient = Gradient.new()
    sprite.texture.gradient.colors = [Color(0.6, 0.3, 1), Color(0.2, 0.0, 0.4)]
    sprite.scale = Vector2(20, 1)
    ground.add_child(sprite)

func create_player():
    player = CharacterBody2D.new()
    player.position = Vector2(512, 400)
    add_child(player)
    
    # 碰撞体
    var shape = CapsuleShape2D.new()
    shape.radius = 20
    shape.height = 50
    var collider = CollisionShape2D.new()
    collider.shape = shape
    player.add_child(collider)
    
    # 紫蓝主角（用 Polygon2D 画）
    var poly = Polygon2D.new()
    poly.polygon = PackedVector2Array([
        Vector2(0, -30), Vector2(20, -10), Vector2(15, 30),
        Vector2(0, 40), Vector2(-15, 30), Vector2(-20, -10)
    ])
    poly.color = Color(0.7, 0.4, 1)
    player.add_child(poly)
    
    # 发光外边框
    var light = PointLight2D.new()
    # 移除不存在的资源引用
    light.energy = 1.5
    light.color = Color(0.8, 0.5, 1)
    player.add_child(light)

func create_camera():
    var cam = Camera2D.new()
    cam.zoom = Vector2(1.2, 1.2)
    player.add_child(cam)
    cam.make_current()  # Godot 4 正确激活方式：先添加到场景树，再激活

func create_echo_particles():
    var gp = GPUParticles2D.new()
    gp.emitting = true
    gp.amount = 30
    gp.lifetime = 1.5
    gp.process_material = ParticleProcessMaterial.new()
    gp.process_material.emission_shape = 1  # 圆形
    gp.process_material.emission_sphere_radius = 30
    # 移除不支持的重力属性设置
    gp.process_material.initial_velocity_min = 20
    gp.process_material.initial_velocity_max = 60
    gp.process_material.color = Color(0.6, 0.3, 1, 0.8)
    player.add_child(gp)

func create_welcome_label():
    var label = Label.new()
    label.position = Vector2(512, 200)
    label.text = "欢迎来到虚空回响！"
    label.horizontal_alignment = 1  # CENTER
    label.vertical_alignment = 1  # CENTER
    label.custom_minimum_size = Vector2(600, 60)
    label.add_theme_color_override("font_color", Color(1, 1, 1, 1))
    label.add_theme_font_size_override("font_size", 36)
    
    # 添加发光效果
    var glow_material = ShaderMaterial.new()
    glow_material.shader = Shader.new()
    glow_material.shader.code = """
    shader_type canvas_item;
    
    void fragment() {
        COLOR = texture(TEXTURE, UV);
        COLOR += vec4(0.3, 0.1, 0.5, 0.0); // 添加紫色辉光
    }
    """
    label.material = glow_material
    
    add_child(label)

func _physics_process(delta):
    # 玩家移动逻辑
    if player:
        var direction = Input.get_axis("ui_left", "ui_right")
        player.velocity.x = direction * move_speed
        
        # 跳跃
        if Input.is_action_just_pressed("ui_up") and player.is_on_floor():
            player.velocity.y = jump_force
        
        # 应用重力
        player.velocity.y += gravity * delta
        
        # 移动玩家
        player.move_and_slide()
    
    print("场景元素已动态创建完成！")