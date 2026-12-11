//+------------------------------------------------------------------+
//|  NormalizeLotStep.mqh                                            |
//|  Atomic Function - Pilar 4: Leverage & Lot (VolumeStep)          |
//|  MQL4 VERSION | 1 File = 1 Fungsi | Tidak Duplikat               |
//+------------------------------------------------------------------+
#ifndef __NORMALIZE_LOT_STEP_MQH__
#define __NORMALIZE_LOT_STEP_MQH__

//+------------------------------------------------------------------+
//| Normalisasi lot ke kelipatan VolumeStep broker                   |
//|                                                                  |
//| Formula:                                                         |
//|   Lot_Stepped = floor(Lot_Base / VolumeStep) * VolumeStep         |
//|                                                                  |
//| Pure arithmetic - identical untuk MQL4 & MQL5.                   |
//+------------------------------------------------------------------+
double NormalizeLotStep(const double lotBase, const double volumeStep)
{
   if(volumeStep <= 0.0) return(lotBase);
   if(lotBase <= 0.0)    return(0.0);

   const double steppedLot = MathFloor(lotBase / volumeStep) * volumeStep;

   if(steppedLot <= 0.0) return(0.0);

   const double normalizedLot = NormalizeDouble(steppedLot, 2);

   return(normalizedLot);
}

#endif // __NORMALIZE_LOT_STEP_MQH__
