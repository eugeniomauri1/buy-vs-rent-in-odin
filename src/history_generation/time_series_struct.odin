package history_generation

import "core:encoding/csv"
import "core:fmt"
import "core:os"
import "core:strconv"

TimeSeries :: struct {
    inflation: []f32,
    bonds: []f32,
    realEstate: []f32,
    equity: []f32,

    totalMonths: int,
    numberOfSeries: int,

    dividendYield: f32,
    currency: string,
}

HistoricalRow :: struct {
    inflation: f32,
    realEstate: f32,
    bonds: f32,
    equity: f32,
}

loadHistoricalData :: proc(filename: string) -> ([]HistoricalRow, bool) {

    data, err := os.read_entire_file(filename)

    if err != nil {
        fmt.println("Failed to read file:", filename)
        return nil, false
    }

    reader: csv.Reader
    csv.reader_init_bytes(&reader, data)

    defer csv.reader_destroy(&reader)

    rows := make([]HistoricalRow, 0, 1024)

    first := true

    for {
        record, ok := csv.reader_read(&reader)

        if !ok {
            break
        }

        // Skip header
        if first {
            first = false
            continue
        }

        inflation, _ := strconv.parse_f32(record[1])
        realEstate, _ := strconv.parse_f32(record[2])
        bonds, _ := strconv.parse_f32(record[3])
        equity, _ := strconv.parse_f32(record[4])

        row := HistoricalRow{
            inflation = inflation,
            realEstate = realEstate,
            bonds = bonds,
            equity = equity,
        }

        append(&rows, row)
    }

    return rows, true
}


createTimeSeries :: proc(ccy: string) -> TimeSeries {

    dividendYield, ok := DIVIDEND_YIELDS[ccy]

    if !ok {
        panic("Currency not found")
    }

    filename := "data/" + ccy + ".csv"

    historical, ok := loadHistoricalData(filename)

    if !ok {
        panic("Could not load historical data")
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

            start := rand.intn(historicalLength)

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