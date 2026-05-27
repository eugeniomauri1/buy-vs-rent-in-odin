#+feature dynamic-literals
package portfolio

import "core:encoding/csv"
import "core:os"
import "core:fmt"

savePortfolioSimulation :: proc (portf: ^Portfolio, field: string, filename: string)->bool {

    fieldToWrite := map[string][]f32 {
        "netWorth" = portf.netWorth,
        "salary" = portf.salary
    }
    
    file, err := os.create(filename)

    if err != nil {
        fmt.println("Could not create file:", filename)
        return false
    }

    defer os.close(file)

    writer: csv.Writer
    csv.writer_init(&writer, os.to_stream(file))

    defer csv.writer_flush(&writer)
    numberOfSeries := portf.numberOfSeries
    totalMonths := portf.totalMonths

    // Optional header
    {
        header := make([]string, numberOfSeries)

        for scenario in 0..<numberOfSeries {
            header[scenario] = fmt.aprintf(
                "scenario_%d",
                scenario,
            )
        }

        csv.write(&writer, header)
    }

    // Data rows
    for month in 0..<totalMonths {

        row := make([]string, numberOfSeries)

        for scenario in 0..<numberOfSeries {

            idx := scenario + month * numberOfSeries

            row[scenario] = fmt.aprintf(
                "%f",
                fieldToWrite[field][idx],
            )
        }

        csv.write(&writer, row)
    }

    return true
}
