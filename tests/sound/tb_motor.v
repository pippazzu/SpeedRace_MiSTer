// Sheet 6's motor tone: rtl/wheels_motor.v against its fixed-point twin,
// scripts/motor_model.py run_fixed.
// sources: rtl/wheels_motor.v
// top: tb_motor
//
// The scenario (motor_model.py vec_rpm, vec_ca, vec_bd): RPM 0 V for 40 000
// steps, 1 V to step 80 000, then 3.5 V; CASTOP from step 100 000 to
// 120 000; BD SHFT from 130 000 to 160 000. tests/sound/motor_ref.txt holds,
// every 1000 steps, the twin's B1.6 (Q24), C1.4 and the running sum of
// (B1.6 + 65536 x C1.4) over every step so far, modulo 2**32: a difference
// at any step shows at the next checkpoint. Regenerate it with
// `python scripts/motor_model.py --vectors`.
//
// Also checked here: C1.4 never toggles while CASTOP is high. The rates
// against ngspice are checked in tests/test_motor_model.py.
`timescale 1ns/1ps

module tb_motor;
    reg clk = 0;
    always #5 clk = ~clk;

    reg  step = 0;
    reg  signed [15:0] rpm = 0;
    reg  ca = 0, bd = 0;
    wire c14;
    wire signed [31:0] b16;
    wheels_motor dut(.clk(clk),.step(step),.C1_pin5_RPM(rpm),.C3_pin2_CASTOP(ca),
                     .D2_pin3_BDSHFT(bd),.C1_pin4(c14),.B1_pin6(b16));

    integer fd, n, rn, errors = 0, checks = 0, k, fails = 0;
    reg [31:0] r_b16;
    reg [31:0] r_sum, sum = 0;
    integer r_c;
    integer ca_toggles = 0;
    reg c14_d = 0;
    initial begin
        fd = $fopen("tests/sound/motor_ref.txt", "r");
        if (fd == 0) begin $display("FAIL cannot open tests/sound/motor_ref.txt"); $finish; end
        for (n = 0; n < 160000; n = n + 1) begin
            rpm = (n < 40000) ? 16'sd0 : (n < 80000) ? 16'sd1024 : 16'sd3584;
            ca  = (n >= 100000 && n < 120000);
            bd  = (n >= 130000 && n < 160000);
            @(posedge clk) step <= 1;
            @(posedge clk) step <= 0;
            for (k = 0; k < 62; k = k + 1) @(posedge clk);
            sum = sum + b16 + (c14 ? 32'd65536 : 32'd0);
            if (c14 !== c14_d && n > 100000 && n < 120000) ca_toggles = ca_toggles + 1;
            c14_d = c14;
            if (n % 1000 == 999) begin
                rn = $fscanf(fd, "%d %h %d %h\n", k, r_b16, r_c, r_sum);
                checks = checks + 1;
                if (k != n || r_b16 !== b16 || r_c !== c14 || r_sum !== sum) begin
                    errors = errors + 1;
                    if (errors <= 5)
                        $display("FAIL step %0d: B1.6 %h want %h, C1.4 %0d want %0d, sum %h want %h",
                                 n, b16, r_b16, c14, r_c, sum, r_sum);
                end
            end
        end
        if (ca_toggles > 0) begin
            fails = fails + 1;
            $display("FAIL C1.4 toggled %0d times while CASTOP was high", ca_toggles);
        end
        $display("%0d checkpoints, %0d mismatches", checks, errors);
        if (errors == 0 && fails == 0 && checks == 160) $display("PASS tb_motor");
        $finish;
    end
endmodule
