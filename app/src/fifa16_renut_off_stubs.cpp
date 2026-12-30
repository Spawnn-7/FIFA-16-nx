// Stubs for banjo::renut_gpu and banjo::display_sync symbols when BANJO_RENUT_RENDERER=OFF.
#include <cstdint>

namespace banjo::renut_gpu {
uint64_t g_ab_draws = 0;
bool SmaaPerMode() { return false; }
bool MsaaPerMode() { return false; }
void StatsGameFrame() {}
void StatsGpuFrame(double) {}
void StatsRenderThreadFrame(double) {}
}  // namespace banjo::renut_gpu

namespace banjo::display_sync {
bool TakeHold() { return false; }
void Start() {}
void WaitForFrameStart() {}
uint64_t NextRelease(uint64_t, uint64_t, uint64_t, bool* out_late) {
  if (out_late) *out_late = false;
  return 0;
}
void NoteRelease(uint64_t, bool) {}
bool QueueDrainOn() { return false; }
bool FramePacingOn() { return false; }
}  // namespace banjo::display_sync
