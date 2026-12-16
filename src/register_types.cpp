#include <gdextension_interface.h>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/core/defs.hpp>
#include <godot_cpp/godot.hpp>

#include "doom_app.hpp"
#include "ui_widgets.hpp"

using namespace godot;

static void initialize(ModuleInitializationLevel level) {
    if (level != MODULE_INITIALIZATION_LEVEL_SCENE) return;
    GDREGISTER_CLASS(DoomApp);
    GDREGISTER_CLASS(DoomButton);
    GDREGISTER_CLASS(DoomIcon);
    GDREGISTER_CLASS(DoomAtmosphere);
    GDREGISTER_CLASS(DoomRarityFx);
    GDREGISTER_CLASS(DoomFx);
    GDREGISTER_CLASS(DoomRoute);
}

static void terminate(ModuleInitializationLevel level) {
    if (level != MODULE_INITIALIZATION_LEVEL_SCENE) return;
}

extern "C" {
GDExtensionBool GDE_EXPORT deck_of_doom_init(GDExtensionInterfaceGetProcAddress get_proc_address, GDExtensionClassLibraryPtr library, GDExtensionInitialization *initialization) {
    godot::GDExtensionBinding::InitObject init(get_proc_address, library, initialization);
    init.register_initializer(initialize);
    init.register_terminator(terminate);
    init.set_minimum_library_initialization_level(MODULE_INITIALIZATION_LEVEL_SCENE);
    return init.init();
}
}
