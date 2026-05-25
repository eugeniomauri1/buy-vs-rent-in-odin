package history_generation

import "core:fmt"
import "core:math/rand"


generateTimeSeries :: proc(ccy: string) -> TimeSeries {

    dividendYield, ok := DIVIDEND_YIELDS[ccy]

    if !ok {
        fmt.println("Currency not found:", ccy)
        return TimeSeries{}
    }

    filename := fmt.aprintf("data/%s.csv", ccy)

    historical, ok_ := loadHistoricalData(filename)

    if !ok_ {
        fmt.println("Could not load historical data for currency:", ccy)
        return TimeSeries{}
    }

    historicalLength := len(historical)

    // Cyclic extension
    extended := make([]HistoricalRow, 2 * historicalLength)

    copy(extended[0:historicalLength], historical)
    copy(extended[historicalLength:], historical)

    ts: TimeSeries

    ts.currency = ccy
    ts.dividendYield = f32(dividendYield)

    ts.totalMonths = BATCH_SIZE * TOTAL_BATCHES
    ts.numberOfSeries = NUMBER_OF_SERIES

    totalSize := ts.totalMonths * ts.numberOfSeries

    ts.inflation = make([]f32, totalSize)
    ts.bonds = make([]f32, totalSize)
    ts.realEstate = make([]f32, totalSize)
    ts.equity = make([]f32, totalSize)

    for scenario in 0..<ts.numberOfSeries {

        writeOffset := 0

        for batch in 0..<TOTAL_BATCHES {

            start := rand.int_max(historicalLength)

            for k in 0..<BATCH_SIZE {

                row := extended[start + k]

                month := writeOffset + k

                idx := scenario + month * ts.numberOfSeries

                ts.inflation[idx] = row.inflation
                ts.bonds[idx] = row.bonds
                ts.realEstate[idx] = row.realEstate
                ts.equity[idx] = row.equity + ts.dividendYield / 12.0
            }

            writeOffset += BATCH_SIZE
        }
    }

    return ts
}