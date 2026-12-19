// -----------------------------------------------------------------------------
// controller.v  -  Task 02 (Write Verilog)
// Small synthesizable combinational controller.
//
// Behaviour (derived from practice-data.csv, 16 rows = full truth table):
//   output = 1  only when reset=0, enable=1, input_a=1, input_b=1
//   output = 0  in every other case (reset has priority over everything)
//
// Assumptions / constraints (documented, see README):
//   A1. All ports are 1 bit. reset is active-high.
//   A2. Purely combinational: no clock is present in the supplied data.
//   A3. reset overrides enable, input_a and input_b.
//   A4. Missing/unknown inputs (X/Z in simulation) are NOT silently replaced
//       by 0. If reset=0 and the result depends on the unknown, output is X.
//       If reset=1, output is 0 regardless (reset dominates).
// -----------------------------------------------------------------------------
module controller (
    input  wire reset,      // active-high reset, forces output to 0
    input  wire enable,     // must be 1 for output to be allowed
    input  wire input_a,
    input  wire input_b,
    output wire out         // maps to expected_output in the dataset
);
    assign out = (~reset) & enable & input_a & input_b;
endmodule
