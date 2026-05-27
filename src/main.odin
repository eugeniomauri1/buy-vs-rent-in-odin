package main

import "core:fmt"
import "history_generation"
import "portfolio"

main :: proc() {

	CCY :: "EUR"

	SALARY :: 3_000 //Monthly salary
	SALARY_GROWTH :: 0.05 //annual growth
	EQUITY_ALLOCATION :: 0.6

	HOUSE_PRICE :: 500_000
	HOUSING_COST :: 100 // Monthly cost for maintaining the owned house
	DOWNPAYMENT :: 100_000
	MORTGAGE_INTEREST :: 0.035
	MORTGAGE_DURATION_MONTHS :: 240

	RENT :: 1_500
	INITIAL_CASH :: DOWNPAYMENT

	fmt.println("Creating TimeSeries...")
	ts := history_generation.generateTimeSeries(CCY)

	fmt.println("Simulating Buy...")
	portf_buy := portfolio.simulateBuy(
		HOUSE_PRICE,
		DOWNPAYMENT,
		MORTGAGE_DURATION_MONTHS,
		HOUSING_COST,
		MORTGAGE_INTEREST,
		SALARY,
		SALARY_GROWTH,
		EQUITY_ALLOCATION,
		&ts,
	)
	fmt.println("Simulating Rent...")
	portf_rent := portfolio.simulateRent(
		RENT,
		SALARY,
		INITIAL_CASH,
		SALARY_GROWTH,
		EQUITY_ALLOCATION,
		&ts,
	)

	fmt.println("Saving Buy...", len(portf_buy.netWorth))
	is_saved_buy := portfolio.savePortfolioAsBinary(portf_buy.netWorth , "output/buy.bin")
	fmt.println("Saving Rent...", len(portf_buy.netWorth))
	is_saved_rent := portfolio.savePortfolioAsBinary(portf_rent.netWorth, "output/rent.bin")
    fmt.println(is_saved_buy, is_saved_rent)

}
