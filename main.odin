// main.odin
package main

import ui "webui"
import "core:fmt"
import "base:runtime"
import "core:c"

test_press_button :: proc "c" (e: ^ui.Event) {
    context = runtime.default_context()
    fmt.println("Button Pressed!")
}


main :: proc() {
    my_window : c.size_t = ui.new_window()
    defer ui.clean()

    ui.bind(my_window, "simulatePortfolios", test_press_button)

    ui.show(my_window, "html/index.html")
    
    ui.wait()
}