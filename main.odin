// main.odin
package main

import "base:runtime"
import "core:c"
import "core:encoding/json"
import "core:fmt"
import buy_vs_rent "src/buy-vs-rent"
import "src/buy-vs-rent/history_generation"
import "src/buy-vs-rent/portfolio"
import ui "webui"
import "core:strings"
import "core:math"


TOTAL_MONTHS :: history_generation.TOTAL_BATCHES * history_generation.BATCH_SIZE

simulationResults :: struct {
	buy:  portfolio.Portfolio,
	rent: portfolio.Portfolio,
}

simulationContext :: struct {
	ts:      history_generation.TimeSeries,
	config:  buy_vs_rent.SimulationConfig,
	results: simulationResults,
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

runSimulation :: proc "c" (e: ^ui.Event) {
	context = runtime.default_context()

	simContext := cast(^simulationContext)ui.get_context(e)
	if simContext == nil {
		fmt.println("Simulation context is not initialized")
		return
	}


	configFetchedJSON, err := ui.get_arg(string, e, 0)
	useCachedScenarios, err2 := ui.get_arg(bool, e, 1)

	if err != nil || err2 != nil {
		fmt.println("Error fetching simulation config:", err, err2)
		return
	}

	old_ccy := simContext.config.ccy

	err_ := json.unmarshal_string(configFetchedJSON, &simContext.config)
	if err_ != nil {
		fmt.println("Error parsing simulation config JSON:", err_)
		return
	}

	// Check if we need to generate new scenarios
	if (old_ccy != simContext.config.ccy) || (useCachedScenarios == false) {
		fmt.println("Generating new scenarios...")
		newTS := history_generation.generateTimeSeries(simContext.config.ccy)
		simContext.ts = newTS
		fmt.println("New scenarios generated for currency:", simContext.config.ccy)
	}

	// Run the simulation
	fmt.println("Simulate Buyer...")
	portf_buy := portfolio.simulateBuy(
		simContext.config.housePrice,
		simContext.config.downPayment,
		simContext.config.mortgageDurationMonths,
		simContext.config.housingCost,
		simContext.config.mortgageInterest,
		simContext.config.salary,
		simContext.config.salaryGrowth,
		simContext.config.equityAllocation,
		&simContext.ts,
	)

	initialCash :=
		simContext.config.downPayment + simContext.config.housePrice * simContext.config.transactionCost
	fmt.println("Simulate Renter...")
	portf_rent := portfolio.simulateRent(
		simContext.config.rent,
		simContext.config.salary,
		initialCash,
		simContext.config.salaryGrowth,
		simContext.config.equityAllocation,
		&simContext.ts,
	)
	fmt.println("Simulation completed!")

	simContext.results.buy = portf_buy
	simContext.results.rent = portf_rent

	ChartResults :: struct {
		buy_average:  []f32,
		rent_average: []f32,
	}


	buy_average := make([]f32, TOTAL_MONTHS)
	rent_average := make([]f32, TOTAL_MONTHS)

	for month in 0..<TOTAL_MONTHS {
		sum_buy: f32 = 0
		sum_rent: f32 = 0

		start := month * history_generation.NUMBER_OF_SERIES
		end := start + history_generation.NUMBER_OF_SERIES

		buy_average[month] = mean(portf_buy.netWorth[month *
			portf_buy.numberOfSeries:(month + 1) *
			portf_buy.numberOfSeries])

		rent_average[month] = mean(portf_rent.netWorth[month *
			portf_rent.numberOfSeries:(month + 1) *
			portf_rent.numberOfSeries])

	}

	chart_results := ChartResults{
		buy_average = buy_average,
		rent_average = rent_average,
	}

	json_bytes, err3 := json.marshal(chart_results)
	if err3 != nil {
		fmt.println("Failed to serialize chart results:", err3)
		return
	}

	json_str := cast(string)json_bytes
	json_cstr := strings.clone_to_cstring(json_str)

	ui.return_string(e, json_cstr)
}

main :: proc() {
	my_window: c.size_t = ui.new_window()
	defer ui.clean()

	simContext := new(simulationContext)
	defer free(simContext)

	ui.set_root_folder(my_window, "html/")

	ui.bind(my_window, "runSimulation", runSimulation)
	ui.set_context(my_window, "runSimulation", simContext)

	ui.show(my_window, "index.html")

	ui.wait()
}
