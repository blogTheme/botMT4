//+------------------------------------------------------------------+
//|  ClampLotToBroker.mqh                                            |
//|  Atomic Function - Pilar 4: Leverage & Lot (Volume Min/Max)      |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __CLAMP_LOT_TO_BROKER_MQH__
#define __CLAMP_LOT_TO_BROKER_MQH__

//+------------------------------------------------------------------+
//| Clamp lot ke batas [VolumeMin, VolumeMax] broker                 |
//|                                                                  |
//| Formula:                                                         |
//|   Lot_Clamped = max(VolumeMin, min(VolumeMax, lotInput))         |
//|                                                                  |
//| Pure arithmetic - identical untuk MQL4 & MQL5.                   |
//+------------------------------------------------------------------+
double ClampLotToBroker(const double lotInput,
                        const double volumeMin,
                        const double volumeMax)
{
   if(volumeMin <= 0.0) return(0.0);
   if(volumeMax <= 0.0) return(0.0);
   if(volumeMin > volumeMax) return(volumeMin);

   const double clampedLot = MathMin(volumeMax, MathMax(volumeMin, lotInput));

   if(clampedLot <= 0.0) return(volumeMin);

   return(clampedLot);
}

#endif // __CLAMP_LOT_TO_BROKER_MQH__
