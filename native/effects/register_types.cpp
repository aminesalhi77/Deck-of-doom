#include "godot_fx_motion.hpp"
#include "godot_impact_effect.hpp"
#include "godot_light_rig.hpp"
#include "godot_offer_rng.hpp"
#include "godot_portal_effect.hpp"
#include <gdextension_interface.h>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/godot.hpp>

using namespace godot;
static void initialize_effects(ModuleInitializationLevel level) {
    if (level == MODULE_INITIALIZATION_LEVEL_SCENE) {
        GDREGISTER_CLASS(DeckImpactEffect);
        GDREGISTER_CLASS(DeckAtmosphereEffect);
        GDREGISTER_CLASS(DeckLightRig);
        GDREGISTER_CLASS(DeckArcMotion);
        GDREGISTER_CLASS(DeckShakeField);
        GDREGISTER_CLASS(DeckSpringMotion);
        GDREGISTER_CLASS(DeckFrameBeam);
        GDREGISTER_CLASS(DeckOfferRng);
        GDREGISTER_CLASS(DeckSummonPortalEffect);
    }
}
static void uninitialize_effects(ModuleInitializationLevel) {}
extern "C" GDExtensionBool GDE_EXPORT deck_effects_library_init(
    GDExtensionInterfaceGetProcAddress get_proc_address,
    GDExtensionClassLibraryPtr library, GDExtensionInitialization *initialization) {
    GDExtensionBinding::InitObject init(get_proc_address, library, initialization);
    init.register_initializer(initialize_effects);
    init.register_terminator(uninitialize_effects);
    init.set_minimum_library_initialization_level(MODULE_INITIALIZATION_LEVEL_SCENE);
    return init.init();
}
