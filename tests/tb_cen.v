// wheels_cen: the crystal enable, one clk cycle in four, on the system
// clock of four times the crystal. Before
// that this test checked a phase accumulator on the earlier 48 MHz clock
// (14.318 MHz within one count over 100 ms, gaps of 3 or 4); the divide is
// now exact, so the checks are exact.
// sources: rtl/wheels_cen.v
// top: tb_cen
//
// Over 4 000 000 clk cycles (69.84 ms at 630/11 MHz) from the first
// enable it checks:
//   - cen_xtal is high on exactly 1 000 000 of them;
//   - the first enable comes within the first five cycles after power-up
//     (the enable is registered), and every gap between enables is exactly
//     4 clk cycles (never two in a row);
//   - at the simulated clock period of 11/630 us (17.4603 ns) that is
//     14.318182 MHz: 1 000 000 enables in 69.841 ms.
`timescale 1ns/1fs

module tb_cen;
    localparam integer CYCLES = 4000000;
    reg clk = 0, run = 1;
    always #8.730159 clk = ~clk;    // 57.272727 MHz

    wire cx;
    wheels_cen dut(.clk(clk),.cen_xtal(cx));

    integer errors = 0, i;
    integer n_x = 0, gap = 0, n_clk = 0, first = -1;
    reg seen_x = 0;
    realtime t0, t1;

    always @(posedge clk) if (run) begin
        n_clk <= n_clk + 1;
        if (cx && (!seen_x || n_clk < first + CYCLES)) n_x <= n_x + 1;
        if (cx) begin
            if (!seen_x) first <= n_clk;
            if (seen_x && gap != 3) begin
                errors = errors + 1;
                if (errors < 10) $display("FAIL gap of %0d clk at %0t", gap + 1, $time);
            end
            seen_x <= 1;
            gap <= 0;
        end else gap <= gap + 1;
    end

    initial begin
        wait (seen_x);
        t0 = $realtime;
        for (i = 0; i < CYCLES; i = i + 1) @(posedge clk);
        t1 = $realtime;
        for (i = 0; i < 8; i = i + 1) @(posedge clk);
        #1 run = 0;
        @(posedge clk); #1;
        $display("over %0d clk (%0.3f ms): cen_xtal %0d (want 1000000), first after %0d clk, %0.6f MHz",
                 CYCLES, (t1 - t0) / 1.0e6, n_x, first, n_x / ((t1 - t0) / 1.0e3));
        if (n_x != 1000000) begin errors = errors + 1; $display("FAIL cen_xtal count"); end
        if (first < 0 || first > 4) begin errors = errors + 1; $display("FAIL first enable"); end
        if (errors == 0) $display("PASS wheels_cen: one clk in four exactly, 1 000 000 enables in 4 000 000 clk (14.318182 MHz at 57.272727 MHz)");
        else $display("FAIL wheels_cen: %0d errors", errors);
        $finish;
    end
endmodule
