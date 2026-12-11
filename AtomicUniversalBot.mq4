//+------------------------------------------------------------------+
//|                                            AtomicUniversalBot.mq4|
//|                                  Multi-Broker Adaptive EA Engine |
//|  MQL4 VERSION - 6 Pilar Atomic: Broker Normalizer + TF Scaler + |
//|  Equity Risk Decay + Leverage Lot + Signal Engine + Weekly Ratchet|
//|                                                                  |
//|  ORCHESTRATOR ONLY - tidak ada definisi fungsi di sini.          |
//|  Setiap fungsi atomic di-import dari 1 file .mqh terpisah.       |
//+------------------------------------------------------------------+
#property copyright "Atomic Trading Engine - MQL4"
#property version   "1.00"
#property strict

//==== Pilar 0: Fondasi ============================================
#include <Foundation\CalcNetExpectancy.mqh>

//==== Pilar 1: Broker Normalizer ==================================
#include <Broker_Normalizer\GetBrokerPipSize.mqh>
#include <Broker_Normalizer\GetBrokerPipValue.mqh>
#include <Broker_Normalizer\GetBrokerSpreadPips.mqh>
#include <Broker_Normalizer\GetBrokerCommissionPips.mqh>
#include <Broker_Normalizer\GetBrokerTotalCostPips.mqh>

//==== Pilar 2: TF Scaler ==========================================
#include <TF_Scaler\GetTFRatio.mqh>
#include <TF_Scaler\GetSLMultiplier.mqh>
#include <TF_Scaler\CalcDynamicSLPips.mqh>
#include <TF_Scaler\CalcDynamicTPPips.mqh>

//==== Pilar 3: Equity Risk Decay ==================================
#include <Equity_Risk_Decay\GetEquityRiskPct.mqh>

//==== Pilar 4: Leverage & Dual-Mode Lot ===========================
#include <Leverage_Lot\CalcRiskBaseLot.mqh>
#include <Leverage_Lot\CalcMarginCapLot.mqh>
#include <Leverage_Lot\NormalizeLotStep.mqh>
#include <Leverage_Lot\ClampLotToBroker.mqh>

//==== Pilar 5: Signal Engine ======================================
#include <Signal_Engine\CalcKaufmanER.mqh>
#include <Signal_Engine\CheckBrokerMarketGate.mqh>
#include <Signal_Engine\ResolveHTF.mqh>
#include <Signal_Engine\CheckBuySignal.mqh>
#include <Signal_Engine\CheckSellSignal.mqh>

//==== Pilar 6: Weekly Ratchet & Asymmetric Exit ===================
#include <Weekly_Ratchet\CheckTimeDecayCut.mqh>
#include <Weekly_Ratchet\CalcBreakEvenSL.mqh>
#include <Weekly_Ratchet\GetMondayEquity.mqh>
#include <Weekly_Ratchet\CheckWeeklyFloorHit.mqh>
#include <Weekly_Ratchet\CheckWeeklyLossLimit.mqh>

//+------------------------------------------------------------------+
//| INPUT PARAMETERS                                                 |
//+------------------------------------------------------------------+
extern ENUM_TIMEFRAMES InpTimeframeChart = PERIOD_CURRENT; // (auto-detected)
extern int    InpModeLot          = 1;        // 0=FIXED, 1=DINAMIS
extern double InpFixedLot         = 0.01;     // Lot statis jika Mode=FIXED
extern double InpKomisiPerLotUSD  = 0.0;      // Komisi RT per 1.0 lot (cadangan)
extern double InpBufferSlipPips   = 0.3;      // Buffer Slippage (pips)
extern double InpTargetMingguPct  = 8.0;      // Target profit mingguan (%)
extern double InpMaxRugiMingguPct = 6.0;      // Batas rugi mingguan (%)
extern int    InpMagicNumber      = 91207;    // Magic Number EA
extern int    InpSlippagePoints   = 10;       // Slippage maksimal (points)

//+------------------------------------------------------------------+
//| STATE GLOBAL EA                                                  |
//+------------------------------------------------------------------+
datetime g_lastBarTime   = 0;
double   g_peakWeeklyEquity = 0.0;
bool     g_weeklyHalt       = false;
int      g_barsSinceOpen    = 0;
int      g_openTicket       = 0;
datetime g_lastBarOpenTime  = 0;

//+------------------------------------------------------------------+
//| Helper: deteksi bar baru                                         |
//+------------------------------------------------------------------+
bool IsNewBar()
{
   const datetime currentBarTime = iTime(_Symbol, _Period, 0);
   if(currentBarTime == g_lastBarTime) return(false);
   g_lastBarTime = currentBarTime;
   return(true);
}

//+------------------------------------------------------------------+
//| Helper: deteksi minggu baru (Senin 00:00 server)                 |
//+------------------------------------------------------------------+
bool IsWeekStart()
{
   const datetime now = TimeCurrent();
   // MQL4: TimeDayOfWeek returns 0=Sunday, 1=Monday, ..., 6=Saturday
   if(TimeDayOfWeek(now) != 1) return(false);
   if(TimeHour(now) != 0)      return(false);
   if(TimeMinute(now) > 5)     return(false);
   return(true);
}

//+------------------------------------------------------------------+
//| Helper: hitung ATR(14) untuk timeframe aktif                     |
//+------------------------------------------------------------------+
double GetATR14()
{
   // MQL4: iATR langsung return nilai - shift=1 untuk bar selesai
   const double atrValue = iATR(_Symbol, _Period, 14, 1);
   if(atrValue <= 0.0) return(0.0);
   return(atrValue);
}

//+------------------------------------------------------------------+
//| Helper: cari & track open position EA pada symbol aktif          |
//+------------------------------------------------------------------+
void RefreshOpenPosition()
{
   g_openTicket = 0;

   for(int i = OrdersTotal() - 1; i >= 0; i--)
   {
      if(!OrderSelect(i, SELECT_BY_POS, MODE_TRADES)) continue;
      if(OrderSymbol() != _Symbol)         continue;
      if(OrderMagicNumber() != InpMagicNumber) continue;
      if(OrderType() != OP_BUY && OrderType() != OP_SELL) continue;

      g_openTicket = OrderTicket();

      // Track bar open time untuk hitung barsSinceOpen
      const datetime openTime = OrderOpenTime();
      if(g_lastBarOpenTime != openTime)
      {
         g_lastBarOpenTime = openTime;
         g_barsSinceOpen   = 0;
      }
      return;
   }
   g_lastBarOpenTime = 0;
   g_barsSinceOpen   = 0;
}

//+------------------------------------------------------------------+
//| Helper: hitung net profit posisi terpilih                        |
//+------------------------------------------------------------------+
double GetSelectedNetProfit()
{
   // OrderProfit() + OrderSwap() + OrderCommission()
   // Commission di MQL4 biasanya negatif, jadi langsung dijumlahkan
   return(OrderProfit() + OrderSwap() + OrderCommission());
}

//+------------------------------------------------------------------+
//| Helper: tutup posisi terpilih                                    |
//+------------------------------------------------------------------+
bool CloseSelectedPosition()
{
   const int    orderType = OrderType();
   const double closePrice = (orderType == OP_BUY)
                            ? MarketInfo(_Symbol, MODE_BID)
                            : MarketInfo(_Symbol, MODE_ASK);
   const double lots = OrderLots();

   const bool ok = OrderClose(OrderTicket(), lots, closePrice, InpSlippagePoints, clrNONE);
   return(ok);
}

//+------------------------------------------------------------------+
//| Expert initialization                                            |
//+------------------------------------------------------------------+
int OnInit()
{
   Print("[ATOMIC-MT4] Universal Trading Engine initialized on ", _Symbol);
   Print("[ATOMIC-MT4] Mode Lot: ", (InpModeLot == 0 ? "FIXED" : "DINAMIS"));
   Print("[ATOMIC-MT4] Komisi Cadangan: $", InpKomisiPerLotUSD, "/lot");
   Print("[ATOMIC-MT4] Target Mingguan: +", InpTargetMingguPct, "%");
   Print("[ATOMIC-MT4] Batas Rugi Mingguan: -", InpMaxRugiMingguPct, "%");

   const bool   weekStart    = IsWeekStart();
   const double mondayEquity = GetMondayEquity(weekStart);
   g_peakWeeklyEquity = mondayEquity;

   Print("[ATOMIC-MT4] Monday Equity baseline: $", mondayEquity);
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert deinitialization                                          |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   Print("[ATOMIC-MT4] Engine deinitialized. Reason: ", reason);
}

//+------------------------------------------------------------------+
//| Expert tick handler - ORCHESTRATOR                               |
//+------------------------------------------------------------------+
void OnTick()
{
   // === TAHAP 0: Cek Weekly Ratchet & Halt ===
   const bool newWeek = IsWeekStart();
   if(newWeek)
   {
      g_weeklyHalt = false;
      g_peakWeeklyEquity = AccountEquity();
   }

   const double equitySenin    = GetMondayEquity(newWeek);
   const double equitySekarang = AccountEquity();

   if(equitySekarang > g_peakWeeklyEquity)
      g_peakWeeklyEquity = equitySekarang;

   if(CheckWeeklyLossLimit(equitySenin, equitySekarang, InpMaxRugiMingguPct))
   {
      if(!g_weeklyHalt) Print("[ATOMIC-MT4] Weekly Loss Limit hit (-", InpMaxRugiMingguPct, "%). Halt until Monday.");
      g_weeklyHalt = true;
   }

   if(CheckWeeklyFloorHit(equitySenin, equitySekarang, g_peakWeeklyEquity, InpTargetMingguPct))
   {
      if(!g_weeklyHalt) Print("[ATOMIC-MT4] Weekly Floor 75% hit. Halt until Monday.");
      g_weeklyHalt = true;
   }

   if(g_weeklyHalt) return;

   // === TAHAP 1: Manajemen posisi terbuka ===
   RefreshOpenPosition();

   if(g_openTicket != 0 && IsNewBar())
      g_barsSinceOpen++;

   // Cek Time-Decay Cut
   if(g_openTicket != 0 && OrderSelect(g_openTicket, SELECT_BY_TICKET, MODE_TRADES))
   {
      const double netProfit = GetSelectedNetProfit();
      if(CheckTimeDecayCut(g_barsSinceOpen, netProfit))
      {
         Print("[ATOMIC-MT4] Time-Decay Cut triggered. Closing position #", g_openTicket);
         CloseSelectedPosition();
         g_openTicket = 0;
         return;
      }
   }

   // === TAHAP 2: Tidak ada posisi -> evaluasi entry ===
   if(g_openTicket != 0) return;
   if(!IsNewBar())       return;

   // Pilar 1: Hitung Broker Normalizer
   const double pipSize         = GetBrokerPipSize(_Symbol);
   const double pipVal          = GetBrokerPipValue(_Symbol, pipSize);
   const double spreadPips      = GetBrokerSpreadPips(_Symbol, pipSize);
   const double commissionPips  = GetBrokerCommissionPips(InpKomisiPerLotUSD, pipVal);
   const double costPips        = GetBrokerTotalCostPips(spreadPips, commissionPips, InpBufferSlipPips);

   if(pipSize <= 0.0 || pipVal <= 0.0 || costPips <= 0.0) return;

   const double atrValue = GetATR14();
   if(atrValue <= 0.0) return;

   // Pilar 5a: Kaufman ER
   const double efficiencyRatio = CalcKaufmanER(_Symbol, _Period);

   // Pilar 5b: Gerbang Broker & Pasar
   const double currentHigh = iHigh(_Symbol, _Period, 0);
   const double currentLow  = iLow(_Symbol,  _Period, 0);
   const bool   gateOK      = CheckBrokerMarketGate(efficiencyRatio, costPips, atrValue,
                                                    pipSize, currentHigh, currentLow);
   if(!gateOK) return;

   // Pilar 5c: Resolve HTF
   const int htf = ResolveHTF(_Period);

   // Pilar 5d: Sinyal BUY/SELL
   const bool buySignal  = CheckBuySignal(_Symbol,  _Period, htf, gateOK);
   const bool sellSignal = CheckSellSignal(_Symbol, _Period, htf, gateOK);

   if(!buySignal && !sellSignal) return;

   // Pilar 2: TF Scaler - SL & TP dinamis
   const double tfRatio      = GetTFRatio(_Period);
   const double slMultiplier = GetSLMultiplier(tfRatio);
   const double slPips       = CalcDynamicSLPips(costPips, atrValue, pipSize, slMultiplier);
   const double tpPips       = CalcDynamicTPPips(slPips, costPips);

   if(slPips <= 0.0 || tpPips <= 0.0) return;

   // Pilar 3: Equity Risk Decay
   const double riskPct = GetEquityRiskPct(equitySekarang);

   // Tentukan arah & harga entry
   const int    orderType  = buySignal ? OP_BUY : OP_SELL;
   const double entryPrice = (orderType == OP_BUY)
                            ? MarketInfo(_Symbol, MODE_ASK)
                            : MarketInfo(_Symbol, MODE_BID);

   // Pilar 4a: Lot_Base (Fixed atau Dinamis)
   double lotBase = InpFixedLot;
   if(InpModeLot == 1) // DINAMIS
      lotBase = CalcRiskBaseLot(equitySekarang, riskPct, slPips, pipVal);

   if(lotBase <= 0.0) return;

   // Pilar 4b: Normalize Step
   const double stepLot    = MarketInfo(_Symbol, MODE_LOTSTEP);
   double       lotStepped = NormalizeLotStep(lotBase, stepLot);

   // Pilar 4c: Clamp [Min, Max]
   const double minLot = MarketInfo(_Symbol, MODE_MINLOT);
   const double maxLot = MarketInfo(_Symbol, MODE_MAXLOT);
   double lotClamped = ClampLotToBroker(lotStepped, minLot, maxLot);

   // Pilar 4d: Margin Cap (30% Free Margin) via MODE_MARGINREQUIRED
   const double freeMargin = AccountFreeMargin();
   const double marginCap  = CalcMarginCapLot(orderType, _Symbol, freeMargin);
   if(marginCap > 0.0 && lotClamped > marginCap)
      lotClamped = ClampLotToBroker(NormalizeLotStep(marginCap, stepLot), minLot, maxLot);

   if(lotClamped < minLot) return;

   // Hitung SL & TP dalam harga
   const int    digits  = (int)MarketInfo(_Symbol, MODE_DIGITS);
   const double slPrice = (orderType == OP_BUY)
                          ? entryPrice - (slPips * pipSize)
                          : entryPrice + (slPips * pipSize);
   const double tpPrice = (orderType == OP_BUY)
                          ? entryPrice + (tpPips * pipSize)
                          : entryPrice - (tpPips * pipSize);

   const double finalSL  = NormalizeDouble(slPrice, digits);
   const double finalTP  = NormalizeDouble(tpPrice, digits);
   const double finalLot = NormalizeDouble(lotClamped, 2);

   // Eksekusi order - MQL4 OrderSend langsung
   const int ticket = OrderSend(_Symbol, orderType, finalLot, entryPrice,
                                InpSlippagePoints, finalSL, finalTP,
                                "AtomicUniversalBot", InpMagicNumber, 0, clrNONE);

   if(ticket > 0)
   {
      g_openTicket      = ticket;
      g_barsSinceOpen   = 0;
      g_lastBarOpenTime = OrderOpenTime();
      Print("[ATOMIC-MT4] ", (orderType == OP_BUY ? "BUY" : "SELL"),
            " ", finalLot, " lot @ ", entryPrice,
            " SL=", slPips, "pips TP=", tpPips, "pips",
            " Cost=", costPips, "pips ER=", efficiencyRatio,
            " Ticket=", ticket);
   }
   else
   {
      Print("[ATOMIC-MT4] OrderSend FAILED. Error: ", GetLastError());
   }
}
//+------------------------------------------------------------------+
