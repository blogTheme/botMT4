//+------------------------------------------------------------------+
//|  CheckTimeDecayCut.mqh                                           |
//|  Atomic Function - Pilar 6: Asymmetric Exit (Time-Decay Cut)     |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __CHECK_TIME_DECAY_CUT_MQH__
#define __CHECK_TIME_DECAY_CUT_MQH__

//+------------------------------------------------------------------+
//| Evaluasi pemotong rugi peluruhan waktu (Time-Decay Cut)          |
//|                                                                  |
//| Pure arithmetic - identical untuk MQL4 & MQL5.                   |
//+------------------------------------------------------------------+
bool CheckTimeDecayCut(const int    barsSinceOpen,
                       const double netProfitUSD)
{
   if(barsSinceOpen < 2) return(false);
   if(barsSinceOpen > 2) return(false);

   if(netProfitUSD <= 0.0) return(true);

   return(false);
}

#endif // __CHECK_TIME_DECAY_CUT_MQH__
