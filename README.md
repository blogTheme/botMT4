# Atomic Trading Engine MT4 - Multi-Broker Universal Bot (MQL4)

> **Platform**: MetaTrader 4 (MQL4)
> **Arsitektur**: Broker-Normalized Expectancy & Adaptive Risk Engine
> **Filosofi**: 1 File = 1 Fungsi | Tanpa Duplikasi | 100% Atomic
> **Versi paralel**: [AtomicTradingEngine (MQL5)](../AtomicTradingEngine/) tersedia terpisah

## Perbedaan Utama MQL4 vs MQL5

| Aspek | MQL4 (versi ini) | MQL5 (versi lain) |
|---|---|---|
| Market info | `MarketInfo(_Symbol, MODE_*)` | `SymbolInfoDouble/Integer(_Symbol, SYMBOL_*)` |
| Account info | `AccountEquity()`, `AccountFreeMargin()` | `AccountInfoDouble(ACCOUNT_*)` |
| Margin per lot | `MarketInfo(_Symbol, MODE_MARGINREQUIRED)` | `OrderCalcMargin()` |
| Indikator | `iMA()` / `iADX()` langsung return nilai + shift | Handle + `CopyBuffer()` + `IndicatorRelease()` |
| Order eksekusi | `OrderSend(symbol, cmd, lots, price, slip, sl, tp, ...)` | `MqlTradeRequest` + `OrderSend(request, result)` |
| Order management | `OrderSelect()` + `OrderClose()` / `OrderModify()` | `PositionGetTicket()` + deal request |
| Order type | `OP_BUY`, `OP_SELL` (int) | `ORDER_TYPE_BUY`, `ORDER_TYPE_SELL` (enum) |
| Timeframe type | `int` (PERIOD_M1, PERIOD_H1) | `ENUM_TIMEFRAMES` |
| Time helpers | `TimeDayOfWeek()`, `TimeHour()`, `TimeMinute()` | `MqlDateTime` struct + `TimeToStruct()` |
| File extension | `.mq4` + `.mqh` | `.mq5` + `.mqh` |

## Struktur Direktori

```
AtomicTradingEngineMT4/
├── AtomicUniversalBot.mq4          # Orchestrator MQL4 (OrderSend langsung)
└── include/
    ├── Foundation/                 # Pilar 0: Fondasi Matematika
    │   └── CalcNetExpectancy.mqh       # E_net = (W*R_win) - (L*R_loss) - C_broker/1R
    │
    ├── Broker_Normalizer/          # Pilar 1: Normalisasi Broker (MarketInfo)
    │   ├── GetBrokerPipSize.mqh        # P_size via MarketInfo(MODE_DIGITS/POINT)
    │   ├── GetBrokerPipValue.mqh       # V_pip via MarketInfo(MODE_TICKVALUE/TICKSIZE)
    │   ├── GetBrokerSpreadPips.mqh     # Spread via MarketInfo(MODE_ASK/BID)
    │   ├── GetBrokerCommissionPips.mqh # Komisi_pips = USD/V_pip
    │   └── GetBrokerTotalCostPips.mqh  # C_pips = Spread + Komisi + Slippage
    │
    ├── TF_Scaler/                  # Pilar 2: Timeframe Logaritmik
    │   ├── GetTFRatio.mqh              # TF_Ratio = Detik(TF)/300
    │   ├── GetSLMultiplier.mqh         # multSL = max(1.2, 1.4 + 0.15*ln(TF_Ratio))
    │   ├── CalcDynamicSLPips.mqh       # SL = max(3*C_pips, ATR_pips*multSL)
    │   └── CalcDynamicTPPips.mqh       # TP = 1.6*SL + C_pips (RR bersih 1.6:1)
    │
    ├── Equity_Risk_Decay/          # Pilar 3: Penyesuaian Modal
    │   └── GetEquityRiskPct.mqh        # Decay: <$250=3%, <$1K=2%, <$10K=1.25%, >=$10K=0.75%
    │
    ├── Leverage_Lot/               # Pilar 4: Dual-Mode Lot & Leverage
    │   ├── CalcRiskBaseLot.mqh         # Lot_Base = Equity*R% / (SL_pips*V_pip)
    │   ├── CalcMarginCapLot.mqh        # Lot_Cap via MarketInfo(MODE_MARGINREQUIRED)
    │   ├── NormalizeLotStep.mqh        # floor(Lot/Step)*Step
    │   └── ClampLotToBroker.mqh        # max(MINLOT, min(MAXLOT, Lot))
    │
    ├── Signal_Engine/              # Pilar 5: Gerbang & Pemicu Arah
    │   ├── CalcKaufmanER.mqh           # ER_10 (iClose langsung)
    │   ├── CheckBrokerMarketGate.mqh   # ER>=0.30 & C/ATR<=0.22 & Range/ATR<=2.8
    │   ├── ResolveHTF.mqh              # Auto-select HTF (int return)
    │   ├── CheckBuySignal.mqh          # iMA/iADX langsung + Pullback Bullish
    │   └── CheckSellSignal.mqh         # iMA/iADX langsung + Pullback Bearish
    │
    └── Weekly_Ratchet/             # Pilar 6: Asymmetric Exit & Profit Lock
        ├── CheckTimeDecayCut.mqh       # Tutup paksa jika bar-2 masih rugi
        ├── CalcBreakEvenSL.mqh         # SL_BE via MarketInfo(MODE_DIGITS)
        ├── GetMondayEquity.mqh         # Snapshot equity Senin (AccountEquity)
        ├── CheckWeeklyFloorHit.mqh     # Floor 75% dari peak mingguan
        └── CheckWeeklyLossLimit.mqh    # Halt jika loss mingguan >= -6%
```

## Aturan Atomic (Wajib Dipatuhi)

1. **1 file .mqh = 1 fungsi** - 25 file, 25 fungsi (terverifikasi via grep).
2. **Tidak duplikasi** - setiap nama fungsi muncul tepat 1 kali.
3. **Header guard** - setiap file dilindungi `#ifndef __NAMA_FILE_MQH__`.
4. **Tidak ada state global di file .mqh** - state EA hanya di `AtomicUniversalBot.mq4`.
5. **Orchestrator murni** - `AtomicUniversalBot.mq4` hanya `#include` + panggilan fungsi.
6. **MQL4 compliant** - tidak ada API MQL5 (`SymbolInfo*`, `OrderCalcMargin`, `MqlTradeRequest`) di kode aktif.

## Cara Instalasi MT4

1. Buka MetaEditor di MT4 (F4).
2. Salin folder `include/` ke `MQL4/Include/` (File > Open Data Folder > MQL4 > Include).
3. Salin `AtomicUniversalBot.mq4` ke `MQL4/Experts/` (atau `MQL4/Indicators/` lalu pindah manual).
4. Compile (F7) di MetaEditor - pastikan tidak ada error.
5. Drag EA ke chart manapun di MT4 (M5, M15, H1, H4 - auto-adaptif).
6. Pastikan "Allow Automated Trading" aktif di toolbar MT4.

## Input Parameter EA

| Parameter              | Default | Fungsi                                             |
|------------------------|---------|---------------------------------------------------|
| `InpModeLot`           | 1       | 0=FIXED, 1=DINAMIS (risk-based)                   |
| `InpFixedLot`          | 0.01    | Lot statis jika Mode=FIXED                        |
| `InpKomisiPerLotUSD`   | 0.0     | Cadangan komisi RT/lot (broker ECN non-auto)      |
| `InpBufferSlipPips`    | 0.3     | Buffer slippage estimasi (pips)                   |
| `InpTargetMingguPct`   | 8.0     | Target profit mingguan aktifkan ratchet (%)       |
| `InpMaxRugiMingguPct`  | 6.0     | Batas rugi mingguan -> halt hingga Senin (%)      |
| `InpMagicNumber`       | 91207   | Magic Number EA untuk identifikasi posisi         |
| `InpSlippagePoints`    | 10      | Slippage maksimal untuk OrderSend (points)        |

## Catatan MQL4-Specific

1. **`MODE_MARGINREQUIRED`** menghitung margin pada harga current broker, tidak pada entryPrice spesifik seperti `OrderCalcMargin()` di MQL5. Pada EA MQL4 ini, perbedaan harga antara current dan entryPrice sangat kecil (dalam orde spread), sehingga tidak material untuk plafon 30% Free Margin.

2. **`TimeDayOfWeek()`** di MQL4 return int (0=Sunday, 1=Monday, ..., 6=Saturday). Berbeda dengan MQL5 yang menggunakan `MqlDateTime` struct.

3. **`OrderSend()` di MQL4 synchronous** - return ticket langsung jika sukses, atau -1 jika gagal (cek `GetLastError()`). Tidak ada async retry seperti MQL5.

4. **`OrderCommission()` di MQL4 biasanya return nilai negatif** (sudah dikurangi dari profit), sehingga `GetSelectedNetProfit()` langsung menjumlahkan ketiganya: `OrderProfit() + OrderSwap() + OrderCommission()`.

5. **`OrdersTotal()` di MQL4 menghitung pending orders juga**, sehingga filter `OP_BUY` dan `OP_SELL` wajib (lihat `RefreshOpenPosition()`).

6. **Header guard identik** dengan versi MQL5 - kedua versi bisa berada di folder Include yang berbeda tanpa konflik.

## Disclaimer Risiko

**Tidak ada rumus matematis yang menjamin profit 100% setiap minggu tanpa risiko.**
Pasar finansial memiliki elemen acak dan fat-tail event yang tak terduga. Sistem ini memaksimalkan konsistensi pertumbuhan mingguan dan menutup celah zero-ruin, tetapi tetap tunduk pada risiko pasar. Uji di akun demo minimal 3 bulan sebelum live trading.
