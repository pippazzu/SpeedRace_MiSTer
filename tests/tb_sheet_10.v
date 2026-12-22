// Sheet 10 (controlled car speed generator and control): wheels_speed
// against the pin-wired reference generated from docs/trace/SHEET_10.net,
// and what the sheet does.
// sources: rtl/wheels_speed.v tests/sheet_10_reference.v tests/ttl_ref_cells.v
// top: tb_sheet_10
//
// 1. Comparison. The sheet is analog, and the reference is a logic model:
//    its 555 cells take their threshold pins (A2.6, D2.6) as three levels,
//    and its LM3900 cells cannot compute currents. So the testbench feeds
//    the reference the module's analog state: node B and D2's capacitor
//    as three levels, and each comparator's decision on its input wires
//    (ref_3900). The reference then gives the 555 flip-flops (A2: DSPED1;
//    D2: BD SHFT, with reset from HI SHFT and trigger from E1.4), the
//    comparator outputs on their wires, and the six 4016 switch states
//    from their control wires. After every pixel, 13 signals are compared:
//    DSPED1, DSPED2, CRSH EN, BD SHFT, E1.10, E1.4, F1.9 and the six
//    switches. This proves the wiring of the logic parts and the 555s'
//    priority, not the analog model; that is tests/test_speed_model.py
//    (Verilog = Python model bit for bit; Python model against ngspice).
// 2. Behaviour, on the same run: DSPED1 starts at /VRST and lasts the A2
//    time (TP146); DSPED2 falls inside DSPED1, later at a higher speed
//    (TP145); CRSH EN rises as the speed passes a threshold (TP147); a
//    shift to high gear at low speed fires BD SHFT, which shifting down
//    clears; CASTOP drops the speed.
//
// The run is short (3000 lines, 0.19 s) because the slow capacitors are
// made smaller by parameters (N1 10 ms, D2 0.47 uF, Q/P 1 uF / 0.1 uF,
// C1's capacitor 0.33 uF); the A2 timing is the default. The pixel enable
// is high on every clk (the sequencer needs 32 clk per line).
`timescale 1ns/1ps
`default_nettype none
module tb_sheet_10;
    reg clk = 1'b0;
    reg [7:0] acc = 8'd0;
    reg hi = 1'b0, lo = 1'b1, ca = 1'b0, vrst_n = 1'b1;
    wire m_dsped1, m_dsped2, m_crshen, m_bdshft, m_e110, m_e14, m_f19;
    wire signed [15:0] m_rpm;

    wheels_speed #(.C_N1(100000), .C_D2(470000), .C_Q(1000000),
                   .C_P_Q(100000), .C_T_X(330000)) dut(
        .clk(clk), .pxl_cen(1'b1),
        .EC18_R_ACC_N1_R_ACC_D_ACCELERATOR(acc),
        .EC15_R_HI_C_Z_HI_HISHFT(hi), .EC16_R_LO_R_E1_12_LO_LOSHFT(lo),
        .C3_pin2_CASTOP(ca), .K2_pin5_VRST_n(vrst_n),.VR_A2_SEL(4'd0),
        .A2_pin3_DSPED1(m_dsped1), .F1_pin4_DSPED2(m_dsped2),
        .E1_pin5_CRSHEN(m_crshen), .D2_pin3_BDSHFT(m_bdshft), .C1_pin5_RPM(m_rpm),
        .E1_pin10_E2_pin13(m_e110), .E1_pin4_D2_pin2(m_e14),
        .F1_pin9_R_F1_9_13_R_Q_F1_9(m_f19));

    // three levels of a 555 threshold pin: 0 below 1/3 of 5 V, z between,
    // 1 above 2/3 (the module's own threshold constant)
    function lvl(input signed [35:0] v);
        lvl = (v > dut.TH_HI) ? 1'b1 : (v < dut.TH_HI / 2) ? 1'b0 : 1'bz;
    endfunction

    reg r_hi = 1'b0, r_ca = 1'b0, r_a2thr = 1'b0, r_d2thr = 1'b0;
    reg r_e1a = 1'b0, r_e1b = 1'b1, r_e1c = 1'b0, r_e1d = 1'b0, r_f1b = 1'b0, r_f1c = 1'b1;
    wire x_dsped1, x_dsped2, x_crshen, x_bdshft, x_rpm;
    sheet_10_reference ref10(
        .observe(1'b1),
        .EC15_R_HI_C_Z_HI_HISHFT(r_hi),
        .EC16_R_LO_R_E1_12_LO_LOSHFT(1'b0),
        .EC18_R_ACC_N1_R_ACC_D_ACCELERATOR(1'b0),
        .C3_pin2_CASTOP(r_ca),
        .R_N1_C2_C2_pin3(1'b0), .R_N1_E2_E2_pin10(1'b0), .R_T_E2_E2_pin1(1'b0),
        .C_T_X_E2_pin9_E2_pin2(1'b0), .R_C1_5_M_R_M_F1_E2_pin3(1'b0),
        .R_M_F1_E2_pin4_F1_pin2(r_f1b), .R_Q_F2_F2_pin8(1'b0),
        .R_N1_C1_R_C1_1_C1_pin1(1'b0), .R_C1_6_R_C1_5_6_R_C1_6_T_C1_pin6(1'b1),
        .K2_pin5_VRST_n(vrst_n),
        .VR_A2_R_A2_7_C_A2_R_F1_3_B_A2_pin6(r_a2thr),
        .R_F1_3_B_R_F1_3_P_F1_pin3(~r_f1b),
        .R_Q_F1_8_F1_pin8(~r_f1c), .R_F1_13_R_F1_9_13_F1_pin13(r_f1c),
        .R_C1_5_E1_E1_pin13(r_e1c), .R_E1_8_E1_pin8(~r_e1c),
        .R_E1_9_1_R_E1_5_1_E1_pin1(r_e1a), .R_E1_6_R_E1_6_CA_E1_pin6(~r_e1a),
        .R_E1_11_E1_pin11(~r_e1d), .R_E1_12_LO_R_E1_12_CA_E1_pin12(r_e1d),
        .R_E1_3_R_E1_3_Z_E1_pin3(~r_e1b), .R_E1_2_R_E1_2_C1_E1_pin2(r_e1b),
        .R_D2_7_6_C_D2_D2_pin6(r_d2thr),
        .C1_pin5_RPM(x_rpm), .A2_pin3_DSPED1(x_dsped1), .F1_pin4_DSPED2(x_dsped2),
        .E1_pin5_CRSHEN(x_crshen), .D2_pin3_BDSHFT(x_bdshft));

    integer errors = 0, line = 0, x = 0, frame_px = 0;
    integer n_d1 = 0, n_d2low = 0, n_crsh = 0, n_bd = 0, n_e110 = 0, n_f19 = 0;
    integer bd_rises = 0, crsh_rises = 0, d1_len = 0, d1_run = 0, d2_fall = -1;
    integer d2_fall_slow = -1, d2_fall_fast = -1;
    reg prev_bd = 1'b0, prev_crsh = 1'b0, prev_d1 = 1'b0, prev_d2 = 1'b0;

    task check(input [255:0] what, input a, input b);
        if (a !== b) begin
            errors = errors + 1;
            if (errors <= 20)
                $display("FAIL line %0d pixel %0d: %0s module %b reference %b",
                         line, x, what, a, b);
        end
    endtask

    initial begin
        for (line = 0; line < 3000; line = line + 1) begin
            // inputs change at line starts only
            if (line == 100)  acc = 8'd255;
            if (line == 130)  begin hi = 1'b1; lo = 1'b0; end   // too early: bad shift
            if (line == 700)  begin hi = 1'b0; lo = 1'b1; end   // down: clears BD SHFT
            if (line == 1200) begin hi = 1'b1; lo = 1'b0; end   // up at speed: good shift
            if (line == 1600) ca = 1'b1;
            if (line == 1700) ca = 1'b0;
            if (line == 2200) acc = 8'd0;
            if (line == 2600) acc = 8'd255;
            vrst_n = (line % 262) != 0;
            if (line % 262 == 0) begin frame_px = 0; d2_fall = -1; end
            for (x = 0; x < 455; x = x + 1) begin
                #5 clk = 1'b1;
                #1;
                // the module's analog state and decisions into the reference
                r_hi = dut.s_hi; r_ca = dut.s_ca;
                r_a2thr = lvl(dut.vb); r_d2thr = lvl(dut.s_v6);
                r_e1a = dut.s_e1a; r_e1b = dut.s_e1b; r_e1c = dut.s_e1c;
                r_e1d = dut.s_e1d; r_f1b = dut.dsped2; r_f1c = dut.s_f1c;
                #5;
                check("DSPED1", m_dsped1, x_dsped1);
                check("DSPED2", m_dsped2, x_dsped2);
                check("CRSH EN", m_crshen, x_crshen);
                check("BD SHFT", m_bdshft, x_bdshft);
                check("E1.10", m_e110, ref10.E1_pin10_E2_pin13);
                check("E1.4", m_e14, ref10.E1_pin4_D2_pin2);
                check("F1.9", m_f19, ref10.F1_pin9_R_F1_9_13_R_Q_F1_9);
                check("C2 switch", dut.c2b_on, ref10.c2b.on);
                check("E2 switch a", dut.e2a_on, ref10.e2a.on);
                check("E2 switch b", dut.e2b_on, ref10.e2b.on);
                check("E2 switch c", dut.e2c_on, ref10.e2c.on);
                check("E2 switch d", dut.e2d_on, ref10.e2d.on);
                check("F2 switch", dut.f2c_on, ref10.f2c.on);
                // behaviour
                if (m_dsped1 && !prev_d1 && frame_px > 455)
                    begin errors = errors + 1; $display("FAIL DSPED1 rose outside /VRST, line %0d", line); end
                if (m_dsped1) d1_run = d1_run + 1;
                if (!m_dsped1 && prev_d1) begin d1_len = d1_run; d1_run = 0; end
                if (prev_d2 && !m_dsped2 && m_dsped1 && d2_fall < 0) d2_fall = frame_px;
                if (m_bdshft && !prev_bd) bd_rises = bd_rises + 1;
                if (m_crshen && !prev_crsh) crsh_rises = crsh_rises + 1;
                n_d1 = n_d1 + m_dsped1; n_d2low = n_d2low + !m_dsped2;
                n_crsh = n_crsh + m_crshen; n_bd = n_bd + m_bdshft;
                n_e110 = n_e110 + m_e110; n_f19 = n_f19 + !m_f19;
                prev_bd = m_bdshft; prev_crsh = m_crshen; prev_d1 = m_dsped1; prev_d2 = m_dsped2;
                frame_px = frame_px + 1;
                #4 clk = 1'b0;
            end
            if (line == 2 * 262 + 261) d2_fall_slow = d2_fall;   // frame 2: just floored
            if (line == 6 * 262 + 261) d2_fall_fast = d2_fall;   // frame 6: high gear, fast
            if (line == 120 && m_bdshft) begin errors = errors + 1; $display("FAIL BD SHFT before the shift"); end
            if (line == 690 && !m_bdshft) begin errors = errors + 1; $display("FAIL BD SHFT not held in high gear"); end
            if (line == 710 && m_bdshft) begin errors = errors + 1; $display("FAIL BD SHFT not cleared by the down shift"); end
            if (line == 1599 && !m_crshen) begin errors = errors + 1; $display("FAIL CRSH EN low at speed"); end
            if (line == 1650 && m_rpm > 16'sd100) begin errors = errors + 1; $display("FAIL CASTOP did not drop the speed (RPM %0d)", m_rpm); end
        end
        // DSPED1 lasts the A2 time: 0.325 R C from 12 V to 2/3 of 5 V,
        // 25K and 0.1 uF: about 0.80 ms = 5740 pixels (TP146)
        if (d1_len < 5600 || d1_len > 5900) begin
            errors = errors + 1; $display("FAIL DSPED1 lasts %0d pixels", d1_len);
        end
        // DSPED2 falls later at a higher speed (TP145)
        if (!(d2_fall_slow > 0 && d2_fall_fast > d2_fall_slow)) begin
            errors = errors + 1;
            $display("FAIL DSPED2 falls at pixel %0d (slow) and %0d (fast)", d2_fall_slow, d2_fall_fast);
        end
        if (bd_rises != 1) begin errors = errors + 1; $display("FAIL BD SHFT rose %0d times", bd_rises); end
        if (crsh_rises < 1) begin errors = errors + 1; $display("FAIL CRSH EN never rose"); end
        if (n_e110 == 0) begin errors = errors + 1; $display("FAIL E1.10 never high"); end
        $display("info: DSPED1 %0d px; DSPED2 falls at %0d px (frame 2) and %0d px (frame 6); BD SHFT %0d px; CRSH EN rises %0d",
                 d1_len, d2_fall_slow, d2_fall_fast, n_bd, crsh_rises);
        if (errors == 0)
            $display("PASS sheet 10: module = reference on 13 signals over %0d pixels; DSPED1, DSPED2, CRSH EN, BD SHFT, CASTOP behave", 3000 * 455);
        $finish;
    end
endmodule
`default_nettype wire
