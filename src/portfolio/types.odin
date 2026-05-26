package portfolio

Portfolio :: struct {
    realEstate: []f32,
    bonds: []f32,
    equity: []f32,
    debt: []f32,
    netWorth: []f32,

    salary: []f32,
    salaryGrowth: f32,
    mortgageInterest: f32,
    mortgageDurationMonths: []int,
    housingCosts: []f32,
    mortgagePayment: []f32,
    equityAllocation: f32,

    totalMonths: int,
    numberOfSeries: int,

    currency: string,

}