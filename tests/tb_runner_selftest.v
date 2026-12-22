// Runner self-test: a trivial testbench that checks scripts/run_tests.py
// can compile and run a Verilog test. It is not Wheels circuitry.
// sources:
// top: tb_runner_selftest
`timescale 1ns/1ps

module runner_selftest_counter (
    input  wire       clk,
    input  wire       rst,
    output reg  [3:0] q
);
    always @(posedge clk) q <= rst ? 4'd0 : q + 4'd1;
endmodule

module tb_runner_selftest;
    reg clk = 1'b0;
    reg rst = 1'b1;
    wire [3:0] q;
    integer errors = 0;
    integer i;

    runner_selftest_counter dut (.clk(clk), .rst(rst), .q(q));

    always #5 clk = ~clk;

    initial begin
        @(posedge clk); #1 rst = 1'b0;
        for (i = 1; i <= 20; i = i + 1) begin
            @(posedge clk); #1;
            if (q !== i[3:0]) begin
                $display("mismatch at step %0d: q=%0d expected %0d", i, q, i[3:0]);
                errors = errors + 1;
            end
        end
        if (errors == 0) $display("PASS tb_runner_selftest (20 counts, wraps at 16)");
        else             $display("FAIL tb_runner_selftest: %0d mismatches", errors);
        $finish;
    end
endmodule
