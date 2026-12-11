//+------------------------------------------------------------------+
//|  CalcMarginCapLot.mqh                                            |
//|  Atomic Function - Pilar 4: Leverage & Lot (Lot_MarginCap)       |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __CALC_MARGIN_CAP_LOT_MQH__
#define __CALC_MARGIN_CAP_LOT_MQH__

//+------------------------------------------------------------------+
//| Hitung plafon keamanan leverage: maksimal 30% Free Margin        |
//|                                                                  |
//| Formula:                                                         |
//|   Lot_MarginCap = (FreeMargin * 0.30) / MarginPer1Lot_Broker     |
//|                                                                  |
//| MQL4 adaptation (PERBEDAAN UTAMA dengan MQL5):                  |
//|   MQL4 tidak memiliki OrderCalcMargin().                        |
//|   Gunakan MarketInfo(symbolName, MODE_MARGINREQUIRED) yang       |
//|   mengembalikan margin required per 1.0 lot pada harga saat ini  |
//|   - sudah mengikuti leverage dinamis broker secara otomatis.     |
//+------------------------------------------------------------------+
double CalcMarginCapLot(const int    orderType,
                        const string symbolName,
                        const double freeMargin)
{
   if(freeMargin <= 0.0) return(0.0);

   // MQL4: MODE_MARGINREQUIRED = margin per 1 lot pada harga current
   // Tidak butuh entryPrice karena broker menghitung pada harga real-time
   const double marginPer1Lot = MarketInfo(symbolName, MODE_MARGINREQUIRED);

   if(marginPer1Lot <= 0.0) return(0.0);

   // Plafon 30% Free Margin
   const double lotMarginCap = (freeMargin * 0.30) / marginPer1Lot;

   if(lotMarginCap <= 0.0) return(0.0);

   return(lotMarginCap);
}

#endif // __CALC_MARGIN_CAP_LOT_MQH__
