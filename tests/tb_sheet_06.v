// Sheet 6 (score count, crash timing; the sound is in tests/sound):
// wheels_audio against the pin-wired reference generated from
// docs/trace/SHEET_06.net, and what the modelled part does.
// sources: rtl/wheels_cen.v rtl/wheels_timing.v rtl/wheels_audio.v tests/sheet_06_reference.v tests/ttl_ref_cells.v
// top: tb_sheet_06
//
// Sheet 1's module gives the pixel strobe. The inputs (the RPM voltage,
// HI SHFT, R CAR, C CAR, CRSH EN, D4, TRIPP) come from this file. The
// drawn values give a CRASH pulse of 66 frames and score periods of up to
// 2.5 s, too long to simulate: here the 555 times are 4 000 and 12 000
// pixels and the oscillator's rate constants are 64 times the drawn ones;
// the behaviour checks use the same formulas with these values (the
// module's own constants are checked by hand in its header).
//
// The reference's analog inputs are driven from the module: F1d's two
// inputs from its comparator decision, B2's and D1's pin 6 from their
// stand-ins (1 above 2/3, z below); the sound section's amplifier inputs
// low (its outputs are held low in the module).
//
// 1. Comparison on every cen_xtal: every gate and 555 output, F1d's output,
//    the sound section's held outputs.
// 2. Behaviour: the score period against the formula (low and high gear,
//    RPM 0 trickle); high gear faster; GTSCR = NOR(score oscillator,
//    TRIPP); the crash: R CAR, C CAR and CRSH EN together fire B2 for its
//    time, B2 fires D1 (CRASH) for its time, S6OUTR and S6OUTL as gated.
`timescale 1ns/1ps

module tb_sheet_06;
    reg clk = 0;
    always #9 clk = ~clk;
    wire cen_xtal;
    wheels_cen cen(.clk(clk),.cen_xtal(cen_xtal));
    wire pxl_cen;
    wheels_timing tim(.clk(clk),.cen_xtal(cen_xtal),.pxl_cen(pxl_cen));

    reg signed [15:0] rpm = 16'sd0;
    reg hishft = 0, rcar = 0, ccar = 0, crshen = 0, d4 = 0, tripp = 0;

    localparam [31:0] SCALE = 64;
    localparam [31:0] K820 = 1557 * SCALE, K470 = 2716 * SCALE, K47 = 27159 * SCALE;
    localparam [23:0] B2T = 24'd4000, D1T = 24'd12000;
    wire d_osc, d_gts, d_b2n, d_crash, d_s6r, d_s6l, d_b2hi, d_d1hi;
    wire signed [47:0] d_v5;
    wheels_audio #(.B2_PX(B2T),.D1_PX(D1T),.K_820(K820),.K_470(K470),.K_47(K47)) dut(
        .clk(clk),.pxl_cen(pxl_cen),.C1_pin5_RPM(rpm),.EC15_R_HI_C_Z_HI_HISHFT(hishft),
        .D2_pin3_BDSHFT(1'b0),.E1_pin5_CRSHEN(crshen),.C3_pin2_CASTOP(1'b0),
        .C4_pin8_D4(d4),.F6_pin10_RCAR(rcar),.H2_pin6_CCAR(ccar),.NET_TRIPP(tripp),
        .F1_pin10_SCOREOSC(d_osc),.F3_pin10_GTSCR(d_gts),.E4_pin2_B2OUT_n(d_b2n),
        .D1_pin3_CRASH(d_crash),.F4_pin3_S6OUTR(d_s6r),.F3_pin13_S6OUTL(d_s6l),
        .B2_PIN6_HIGH(d_b2hi),.D1_PIN6_HIGH(d_d1hi),.F1_PIN5_V(d_v5));

    // ---- reference -------------------------------------------------------------
    reg observe = 0;
    sheet_06_reference refm(
        .observe(observe),.C1_pin5_RPM(1'b0),.EC15_R_HI_C_Z_HI_HISHFT(hishft),
        .D2_pin3_BDSHFT(1'b0),.C4_pin8_D4(d4),.F6_pin10_RCAR(rcar),.H2_pin6_CCAR(ccar),
        .E1_pin5_CRSHEN(crshen),.C3_pin2_CASTOP(1'b0),.NET_TRIPP(tripp),
        .D_F2_4_R_F2_4_R_S_F1_6_F2_pin4(1'b0),.R_F2_3_F2_pin3(1'b0),
        .R_F2_2_F2_pin2(1'b0),.R_S_F1_6_R_F2_3_C_F1_6_5_F1_pin6(1'b1),
        .R_F2_2_F1_pin1(1'b0),
        .R_F1_5_11_F1_pin11(~d_osc),.R_F1_12_R_F1_10_12_F1_pin12(d_osc),
        .R_B2_D_B2_C_B2_B2_pin6(d_b2hi ? 1'b1 : 1'bz),.C_B2_5_B2_pin5(1'b1),
        .R_D1_D_D1_C_D1_D1_pin6(d_d1hi ? 1'b1 : 1'bz),.C_D1_5_D1_pin5(1'b1),
        .R_C1_12_R_C1_12_10_C1_pin12(1'b0),.R_T_C1_11_C1_pin11(1'b1),
        .C_C2_11_T_R_C2_11_C1_8_C2_pin11(1'b0),.R_C2_10_C1_8_C2_pin10(1'b0),
        .R_C2_11_C1_8_R_C2_10_C1_8_C_C1_8_9_R_C1_8_R_C1_8_RPM_C1_pin8(1'b1),
        .R_C2_8_R_C2_8_RPM_C2_pin8(1'b0),.NET_C2_PIN9(1'b0),
        .R_C1_9_3_R_CA_C1_3_C1_pin3(1'b1),.R_C1_2_R_C1_4_2_C1_pin2(1'b0),
        .R_X_B1_3_C_B1_3_B1_pin3(1'b0),.R_B1_6_A1_R_A1_6_MX_VR_VOL_A1_pin6(1'b1),
        .C_OUT_AUDIOOUT(1'b0),
        .F1_pin10_SCOREOSC(),.F3_pin10_GTSCR(),.E4_pin2_B2OUT_n(),.D1_pin3_CRASH(),
        .F4_pin3_S6OUTR(),.F3_pin13_S6OUTL());
    initial begin #3 observe = 1; end   // power-up: every cell's INIT, = the module's

    wire [14:0] d_all = {d_osc, d_gts, d_b2n, d_crash, d_s6r, d_s6l,
        dut.A4_pin8_B2_pin2, dut.B2_pin3_E4_pin1, dut.B2_pin7_D_B2, dut.D1_pin7_D_D1,
        dut.C1_pin4_C2_pin6, dut.C1_pin9_C_C1_8_9_R_C1_9_3,
        dut.C1_pin10_R_C1_12_10_R_C1_10_T, dut.B1_pin6_B1_pin2, dut.A1_pin8_C_OUT_R_A1_8};
    wire [14:0] r_all = {refm.F1_pin10_SCOREOSC, refm.F3_pin10_GTSCR,
        refm.E4_pin2_B2OUT_n, refm.D1_pin3_CRASH, refm.F4_pin3_S6OUTR,
        refm.F3_pin13_S6OUTL, refm.A4_pin8_B2_pin2, refm.B2_pin3_E4_pin1,
        refm.B2_pin7_D_B2, refm.D1_pin7_D_D1, refm.C1_pin4_C2_pin6,
        refm.C1_pin9_C_C1_8_9_R_C1_9_3, refm.C1_pin10_R_C1_12_10_R_C1_10_T,
        refm.B1_pin6_B1_pin2, refm.A1_pin8_C_OUT_R_A1_8};
    reg compare = 0;
    integer errors = 0, compared = 0, fails = 0;
    always @(posedge clk) if (cen_xtal && compare) begin
        compared = compared + 1;
        if (d_all !== r_all) begin
            errors = errors + 1;
            if (errors <= 5) $display("FAIL compare at %0t: module %b, reference %b", $time, d_all, r_all);
        end
    end

    task check(input cond, input [8*72-1:0] what);
        if (!cond) begin
            fails = fails + 1;
            $display("FAIL behaviour: %0s (at %0t)", what, $time);
        end
    endtask

    // the score oscillator's period in pixels, measured between rises
    integer px = 0, last_rise = -1, period = 0, pulses = 0, gts_falls = 0;
    reg was_osc = 0, was_gts = 1;
    always @(posedge clk) if (pxl_cen) begin
        px = px + 1;
        if (d_osc && !was_osc) begin
            if (last_rise >= 0) period = px - last_rise;
            last_rise = px; pulses = pulses + 1;
        end
        if (!d_gts && was_gts) gts_falls = gts_falls + 1;
        was_osc = d_osc; was_gts = d_gts;
    end
    // the formula: down ramp over the hysteresis at I-, up at I+ - I-
    function real want_period(input real vs, input integer hi);
        real dvh, kdn, kup, vin, dn, up;
        begin
            vin = -0.23;
            dvh = 2.2642474389 - 0.7457289204;
            kdn = (K820 + (hi ? K470 : 0)) / 4294967296.0;
            kup = K47 / 4294967296.0;
            dn = (vs - vin) * kdn;
            up = (5.0 - vin) * kup - dn;
            want_period = dvh / dn + dvh / up;
        end
    endfunction
    task measure(input real rpm_v, input integer hi, input [8*40-1:0] what);
        real w, got;
        begin
            rpm = $rtoi(rpm_v * 1024.0); hishft = hi;
            pulses = 0;
            while (pulses < 4) @(posedge clk);
            got = period;
            w = want_period(rpm_v > 0.6 ? rpm_v - 0.6 : 0.0, hi);
            $display("%0s: RPM %0.2f V, %s gear: period %0d pixels, formula %0.0f",
                     what, rpm_v, hi ? "high" : "low", period, w);
            check(got > w * 0.98 && got < w * 1.02, "score period = the formula (2%)");
        end
    endtask

    integer t0, b2_len, d1_len, p_low, p_high;
    initial begin
        #5000 compare = 1;
        // ---- the score oscillator
        measure(2.0, 0, "low gear");   p_low = period;
        measure(2.0, 1, "high gear");  p_high = period;
        check(p_high < p_low, "high gear scores faster (F2b adds the 470K)");
        measure(3.2, 0, "low gear, higher RPM");
        check(period < p_low, "higher RPM scores faster");
        measure(0.0, 0, "standstill");
        // GTSCR: NOR(oscillator, TRIPP)
        rpm = 2048; hishft = 1;
        tripp = 1; t0 = gts_falls; pulses = 0;
        while (pulses < 3) @(posedge clk);
        check(gts_falls == t0, "TRIPP high: no score pulses on GTSCR");
        tripp = 0; t0 = gts_falls; pulses = 0;
        while (pulses < 3) @(posedge clk);
        check(gts_falls - t0 >= 2, "TRIPP low: one GTSCR fall per oscillator pulse");
        rpm = 0;
        // ---- the crash
        d4 = 0;
        rcar = 1; ccar = 1; crshen = 0; repeat (2000) @(posedge clk);
        check(d_crash == 0 && d_b2n == 1, "no crash without CRSH EN");
        t0 = px; crshen = 1; repeat (40) @(posedge clk);
        rcar = 0; ccar = 0; crshen = 0;
        check(d_b2n == 0 && d_crash == 1, "R CAR, C CAR, CRSH EN: B2 fires, and B2 fires D1 (CRASH)");
        check(d_s6l == 1 && d_s6r == 1, "during B2: S6OUTL = NOR(0, D4) high, S6OUTR = NAND(CRASH, 0) high");
        while (!d_b2n) @(posedge clk); b2_len = px - t0;
        check(d_crash == 1 && d_s6r == 0, "after B2: CRASH still high, S6OUTR low");
        while (d_crash) @(posedge clk); d1_len = px - t0;
        $display("B2 %0d pixels after the trigger, D1 (CRASH) %0d", b2_len, d1_len);
        check(b2_len >= B2T - 2 && b2_len <= B2T + 4, "B2 lasts its time");
        check(d1_len >= D1T - 2 && d1_len <= D1T + 4, "CRASH lasts D1's time");
        check(d_s6r == 1 && d_s6l == 0, "after the crash: S6OUTR high, S6OUTL = NOR(1, D4) low");
        repeat (100) @(posedge clk);

        check(compared > 100000, "enough half pixels compared");
        $display("compared %0d half pixels, %0d mismatches; %0d behaviour failures",
                 compared, errors, fails);
        if (errors == 0 && fails == 0) $display("PASS tb_sheet_06");
        $finish;
    end
endmodule
