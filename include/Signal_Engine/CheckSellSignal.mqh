//+------------------------------------------------------------------+
//|  CheckSellSignal.mqh                                             |
//|  Atomic Function - Pilar 5: Signal_Engine (Pemicu SELL)          |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __CHECK_SELL_SIGNAL_MQH__
#define __CHECK_SELL_SIGNAL_MQH__

//+------------------------------------------------------------------+
//| Evaluasi pemicu SELL (Breakout Pullback Bearish)                 |
//|                                                                  |
//| MQL4 adaptation (PERBEDAAN UTAMA dengan MQL5):                  |
//|   MQL4: iMA & iADX langsung return nilai (no handle).            |
//+------------------------------------------------------------------+
bool CheckSellSignal(const string symbolName,
                     const int    ltf,
                     const int    htf,
                     const bool   brokerMarketGateOK)
{
   if(!brokerMarketGateOK) return(false);

   // MQL4: iMA langsung return nilai - shift=1 untuk bar terakhir selesai
   const double ema50HTF = iMA(symbolName, htf, 50, 0, MODE_EMA, PRICE_CLOSE, 1);
   const double adxMain  = iADX(symbolName, htf, 14, PRICE_CLOSE, MODE_MAIN, 1);

   // Kondisi trend HTF (bearish)
   const double closeHTF = iClose(symbolName, htf, 1);
   if(closeHTF >= ema50HTF)        return(false); // close HTF harus di bawah EMA50
   if(adxMain < 20.0)              return(false); // ADX minimal 20

   // Pola LTF: Pullback bearish breakout
   const double close2 = iClose(symbolName, ltf, 2);
   const double open2  = iOpen(symbolName,  ltf, 2);
   const double high2  = iHigh(symbolName,  ltf, 2);
   const double high3  = iHigh(symbolName,  ltf, 3);
   const double close1 = iClose(symbolName, ltf, 1);
   const double low2   = iLow(symbolName,   ltf, 2);

   if(close2 <= open2)   return(false); // bar 2 harus bullish (pullback)
   if(high2 >= high3)    return(false); // struktur lower high
   if(close1 >= low2)    return(false); // close 1 harus breakout low 2

   return(true);
}

#endif // __CHECK_SELL_SIGNAL_MQH__
