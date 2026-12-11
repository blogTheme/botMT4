//+------------------------------------------------------------------+
//|  CalcBreakEvenSL.mqh                                             |
//|  Atomic Function - Pilar 6: Asymmetric Exit (SL Break-Even)      |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __CALC_BREAK_EVEN_SL_MQH__
#define __CALC_BREAK_EVEN_SL_MQH__

//+------------------------------------------------------------------+
//| Hitung level SL Break-Even bersih biaya broker                   |
//|                                                                  |
//| Formula:                                                         |
//|   BUY  : SL_BE = EntryPrice - ((C_pips + 0.5) * P_size)         |
//|   SELL : SL_BE = EntryPrice + ((C_pips + 0.5) * P_size)         |
//|                                                                  |
//| MQL4 adaptation:                                                 |
//|   MQL4 menggunakan OP_BUY / OP_SELL (int) bukan ORDER_TYPE_*     |
//|   SymbolInfoInteger -> MarketInfo(MODE_DIGITS)                   |
//+------------------------------------------------------------------+
double CalcBreakEvenSL(const int    orderType,
                       const double entryPrice,
                       const double brokerCostPips,
                       const double pipSize)
{
   if(pipSize <= 0.0)        return(entryPrice);
   if(brokerCostPips <= 0.0) return(entryPrice);
   if(entryPrice <= 0.0)     return(0.0);

   const double offsetPrice = (brokerCostPips + 0.5) * pipSize;

   double slBE = 0.0;

   if(orderType == OP_BUY)
      slBE = entryPrice - offsetPrice;
   else if(orderType == OP_SELL)
      slBE = entryPrice + offsetPrice;
   else
      slBE = entryPrice;

   // MQL4: MarketInfo(MODE_DIGITS) untuk dapatkan digits broker
   const int digits = (int)MarketInfo(_Symbol, MODE_DIGITS);
   slBE = NormalizeDouble(slBE, digits);

   return(slBE);
}

#endif // __CALC_BREAK_EVEN_SL_MQH__
