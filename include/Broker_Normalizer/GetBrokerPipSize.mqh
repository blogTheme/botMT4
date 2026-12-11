//+------------------------------------------------------------------+
//|  GetBrokerPipSize.mqh                                            |
//|  Atomic Function - Pilar 1: Broker Normalizer (P_size)           |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __GET_BROKER_PIP_SIZE_MQH__
#define __GET_BROKER_PIP_SIZE_MQH__

//+------------------------------------------------------------------+
//| Hitung nilai 1 Pip dalam harga (P_size) berdasarkan Digits broker|
//|                                                                  |
//| Formula:                                                         |
//|   Digits = 3 atau 5  ->  P_size = Point * 10                     |
//|   Digits = 2 atau 4  ->  P_size = Point                          |
//|                                                                  |
//| MQL4 adaptation:                                                 |
//|   SymbolInfoInteger -> MarketInfo(MODE_DIGITS)                   |
//|   SymbolInfoDouble  -> MarketInfo(MODE_POINT)                    |
//+------------------------------------------------------------------+
double GetBrokerPipSize(const string symbolName)
{
   const int    digits = (int)MarketInfo(symbolName, MODE_DIGITS);
   const double point  = MarketInfo(symbolName, MODE_POINT);

   if(digits == 3 || digits == 5)
      return(point * 10.0);

   return(point);
}

#endif // __GET_BROKER_PIP_SIZE_MQH__
