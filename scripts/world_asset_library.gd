extends RefCounted
## Imported CC0 world models and runtime-decoded 2K PBR textures.
static var _texture_cache: Dictionary = {}
const BUILDING_NAMES: Array[String] = [
 "a",
 "b",
 "c",
 "d",
 "e",
 "f",
 "g",
 "h",
 "i",
 "j",
 "k",
 "l",
 "m",
 "n",
 "o",
 "p",
 "q",
 "r",
 "s",
 "t",
 "u",
]
const VEGETATION_NAMES: Array[String] = [
 "Bush with Flowers",
 "Bush",
 "Clover",
 "Dead Tree",
 "Fern",
 "Flower Group",
 "Flower Petal",
 "Flower Single",
 "Grass Wispy",
 "Grass",
 "Mushroom",
 "Pebble Round",
 "Pebble Square",
 "Pine",
 "Plant Big",
 "Plant",
 "Rock Medium",
 "Rock Path Round Small",
 "Rock Path Round Thin",
 "Rock Path Round Wide",
 "Rock Path Square Smal",
 "Rock Path Square Thin",
 "Rock Path Square Wide",
 "Tall Grass",
 "Tree",
 "Twisted Tree",
]
const ROAD_PROP_NAMES: Array[String] = [
 "bridge-pillar-wide",
 "bridge-pillar",
 "construction-barrier",
 "construction-cone",
 "construction-light",
 "light-curved-cross",
 "light-curved-double",
 "light-curved",
 "light-square-cross",
 "light-square-double",
 "light-square",
 "road-bend-barrier",
 "road-bend-sidewalk",
 "road-bend-square-barrier",
 "road-bend-square",
 "road-bend",
 "road-bridge",
 "road-crossing",
 "road-crossroad-barrier",
 "road-crossroad-line",
 "road-crossroad-path",
 "road-crossroad",
 "road-curve-barrier",
 "road-curve-intersection-barrier",
 "road-curve-intersection",
 "road-curve-pavement",
 "road-curve",
 "road-driveway-double-barrier",
 "road-driveway-double",
 "road-driveway-single-barrier",
 "road-driveway-single",
 "road-end-barrier",
 "road-end-round-barrier",
 "road-end-round",
 "road-end",
 "road-intersection-barrier",
 "road-intersection-line",
 "road-intersection-path",
 "road-intersection",
 "road-roundabout-barrier",
 "road-roundabout",
 "road-side-barrier",
 "road-side-entry-barrier",
 "road-side-entry",
 "road-side-exit-barrier",
 "road-side-exit",
 "road-side",
 "road-slant-barrier",
 "road-slant-curve-barrier",
 "road-slant-curve",
 "road-slant-flat-curve",
 "road-slant-flat-high",
 "road-slant-flat",
 "road-slant-high-barrier",
 "road-slant-high",
 "road-slant",
 "road-split-barrier",
 "road-split",
 "road-square-barrier",
 "road-square",
 "road-straight-barrier-end",
 "road-straight-barrier-half",
 "road-straight-barrier",
 "road-straight-half",
 "road-straight",
 "sign-highway-detailed",
 "sign-highway-wide",
 "sign-highway",
 "tile-high",
 "tile-low",
 "tile-slant",
 "tile-slantHigh",
]
static func building_path(index: int) -> String:
 return "res://assets/world/buildings/building-type-%s.glb" % BUILDING_NAMES[posmod(index, BUILDING_NAMES.size())]
static func vegetation_path(name: String) -> String:
 return "res://assets/world/vegetation/%s.glb" % name
static func road_path(name: String) -> String:
 return "res://assets/world/roads/%s.glb" % name
static func spawn_model(parent: Node3D, path: String, at: Vector3, scale_value: float = 1.0, yaw: float = 0.0) -> Node3D:
 if not ResourceLoader.exists(path): return null
 var packed := load(path) as PackedScene
 if packed == null: return null
 var instance := packed.instantiate() as Node3D
 if instance == null: return null
 parent.add_child(instance)
 instance.position = at
 instance.scale = Vector3.ONE * scale_value
 instance.rotation.y = yaw
 return instance
static func load_pbr_texture(path: String) -> Texture2D:
 if _texture_cache.has(path):
  return _texture_cache[path] as Texture2D
 var file := FileAccess.open(path, FileAccess.READ)
 if file == null: return null
 var image := Image.new()
 var error := image.load_jpg_from_buffer(file.get_buffer(file.get_length()))
 file.close()
 if error != OK: return null
 var target_size := 512 if OS.has_feature("mobile") else 1024
 if image.get_width() > target_size or image.get_height() > target_size:
  image.resize(target_size, target_size, Image.INTERPOLATE_LANCZOS)
 var texture := ImageTexture.create_from_image(image)
 _texture_cache[path] = texture
 return texture
static func make_pbr_material(kind: String, tiling: float = 1.0) -> StandardMaterial3D:
 var folders := {"grass":"Grass004","ground":"Ground037","asphalt":"Asphalt021","road":"Road001","bricks":"Bricks066","concrete":"Concrete012","metal":"Metal063"}
 if not folders.has(kind): return null
 var folder: String = folders[kind]
 var root := "res://assets/world/materials/%s/" % folder
 var prefix := "%s_2K-JPG_" % folder
 var albedo := load_pbr_texture(root + prefix + "Color.pbrdata")
 var normal := load_pbr_texture(root + prefix + "NormalGL.pbrdata")
 var roughness := load_pbr_texture(root + prefix + "Roughness.pbrdata")
 if albedo == null or normal == null or roughness == null: return null
 var material := StandardMaterial3D.new()
 material.albedo_texture = albedo
 material.normal_enabled = true
 material.normal_texture = normal
 material.roughness_texture = roughness
 material.roughness = 0.88
 var ao := load_pbr_texture(root + prefix + "AmbientOcclusion.pbrdata")
 if ao != null:
  material.ao_enabled = true
  material.ao_texture = ao
 var height := load_pbr_texture(root + prefix + "Displacement.pbrdata")
 if height != null:
  material.heightmap_enabled = true
  material.heightmap_texture = height
  material.heightmap_scale = 0.018
 var metal := load_pbr_texture(root + prefix + "Metalness.pbrdata")
 if metal != null:
  material.metallic = 0.72
  material.metallic_texture = metal
 material.uv1_scale = Vector3(tiling, tiling, 1.0)
 material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
 return material
static func catalog_is_complete() -> bool:
 for name in BUILDING_NAMES:
  var path := "res://assets/world/buildings/building-type-%s.glb" % name
  if not ResourceLoader.exists(path) or load(path) == null: return false
 for name in VEGETATION_NAMES:
  if not ResourceLoader.exists(vegetation_path(name)) or load(vegetation_path(name)) == null: return false
 for name in ROAD_PROP_NAMES:
  if not ResourceLoader.exists(road_path(name)) or load(road_path(name)) == null: return false
 for folder in ["Grass004","Ground037","Asphalt021","Road001","Bricks066","Concrete012","Metal063"]:
  var root := "res://assets/world/materials/%s/" % folder
  for suffix in ["Color","NormalGL","Roughness"]:
   if not FileAccess.file_exists(root + folder + "_2K-JPG_" + suffix + ".pbrdata"): return false
 return ResourceLoader.exists("res://assets/world/sky/kloppenheim_02_puresky_2k.hdr")
