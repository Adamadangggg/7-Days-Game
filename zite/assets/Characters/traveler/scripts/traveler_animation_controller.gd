class_name TravelerAnimationController
extends Node
## Drives the traveler [SpriteFrames] from a [CharacterBody2D].
##
## Attach this node as a child of the character body, assign [member sprite] and
## [member body] (or leave them empty and let the node find its siblings), and it
## will select idle / walk / run / jump / fall based on the body's motion.
## One-shot states (land, hurt, death) are driven through the public methods or
## the finished-animation signal, and are never restarted while still playing.
##
## The controller only changes animations; it does not move the body. Disable
## [member auto_process] to drive every state manually from your own state machine.

signal animation_finished(animation: StringName)
signal state_changed(state: StringName)

@export var sprite: AnimatedSprite2D
@export var body: CharacterBody2D

## When true the controller reads the body's velocity / floor state every
## physics frame and picks the locomotion animation automatically.
@export var auto_process: bool = true

## Horizontal speed above which the walk cycle is used.
@export var walk_threshold: float = 10.0
## Horizontal speed above which the run cycle is used.
@export var run_threshold: float = 140.0

## Current animation name.
var state: StringName = &"idle"
## 1 = facing right, -1 = facing left.
var facing: int = 1
## True after [method play_death] until [method reset] is called.
var is_dead: bool = false
## True while a one-shot state (land / hurt) owns the sprite.
var is_locked: bool = false

var _was_on_floor: bool = true

const _LOCOMOTION := [&"idle", &"walk", &"run"]


func _ready() -> void:
    if sprite == null:
        sprite = _find_sprite()
    if body == null:
        body = get_parent() as CharacterBody2D
    if sprite == null:
        push_warning("TravelerAnimationController: no AnimatedSprite2D assigned.")
        return
    if not sprite.animation_finished.is_connected(_on_animation_finished):
        sprite.animation_finished.connect(_on_animation_finished)
    if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(&"idle"):
        play_idle(true)


func _physics_process(_delta: float) -> void:
    if not auto_process or body == null or sprite == null or is_dead:
        return

    var on_floor: bool = body.is_on_floor()
    var vx: float = body.velocity.x
    if absf(vx) > 1.0:
        set_facing(1 if vx > 0.0 else -1)

    if is_locked:
        if state == &"land" and not on_floor:
            is_locked = false  # jumping out of a landing must not feel stuck
        else:
            _was_on_floor = on_floor
            return

    if on_floor:
        if not _was_on_floor:
            play_land()
        elif absf(vx) >= run_threshold:
            play_run()
        elif absf(vx) > walk_threshold:
            play_walk()
        else:
            play_idle()
    else:
        if body.velocity.y < -5.0:
            play_jump()
        else:
            play_fall()

    _was_on_floor = on_floor


# ------------------------------------------------------------------ locomotion

func play_idle(force: bool = false) -> void:
    _play(&"idle", force)


func play_walk(force: bool = false) -> void:
    _play(&"walk", force)


func play_run(force: bool = false) -> void:
    _play(&"run", force)


func play_jump(force: bool = false) -> void:
    _play(&"jump", force)


func play_fall(force: bool = false) -> void:
    _play(&"fall", force)


# ------------------------------------------------------------------ one-shots

## Plays the landing squash once, then returns to locomotion.
func play_land() -> void:
    if is_dead:
        return
    is_locked = true
    _play(&"land")


## Plays the hurt reaction once. Ignored while dead.
func play_hurt(force: bool = true) -> void:
    if is_dead:
        return
    is_locked = true
    _play(&"hurt", force)


## Plays the death animation once and holds its last frame. No further state
## changes happen until [method reset] is called.
func play_death() -> void:
    is_dead = true
    is_locked = true
    _play(&"death", true)


## Clears death / one-shot locks and returns to idle.
func reset(force: bool = true) -> void:
    is_dead = false
    is_locked = false
    _was_on_floor = true
    _play(&"idle", force)


# ------------------------------------------------------------------ helpers

func set_facing(direction: int) -> void:
    if direction == 0:
        return
    facing = 1 if direction > 0 else -1
    if sprite != null:
        sprite.flip_h = facing < 0


func is_playing_locomotion() -> bool:
    return state in _LOCOMOTION


func _play(animation: StringName, force: bool = false) -> void:
    if sprite == null:
        return
    if not force and sprite.animation == animation:
        return
    if sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(animation):
        push_warning("TravelerAnimationController: missing animation '%s'." % animation)
        return
    sprite.play(animation)
    state = animation
    state_changed.emit(animation)


func _on_animation_finished() -> void:
    if sprite == null:
        return
    var finished: StringName = sprite.animation
    animation_finished.emit(finished)

    if finished == &"death":
        sprite.pause()  # hold the final pose
        return

    if finished == &"hurt" or finished == &"land":
        is_locked = false
        if auto_process and body != null and not is_dead:
            _resume_locomotion()


func _resume_locomotion() -> void:
    if not body.is_on_floor():
        if body.velocity.y < -5.0:
            play_jump()
        else:
            play_fall()
        return
    var vx: float = body.velocity.x
    if absf(vx) >= run_threshold:
        play_run()
    elif absf(vx) > walk_threshold:
        play_walk()
    else:
        play_idle()


func _find_sprite() -> AnimatedSprite2D:
    var parent := get_parent()
    if parent != null:
        for child in parent.get_children():
            if child is AnimatedSprite2D:
                return child
    return get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
