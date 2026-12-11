//+------------------------------------------------------------------+
//|  CheckWeeklyLossLimit.mqh                                        |
//|  Atomic Function - Pilar 6: Weekly Ratchet (Loss Limit Detector) |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __CHECK_WEEKLY_LOSS_LIMIT_MQH__
#define __CHECK_WEEKLY_LOSS_LIMIT_MQH__

//+------------------------------------------------------------------+
//| Deteksi apakah kerugian mingguan mencapai batas maksimal         |
//|                                                                  |
//| Pure arithmetic - identical untuk MQL4 & MQL5.                   |
//+------------------------------------------------------------------+
bool CheckWeeklyLossLimit(const double equitySenin,
                          const double equitySekarang,
                          const double maxRugiPct)
{
   if(equitySenin <= 0.0) return(false);
   if(maxRugiPct <= 0.0)  return(false);

   const double weeklyPct = ((equitySekarang - equitySenin) / equitySenin) * 100.0;

   if(weeklyPct <= -maxRugiPct) return(true);

   return(false);
}

#endif // __CHECK_WEEKLY_LOSS_LIMIT_MQH__
