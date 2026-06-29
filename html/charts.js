let netWorthChart = null;

function initializeChart() {

    const ctx = document
        .getElementById("netWorthChart")
        .getContext("2d");

    netWorthChart = new Chart(ctx, {
        type: "line",

        data: {
            labels: [],
            datasets: [
                {
                    label: "Buyer",
                    data: []
                },
                {
                    label: "Renter",
                    data: []
                }
            ]
        },

        options: {
            responsive: true,
            animation: {
                duration: 1000
            }
        }
    });
}

function updateChart(results) {

    // Create chart only once
    if (netWorthChart === null) {
        initializeChart();
    }

    const months = Array.from(
        { length: results.buy_average.length },
        (_, i) => i
    );

    netWorthChart.data.labels = months;

    netWorthChart.data.datasets[0].data =
        results.buy_average;

    netWorthChart.data.datasets[1].data =
        results.rent_average;

    netWorthChart.update();
}