//+------------------------------------------------------------------+
//|  CalcKaufmanER.mqh                                               |
//|  Atomic Function - Pilar 5: Signal_Engine (Efficiency Ratio ER)  |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __CALC_KAUFMAN_ER_MQH__
#define __CALC_KAUFMAN_ER_MQH__

//+------------------------------------------------------------------+
//| Hitung Kaufman Efficiency Ratio (ER_10)                          |
//|                                                                  |
//| Formula:                                                         |
//|   ER = |Close[1] - Close[11]| / Sum|Close[i] - Close[i+1]|       |
//|                                                                  |
//| MQL4 adaptation:                                                 |
//|   iClose() syntax sama di MQL4 dan MQL5 - return value langsung.|
//+------------------------------------------------------------------+
double CalcKaufmanER(const string symbolName, const int timeframe)
{
   const int periodER = 10;

   const double close1  = iClose(symbolName, timeframe, 1);
   const double close11 = iClose(symbolName, timeframe, periodER + 1);

   if(close1 <= 0.0 || close11 <= 0.0) return(0.0);

   const double direction = MathAbs(close1 - close11);

   double volatility = 0.0;
   for(int i = 1; i <= periodER; i++)
   {
      const double c1 = iClose(symbolName, timeframe, i);
      const double c2 = iClose(symbolName, timeframe, i + 1);
      if(c1 > 0.0 && c2 > 0.0)
         volatility += MathAbs(c1 - c2);
   }

   if(volatility <= 0.0) return(0.0);

   const double efficiencyRatio = direction / volatility;

   if(efficiencyRatio < 0.0) return(0.0);
   if(efficiencyRatio > 1.0) return(1.0);

   return(efficiencyRatio);
}

#endif // __CALC_KAUFMAN_ER_MQH__
