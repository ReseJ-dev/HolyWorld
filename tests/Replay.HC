#include "T:/Civ/src/World.HC"
HwWorld dry,storm;
HwInit(&dry); HwInit(&storm);
HwQueue(&storm,54,HW_RAIN);
HwUntil(&dry,156); HwUntil(&storm,156);
"Dry arrival %d, rain arrival %d, delay %d, wood returned %d\n",dry.arrived,storm.arrived,storm.delay,storm.returned;
if (dry.arrived && storm.arrived>dry.arrived && storm.returned)
  "HOLYWORLD_TESTS_PASS\n";
ExitAiwnios;
