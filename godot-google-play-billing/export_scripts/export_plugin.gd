@tool
extends EditorPlugin

# A class member to hold the editor export plugin during its lifecycle.
var export_plugin : BillingPluginExportPlugin

func _enter_tree():
	# Initialization of the plugin goes here.
	export_plugin = BillingPluginExportPlugin.new()
	add_export_plugin(export_plugin)


func _exit_tree():
	# Clean-up of the plugin goes here.
	remove_export_plugin(export_plugin)
	export_plugin = null


class BillingPluginExportPlugin extends EditorExportPlugin:
	const ENABLED_OPTION = "google_play_billing/enabled"

	var _plugin_name = "GodotGooglePlayBilling"

	func _supports_platform(platform):
		if platform is EditorExportPlatformAndroid:
			return true
		return false

	# An Android preset for another store (Amazon Appstore, Galaxy Store, ...) turns this off to leave the plugin out.
	func _get_export_options(platform):
		if not _supports_platform(platform):
			return []
		return [{
			"option": {"name": ENABLED_OPTION, "type": TYPE_BOOL},
			"default_value": true,
		}]

	func _is_enabled():
		return get_option(ENABLED_OPTION) != false

	func _get_android_libraries(platform, debug):
		if not _is_enabled():
			return PackedStringArray()
		if debug:
			return PackedStringArray([_plugin_name + "/bin/debug/" + _plugin_name + "-debug.aar"])
		else:
			return PackedStringArray([_plugin_name + "/bin/release/" + _plugin_name + "-release.aar"])

	func _get_android_dependencies(platform, debug):
		if not _is_enabled():
			return PackedStringArray()
		if debug:
			return PackedStringArray(["com.android.billingclient:billing-ktx:9.1.0"])
		else:
			return PackedStringArray(["com.android.billingclient:billing-ktx:9.1.0"])

	func _get_name():
		return _plugin_name
