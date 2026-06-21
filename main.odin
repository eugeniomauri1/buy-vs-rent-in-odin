// main.odin
package main

import ui "webui"
import "core:fmt"
import "base:runtime"
import "core:c"
import "core:encoding/json"
import buy_vs_rent "src/buy-vs-rent"
import "src/buy-vs-rent/history_generation"
import "src/buy-vs-rent/portfolio"

printSimulationConfig :: proc "c" (e: ^ui.Event) {
    context = runtime.default_context()

    ts := cast(^history_generation.TimeSeries)ui.get_context(e)
    config := cast(^buy_vs_rent.SimulationConfig)ui.get_context(e)

    configFetchedJSON , err := ui.get_arg(string,e,0)
    useCachedScenarios , err2 := ui.get_arg(bool,e,1)

    if err != nil || err2 != nil {
        fmt.println("Error fetching simulation config:", err, err2)
        return
    }

    old_ccy := config.ccy

    err_ := json.unmarshal_string(configFetchedJSON, config)
    if err_ != nil {
        fmt.println("Error parsing simulation config JSON:", err_)
        return
    }

    if (old_ccy != config.ccy) || (useCachedScenarios == false) || (ts.currency == ""){
        fmt.println("Currency changed from ", old_ccy, " to ", config.ccy, ". Clearing cached scenarios.")
    }

    // print configFetchedJSON for debugging
    fmt.println("Fetched simulation config JSON:", configFetchedJSON)

}

test_press_button :: proc "c" (e: ^ui.Event) {
    context = runtime.default_context()
    fmt.println("Button Pressed!")
}


main :: proc() {
    my_window : c.size_t = ui.new_window()
    defer ui.clean()

    ts := new(history_generation.TimeSeries)
    defer free(ts)
    fmt.println("TimeSeries allocated at: ", ts)
    config := new(buy_vs_rent.SimulationConfig)
    defer free(config)

    ui.set_root_folder(my_window, "html/")


    ui.bind(my_window, "printSimulationConfig", printSimulationConfig)
    ui.set_context(my_window, "printSimulationConfig", ts)
    ui.set_context(my_window, "printSimulationConfig", config)

    ui.show(my_window, "index.html")

    ui.wait()
}