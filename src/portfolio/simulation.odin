package portfolio

import "../history_generation"

simulateBuyer :: proc(
	housePrice: f32,
	downPayment: f32,
	mortgageDurationMonths: int,
	housingCost: f32,
	mortgageInterest: f32,
	salary: f32,
	salaryGrowth: f32,
	equityAllocation: f32,
	historicalData: ^history_generation.TimeSeries,
) -> Portfolio {

	totalMonths := historicalData.totalMonths + 1
	numberOfSeries := historicalData.numberOfSeries
	currency := historicalData.currency

	portf: Portfolio
	portf.currency = currency
	portf.totalMonths = totalMonths
	portf.numberOfSeries = numberOfSeries

	portf.mortgageInterest = mortgageInterest
	portf.salaryGrowth = salaryGrowth
	portf.equityAllocation = equityAllocation

	for scenario in 0 ..< numberOfSeries {
		for month in 0 ..< totalMonths + 1 {
			if month == 0 {
				portf.realEstate[scenario] = housePrice
				portf.debt[scenario] = housePrice - downPayment
				portf.mortgageDurationMonths[scenario] = mortgageDurationMonths
				portf.salary[scenario] = salary
				portf.housingCosts[scenario] = housingCost
				portf.equity[scenario] = 0.
				portf.bonds[scenario] = 0.
				portf.netWorth[scenario] = downPayment
			}


		}
	}


	return portf

}

simulateRenter :: proc(
	rent: f32,
	salary: f32,
	salaryGrowth: f32,
	equityAllocation: f32,
	historicalData: ^history_generation.TimeSeries,
) -> Portfolio {

	totalMonths := historicalData.totalMonths
	numberOfSeries := historicalData.numberOfSeries
	currency := historicalData.currency

	portf: Portfolio
	portf.currency = currency
	portf.totalMonths = totalMonths
	portf.numberOfSeries = numberOfSeries

	return portf


}
