function getSimulationConfig() {
    console.log("Fetching simulation config...");

    return {
        config: {
            ccy: document.getElementById("ccy").value,

            salary: Number(document.getElementById("salary").value),
            salaryGrowth: Number(document.getElementById("salaryGrowth").value),
            equityAllocation: Number(document.getElementById("equityAllocation").value),

            housePrice: Number(document.getElementById("housePrice").value),
            housingCost: Number(document.getElementById("housingCost").value),
            downPayment: Number(document.getElementById("downPayment").value),
            transactionCost: Number(document.getElementById("transactionCost").value),
            mortgageInterest: Number(document.getElementById("mortgageInterest").value),
            mortgageDurationMonths: Number(document.getElementById("mortgageDurationMonths").value),

            rent: Number(document.getElementById("rent").value)
        },

        useCachedScenarios: document.getElementById("useCachedScenarios").checked
    };
}

document.getElementById("simulatePortfolios").addEventListener("click", () => {
    const { config, useCachedScenarios } = getSimulationConfig();

    webui.call(
        "printSimulationConfig",
        JSON.stringify(config),
        useCachedScenarios
    );
});