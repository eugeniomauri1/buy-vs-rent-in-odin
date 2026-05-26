package main

import "core:fmt"
import "history_generation"
import "portfolio"

main :: proc() {

    currencies := []string{"EUR", "USD", "GBP"}



    for ccy in currencies {
        ts := history_generation.generateTimeSeries(ccy)
        fmt.println("Currency:", ccy)
        fmt.println("Months:", ts.totalMonths)
        fmt.println("Mean inflation sample:", ts.inflation[0])
    }

    ts := history_generation.generateTimeSeries("EUR")
    portf := portfolio.simulateBuyer(0,0,0,0,0,0,0,&ts)
    fmt.println(portf.numberOfSeries)



}