//+------------------------------------------------------------------+
//|  GetTFRatio.mqh                                                  |
//|  Atomic Function - Pilar 2: TF_Scaler (TF_Ratio)                 |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __GET_TF_RATIO_MQH__
#define __GET_TF_RATIO_MQH__

//+------------------------------------------------------------------+
//| Hitung rasio timeframe aktif terhadap baseline M5 (300 detik)    |
//|                                                                  |
//| Formula:                                                         |
//|   TF_Ratio = Detik(TF_aktif) / 300                               |
//|                                                                  |
//| MQL4 adaptation:                                                 |
//|   PeriodSeconds() tersedia di MQL4 modern.                       |
//+------------------------------------------------------------------+
double GetTFRatio(const int timeframe)
{
   const int seconds = PeriodSeconds(timeframe);
   if(seconds <= 0) return(1.0);

   const double tfRatio = (double)seconds / 300.0;

   if(tfRatio <= 0.0) return(1.0);

   return(tfRatio);
}

#endif // __GET_TF_RATIO_MQH__
