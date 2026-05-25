package history_generation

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