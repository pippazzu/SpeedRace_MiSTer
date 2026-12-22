// Sheet 6's sound output: rtl/wheels_sndmix.v against its fixed-point twin,
// scripts/sndmix_model.py run_fixed.
// sources: rtl/wheels_sndmix.v
// top: tb_sndmix
//
// Deterministic inputs spanning +-2 V and +-0.5 V (sndmix_model.py vec_b16,
// vec_crash), deep into the LM380's clipping. tests/sound/sndmix_ref.txt
// holds, every 500 steps, the twin's sample and the running sum of every
// sample so far. Regenerate it with `python scripts/sndmix_model.py --vectors`.
`timescale 1ns/1ps

module tb_sndmix;
    reg clk = 0;
    always #5 clk = ~clk;

    reg step = 0;
    reg signed [31:0] b16 = 0, cr = 0;
    wire signed [15:0] audio;
    wheels_sndmix dut(.clk(clk),.step(step),.B1_pin6(b16),.A1_pin6_crash(cr),.audio(audio));

    integer fd, n, rn, k, errors = 0, checks = 0;
    reg [15:0] r_a;
    reg [31:0] r_sum, sum = 0;
    reg [31:0] t1, t2;
    initial begin
        fd = $fopen("tests/sound/sndmix_ref.txt", "r");
        if (fd == 0) begin $display("FAIL cannot open tests/sound/sndmix_ref.txt"); $finish; end
        for (n = 0; n < 50000; n = n + 1) begin
            t1 = n * 40503; t2 = n * 69069;
            b16 = $signed({6'd0, t1[25:0]}) - 32'sh2000000;
            cr  = $signed({8'd0, t2[23:0]}) - 32'sh800000;
            @(posedge clk) step <= 1;
            @(posedge clk) step <= 0;
            for (k = 0; k < 12; k = k + 1) @(posedge clk);
            sum = sum + {{16{audio[15]}}, audio};
            if (n % 500 == 499) begin
                rn = $fscanf(fd, "%d %h %h\n", k, r_a, r_sum);
                checks = checks + 1;
                if (k != n || r_a !== audio || r_sum !== sum) begin
                    errors = errors + 1;
                    if (errors <= 5)
                        $display("FAIL step %0d: audio %h want %h, sum %h want %h", n, audio, r_a, sum, r_sum);
                end
            end
        end
        $display("%0d checkpoints, %0d mismatches", checks, errors);
        if (errors == 0 && checks == 100) $display("PASS tb_sndmix");
        $finish;
    end
endmodule
