//+------------------------------------------------------------------+
//|  CalcDynamicTPPips.mqh                                           |
//|  Atomic Function - Pilar 2: TF_Scaler (TP_pips Dinamis)          |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __CALC_DYNAMIC_TP_PIPS_MQH__
#define __CALC_DYNAMIC_TP_PIPS_MQH__

//+------------------------------------------------------------------+
//| Hitung TP_pips = (1.6 * SL_pips) + C_pips (RR bersih 1.6:1)      |
//|                                                                  |
//| Pure arithmetic - identical untuk MQL4 & MQL5.                   |
//+------------------------------------------------------------------+
double CalcDynamicTPPips(const double slPips,
                         const double brokerCostPips)
{
   if(slPips <= 0.0) return(0.0);

   const double tpPips = (1.6 * slPips) + brokerCostPips;

   if(tpPips <= 0.0) return(0.0);

   return(tpPips);
}

#endif // __CALC_DYNAMIC_TP_PIPS_MQH__
