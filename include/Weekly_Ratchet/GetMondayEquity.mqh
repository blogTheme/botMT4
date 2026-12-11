//+------------------------------------------------------------------+
//|  GetMondayEquity.mqh                                             |
//|  Atomic Function - Pilar 6: Weekly Ratchet (Equity Senin)        |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __GET_MONDAY_EQUITY_MQH__
#define __GET_MONDAY_EQUITY_MQH__

//+------------------------------------------------------------------+
//| Ambil equity akun pada pembukaan minggu (Senin 00:00 server)     |
//|                                                                  |
//| MQL4 adaptation:                                                 |
//|   AccountInfoDouble(ACCOUNT_EQUITY) -> AccountEquity()           |
//|   GlobalVariableSet/Get/Check - syntax sama di MQL4 & MQL5.     |
//+------------------------------------------------------------------+
double GetMondayEquity(const bool isWeekStart)
{
   const string gvName = "ATOMIC_MONDAY_EQUITY_MT4";

   if(isWeekStart)
   {
      const double currentEquity = AccountEquity();
      GlobalVariableSet(gvName, currentEquity);
      return(currentEquity);
   }

   if(GlobalVariableCheck(gvName))
      return(GlobalVariableGet(gvName));

   const double fallbackEquity = AccountEquity();
   GlobalVariableSet(gvName, fallbackEquity);
   return(fallbackEquity);
}

#endif // __GET_MONDAY_EQUITY_MQH__
