extends Resource
class_name UpgradeData

@export_group("Identity")
@export var id: DataManager.Upgrade
@export var display_name: String
@export var capabilities: Array[DataManager.UpgradeType] = [DataManager.UpgradeType.CLICK]
@export_multiline var description: String = ""

@export_group("Visuals")
@export var sprite: Texture2D
@export var idle_anim: DataManager.IdleAnimation = DataManager.IdleAnimation.JITTER
@export var anim_speed: float = 1.0

@export_group("Economy")
@export var base_price: int = DataManager.BASE_UPGRADE_PRICE
@export var price_multiplier: float = DataManager.UPGRADE_PRICE_MULTIPLIER
@export var max_tiers: int = DataManager.DEFAULT_MAX_TIERS

@export_group("Stats (Tier 1)")
@export var base_add_corr: int = 0
@export var base_add_ins: float = 0.0
@export var mult_corr: float = 1.0
@export var mult_ins: float = 1.0
@export var add_cap: int = 0
@export var time_reduction: float = 0.0

@export_group("Progression Steps")
# Если оставить 0, логика в GameState будет использовать базовое значение
@export var step_add_corr: int = 0 
@export var step_add_ins: float = 0.0
