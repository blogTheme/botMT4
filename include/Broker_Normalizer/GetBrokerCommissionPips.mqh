//+------------------------------------------------------------------+
//|  GetBrokerCommissionPips.mqh                                     |
//|  Atomic Function - Pilar 1: Broker Normalizer (Komisi dalam Pip) |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __GET_BROKER_COMMISSION_PIPS_MQH__
#define __GET_BROKER_COMMISSION_PIPS_MQH__

//+------------------------------------------------------------------+
//| Hitung komisi round-trip broker per 1.0 Lot dikonversi ke Pip    |
//|                                                                  |
//| Formula:                                                         |
//|   Komisi_pips = InpKomisiPerLotUSD / V_pip                       |
//|                                                                  |
//| Pure arithmetic - identical untuk MQL4 & MQL5.                   |
//+------------------------------------------------------------------+
double GetBrokerCommissionPips(const double komisiPerLotUSD,
                               const double pipValuePerLot)
{
   if(pipValuePerLot <= 0.0) return(0.0);
   if(komisiPerLotUSD <= 0.0) return(0.0);

   const double komisiPips = komisiPerLotUSD / pipValuePerLot;

   if(komisiPips < 0.0) return(0.0);

   return(komisiPips);
}

#endif // __GET_BROKER_COMMISSION_PIPS_MQH__
