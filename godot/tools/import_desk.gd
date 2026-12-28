@tool
extends EditorScenePostImport

# Filter the printed forms at a grazing angle. Embedded uncompressed glTF
# images arrive without mipmaps. Build the chain once, at import time.
func _post_import(scene: Node) -> Object:
	var filtered := {}
	for part in scene.find_children("*", "MeshInstance3D", true, false):
		for index in part.mesh.get_surface_count():
			var material := part.mesh.surface_get_material(index) as StandardMaterial3D
			if not material or not material.albedo_texture:
				continue
			material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			for slot in [BaseMaterial3D.TEXTURE_ALBEDO, BaseMaterial3D.TEXTURE_NORMAL,
					BaseMaterial3D.TEXTURE_METALLIC, BaseMaterial3D.TEXTURE_ROUGHNESS]:
				var texture := material.get_texture(slot)
				if not texture:
					continue
				if not filtered.has(texture):
					var image := texture.get_image()
					if image.has_mipmaps():
						continue
					image.generate_mipmaps(slot == BaseMaterial3D.TEXTURE_NORMAL)
					filtered[texture] = ImageTexture.create_from_image(image)
				material.set_texture(slot, filtered[texture])
	return scene
