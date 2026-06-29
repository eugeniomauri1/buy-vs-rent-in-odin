function getSimulationConfig() {
    console.log("Fetching simulation config...");

    return {
        config: {
            ccy: document.getElementById("ccy").value,

            salary: Number(document.getElementById("salary").value),
            salaryGrowth: Number(document.getElementById("salaryGrowth").value)/100,
            equityAllocation: Number(document.getElementById("equityAllocation").value)/100,

            housePrice: Number(document.getElementById("housePrice").value),
            housingCost: Number(document.getElementById("housingCost").value),
            downPayment: Number(document.getElementById("downPayment").value),
            transactionCost: Number(document.getElementById("transactionCost").value)/100,
            mortgageInterest: Number(document.getElementById("mortgageInterest").value)/100,
            mortgageDurationMonths: Number(document.getElementById("mortgageDurationMonths").value),

            rent: Number(document.getElementById("rent").value)
        },

        useCachedScenarios: document.getElementById("useCachedScenarios").checked
    };
}

document.getElementById("simulatePortfolios").addEventListener("click", () => {
    buttonClicked();

});

async function buttonClicked() {
    const { config, useCachedScenarios } = getSimulationConfig();

    const result_json = await webui.runSimulation(
        JSON.stringify(config),
        useCachedScenarios
    );
    // print the result to the console for debugging
    console.log("Simulation result:", result_json);
    const results = JSON.parse(result_json);
    updateChart(results);
}