//+------------------------------------------------------------------+
//|  CalcDynamicSLPips.mqh                                           |
//|  Atomic Function - Pilar 2: TF_Scaler (SL_pips Dinamis)          |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __CALC_DYNAMIC_SL_PIPS_MQH__
#define __CALC_DYNAMIC_SL_PIPS_MQH__

//+------------------------------------------------------------------+
//| Hitung SL_pips dinamis: max(3.0*C_pips, ATR_pips * multSL)       |
//|                                                                  |
//| Pure arithmetic - identical untuk MQL4 & MQL5.                   |
//+------------------------------------------------------------------+
double CalcDynamicSLPips(const double brokerCostPips,
                         const double atrValuePrice,
                         const double pipSize,
                         const double slMultiplier)
{
   if(pipSize <= 0.0)        return(0.0);
   if(atrValuePrice <= 0.0)  return(0.0);

   const double atrPips    = atrValuePrice / pipSize;
   const double costFloor  = 3.0 * brokerCostPips;
   const double atrScaled  = atrPips * slMultiplier;
   const double slPips     = MathMax(costFloor, atrScaled);

   if(slPips <= 0.0) return(0.0);

   return(slPips);
}

#endif // __CALC_DYNAMIC_SL_PIPS_MQH__
