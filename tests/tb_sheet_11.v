// Sheet 11 (extended play and added cars): wheels_extplay against the
// pin-wired reference generated from docs/trace/SHEET_11.net, and what the
// sheet does.
// sources: rtl/wheels_extplay.v tests/sheet_11_reference.v tests/ttl_ref_cells.v
// top: tb_sheet_11
//
// The score's hundreds digit (SA-SD, from sheet 7, not transcribed), /START
// and ODD come from this file and change one clk cycle after a step of a
// 1 MHz strobe; nothing on this sheet runs on the pixel clock. /ST XPLY is
// a wired AND through the DIP switch, which the reference takes as an
// input: it is driven from the module.
//
// 1. Comparison on every clk cycle once the inputs are settled: /ADCAR1, /ADCAR2, the A12 outputs and
//    the flip-flops, with DIP all off.
// 2. Behaviour:
//    - after /START, /ADCAR1 and /ADCAR2 high below 200; /ADCAR1 low from
//      200 (TP82); /ADCAR2 following ODD from 300 to 399, low from 400
//      (sheet 11 trace, review U16: sheet 5's TP83 says "drops LO" at 300);
//      /START clears both;
//    - one instance per DIP position 2-7 (the input DIP): /ST XPLY low
//      exactly while the digit is that position's (score n00-n99, the
//      manual's "SW n ON"); position 1 does nothing (drawn free); position
//      8 acts at digit 8 as the manual says (MANUAL_SW8 = 1, not on the
//      drawing, U5) and does nothing with MANUAL_SW8 = 0.
`timescale 1ns/1ps

module tb_sheet_11;
    reg clk = 0;
    always #9 clk = ~clk;

    reg [3:0] digit = 0;
    reg start_n = 1, odd = 0;

    // ---- module, DIP all off ---------------------------------------------------
    wire d_ad1, d_ad2, d_stx;
    wire [9:0] d_y;
    wheels_extplay dut(
        .clk(clk),.DIP(8'b0000_0000),.A11_pin12_SA(digit[0]),.A11_pin9_SB(digit[1]),.A11_pin8_SC(digit[2]),
        .A11_pin11_SD(digit[3]),.EC4_R_START_START_n(start_n),.M12_pin12_ODD(odd),
        .C12_pin2_ADCR1(d_ad1),.E12_pin4_ADCR2(d_ad2),
        .SW_B12_2_SW_B12_3_SW_B12_4_SW_B12_5_SW_B12_6_SW_B12_7_R_B12_STXPLY_n(d_stx),
        .A12_Y(d_y));

    // ---- one instance per DIP position ----------------------------------------
    wire [8:1] stx;
    genvar g;
    generate for (g = 1; g <= 8; g = g + 1) begin : pos
        wheels_extplay u(
            .clk(clk),.DIP(8'b1 << (g - 1)),.A11_pin12_SA(digit[0]),.A11_pin9_SB(digit[1]),.A11_pin8_SC(digit[2]),
            .A11_pin11_SD(digit[3]),.EC4_R_START_START_n(start_n),.M12_pin12_ODD(odd),
            .C12_pin2_ADCR1(),.E12_pin4_ADCR2(),
            .SW_B12_2_SW_B12_3_SW_B12_4_SW_B12_5_SW_B12_6_SW_B12_7_R_B12_STXPLY_n(stx[g]),
            .A12_Y());
    end endgenerate

    // position 8 as drawn
    wire stx8_drawn;
    wheels_extplay #(.MANUAL_SW8(0)) pos8_drawn(
        .clk(clk),.DIP(8'b1000_0000),.A11_pin12_SA(digit[0]),.A11_pin9_SB(digit[1]),.A11_pin8_SC(digit[2]),
        .A11_pin11_SD(digit[3]),.EC4_R_START_START_n(start_n),.M12_pin12_ODD(odd),
        .C12_pin2_ADCR1(),.E12_pin4_ADCR2(),
        .SW_B12_2_SW_B12_3_SW_B12_4_SW_B12_5_SW_B12_6_SW_B12_7_R_B12_STXPLY_n(stx8_drawn),
        .A12_Y());

    // ---- reference -------------------------------------------------------------
    reg observe = 0;
    sheet_11_reference refm(
        .observe(observe),.A11_pin12_SA(digit[0]),.A11_pin9_SB(digit[1]),.A11_pin8_SC(digit[2]),
        .A11_pin11_SD(digit[3]),
        .SW_B12_2_SW_B12_3_SW_B12_4_SW_B12_5_SW_B12_6_SW_B12_7_R_B12_STXPLY_n(d_stx),
        .EC4_R_START_START_n(start_n),.M12_pin12_ODD(odd),
        .C12_pin2_ADCR1(),.E12_pin4_ADCR2());
    initial begin #3 observe = 1; end   // power-up: every cell's INIT, = the module's

    wire [10:0] d_all = {d_ad1, d_ad2, dut.D12_pin2_E12_pin2, dut.D12_pin5_E12_pin5,
                         dut.E12_pin1_E12_pin6, d_y[7:2]};
    wire [10:0] r_all = {refm.C12_pin2_ADCR1, refm.E12_pin4_ADCR2,
                         refm.D12_pin2_E12_pin2, refm.D12_pin5_E12_pin5,
                         refm.E12_pin1_E12_pin6, refm.A12_pin9_SW_B12_7,
                         refm.A12_pin7_SW_B12_6, refm.A12_pin6_SW_B12_5,
                         refm.A12_pin5_D12_pin9, refm.A12_pin4_D12_pin12,
                         refm.A12_pin3_C12_pin12};
    integer errors = 0, compared = 0, fails = 0;
    reg compare = 0;
    // compared once the inputs have been still for three clk cycles (the
    // settled state, as the other sheets compare at the end of a half pixel)
    reg [5:0] was_in = 0;
    integer quiet = 0;
    always @(posedge clk) begin
        quiet = ({digit, start_n, odd} == was_in) ? quiet + 1 : 0;
        was_in = {digit, start_n, odd};
        if (compare && quiet >= 3) begin
        compared = compared + 1;
        if (d_all !== r_all) begin
            errors = errors + 1;
            if (errors <= 8) $display("FAIL compare at %0t digit %0d start %b: module %b, reference %b", $time, digit, start_n,
                                      d_all, r_all);
        end
        end
    end

    task check(input cond, input [8*72-1:0] what);
        if (!cond) begin
            fails = fails + 1;
            $display("FAIL behaviour: %0s (at %0t, digit %0d)", what, $time, digit);
        end
    endtask
    task step(input [3:0] d);
        begin
            @(posedge clk); #1 digit = d; repeat (60) @(posedge clk); #1;
        end
    endtask

    integer i, n;
    initial begin
        #5;
        start_n = 0; repeat (5) @(posedge clk); #1 start_n = 1; repeat (5) @(posedge clk);
        compare = 1;
        // ---- extended play: each DIP position against each digit
        for (i = 0; i < 16; i = i + 1) begin
            step(i);
            for (n = 1; n <= 8; n = n + 1)
                check(stx[n] == !(n >= 2 && n <= 8 && i == n),
                      "/ST XPLY low only at the closed position's digit (1 free; 8 from the manual)");
            check(stx8_drawn == 1, "MANUAL_SW8 = 0 (as drawn): position 8 does nothing");
            check(d_stx == 1, "/ST XPLY high with every position off");
        end
        // ---- added cars: a game from 0 to 990
        start_n = 0; repeat (5) @(posedge clk); #1 start_n = 1;
        step(0);
        check(d_ad1 == 1 && d_ad2 == 1, "below 200: /ADCAR1 and /ADCAR2 high");
        step(1);
        check(d_ad1 == 1 && d_ad2 == 1, "100s: both high");
        step(2);
        check(d_ad1 == 0 && d_ad2 == 1, "200 (TP82): /ADCAR1 low, /ADCAR2 high");
        step(3);
        odd = 0; repeat (5) @(posedge clk); #1;
        check(d_ad1 == 0 && d_ad2 == 0, "300-399: /ADCAR2 = ODD (0)");
        odd = 1; repeat (5) @(posedge clk); #1;
        check(d_ad2 == 1, "300-399: /ADCAR2 = ODD (1) (review U16 against TP83)");
        step(4);
        check(d_ad2 == 0, "from 400: /ADCAR2 low");
        odd = 0; repeat (5) @(posedge clk); #1;
        check(d_ad2 == 0, "from 400: /ADCAR2 low whatever ODD");
        step(9); step(0);
        check(d_ad1 == 0 && d_ad2 == 0, "the flip-flops hold after the digit wraps");
        start_n = 0; repeat (5) @(posedge clk); #1;
        check(d_ad1 == 1 && d_ad2 == 1, "/START clears both");
        start_n = 1; repeat (5) @(posedge clk);
        // ---- a random walk for the comparison
        for (i = 0; i < 400; i = i + 1) begin
            @(posedge clk); #1;
            digit = $random; odd = $random;
            if (($random & 15) == 0) start_n = ~start_n;
            repeat (8) @(posedge clk);
        end

        check(compared > 1000, "enough cycles compared");
        $display("compared %0d cycles, %0d mismatches; %0d behaviour failures",
                 compared, errors, fails);
        if (errors == 0 && fails == 0) $display("PASS tb_sheet_11");
        $finish;
    end
endmodule
