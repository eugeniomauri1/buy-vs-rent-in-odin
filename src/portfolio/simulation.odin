package portfolio

import "../history_generation"
import "core:math"

//Simulation of the net worth of a house buyer.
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

	portf : Portfolio
	portf.currency = currency
	portf.totalMonths = totalMonths
	portf.numberOfSeries = numberOfSeries

	portf.mortgageInterest = mortgageInterest
	portf.salaryGrowth = salaryGrowth
	portf.equityAllocation = equityAllocation

    initialDebt := housePrice - downPayment
    monthlyIR := mortgageInterest/12
    mortgagePayment := (
        initialDebt * 
        monthlyIR * 
        math.pow(1+monthlyIR, f32(mortgageDurationMonths)) /
        (
            math.pow(1+monthlyIR, f32(mortgageDurationMonths)) -1 
        ) 
    )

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

	for scenario in 0 ..< numberOfSeries {
		for month in 0 ..< totalMonths {
			if month == 0 {
                //first month initialisation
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
            else
            {   
                iold := scenario + (month-1) * numberOfSeries
                inew := scenario + month * numberOfSeries
                interestPaid := portf.debt[iold] * monthlyIR
                savings := (
                    portf.salary[iold] +
                    - portf.mortgagePayment[iold] + 
                    - portf.housingCosts[iold]
                )
                newEquity := portf.equity[iold] * (1 + historicalData.equity[iold])
                newBond := portf.bonds[iold] * (1 + historicalData.bonds[iold])
                newInvestment := newEquity + newBond + savings 

                portf.realEstate[inew] = (
                    portf.realEstate[iold] * 
                    (1 + historicalData.realEstate[iold])
                )
                portf.debt[inew] =( 
                    portf.debt[iold] +
                    - portf.mortgagePayment[iold] +
                    + interestPaid
                )
                portf.equity[inew] = newInvestment * equityAllocation
                portf.bonds[inew] = newInvestment * (1-equityAllocation)
                portf.netWorth[inew] = (
                    portf.realEstate[inew] + 
                    portf.equity[inew] +
                    portf.bonds[inew] +
                    - portf.debt[inew]  
                )

                portf.salary[inew] = portf.salary[iold] * (1 + salaryGrowth/12 )
                portf.housingCosts[inew] = (
                    portf.housingCosts[iold] *
                    (1+historicalData.inflation[iold])
                )
                portf.mortgageDurationMonths[inew] = portf.mortgageDurationMonths[inew] - 1
                if portf.mortgageDurationMonths[inew] == 0 {
                    portf.mortgagePayment[inew] = 0
                }
                else {
                    portf.mortgagePayment[inew] = portf.mortgagePayment[iold]
                }
            }
            if portf.netWorth[scenario + month * numberOfSeries] < 0. {
                break
            }

		}
	}


	return portf

}

//Simulation of the net worth of a tenant
simulateRenter :: proc(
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

	portf : Portfolio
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

    for scenario in 0 ..< numberOfSeries {
		for month in 0 ..< totalMonths {
			if month == 0 {
                //first month initialisation
				portf.realEstate[scenario] = 0.
				portf.debt[scenario] = 0.
				portf.mortgageDurationMonths[scenario] = 0
				portf.salary[scenario] = salary
				portf.housingCosts[scenario] = rent
				portf.equity[scenario] = initialCash * equityAllocation
				portf.bonds[scenario] = initialCash * (1-equityAllocation)
				portf.netWorth[scenario] = initialCash
                portf.mortgagePayment[scenario] = 0
			}
            else {
                iold := scenario + (month-1) * numberOfSeries
                inew := scenario + month * numberOfSeries
                savings := (
                    portf.salary[iold] + 
                    - portf.housingCosts[iold]
                )
                newEquity := portf.equity[iold] * (1 + historicalData.equity[iold])
                newBond := portf.bonds[iold] * (1 + historicalData.bonds[iold])
                newInvestment := newEquity + newBond + savings 

                portf.realEstate[inew] = 0.
                portf.debt[inew] = 0.
                portf.equity[inew] = newInvestment * equityAllocation
                portf.bonds[inew] = newInvestment * (1-equityAllocation)
                portf.netWorth[inew] = (
                    portf.realEstate[inew] + 
                    portf.equity[inew] +
                    portf.bonds[inew] +
                    - portf.debt[inew]  
                )

                portf.salary[inew] = portf.salary[iold] * (1 + salaryGrowth/12 )
                portf.housingCosts[inew] = (
                    portf.housingCosts[iold] *
                    (1+historicalData.inflation[iold])
                )
                portf.mortgageDurationMonths[inew] = 0
                portf.mortgagePayment[inew] = 0.
                
            }
            if portf.netWorth[scenario + month * numberOfSeries] < 0. {
                break
            }
        }
    }

	return portf
}
