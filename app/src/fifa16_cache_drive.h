// Fifa 16 nx v0.1: the cache: drive (adapted from brazuca-nx wc14_cache_drive.h).
#pragma once

namespace rex {
class Runtime;
}

namespace fifa16 {

// Mounts cache: on a writable folder when fifa16_cache_drive is on (the default). Before the game starts.
void MountCacheDrive(rex::Runtime* runtime);

}  // namespace fifa16
