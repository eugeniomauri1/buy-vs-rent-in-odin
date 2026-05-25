package history_generation

import "core:encoding/csv"
import "core:fmt"
import "core:os"
import "core:strconv"

loadHistoricalData :: proc(filename: string) -> ([]HistoricalRow, bool) {

    csv_data, err := os.read_entire_file_from_path(filename, context.allocator)

    if err != nil {
        fmt.println("Failed to open file:", filename)
        return nil, false
    }

    defer delete(csv_data, context.allocator)

    reader: csv.Reader
    reader.trim_leading_space = true
    reader.reuse_record = true
    reader.reuse_record_buffer = true

    defer csv.reader_destroy(&reader)

    csv.reader_init_with_string(&reader, string(csv_data))

    rows := make([dynamic]HistoricalRow)

    first := true

    for record, iter in csv.iterator_next(&reader) {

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

    return rows[:], true
}
