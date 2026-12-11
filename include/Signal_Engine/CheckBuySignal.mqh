//+------------------------------------------------------------------+
//|  CheckBuySignal.mqh                                              |
//|  Atomic Function - Pilar 5: Signal_Engine (Pemicu BUY)           |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __CHECK_BUY_SIGNAL_MQH__
#define __CHECK_BUY_SIGNAL_MQH__

//+------------------------------------------------------------------+
//| Evaluasi pemicu BUY (Breakout Pullback Bullish)                  |
//|                                                                  |
//| MQL4 adaptation (PERBEDAAN UTAMA dengan MQL5):                  |
//|   MQL4: iMA(symbol, tf, period, ma_shift, ma_method, price,      |
//|          shift) -> return nilai LANGSUNG (no handle, no buffer)  |
//|   MQL4: iADX(symbol, tf, period, applied_price, mode, shift)     |
//|          -> return nilai LANGSUNG                                 |
//|   Tidak perlu IndicatorRelease() - tidak ada handle di MQL4.     |
//+------------------------------------------------------------------+
bool CheckBuySignal(const string symbolName,
                    const int    ltf,
                    const int    htf,
                    const bool   brokerMarketGateOK)
{
   if(!brokerMarketGateOK) return(false);

   // MQL4: iMA langsung return nilai - shift=1 untuk bar terakhir selesai
   const double ema50HTF = iMA(symbolName, htf, 50, 0, MODE_EMA, PRICE_CLOSE, 1);
   const double adxMain  = iADX(symbolName, htf, 14, PRICE_CLOSE, MODE_MAIN, 1);

   // Kondisi trend HTF (bullish)
   const double closeHTF = iClose(symbolName, htf, 1);
   if(closeHTF <= ema50HTF)        return(false); // close HTF harus di atas EMA50
   if(adxMain < 20.0)              return(false); // ADX minimal 20

   // Pola LTF: Pullback bullish breakout
   const double close2 = iClose(symbolName, ltf, 2);
   const double open2  = iOpen(symbolName,  ltf, 2);
   const double low2   = iLow(symbolName,   ltf, 2);
   const double low3   = iLow(symbolName,   ltf, 3);
   const double close1 = iClose(symbolName, ltf, 1);
   const double high2  = iHigh(symbolName,  ltf, 2);

   if(close2 >= open2)   return(false); // bar 2 harus bearish (pullback)
   if(low2 <= low3)      return(false); // struktur higher low
   if(close1 <= high2)   return(false); // close 1 harus breakout high 2

   return(true);
}

#endif // __CHECK_BUY_SIGNAL_MQH__
