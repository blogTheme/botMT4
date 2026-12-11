//+------------------------------------------------------------------+
//|  GetBrokerPipValue.mqh                                           |
//|  Atomic Function - Pilar 1: Broker Normalizer (V_pip)            |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __GET_BROKER_PIP_VALUE_MQH__
#define __GET_BROKER_PIP_VALUE_MQH__

//+------------------------------------------------------------------+
//| Hitung nilai dolar per 1 Pip untuk 1.0 Lot (V_pip)               |
//|                                                                  |
//| Formula:                                                         |
//|   V_pip = (TickValue / TickSize) * P_size                        |
//|                                                                  |
//| MQL4 adaptation:                                                 |
//|   SYMBOL_TRADE_TICK_VALUE -> MarketInfo(MODE_TICKVALUE)          |
//|   SYMBOL_TRADE_TICK_SIZE  -> MarketInfo(MODE_TICKSIZE)           |
//+------------------------------------------------------------------+
double GetBrokerPipValue(const string symbolName, const double pipSize)
{
   const double tickVal  = MarketInfo(symbolName, MODE_TICKVALUE);
   const double tickSize = MarketInfo(symbolName, MODE_TICKSIZE);

   if(tickSize <= 0.0) return(10.0);
   if(pipSize <= 0.0)   return(10.0);

   const double pipValuePerLot = (tickVal / tickSize) * pipSize;

   if(pipValuePerLot <= 0.0) return(10.0);

   return(pipValuePerLot);
}

#endif // __GET_BROKER_PIP_VALUE_MQH__
