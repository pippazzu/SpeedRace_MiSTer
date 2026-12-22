// Sheet 6's crash noise: rtl/wheels_crash.v against its fixed-point twin,
// scripts/crash_model.py run_fixed.
// sources: rtl/wheels_crash.v
// top: tb_crash
//
// The scenario (crash_model.py vec_b2): 200 000 steps, B2's crash pulse
// high from step 20 000 to 131 860 (0.25 s at 447 443 steps a second).
// tests/sound/crash_ref.txt holds, every 1000 steps, the twin's output
// (the crash's share of A1.6), node V and the running sum of the output
// over every step so far, modulo 2**32. Regenerate it with
// `python scripts/crash_model.py --vectors`.
//
// Also checked: silence before the crash (no output while node V is 0).
`timescale 1ns/1ps

module tb_crash;
    reg clk = 0;
    always #5 clk = ~clk;

    reg  step = 0, b2 = 0;
    wire signed [31:0] a16, v;
    wheels_crash dut(.clk(clk),.step(step),.B2_pin3(b2),.A1_pin6_crash(a16),.node_V(v));

    integer fd, n, rn, k, errors = 0, checks = 0, fails = 0;
    reg [31:0] r_a, r_v, r_sum, sum = 0;
    initial begin
        fd = $fopen("tests/sound/crash_ref.txt", "r");
        if (fd == 0) begin $display("FAIL cannot open tests/sound/crash_ref.txt"); $finish; end
        for (n = 0; n < 200000; n = n + 1) begin
            b2 = (n >= 20000 && n < 131860);
            @(posedge clk) step <= 1;
            @(posedge clk) step <= 0;
            for (k = 0; k < 62; k = k + 1) @(posedge clk);
            sum = sum + a16;
            if (n < 20000 && a16 !== 32'sd0) fails = fails + 1;
            if (n % 1000 == 999) begin
                rn = $fscanf(fd, "%d %h %h %h\n", k, r_a, r_v, r_sum);
                checks = checks + 1;
                if (k != n || r_a !== a16 || r_v !== v || r_sum !== sum) begin
                    errors = errors + 1;
                    if (errors <= 5)
                        $display("FAIL step %0d: out %h want %h, V %h want %h, sum %h want %h",
                                 n, a16, r_a, v, r_v, sum, r_sum);
                end
            end
        end
        if (fails) $display("FAIL output before the crash on %0d steps", fails);
        $display("%0d checkpoints, %0d mismatches", checks, errors);
        if (errors == 0 && fails == 0 && checks == 200) $display("PASS tb_crash");
        $finish;
    end
endmodule
