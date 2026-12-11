//+------------------------------------------------------------------+
//|  CheckWeeklyFloorHit.mqh                                         |
//|  Atomic Function - Pilar 6: Weekly Ratchet (Floor Hit Detector)  |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __CHECK_WEEKLY_FLOOR_HIT_MQH__
#define __CHECK_WEEKLY_FLOOR_HIT_MQH__

//+------------------------------------------------------------------+
//| Deteksi apakah profit mingguan menyentuh lantai 75% dari puncak  |
//|                                                                  |
//| Pure arithmetic - identical untuk MQL4 & MQL5.                   |
//+------------------------------------------------------------------+
bool CheckWeeklyFloorHit(const double equitySenin,
                         const double equitySekarang,
                         const double peakEquity,
                         const double targetPct)
{
   if(equitySenin <= 0.0) return(false);

   const double weeklyPct = ((equitySekarang - equitySenin) / equitySenin) * 100.0;

   if(weeklyPct < targetPct) return(false);

   if(peakEquity <= equitySenin) return(false);

   const double peakProfit = peakEquity - equitySenin;
   const double floorEquity = equitySenin + (peakProfit * 0.75);

   if(equitySekarang <= floorEquity) return(true);

   return(false);
}

#endif // __CHECK_WEEKLY_FLOOR_HIT_MQH__
