// SPDX-License-Identifier: GPL-3.0-or-later
// Cells of the pin-wired references (tests/sheet_NN_reference.v, generated
// by scripts/net2v.py). One module per gate or flip-flop of a 74xx package;
// the generator knows which pins each section has. These are test models
// only and share no code with rtl.
//
// Every stage takes 1 ns. That only gives the settling order; it is NOT a
// measured TTL delay. Flip-flops and counters have real clock edges and
// asynchronous clears. Their `observe` input is a test fixture: while it is
// low they ignore every edge, so the X-to-value events of start-up are not
// taken as clocks. INIT is the power-up state, for simulation only; a
// testbench may also set q directly before raising `observe`.
`timescale 1ns/1ps
`default_nettype none

module ref_7400(input wire a, b, output wire y);     // 2-input NAND
    assign #1 y = ~(a & b);
endmodule

module ref_7402(input wire a, b, output wire y);     // 2-input NOR
    assign #1 y = ~(a | b);
endmodule

module ref_7404(input wire a, output wire y);        // inverter
    assign #1 y = ~a;
endmodule

// 7406: open-collector inverter. The reference gives it a plain logic
// output; each one drives its own wire (a lamp transistor's base resistor).
module ref_7406(input wire a, output wire y);
    assign #1 y = ~a;
endmodule

module ref_7408(input wire a, b, output wire y);     // 2-input AND
    assign #1 y = a & b;
endmodule

module ref_7410(input wire a, b, c, output wire y);  // 3-input NAND
    assign #1 y = ~(a & b & c);
endmodule

module ref_7420(input wire a, b, c, d, output wire y);   // 4-input NAND
    assign #1 y = ~(a & b & c & d);
endmodule

module ref_7427(input wire a, b, c, output wire y);  // 3-input NOR
    assign #1 y = ~(a | b | c);
endmodule

// Half a 7425: 4-input NOR with strobe G (sheet 2)
module ref_7425(input wire a, b, g, c, d, output wire y);
    assign #1 y = ~((a | b | c | d) & g);
endmodule

module ref_7430(input wire a, b, c, d, e, f, g, h, output wire y);  // 8-input NAND
    assign #1 y = ~(a & b & c & d & e & f & g & h);
endmodule

module ref_7432(input wire a, b, output wire y);     // 2-input OR
    assign #1 y = a | b;
endmodule

module ref_7486(input wire a, b, output wire y);     // 2-input XOR
    assign #1 y = a ^ b;
endmodule

// Half a 7474: D, rising-edge clock, asynchronous /PR and /CLR. /PR and
// /CLR act by level (a preset still held low when the clear is released
// sets the flip-flop), /CLR first. With both low both outputs are high, as
// in TI's function table (SDLS119, checked 19 November 2026); that state
// does not persist, so the stored bit keeps /CLR first.
module ref_7474 #(parameter INIT = 1'b1)(
    input  wire clr_n, d, cp, pr_n, observe,
    output wire q, q_n
);
    reg r = INIT;
    assign q   = (observe && !pr_n)  ? 1'b1 : (observe && !clr_n) ? 1'b0 : r;
    assign q_n = (observe && !clr_n) ? 1'b1 : (observe && !pr_n)  ? 1'b0 : ~r;
    always @(posedge cp) if (observe && clr_n && pr_n) r <= #1 d;
    always @(clr_n or pr_n or observe) if (observe) begin
        if (!clr_n) r <= #1 1'b0;
        else if (!pr_n) r <= #1 1'b1;
    end
endmodule

// Half a 74107: JK, falling-edge clock, asynchronous /CLR (by level)
module ref_74107 #(parameter INIT = 1'b0)(
    input  wire j, cp, k, clr_n, observe,
    output wire q, q_n
);
    reg r = INIT;
    assign q = r, q_n = ~r;
    always @(negedge cp) if (observe && clr_n) begin
        case ({j, k})
            2'b01: r <= #1 1'b0;
            2'b10: r <= #1 1'b1;
            2'b11: r <= #1 ~r;
            default: ;
        endcase
    end
    always @(clr_n or observe) if (observe && !clr_n) r <= #1 1'b0;
endmodule

// 7493: divide by 2 (clock A, QA) and ripple divide by 8 (clock B, QB QC
// QD), all on falling edges; both R0 inputs high clear all four
module ref_7493 #(parameter [3:0] INIT = 4'd0)(
    input  wire cka, ckb, r01, r02, observe,
    output wire qa, qb, qc, qd
);
    reg [3:0] r = INIT;
    wire clr = r01 & r02;
    assign {qd, qc, qb, qa} = r;
    always @(negedge cka or posedge clr) if (observe) begin
        if (clr) r[0] <= #1 1'b0; else r[0] <= #1 ~r[0];
    end
    always @(negedge ckb or posedge clr) if (observe) begin
        if (clr) r[1] <= #1 1'b0; else r[1] <= #1 ~r[1];
    end
    always @(negedge r[1] or posedge clr) if (observe) begin
        if (clr) r[2] <= #1 1'b0; else r[2] <= #1 ~r[2];
    end
    always @(negedge r[2] or posedge clr) if (observe) begin
        if (clr) r[3] <= #1 1'b0; else r[3] <= #1 ~r[3];
    end
endmodule

// 74161: synchronous 4-bit binary counter (sheet 2). On a rising clock
// edge: /LOAD low loads D C B A; else with ENP and ENT high it counts.
// /CLR low clears at once (by level). RCO = QA QB QC QD and ENT.
module ref_74161 #(parameter [3:0] INIT = 4'd0)(
    input  wire clr_n, cp, a, b, c, d, enp, ld_n, ent, observe,
    output wire qa, qb, qc, qd, rco
);
    reg [3:0] r = INIT;
    assign {qd, qc, qb, qa} = r;
    assign #1 rco = &r & ent;
    always @(posedge cp) if (observe && clr_n) begin
        if (!ld_n)            r <= #1 {d, c, b, a};
        else if (enp && ent)  r <= #1 r + 4'd1;
    end
    always @(clr_n or observe) if (observe && !clr_n) r <= #1 4'd0;
endmodule

// 74150: 16-to-1 data selector (sheet 8); W is the inverted selected input,
// high while the strobe G is high.
module ref_74150(
    input  wire e0, e1, e2, e3, e4, e5, e6, e7,
    input  wire e8, e9, e10, e11, e12, e13, e14, e15,
    input  wire g, a, b, c, d,
    output wire w
);
    wire [15:0] e = {e15, e14, e13, e12, e11, e10, e9, e8,
                     e7, e6, e5, e4, e3, e2, e1, e0};
    assign #1 w = g | ~e[{d, c, b, a}];
endmodule

// 741 and LM380 (sheet 6): amplifiers. Like the LM3900, the reference
// cannot compute the analog signal; the input wires carry the analog
// model's decision and the output follows it.
module ref_741(input wire inp, inn, output wire out);
    assign #1 out = (inp === 1'b1) && (inn === 1'b0);
endmodule
module ref_LM380(input wire inp, inn, output wire out);
    assign #1 out = (inp === 1'b1) && (inn === 1'b0);
endmodule

// The five cells below: added 19 November 2026, from the TI data sheets
// (74151 SDLS054, 74192 SDLS074, 7448 SDLS111, 7490 SDLS940A, 7445
// SDLS110), cross-checked with DICE's chip files; the data sheet wins.

// 74151: 8-to-1 data selector. Y = D[CBA] while /G is low; W = not Y.
module ref_74151(
    input  wire d0, d1, d2, d3, d4, d5, d6, d7, a, b, c, g_n,
    output wire y, w
);
    wire [7:0] dd = {d7, d6, d5, d4, d3, d2, d1, d0};
    assign #1 y = ~g_n & dd[{c, b, a}];
    assign #1 w = ~(~g_n & dd[{c, b, a}]);
endmodule

// 74192: BCD up/down counter. Counts on the rising edge of UP while DOWN
// is high, or of DOWN while UP is high. The next-state equations are DICE's;
// for the codes 0-9 they give the data sheet's BCD sequence, but for the
// illegal codes 10-15 SDLS074 has no state table, so that part is DICE's
// and not checked against a data sheet. CLR high clears and /LOAD low
// loads D C B A at once, CLR first. /CO is low while the count is 9 and UP
// is low; /BO is low while the count is 0 and DOWN is low.
module ref_74192 #(parameter [3:0] INIT = 4'd0)(
    input  wire a, b, c, d, up, down, ld_n, clr, observe,
    output wire qa, qb, qc, qd, co_n, bo_n
);
    reg [3:0] r = INIT;              // QD QC QB QA
    assign {qd, qc, qb, qa} = r;
    assign #1 co_n = ~(r[0] & r[3] & ~up);
    assign #1 bo_n = |r | down;
    wire A = r[0], B = r[1], C = r[2], D = r[3];
    always @(posedge up) if (observe && !clr && ld_n && down)
        r <= #1 {(A & D) ? ~D : D ^ (A & B & C),
                 C ^ (A & B),
                 B ^ (A & ~D),
                 ~A};
    always @(posedge down) if (observe && !clr && ld_n && up)
        r <= #1 {~((A | B | C) ^ D),
                 C ^ (~A & ~B & (C | D)),
                 B ^ (~A & (B | C | D)),
                 ~A};
    always @(clr or ld_n or a or b or c or d or observe) if (observe) begin
        if (clr)        r <= #1 4'd0;
        else if (!ld_n) r <= #1 {d, c, b, a};
    end
endmodule

// 7448: BCD to 7-segment decoder, outputs high for a lit segment. /BI low
// blanks; /LT low lights all; code 0 with /RBI low blanks. Pin 4 is the
// input /BI only (the /RBO output is not modelled).
module ref_7448(
    input  wire a, b, c, d, lt_n, bi_n, rbi_n,
    output wire oa, ob, oc, od, oe, of, og
);
    // segment patterns for codes 0-15, bit n = code n (TI SDLS111 table T2)
    localparam [15:0] SA = 16'b0010_0011_1010_1101, SB = 16'b0001_0011_1001_1111,
                      SC = 16'b0000_1011_1111_1011, SD = 16'b0110_1101_0110_1101,
                      SE = 16'b0100_0101_0100_0101, SF = 16'b0111_0011_0111_0001,
                      SG = 16'b0111_1111_0111_1100;
    wire [3:0] v = {d, c, b, a};
    wire blank = ~bi_n | (lt_n & ~rbi_n & (v == 4'd0));
    wire test  = bi_n & ~lt_n;
    assign #1 oa = ~blank & (test | SA[v]);
    assign #1 ob = ~blank & (test | SB[v]);
    assign #1 oc = ~blank & (test | SC[v]);
    assign #1 od = ~blank & (test | SD[v]);
    assign #1 oe = ~blank & (test | SE[v]);
    assign #1 of = ~blank & (test | SF[v]);
    assign #1 og = ~blank & (test | SG[v]);
endmodule

// 7490: decade counter. QA toggles on CKA falling. On CKB falling: QB
// toggles unless QD is high (then 0); QD goes to 0 if it was 1, to 1 if
// QB and QC are both 1. QC toggles on QB falling. R9 (both high) sets 9
// and wins over R0 (both high), which clears.
module ref_7490 #(parameter [3:0] INIT = 4'd0)(
    input  wire cka, ckb, r01, r02, r91, r92, observe,
    output wire qa, qb, qc, qd
);
    reg [3:0] r = INIT;              // QD QC QB QA
    assign {qd, qc, qb, qa} = r;
    wire set9 = r91 & r92, clr0 = r01 & r02;
    always @(negedge cka) if (observe && !set9 && !clr0) r[0] <= #1 ~r[0];
    always @(negedge ckb) if (observe && !set9 && !clr0) begin
        r[1] <= #1 r[3] ? 1'b0 : ~r[1];
        r[3] <= #1 r[3] ? 1'b0 : (r[1] & r[2]) ? 1'b1 : r[3];
    end
    always @(negedge r[1]) if (observe && !set9 && !clr0) r[2] <= #1 ~r[2];
    always @(set9 or clr0 or observe) if (observe) begin
        if (set9)      r <= #1 4'b1001;
        else if (clr0) r <= #1 4'b0000;
    end
endmodule

// 7445: BCD-to-decimal decoder (open-collector outputs, seen as logic
// levels). Output n is low when D C B A = n.
module ref_7445(
    input  wire a, b, c, d,
    output wire y0, y1, y2, y3, y4, y5, y6, y7, y8, y9
);
    wire [3:0] v = {d, c, b, a};
    wire [15:0] sel = 16'h0001 << v;
    assign #1 {y9, y8, y7, y6, y5, y4, y3, y2, y1, y0} = ~sel[9:0];
endmodule

// 74153: dual 4-to-1 data selector (sheet 3). Each Y is the selected C
// input while its strobe is low, low while the strobe is high.
module ref_74153(
    input  wire g1_n, g2_n, a, b,
    input  wire c10, c11, c12, c13, c20, c21, c22, c23,
    output wire y1, y2
);
    wire [3:0] c1 = {c13, c12, c11, c10};
    wire [3:0] c2 = {c23, c22, c21, c20};
    assign #1 y1 = ~g1_n & c1[{b, a}];
    assign #1 y2 = ~g2_n & c2[{b, a}];
endmodule

// 74154: 4-to-16 line decoder (sheet 4). Output n is low when D C B A = n
// and both enables are low; every output is high otherwise.
module ref_74154(
    input  wire g1_n, g2_n, a, b, c, d,
    output wire y0, y1, y2, y3, y4, y5, y6, y7,
    output wire y8, y9, y10, y11, y12, y13, y14, y15
);
    wire [15:0] sel = (g1_n | g2_n) ? 16'h0000 : (16'h0001 << {d, c, b, a});
    assign #1 {y15, y14, y13, y12, y11, y10, y9, y8,
               y7, y6, y5, y4, y3, y2, y1, y0} = ~sel;
endmodule

// 555 timer: the two comparators and the flip-flop only. The timing parts
// are outside the cell. Pins 2 (trig) and 6 (thr) are analog nodes that
// carry three levels: 0 = below 1/3 Vcc, z = between, 1 = above 2/3 Vcc.
// A low reset (pin 4) wins, then the trigger, then the threshold. `dis`
// (pin 7) is 0 while the discharge transistor conducts. `cv` (pin 5) is not
// used: what it does to the thresholds is in the timing parts' stand-in.
module ref_555 #(parameter INIT = 1'b0)(
    input  wire trig, thr, rst_n, cv,
    output wire out, dis
);
    reg r = INIT;
    assign #1 out = r;
    assign #1 dis = r;
    always @(trig or thr or rst_n) begin
        if (rst_n === 1'b0) r = 1'b0;
        else if (trig === 1'b0) r = 1'b1;
        else if (thr === 1'b1) r = 1'b0;
    end
endmodule

// One switch of a CD4016 (sheet 10). The two signal pins are analog and
// the cell does nothing with them; `on` is the switch state (control pin
// high), which the testbench reads through the hierarchy (ref.e2b.on).
module ref_4016(input wire x, y, ctl);
    wire on = (ctl === 1'b1);
endmodule

// One amplifier of an LM3900 (sheet 10). A Norton amplifier compares the
// currents into its two inputs; a logic reference cannot compute them.
// The testbench drives the + input's wire with 1 when the analog model
// says the + current is the larger and the - input's wire with the
// opposite. The output is then high when the + current wins. For an
// amplifier used as a linear amplifier (C1, amplifier a) the output is
// not meaningful in the reference.
module ref_3900(input wire inp, inn, output wire out);
    assign #1 out = (inp === 1'b1) && (inn === 1'b0);
endmodule

`default_nettype wire
