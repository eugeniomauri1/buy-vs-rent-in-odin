package buy_vs_rent

import "core:encoding/json"
import "core:fmt"
import "core:io"
import "core:math"
import "core:os"
import "core:text/table"
import "history_generation"
import "portfolio"

SimulationConfig :: struct {
	ccy:                    string,
	salary:                 f32,
	salaryGrowth:           f32, // annual salary growth
	equityAllocation:       f32, // percentage of the investable amount allocated to equity (rest goes to bonds)
	housePrice:             f32,
	housingCost:            f32, // monthly cost of owning the house (maintenance, property tax, etc.)
	downPayment:            f32,
	transactionCost:        f32, // percentage of the house price paid as transaction cost when buying
	mortgageInterest:       f32, // annual mortgage interest rate
	mortgageDurationMonths: int,
	rent:                   f32,
}

loadConfig :: proc(path: string) -> (SimulationConfig, bool) {

	data, err := os.read_entire_file_from_path(path, context.allocator)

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

mean :: proc(arr: []f32) -> f32 {
	sum := f32(0)
	for i in 0 ..< len(arr) {
		sum += arr[i]
	}
	return sum / f32(len(arr))
}

std :: proc(arr: []f32) -> f32 {
	m := mean(arr)
	sum := f32(0)
	for i in 0 ..< len(arr) {
		sum += (arr[i] - m) * (arr[i] - m)
	}
	return math.sqrt(sum / f32(len(arr)))
}

main :: proc() {

	configPath := "data/defaultConfig.json"

	args := os.args

	for i in 0 ..< len(args) - 1 {

		if args[i] == "--config" {
			configPath = args[i + 1]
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


	years := []int{1, 5, 10, 15, 20, 30, 50}

	fmt.println("\nMean net worth snapshots (", config.ccy, ")\n")

	stdout := table.stdio_writer()

	tbl := table.init(&table.Table{})
	defer table.destroy(tbl)

	table.header(tbl, "Year", "Buyer Mean Net Worth", "Tenant Mean Net Worth")

	for year in years {
		month := year * 12
		if month < portf_buy.totalMonths {

			buy_slice := portf_buy.netWorth[month *
			portf_buy.numberOfSeries:(month + 1) *
			portf_buy.numberOfSeries]

			rent_slice := portf_rent.netWorth[month *
			portf_rent.numberOfSeries:(month + 1) *
			portf_rent.numberOfSeries]

			buy_mean := mean(buy_slice)
			buy_std := std(buy_slice)

			rent_mean := mean(rent_slice)
			rent_std := std(rent_slice)

			table.row(
				tbl,
				table.format(tbl, "%d", year),
				table.format(tbl, "%.0f (± %.0f)", buy_mean, buy_std / 2),
				table.format(tbl, "%.0f (± %.0f)", rent_mean, rent_std / 2),
			)
		}
	}
	table.write_plain_table(stdout, tbl)


	fmt.println("\nSaving Binary files for Buyer...")
	portfolio.savePortfolioAsBinary(portf_buy.netWorth, "output/buyNetWorth.bin")
	portfolio.savePortfolioAsBinary(portf_buy.realEstate, "output/buyRealEstate.bin")
	portfolio.savePortfolioAsBinary(portf_buy.debt, "output/buyDebt.bin")
	portfolio.savePortfolioAsBinary(portf_buy.mortgagePayment, "output/buyMortgage.bin")
	portfolio.savePortfolioAsBinary(portf_buy.housingCosts, "output/buyHousing.bin")
	portfolio.savePortfolioAsBinary(
		sum_array(portf_buy.equity, portf_buy.bonds),
		"output/buyMarket.bin",
	)
	fmt.println("Saving Binary files for Tenant...")
	portfolio.savePortfolioAsBinary(portf_rent.netWorth, "output/rentNetWorth.bin")
	portfolio.savePortfolioAsBinary(portf_rent.realEstate, "output/rentRealEstate.bin")
	portfolio.savePortfolioAsBinary(portf_rent.debt, "output/rentDebt.bin")
	portfolio.savePortfolioAsBinary(portf_rent.mortgagePayment, "output/rentMortgage.bin")
	portfolio.savePortfolioAsBinary(portf_rent.housingCosts, "output/rentHousing.bin")
	portfolio.savePortfolioAsBinary(
		sum_array(portf_rent.equity, portf_rent.bonds),
		"output/rentMarket.bin",
	)

	fmt.println("\nSimulation completed successfully!\n")

}
