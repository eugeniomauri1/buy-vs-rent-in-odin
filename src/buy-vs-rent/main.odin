package main

import "core:fmt"
import "history_generation"
import "portfolio"

sum_array :: proc (a :[]f32, b:[]f32)->[]f32{
	
	if len(a)==len(b){
		l := len(a)
		res_ := a
		for i in 0..<len(a){
			res_[i] = a[i]+b[i]
		}
		return res_
	}
	else {
		return nil
	}
}

main :: proc() {

	CCY :: "EUR"

	SALARY :: 6_000 // Monthly salary
	SALARY_GROWTH :: 0.01 // annual growth
	EQUITY_ALLOCATION :: 0.98

	HOUSE_PRICE :: 600_000
	HOUSING_COST :: 250 // Monthly cost for maintaining the owned house
	DOWNPAYMENT :: 200_000
	TRANSACTION_COST :: 0.08 // Transaction cost as a percentage of the house price
	MORTGAGE_INTEREST :: 0.035
	MORTGAGE_DURATION_MONTHS :: 240

	RENT :: 1_800
	INITIAL_CASH :: DOWNPAYMENT + HOUSE_PRICE * TRANSACTION_COST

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

	fmt.println("Saving Buy...")
	portfolio.savePortfolioAsBinary(portf_buy.netWorth , "output/buyNetWorth.bin")
	portfolio.savePortfolioAsBinary(portf_buy.realEstate , "output/buyRealEstate.bin")
	portfolio.savePortfolioAsBinary(portf_buy.debt , "output/buyDebt.bin")
	portfolio.savePortfolioAsBinary(portf_buy.mortgagePayment , "output/buyMortgage.bin")
	portfolio.savePortfolioAsBinary(portf_buy.housingCosts , "output/buyHousing.bin")
	portfolio.savePortfolioAsBinary(sum_array(portf_buy.equity, portf_buy.bonds) , "output/buyMarket.bin")
	fmt.println("Saving Rent...")
	portfolio.savePortfolioAsBinary(portf_rent.netWorth, "output/rentNetWorth.bin")
	portfolio.savePortfolioAsBinary(portf_rent.realEstate , "output/rentRealEstate.bin")
	portfolio.savePortfolioAsBinary(portf_rent.debt, "output/rentDebt.bin")
	portfolio.savePortfolioAsBinary(portf_rent.mortgagePayment, "output/rentMortgage.bin")
	portfolio.savePortfolioAsBinary(portf_rent.housingCosts, "output/rentHousing.bin")
	portfolio.savePortfolioAsBinary(sum_array(portf_rent.equity, portf_rent.bonds) , "output/rentMarket.bin")



}
