`timescale 1ns/1ps
// Self-checking testbench. Part 1: all 16 rows of practice-data.csv.
// Part 2: the three validation cases (normal / missing input / constraint violation).
module tb_controller;
    reg  reset, enable, input_a, input_b;
    wire out;
    integer errors = 0, i;
    reg [4:0] vectors [0:15];   // {reset,enable,a,b,expected} loaded from the CSV
    reg       exp;

    controller dut (.reset(reset), .enable(enable),
                    .input_a(input_a), .input_b(input_b), .out(out));

    initial begin
        $dumpfile("results/waves.vcd");
        $dumpvars(0, tb_controller);

        // ---- Part 1: every row of practice-data.csv (T01..T16); expected_output comes from the CSV
        $readmemb("data/vectors.mem", vectors);
        for (i = 0; i < 16; i = i + 1) begin
            {reset, enable, input_a, input_b, exp} = vectors[i];
            #10;
            $display("CSV  T%02d reset=%b enable=%b a=%b b=%b expected=%b observed=%b %s",
                     i+1, reset, enable, input_a, input_b, exp, out,
                     (out === exp) ? "PASS" : "FAIL");
            if (out !== exp) errors = errors + 1;
        end

        // ---- Part 2: validation cases
        // V01 normal input: reset=0 enable=1 a=1 b=1 -> 1
        {reset, enable, input_a, input_b} = 4'b0111; #10;
        $display("VAL  V01 normal           expected=1 observed=%b %s", out, (out===1'b1)?"PASS":"FAIL");
        if (out !== 1'b1) errors = errors + 1;

        // V02 missing input: input_a unconnected (Z) with reset=0 enable=1 b=1 -> X (not silently 0)
        reset = 0; enable = 1; input_a = 1'bz; input_b = 1; #10;
        $display("VAL  V02 missing input_a  expected=x observed=%b %s", out, (out===1'bx)?"PASS":"FAIL");
        if (out !== 1'bx) errors = errors + 1;

        // V02b missing input but reset=1 -> 0 (reset dominates)
        reset = 1; enable = 1; input_a = 1'bx; input_b = 1; #10;
        $display("VAL  V02b missing a, reset=1 expected=0 observed=%b %s", out, (out===1'b0)?"PASS":"FAIL");
        if (out !== 1'b0) errors = errors + 1;

        // V03 constraint violation (A3): reset and enable both asserted with a=b=1 -> 0
        {reset, enable, input_a, input_b} = 4'b1111; #10;
        $display("VAL  V03 reset+enable     expected=0 observed=%b %s", out, (out===1'b0)?"PASS":"FAIL");
        if (out !== 1'b0) errors = errors + 1;

        $display("TOTAL ERRORS = %0d", errors);
        if (errors == 0) $display("ALL TESTS PASSED");
        $finish;
    end
endmodule
