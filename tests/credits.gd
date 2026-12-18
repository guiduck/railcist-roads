extends SceneTree

# Usa os avisos e as licenças do próprio Godot que está exportando o jogo.
func _initialize():
	var out=FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
	if out==null:
		quit(1)
		return
	out.store_line("Godot Engine "+Engine.get_version_info().string+"\n")
	out.store_line(Engine.get_license_text())
	for component in Engine.get_copyright_info():
		out.store_line("\n"+component.name)
		for part in component.parts:
			out.store_line("  "+part.license)
			for credit in part.copyright:
				out.store_line("  "+credit)
	var licenses=Engine.get_license_info()
	for id in licenses:
		out.store_line("\n"+id+"\n"+licenses[id])
	out.close()
	quit()
