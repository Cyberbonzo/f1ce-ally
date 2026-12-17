#pragma once
#include <algorithm>
#include <cstdlib>

// Zero selects the original unprimed start and 30 ms feedback target.
inline int configured_audio_target_ms() {
    const char* value = std::getenv("F1CE_AUDIO_TARGET_MS");
    if (!value || !*value) return 0;
    char* end;
    const long ms = std::strtol(value, &end, 10);
    return end == value || *end ? 0 : static_cast<int>(std::clamp(ms, 20L, 65L));
}
