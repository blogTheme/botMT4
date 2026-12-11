//+------------------------------------------------------------------+
//|  CheckBrokerMarketGate.mqh                                       |
//|  Atomic Function - Pilar 5: Signal_Engine (Gerbang Pasar+Broker) |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __CHECK_BROKER_MARKET_GATE_MQH__
#define __CHECK_BROKER_MARKET_GATE_MQH__

//+------------------------------------------------------------------+
//| Evaluasi gerbang kualitas pasar & biaya broker                   |
//|                                                                  |
//| Formula (semua kondisi wajib TRUE):                              |
//|   1. ER_10 >= 0.30                                               |
//|   2. C_pips / ATR(14)_pips <= 0.22                              |
//|   3. (High[0] - Low[0]) / ATR(14) <= 2.8                        |
//|                                                                  |
//| Pure arithmetic - identical untuk MQL4 & MQL5.                   |
//+------------------------------------------------------------------+
bool CheckBrokerMarketGate(const double efficiencyRatio,
                           const double brokerCostPips,
                           const double atrValuePrice,
                           const double pipSize,
                           const double currentHigh,
                           const double currentLow)
{
   if(efficiencyRatio < 0.30) return(false);

   if(pipSize <= 0.0)        return(false);
   if(atrValuePrice <= 0.0)  return(false);

   const double atrPips = atrValuePrice / pipSize;
   if(atrPips <= 0.0) return(false);

   const double costToATRRatio = brokerCostPips / atrPips;
   if(costToATRRatio > 0.22) return(false);

   const double barRange = currentHigh - currentLow;
   if(atrValuePrice > 0.0)
   {
      const double barRangeToATR = barRange / atrValuePrice;
      if(barRangeToATR > 2.8) return(false);
   }

   return(true);
}

#endif // __CHECK_BROKER_MARKET_GATE_MQH__
