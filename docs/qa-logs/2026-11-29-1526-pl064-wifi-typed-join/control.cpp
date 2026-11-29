// #1526 PL-064 control: the round's helper pair on a typed SSID saved under another profile name.
#include "WifiText.h"
#include <cstdio>
int main() {
  using namespace WifiText;
  const std::vector<SavedNetwork> renamed = { { "Home 1", false, "Home" }, { "Office", true, "Office" } };
  const bool join = manualAction("Home", "Office", renamed, true) == PressAction::Join;
  const std::string name = manualJoinName("Home", "Office", "Office");
  std::printf("manualAction Join: %s; manualJoinName: \"%s\"; preferredProfile: \"%s\"\n", join ? "yes" : "no", name.c_str(), preferredProfile("Home", renamed).c_str());
  return name == "Home 1" ? 0 : 1;
}
