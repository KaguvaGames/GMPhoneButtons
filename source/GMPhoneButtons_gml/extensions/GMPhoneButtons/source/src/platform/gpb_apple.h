// The buttons of headphones and keyboards on Apple's systems (gpb_apple_media.mm)
#pragma once
#include "../core/gpb_core.h"
namespace gpb {
Result apple_media_start();
void apple_media_stop();
bool apple_media_ready();
void apple_media_info(const std::string& title, const std::string& artist);
void apple_media_pause(bool away); // iOS: the app is in the background
} // namespace gpb
