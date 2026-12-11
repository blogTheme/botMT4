//+------------------------------------------------------------------+
//|  CalcRiskBaseLot.mqh                                             |
//|  Atomic Function - Pilar 4: Leverage & Lot (Lot_Base Dinamis)    |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __CALC_RISK_BASE_LOT_MQH__
#define __CALC_RISK_BASE_LOT_MQH__

//+------------------------------------------------------------------+
//| Hitung Lot_Base berbasis risiko (Mode DINAMIS)                   |
//|                                                                  |
//| Formula:                                                         |
//|   Lot_Base = (Equity * R_%) / (SL_pips * V_pip)                  |
//|                                                                  |
//| Pure arithmetic - identical untuk MQL4 & MQL5.                   |
//+------------------------------------------------------------------+
double CalcRiskBaseLot(const double equityUSD,
                       const double riskPct,
                       const double slPips,
                       const double pipValuePerLot)
{
   if(slPips <= 0.0)         return(0.0);
   if(pipValuePerLot <= 0.0) return(0.0);
   if(equityUSD <= 0.0)      return(0.0);
   if(riskPct <= 0.0)        return(0.0);

   const double maxLossUSD = equityUSD * riskPct;
   const double lotBase    = maxLossUSD / (slPips * pipValuePerLot);

   if(lotBase <= 0.0) return(0.0);

   return(lotBase);
}

#endif // __CALC_RISK_BASE_LOT_MQH__
