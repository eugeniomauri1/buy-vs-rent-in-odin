package main

import "history_generation"
import "portfolio"
import "core:encoding/json"
import "core:fmt"
import "core:os"

SimulationConfig :: struct {
    ccy: string,

    salary: f32,
    salaryGrowth: f32,
    equityAllocation: f32,

    housePrice: f32,
    housingCost: f32,
    downPayment: f32,
    transactionCost: f32,

    mortgageInterest: f32,
    mortgageDurationMonths: int,

    rent: f32,
}

loadConfig :: proc(path: string) -> (SimulationConfig, bool) {

    data, err := os.read_entire_file_from_path(
        path,
        context.allocator,
    )

    if err != nil {
        fmt.println("Could not read config:", path)
        return {}, false
    }

    defer delete(data)

    cfg: SimulationConfig

    err_ := json.unmarshal(data, &cfg)

    if err_ != nil {
        fmt.println("Could not parse JSON")
        return {}, false
    }

    return cfg, true
}

sum_array :: proc(a: []f32, b: []f32) -> []f32 {

	if len(a) == len(b) {
		l := len(a)
		res_ := a
		for i in 0 ..< len(a) {
			res_[i] = a[i] + b[i]
		}
		return res_
	} else {
		return nil
	}
}

main :: proc() {

	configPath := "data/defaultConfig.json"

	args := os.args

    for i in 0..<len(args)-1 {

        if args[i] == "--config" {
            configPath = args[i+1]
        }
    }

	config, ok := loadConfig(configPath)

    if !ok {
        return
    }

	initialCash := config.downPayment + config.housePrice * config.transactionCost

	fmt.println("*******************************************************")
	fmt.println("*                                                     *")
	fmt.println("*          BUY VS RENT SIMULATION IN ODIN             *")
	fmt.println("*                                                     *")
	fmt.println("*******************************************************\n")

	fmt.println("Parameters for simulation:\n")
	fmt.println("-> Currency:", config.ccy, "\n")
	fmt.println("-> Buyer params:")
	fmt.println("   - House price:", config.housePrice)
	fmt.println("   - Down payment:", config.downPayment)
	fmt.println("   - Mortgage duration (months):", config.mortgageDurationMonths)
	fmt.println("   - Housing cost:", config.housingCost)
	fmt.println("   - Mortgage interest:", config.mortgageInterest)
	fmt.println("\n-> Tenant params:\n")
	fmt.println("   - Rent:", config.rent)
	fmt.println("   - Initial cash:", initialCash)
	fmt.println("\n-> Shared params:\n")
	fmt.println("   - Salary:", config.salary)
	fmt.println("   - Salary growth:", config.salaryGrowth)
	fmt.println("   - Equity allocation:", config.equityAllocation)

	fmt.println("\nCreating TimeSeries...")
	ts := history_generation.generateTimeSeries(config.ccy)

	fmt.println("Simulating Buy...")
	portf_buy := portfolio.simulateBuy(
		config.housePrice,
		config.downPayment,
		config.mortgageDurationMonths,
		config.housingCost,
		config.mortgageInterest,
		config.salary,
		config.salaryGrowth,
		config.equityAllocation,
		&ts,
	)
	fmt.println("Simulating Rent...")
	portf_rent := portfolio.simulateRent(
		config.rent,
		config.salary,
		initialCash,
		config.salaryGrowth,
		config.equityAllocation,
		&ts,
	)

	fmt.println("Saving Buy...")
	portfolio.savePortfolioAsBinary(portf_buy.netWorth, "output/buyNetWorth.bin")
	portfolio.savePortfolioAsBinary(portf_buy.realEstate, "output/buyRealEstate.bin")
	portfolio.savePortfolioAsBinary(portf_buy.debt, "output/buyDebt.bin")
	portfolio.savePortfolioAsBinary(portf_buy.mortgagePayment, "output/buyMortgage.bin")
	portfolio.savePortfolioAsBinary(portf_buy.housingCosts, "output/buyHousing.bin")
	portfolio.savePortfolioAsBinary(
		sum_array(portf_buy.equity, portf_buy.bonds),
		"output/buyMarket.bin",
	)
	fmt.println("Saving Rent...")
	portfolio.savePortfolioAsBinary(portf_rent.netWorth, "output/rentNetWorth.bin")
	portfolio.savePortfolioAsBinary(portf_rent.realEstate, "output/rentRealEstate.bin")
	portfolio.savePortfolioAsBinary(portf_rent.debt, "output/rentDebt.bin")
	portfolio.savePortfolioAsBinary(portf_rent.mortgagePayment, "output/rentMortgage.bin")
	portfolio.savePortfolioAsBinary(portf_rent.housingCosts, "output/rentHousing.bin")
	portfolio.savePortfolioAsBinary(
		sum_array(portf_rent.equity, portf_rent.bonds),
		"output/rentMarket.bin",
	)


}
