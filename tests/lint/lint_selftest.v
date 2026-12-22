// Lint self-test: a small, lint-clean module that checks scripts/lint.py
// can run Verilator. It is not Wheels circuitry. The file name matches the
// module name, as Verilator expects.
`default_nettype none

module lint_selftest (
    input  wire       clk,
    input  wire       rst,
    output reg  [3:0] q
);
    always @(posedge clk) begin
        if (rst) q <= 4'd0;
        else     q <= q + 4'd1;
    end
endmodule

`default_nettype wire
