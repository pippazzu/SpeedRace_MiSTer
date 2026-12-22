// The reference cells of tests/ttl_ref_cells.v against the function tables
// of the TI data sheets: 74151 (SDLS054), 74192
// (SDLS074), 7448 (SDLS111 table T2), 7490 (SDLS940A), 7445 (SDLS110) and
// the 7474 row with preset and clear both low (SDLS119). The expected
// values are typed here from the data sheets, not from the cells.
// sources: tests/ttl_ref_cells.v
// top: tb_ttl_cells
`timescale 1ns/1ps

module tb_ttl_cells;
    integer fails = 0, i;
    task check(input cond, input [8*64-1:0] what);
        if (!cond) begin
            fails = fails + 1;
            $display("FAIL %0s (i=%0d)", what, i);
        end
    endtask

    // ---- 74151 -------------------------------------------------------------
    reg [7:0] d151 = 8'b1011_0010;
    reg [2:0] s151 = 0;
    reg g151 = 0;
    wire y151, w151;
    ref_74151 u151(.d0(d151[0]),.d1(d151[1]),.d2(d151[2]),.d3(d151[3]),
        .d4(d151[4]),.d5(d151[5]),.d6(d151[6]),.d7(d151[7]),.a(s151[0]),
        .b(s151[1]),.c(s151[2]),.g_n(g151),.y(y151),.w(w151));

    // ---- 7445 ---------------------------------------------------------------
    reg [3:0] v45 = 0;
    wire [9:0] y45;
    ref_7445 u45(.a(v45[0]),.b(v45[1]),.c(v45[2]),.d(v45[3]),.y0(y45[0]),
        .y1(y45[1]),.y2(y45[2]),.y3(y45[3]),.y4(y45[4]),.y5(y45[5]),
        .y6(y45[6]),.y7(y45[7]),.y8(y45[8]),.y9(y45[9]));

    // ---- 7448 ---------------------------------------------------------------
    reg [3:0] v48 = 0;
    reg lt = 1, bi = 1, rbi = 1;
    wire [6:0] seg;                    // {a, b, c, d, e, f, g}
    ref_7448 u48(.a(v48[0]),.b(v48[1]),.c(v48[2]),.d(v48[3]),.lt_n(lt),
        .bi_n(bi),.rbi_n(rbi),.oa(seg[6]),.ob(seg[5]),.oc(seg[4]),.od(seg[3]),
        .oe(seg[2]),.of(seg[1]),.og(seg[0]));
    // SDLS111 table T2, outputs a b c d e f g for codes 0-15 (1 = H)
    reg [6:0] t2 [0:15];
    initial begin
        t2[0]  = 7'b1111110; t2[1]  = 7'b0110000; t2[2]  = 7'b1101101;
        t2[3]  = 7'b1111001; t2[4]  = 7'b0110011; t2[5]  = 7'b1011011;
        t2[6]  = 7'b0011111; t2[7]  = 7'b1110000; t2[8]  = 7'b1111111;
        t2[9]  = 7'b1110011; t2[10] = 7'b0001101; t2[11] = 7'b0011001;
        t2[12] = 7'b0100011; t2[13] = 7'b1001011; t2[14] = 7'b0001111;
        t2[15] = 7'b0000000;
    end

    // ---- 7490 ---------------------------------------------------------------
    reg cka = 1, r0 = 0, r9 = 0, observe = 0;
    wire [3:0] q90;                    // QD QC QB QA
    // BCD count: QA into CKB (SDLS940A note A)
    ref_7490 u90(.cka(cka),.ckb(q90[0]),.r01(r0),.r02(r0),.r91(r9),.r92(r9),
        .observe(observe),.qa(q90[0]),.qb(q90[1]),.qc(q90[2]),.qd(q90[3]));

    // ---- 74192 --------------------------------------------------------------
    reg up = 1, down = 1, ld_n = 1, clr = 0;
    reg [3:0] dat = 4'd7;
    wire [3:0] q92;
    wire co_n, bo_n;
    ref_74192 u92(.a(dat[0]),.b(dat[1]),.c(dat[2]),.d(dat[3]),.up(up),
        .down(down),.ld_n(ld_n),.clr(clr),.observe(observe),.qa(q92[0]),
        .qb(q92[1]),.qc(q92[2]),.qd(q92[3]),.co_n(co_n),.bo_n(bo_n));

    // ---- 7474 ---------------------------------------------------------------
    reg pr_n = 1, clr_n = 1, d74 = 0, cp74 = 0;
    wire q74, qn74;
    ref_7474 u74(.clr_n(clr_n),.d(d74),.cp(cp74),.pr_n(pr_n),
        .observe(observe),.q(q74),.q_n(qn74));

    initial begin
        #5 observe = 1;
        // 74151: Y = D[CBA], W = not Y; strobe high: Y low, W high
        for (i = 0; i < 8; i = i + 1) begin
            s151 = i; #5;
            check(y151 == d151[i] && w151 == ~d151[i], "74151 select");
        end
        g151 = 1; #5;
        check(y151 == 0 && w151 == 1, "74151 strobe high: Y L, W H");

        // 7445: output n low for code n, all off for 10-15
        for (i = 0; i < 16; i = i + 1) begin
            v45 = i; #5;
            check(y45 == (i < 10 ? ~(10'd1 << i) : 10'h3FF), "7445 table");
        end

        // 7448: table T2, then BI, RBI and LT rows
        for (i = 0; i < 16; i = i + 1) begin
            v48 = i; #5;
            check(seg == t2[i], "7448 table T2");
        end
        bi = 0; v48 = 8; #5; check(seg == 0, "7448 BI low: all L");
        lt = 0; #5;          check(seg == 0, "7448 BI low wins over LT");
        bi = 1; #5;          check(seg == 7'h7F, "7448 LT low: all H");
        lt = 1; rbi = 0; v48 = 0; #5; check(seg == 0, "7448 RBI low, code 0: all L");
        v48 = 1; #5;         check(seg == t2[1], "7448 RBI low, code 1: shown");
        rbi = 1;

        // 7490: reset, BCD count 0-9-0 on CKA falling, R9 wins over R0
        r0 = 1; #5; check(q90 == 0, "7490 R0: 0");
        r0 = 0; #5;
        for (i = 1; i <= 10; i = i + 1) begin
            cka = 0; #10; cka = 1; #10;
            check(q90 == i % 10, "7490 BCD count sequence");
        end
        r9 = 1; r0 = 1; #5; check(q90 == 9, "7490 R9 wins over R0: 9");
        r9 = 0; #5;         check(q90 == 0, "7490 R0 alone: 0");
        r0 = 0; #5;

        // 74192: clear, load, count up 0-9 with carry, down with borrow
        clr = 1; #5; check(q92 == 0, "74192 CLR high clears");
        clr = 0; ld_n = 0; #5; check(q92 == 7, "74192 LOAD low loads 7");
        ld_n = 1; dat = 0; ld_n = 0; #5; ld_n = 1; #5;
        for (i = 1; i <= 10; i = i + 1) begin
            up = 0; #5;
            check(co_n == (q92 != 9), "74192 /CO low only at 9 with UP low");
            up = 1; #5;
            check(q92 == i % 10, "74192 up count 0-9");
            check(co_n == 1, "74192 /CO high with UP high");
        end
        for (i = 9; i >= 0; i = i - 1) begin
            down = 0; #5;
            check(bo_n == (q92 != 0), "74192 /BO low only at 0 with DOWN low");
            down = 1; #5;
            check(q92 == (i + 10) % 10, "74192 down count");
        end
        up = 0; down = 0; #5; up = 1; down = 1; #5;   // no count without the other high

        // 7474: PRE and CLR both low: Q and /Q both high (SDLS119)
        pr_n = 0; clr_n = 0; #5;
        check(q74 == 1 && qn74 == 1, "7474 PRE and CLR low: Q H, /Q H");
        clr_n = 1; #5; check(q74 == 1 && qn74 == 0, "7474 PRE low: Q H");
        pr_n = 1; clr_n = 0; #5; check(q74 == 0 && qn74 == 1, "7474 CLR low: Q L");
        clr_n = 1; d74 = 1; #5; cp74 = 1; #5;
        check(q74 == 1 && qn74 == 0, "7474 clocks D");

        if (fails == 0) $display("PASS tb_ttl_cells");
        else $display("%0d failures", fails);
        $finish;
    end
endmodule
