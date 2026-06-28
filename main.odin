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


TOTAL_MONTHS :: history_generation.TOTAL_BATCHES * history_generation.BATCH_SIZE

simulationData :: struct {
	ts:     ^history_generation.TimeSeries,
	config: ^buy_vs_rent.SimulationConfig,
}

simulationResults :: struct {
	buy:  ^portfolio.Portfolio,
	rent: ^portfolio.Portfolio,
}

runSimulation :: proc "c" (e: ^ui.Event) {
	context = runtime.default_context()
	simData := cast(^simulationData)ui.get_context(e)
	simResults := cast(^simulationResults)ui.get_context(e)

	configFetchedJSON, err := ui.get_arg(string, e, 0)
	useCachedScenarios, err2 := ui.get_arg(bool, e, 1)

	if err != nil || err2 != nil {
		fmt.println("Error fetching simulation config:", err, err2)
		return
	}

	old_ccy := simData.config.ccy

	err_ := json.unmarshal_string(configFetchedJSON, simData.config)
	if err_ != nil {
		fmt.println("Error parsing simulation config JSON:", err_)
		return
	}

	// Check if we need to generate new scenarios
	if (old_ccy != simData.config.ccy) || (useCachedScenarios == false) || (simData.ts == nil) {
		fmt.println("Generating new scenarios...")
		newTS := history_generation.generateTimeSeries(simData.config.ccy)
		if simData.ts == nil {
			simData.ts = new(history_generation.TimeSeries)
		}
		simData.ts^ = newTS
		fmt.println("New scenarios generated for currency:", simData.config.ccy)
	}

	// Run the simulation
	fmt.println("Simulate Buyer...")
	portf_buy := portfolio.simulateBuy(
		simData.config.housePrice,
		simData.config.downPayment,
		simData.config.mortgageDurationMonths,
		simData.config.housingCost,
		simData.config.mortgageInterest,
		simData.config.salary,
		simData.config.salaryGrowth,
		simData.config.equityAllocation,
		simData.ts,
	)

	initialCash :=
		simData.config.downPayment + simData.config.housePrice * simData.config.transactionCost
	fmt.println("Simulate Renter...")
	portf_rent := portfolio.simulateRent(
		simData.config.rent,
		simData.config.salary,
		initialCash,
		simData.config.salaryGrowth,
		simData.config.equityAllocation,
		simData.ts,
	)
	fmt.println("Simulation completed!")

	simResults.buy^ = portf_buy
	simResults.rent^ = portf_rent

}

main :: proc() {
	my_window: c.size_t = ui.new_window()
	defer ui.clean()

	simData := new(simulationData)
	defer free(simData)
	simResults := new(simulationResults)
	defer free(simResults)

	ui.set_root_folder(my_window, "html/")


	ui.bind(my_window, "runSimulation", runSimulation)
	ui.set_context(my_window, "runSimulation", simData)
	ui.set_context(my_window, "runSimulation", simResults)

	ui.show(my_window, "index.html")

	ui.wait()
}
