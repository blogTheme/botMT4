//+------------------------------------------------------------------+
//|  ResolveHTF.mqh                                                  |
//|  Atomic Function - Pilar 5: Signal_Engine (HTF Auto-Resolver)     |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __RESOLVE_HTF_MQH__
#define __RESOLVE_HTF_MQH__

//+------------------------------------------------------------------+
//| Pilih timeframe lebih tinggi (HTF) otomatis, 6x-12x dari LTF     |
//|                                                                  |
//| MQL4 adaptation:                                                 |
//|   MQL4 menggunakan konstanta int (PERIOD_M1, PERIOD_H1, dst),    |
//|   bukan enum ENUM_TIMEFRAMES. Return int.                        |
//+------------------------------------------------------------------+
int ResolveHTF(const int ltf)
{
   switch(ltf)
   {
      case PERIOD_M1:  return(PERIOD_M15);
      case PERIOD_M5:  return(PERIOD_H1);
      case PERIOD_M15: return(PERIOD_H4);
      case PERIOD_M30: return(PERIOD_H4);
      case PERIOD_H1:  return(PERIOD_H4);
      case PERIOD_H4:  return(PERIOD_D1);
      case PERIOD_D1:  return(PERIOD_W1);
      case PERIOD_W1:  return(PERIOD_MN1);
      case PERIOD_MN1: return(PERIOD_MN1);
      default:         return(PERIOD_H1);
   }
}

#endif // __RESOLVE_HTF_MQH__
