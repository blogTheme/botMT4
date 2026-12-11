//+------------------------------------------------------------------+
//|  GetSLMultiplier.mqh                                             |
//|  Atomic Function - Pilar 2: TF_Scaler (Multiplier SL Logaritmik) |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __GET_SL_MULTIPLIER_MQH__
#define __GET_SL_MULTIPLIER_MQH__

//+------------------------------------------------------------------+
//| Hitung multiplier SL berbasis skala logaritmik timeframe         |
//|                                                                  |
//| Formula:                                                         |
//|   multSL = max(1.2, 1.4 + 0.15 * ln(max(0.2, TF_Ratio)))         |
//|                                                                  |
//| Pure arithmetic - identical untuk MQL4 & MQL5.                   |
//+------------------------------------------------------------------+
double GetSLMultiplier(const double tfRatio)
{
   const double safeRatio = MathMax(0.2, tfRatio);
   const double rawMultiplier = 1.4 + (0.15 * MathLog(safeRatio));
   const double finalMultiplier = MathMax(1.2, rawMultiplier);

   return(finalMultiplier);
}

#endif // __GET_SL_MULTIPLIER_MQH__
