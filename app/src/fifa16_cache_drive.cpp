// Fifa 16 nx v0.1: the cache: drive (adapted from brazuca-nx wc14_cache_drive.cpp).
// EA FIFA games open cache:\replay0.bin (read/write, overwrite-if) and fault soon after if cache: is missing.
#include "fifa16_cache_drive.h"

#include <filesystem>
#include <memory>
#include <system_error>

#include <rex/cvar.h>
#include <rex/filesystem/devices/host_path_device.h>
#include <rex/filesystem/vfs.h>
#include <rex/logging.h>
#include <rex/runtime.h>

REXCVAR_DEFINE_BOOL(fifa16_cache_drive, true, "FIFA16",
                    "cache: as a writable folder (<user_data_root>/cache_drive), as the console's utility drive. "
                    "Off: cache: does not resolve (the SDK's default)")
    .lifecycle(rex::cvar::Lifecycle::kInitOnly);

namespace fifa16 {

void MountCacheDrive(rex::Runtime* runtime) {
  if (!REXCVAR_GET(fifa16_cache_drive) || !runtime || !runtime->file_system()) return;
  const auto host = std::filesystem::absolute(runtime->user_data_root()) / "cache_drive";
  std::error_code ec;
  std::filesystem::create_directories(host, ec);
  if (ec) {
    REXLOG_WARN("fifa16_cache_drive: cannot create {} ({}); cache: stays without a device", host.string(),
                ec.message());
    return;
  }
  constexpr const char* kMount = "\\Device\\Fifa16CacheDrive";
  auto device = std::make_unique<rex::filesystem::HostPathDevice>(kMount, host, /*read_only=*/false);
  if (!device->Initialize() || !runtime->file_system()->RegisterDevice(std::move(device))) {
    REXLOG_WARN("fifa16_cache_drive: cannot mount {}; cache: stays without a device", host.string());
    return;
  }
  runtime->file_system()->RegisterSymbolicLink("cache:", kMount);
  REXLOG_INFO("fifa16_cache_drive: cache: is {}", host.string());
}

}  // namespace fifa16
