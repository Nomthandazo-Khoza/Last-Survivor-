class_name StreetConstants
extends Object

const CITY_KIT_DIR := "res://assets/city_kit/"
const BUILDING_ROW_X := 34.0
const LEFT_BUILDING_ROW_X := -BUILDING_ROW_X
const RIGHT_BUILDING_ROW_X := BUILDING_ROW_X

const STREET_LENGTH := 920.0
const GROUND_WIDTH := 44.0
const GROUND_THICKNESS := 0.5
const GROUND_Y := -0.25
const ROAD_STRIP_WIDTH := 12.0
const ROAD_BARRIER_X := ROAD_STRIP_WIDTH * 0.5 + 0.45
const PAVEMENT_X := 9.0
const PLAYER_START_Z := -25.0
const PLAYER_SPAWN_Y := 0.5
const AIRPORT_DISTANCE_M := 400.0
const AIRPORT_Z := PLAYER_START_Z + AIRPORT_DISTANCE_M
const AIRPORT_GATE_Z := AIRPORT_Z - 9.0
const AIRPORT_RUNWAY_START_Z := AIRPORT_Z - 6.0
const AIRPORT_RUNWAY_END_Z := AIRPORT_Z + 3.0
const AIRPORT_TERMINAL_Z := AIRPORT_Z - 3.0
const AIRPORT_PLANE_Z := AIRPORT_Z + 0.5
const T_INTERSECTION_Z := 30.0
const AIRPORT_APPROACH_START_Z := 30.0
const AIRPORT_APPROACH_END_Z := AIRPORT_RUNWAY_END_Z
const GRASS_STRIP_WIDTH := 8.5
const BOSS_SPAWN_Z := AIRPORT_GATE_Z - 3.0
const LEVEL_END_NEAR_Z := -42.0
const LEVEL_END_FAR_Z := AIRPORT_Z + 58.0
const LOOT_BUILDING_X := -12.0
const LOOT_BUILDING_Z := -14.0
const BUILDING_Z_POSITIONS: Array[float] = [
	-28.0, -14.0, 0.0, 14.0, 18.0, 28.0,
	42.0, 56.0, 70.0, 84.0, 98.0, 112.0, 126.0, 140.0, 154.0,
	168.0, 182.0, 196.0, 210.0, 224.0, 238.0, 252.0, 266.0, 280.0,
	294.0, 308.0, 322.0,
]
const WORLD_COLLISION_LAYER := 1
const PLAYER_COLLISION_LAYER := 2
const ZOMBIE_COLLISION_LAYER := 4

const BUILDING_WIDTH_MIN := 10.0
const BUILDING_HEIGHT_MIN := 10.0
const BUILDING_DEPTH_MIN := 10.0

const KIT_DECAL_BROKEN_LINE := CITY_KIT_DIR + "Decal_BrokenLine_Straight.gltf"
const KIT_DECAL_ARROW_STRAIGHT := CITY_KIT_DIR + "Decal_ArrowStraight.gltf"
const KIT_SIDEWALK_3M := CITY_KIT_DIR + "Sidewalk_Straight_3m.gltf"
const KIT_PROP_BOLLARD := CITY_KIT_DIR + "Prop_Bollard.gltf"
const KIT_PROP_MANHOLE := CITY_KIT_DIR + "Prop_ManholeCover.gltf"
const KIT_T_INTERSECTION := CITY_KIT_DIR + "Street_TIntersection.gltf"
const KIT_ENTRANCE_2X2 := CITY_KIT_DIR + "Entrance_Concrete_2x2.gltf"
const KIT_STREET_ASPHALT_9X9 := CITY_KIT_DIR + "Street_Asphalt_9x9.gltf"
const KIT_METAL_WALL := CITY_KIT_DIR + "Metal_FirstFloor_Wall.gltf"
const KIT_BUILDING_LARGE := CITY_KIT_DIR + "Building_Large_2.gltf"

const BUILDING_KIT_PATHS: Array[String] = [
	CITY_KIT_DIR + "Building_Large_2.gltf",
	CITY_KIT_DIR + "Building_Medium_2_001.gltf",
	CITY_KIT_DIR + "Building_Small_1.gltf",
]
