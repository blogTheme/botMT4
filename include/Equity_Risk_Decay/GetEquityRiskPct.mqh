//+------------------------------------------------------------------+
//|  GetEquityRiskPct.mqh                                            |
//|  Atomic Function - Pilar 3: Equity_Risk_Decay (R_%)              |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __GET_EQUITY_RISK_PCT_MQH__
#define __GET_EQUITY_RISK_PCT_MQH__

//+------------------------------------------------------------------+
//| Hitung persentase risiko per transaksi berdasarkan equity aktual |
//|                                                                  |
//| Decay: <$250=3% / <$1K=2% / <$10K=1.25% / >=$10K=0.75%           |
//|                                                                  |
//| Pure arithmetic - identical untuk MQL4 & MQL5.                   |
//+------------------------------------------------------------------+
double GetEquityRiskPct(const double equityUSD)
{
   if(equityUSD >= 10000.0) return(0.0075);
   if(equityUSD >= 1000.0)  return(0.0125);
   if(equityUSD >= 250.0)   return(0.0200);
   return(0.0300);
}

#endif // __GET_EQUITY_RISK_PCT_MQH__
