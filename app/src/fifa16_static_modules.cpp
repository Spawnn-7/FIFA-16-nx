// fifa16-nx (adapted from brazuca-nx wc14_static_modules.cpp): registers FIFA 16's three statically linked
// DLL modules inside the Switch NRO under the library names generated/module_registry.cpp expects.
#include <rex/platform.h>

#if REX_PLATFORM_SWITCH && FIFA16_STATIC_MODULES
#include <rex/platform/dynlib.h>

namespace rex {
struct PPCImageInfo;
namespace runtime {
class IModuleRegistrar;
}
}  // namespace rex

extern "C" {
void fifa16_module_CardsDLLzf_Register(rex::runtime::IModuleRegistrar* registrar);
const rex::PPCImageInfo* fifa16_module_CardsDLLzf_GetImageInfo();
void fifa16_module_powdllzf_Register(rex::runtime::IModuleRegistrar* registrar);
const rex::PPCImageInfo* fifa16_module_powdllzf_GetImageInfo();
void fifa16_module_FootballCompEngzf_Register(rex::runtime::IModuleRegistrar* registrar);
const rex::PPCImageInfo* fifa16_module_FootballCompEngzf_GetImageInfo();
}

void Fifa16RegisterStaticModules() {
  RexSwitchRegisterStaticModule("renut_CardsDLLzf_xex",
                                reinterpret_cast<void*>(&fifa16_module_CardsDLLzf_Register),
                                reinterpret_cast<void*>(&fifa16_module_CardsDLLzf_GetImageInfo));
  RexSwitchRegisterStaticModule("renut_powdllzf_xex",
                                reinterpret_cast<void*>(&fifa16_module_powdllzf_Register),
                                reinterpret_cast<void*>(&fifa16_module_powdllzf_GetImageInfo));
  RexSwitchRegisterStaticModule("renut_FootballCompEngzf_xex",
                                reinterpret_cast<void*>(&fifa16_module_FootballCompEngzf_Register),
                                reinterpret_cast<void*>(&fifa16_module_FootballCompEngzf_GetImageInfo));
}
#else
void Fifa16RegisterStaticModules() {}
#endif
