#property copyright "Hamza Nadeem"
#property version   "2.00"
#property description "QA build: production EA with periodic chart screenshots."

#define RMG_UI_SHOT
#define RMG_FORCE_FULL
#include "..\src\RiskManagedGridEA.mq5"

void OnTimer()
  {
   SaveUiShot();
  }
