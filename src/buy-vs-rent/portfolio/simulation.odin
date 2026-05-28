package portfolio

import "../history_generation"
import "core:math"

// General portfolio simulation. It assumes that the first raw has been already initialized
simulatePortfolio :: proc(portf: ^Portfolio, ts: ^history_generation.TimeSeries) {

	numberOfSeries := portf.numberOfSeries
	totalMonths := portf.totalMonths
	monthlyIR := portf.mortgageInterest / 12

	for scenario in 0 ..< numberOfSeries {
		for month in 1 ..< totalMonths {
			iold := scenario + (month - 1) * numberOfSeries
			inew := scenario + month * numberOfSeries

			//Compute monthly payments and incomes
			interestPaid := portf.debt[iold] * monthlyIR
			savings :=
				(portf.salary[iold] - portf.mortgagePayment[iold] - portf.housingCosts[iold])
			newEquity := portf.equity[iold] * (1 + ts.equity[iold])
			newBond := portf.bonds[iold] * (1 + ts.bonds[iold])
			newInvestment := newEquity + newBond + savings

			//Update assets and liabilities
			portf.realEstate[inew] = (portf.realEstate[iold] * (1 + ts.realEstate[iold]))
			portf.debt[inew] = (portf.debt[iold] - portf.mortgagePayment[iold] + interestPaid)
			portf.equity[inew] = newInvestment * portf.equityAllocation
			portf.bonds[inew] = newInvestment * (1 - portf.equityAllocation)

			// Update Net Worth
			portf.netWorth[inew] =
				(portf.realEstate[inew] +
					portf.equity[inew] +
					portf.bonds[inew] +
					-portf.debt[inew])

			// Update payments and salary
			portf.salary[inew] = portf.salary[iold] * (1 + portf.salaryGrowth / 12)
			portf.housingCosts[inew] = (portf.housingCosts[iold] * (1 + ts.inflation[iold]))

			// Update mortgage duration
			if portf.mortgageDurationMonths[iold] > 0 {
				portf.mortgageDurationMonths[inew] = portf.mortgageDurationMonths[iold] - 1
                portf.mortgagePayment[inew] = portf.mortgagePayment[iold]
			} else {
				portf.mortgagePayment[inew] = 0
			}
		}
	}
}

//Simulation of the net worth of a buyer.
simulateBuy :: proc(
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

	initialDebt := housePrice - downPayment
	monthlyIR := mortgageInterest / 12
	mortgagePayment :=
		(initialDebt *
			monthlyIR *
			math.pow(1 + monthlyIR, f32(mortgageDurationMonths)) /
			(math.pow(1 + monthlyIR, f32(mortgageDurationMonths)) - 1))

	totalSize := totalMonths * numberOfSeries
	portf.equity = make([]f32, totalSize)
	portf.bonds = make([]f32, totalSize)
	portf.debt = make([]f32, totalSize)
	portf.housingCosts = make([]f32, totalSize)
	portf.mortgageDurationMonths = make([]int, totalSize)
	portf.netWorth = make([]f32, totalSize)
	portf.realEstate = make([]f32, totalSize)
	portf.salary = make([]f32, totalSize)
	portf.mortgagePayment = make([]f32, totalSize)

	//first month initialisation
	for scenario in 0 ..< numberOfSeries {
		portf.realEstate[scenario] = housePrice
		portf.debt[scenario] = housePrice - downPayment
		portf.mortgageDurationMonths[scenario] = mortgageDurationMonths
		portf.salary[scenario] = salary
		portf.housingCosts[scenario] = housingCost
		portf.equity[scenario] = 0.
		portf.bonds[scenario] = 0.
		portf.netWorth[scenario] = downPayment
		portf.mortgagePayment[scenario] = mortgagePayment
    }

	simulatePortfolio(&portf, historicalData)

	return portf

}

//Simulation of the net worth of a tenant
simulateRent :: proc(
	rent: f32,
	salary: f32,
	initialCash: f32,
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

	portf.mortgageInterest = 0.
	portf.salaryGrowth = salaryGrowth
	portf.equityAllocation = equityAllocation

	totalSize := totalMonths * numberOfSeries
	portf.equity = make([]f32, totalSize)
	portf.bonds = make([]f32, totalSize)
	portf.debt = make([]f32, totalSize)
	portf.housingCosts = make([]f32, totalSize)
	portf.mortgageDurationMonths = make([]int, totalSize)
	portf.netWorth = make([]f32, totalSize)
	portf.realEstate = make([]f32, totalSize)
	portf.salary = make([]f32, totalSize)
	portf.mortgagePayment = make([]f32, totalSize)

	//first month initialisation
	for scenario in 0 ..< numberOfSeries {
		portf.realEstate[scenario] = 0.
		portf.debt[scenario] = 0.
		portf.mortgageDurationMonths[scenario] = 0
		portf.salary[scenario] = salary
		portf.housingCosts[scenario] = rent
		portf.equity[scenario] = initialCash * equityAllocation
		portf.bonds[scenario] = initialCash * (1 - equityAllocation)
		portf.netWorth[scenario] = initialCash
		portf.mortgagePayment[scenario] = 0
	}

	simulatePortfolio(&portf, historicalData)

	return portf
}
