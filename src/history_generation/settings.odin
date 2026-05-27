#+feature dynamic-literals

package history_generation

BATCH_SIZE :: 60
TOTAL_BATCHES :: 10
NUMBER_OF_SERIES :: 10000

DIVIDEND_YIELDS := map[string]f32{
    "EUR" = 0.03,
    "USD" = 0.02,
    "GBP" = 0.035,
    "CHF" = 0.025,
}