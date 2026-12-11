//+------------------------------------------------------------------+
//|  CalcNetExpectancy.mqh                                           |
//|  Atomic Function - Pilar 0: Fondasi Net Mathematical Expectancy  |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __CALC_NET_EXPECTANCY_MQH__
#define __CALC_NET_EXPECTANCY_MQH__

//+------------------------------------------------------------------+
//| Hitung E_net = (W * R_win) - (L * R_loss) - (C_broker / UnitR)   |
//|                                                                  |
//| Parameter:                                                       |
//|   winProb       - Probabilitas menang W (0.0 - 1.0)              |
//|   avgWinR       - Rata-rata profit dalam satuan R (R_win)        |
//|   avgLossR      - Rata-rata rugi dalam satuan R (R_loss)         |
//|   brokerCostUSD - Total biaya aktual broker per 1R dalam USD     |
//|   unitRiskUSD   - Nilai dolar 1 unit risiko (1R)                 |
//|                                                                  |
//| Return: E_net > 0 berarti sistem memiliki ekspektasi positif     |
//|         setelah dipotong seluruh biaya broker.                   |
//|                                                                  |
//| Pure arithmetic - identical untuk MQL4 & MQL5.                   |
//+------------------------------------------------------------------+
double CalcNetExpectancy(const double winProb,
                         const double avgWinR,
                         const double avgLossR,
                         const double brokerCostUSD,
                         const double unitRiskUSD)
{
   if(unitRiskUSD <= 0.0) return(0.0);
   if(winProb < 0.0 || winProb > 1.0) return(0.0);

   const double lossProb = 1.0 - winProb;
   const double grossExpectancy = (winProb * avgWinR) - (lossProb * avgLossR);
   const double brokerCostInR = brokerCostUSD / unitRiskUSD;
   const double netExpectancy = grossExpectancy - brokerCostInR;

   return(netExpectancy);
}

#endif // __CALC_NET_EXPECTANCY_MQH__
