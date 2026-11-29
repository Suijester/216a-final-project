/* Carried over from Lab 1 (64-bit adder optimized by AI for timing)! */

// =============================================================================
// adder64_ling_sp4 : 64-bit sparse-4 Ling / Kogge-Stone carry-select adder
//
//   {cout, sum} = a + b + cin        (cin enters at bit 0, cout leaves bit 63)
//
// Architecture (critical path = 6 prefix gates + 1 mux, no separate PG level):
//
//   * cin folded into bit 0      g0' = maj(a0, b0, cin)  -> 64-column tree, so
//                                the tree is 6 levels deep, not ceil(log2 65)=7.
//   * Ling pseudo-carries        H[i:j] = g_i + G[i-1:j],   c_{i+1} = t_i & H[i:0]
//                                The first prefix level H[i:i-1] = g_i + g_{i-1}
//                                is computed straight from a/b in ONE AOI22 gate
//                                (the bitwise PG level disappears).
//   * Sparse-4 tree              only every 4th Ling carry H[4k+3:0] is built:
//                                L1-L2 : 4-bit group (H,I) inside each nibble
//                                L3-L6 : Kogge-Stone over the 16 nibble tops
//   * Alternating polarity       odd levels  : true in  -> inverted out (AOI21/NAND2)
//                                even levels : inv. in  -> true out     (OAI21/NOR2)
//                                so no inverters sit on the critical path.
//   * Carry-select sums          each nibble precomputes S0 (carry-in = 0) and
//                                SH (carry-in = t_{4k-1}, the Ling correction)
//                                off the critical path; the Ling carry H[4k-1:0]
//                                drives the select pin of four MUX2s.
//
// Each cell type is its own module so that Genus, with auto-ungrouping and
// boundary optimisation turned off (see syn/genus_adder64.tcl), maps every cell
// on its own and can't merge the prefix tree back into some other adder.
// =============================================================================

// ---------------------------------------------------------------------------
// Level-1 Ling cell, columns (i, i-1), I uses columns (i-1, i-2).  Output inverted.
//   hn = ~(g_i | g_{i-1})            AOI22
//   tn = ~(t_{i-1} & t_{i-2})        OAI22
// ---------------------------------------------------------------------------
module ling_l1_n (
    input  wire ai, bi,   // column i
    input  wire aj, bj,   // column i-1
    input  wire ak, bk,   // column i-2
    output wire hn,
    output wire tn
);
    assign hn = ~((ai & bi) | (aj & bj));
    assign tn = ~((aj | bj) & (ak | bk));
endmodule

// ---------------------------------------------------------------------------
// Level-1 Ling cell for columns (1, 0) with cin folded into column 0.
//   hn = ~(g_1 | maj(a0, b0, cin))   no I needed (span reaches bit 0)
// ---------------------------------------------------------------------------
module ling_l1_cin_n (
    input  wire a1, b1,
    input  wire a0, b0,
    input  wire cin,
    output wire hn
);
    assign hn = ~((a1 & b1) | (a0 & b0) | (cin & (a0 | b0)));
endmodule

// ---------------------------------------------------------------------------
// Prefix cells.  Ling operator:  H = H_hi | (I_hi & H_lo),  I = I_hi & I_lo
// ---------------------------------------------------------------------------
// inverted inputs -> true outputs (even levels)
module ling_blk_p (
    input  wire hn_hi, tn_hi, hn_lo, tn_lo,
    output wire h, t
);
    assign h = ~(hn_hi & (tn_hi | hn_lo));   // OAI21
    assign t = ~(tn_hi | tn_lo);             // NOR2
endmodule

module ling_gry_p (
    input  wire hn_hi, tn_hi, hn_lo,
    output wire h
);
    assign h = ~(hn_hi & (tn_hi | hn_lo));   // OAI21
endmodule

// true inputs -> inverted outputs (odd levels)
module ling_blk_n (
    input  wire h_hi, t_hi, h_lo, t_lo,
    output wire hn, tn
);
    assign hn = ~(h_hi | (t_hi & h_lo));     // AOI21
    assign tn = ~(t_hi & t_lo);              // NAND2
endmodule

module ling_gry_n (
    input  wire h_hi, t_hi, h_lo,
    output wire hn
);
    assign hn = ~(h_hi | (t_hi & h_lo));     // AOI21
endmodule

// ---------------------------------------------------------------------------
// Nibble 0 sums (bits 3:0).  cin is the true carry-in; short local lookahead.
// Not on the critical path.
// ---------------------------------------------------------------------------
module grp0_sum (
    input  wire [3:0] a, b,
    input  wire       cin,
    output wire [3:0] sum
);
    wire [3:0] g = a & b;
    wire [3:0] t = a | b;
    wire [3:0] p = a ^ b;
    wire c1 = g[0] | (t[0] & cin);
    wire c2 = g[1] | (t[1] & g[0]) | (t[1] & t[0] & cin);
    wire c3 = g[2] | (t[2] & g[1]) | (t[2] & t[1] & g[0]) | (t[2] & t[1] & t[0] & cin);
    assign sum = p ^ {c3, c2, c1, cin};
endmodule

// ---------------------------------------------------------------------------
// Nibble k>=1 conditional sums (off the critical path).
//   s0 : sums if the nibble's carry-in = 0
//   sh : sums if the nibble's carry-in = tprev (= t_{4k-1}); used when the Ling
//        carry H[4k-1:0] = 1, because the real carry is c_{4k} = t_{4k-1} & H.
// ---------------------------------------------------------------------------
module ling_csel_grp4 (
    input  wire [3:0] a, b,
    input  wire       tprev,
    output wire [3:0] s0,
    output wire [3:0] sh
);
    wire [3:0] g = a & b;
    wire [3:0] t = a | b;
    wire [3:0] p = a ^ b;
    // local carries, carry-in = 0
    wire z1 = g[0];
    wire z2 = g[1] | (t[1] & g[0]);
    wire z3 = g[2] | (t[2] & g[1]) | (t[2] & t[1] & g[0]);
    // local carries, carry-in = 1
    wire o1 = t[0];
    wire o2 = g[1] | (t[1] & t[0]);
    wire o3 = g[2] | (t[2] & g[1]) | (t[2] & t[1] & t[0]);
    wire [3:0] s1 = p ^ {o3, o2, o1, 1'b1};
    assign s0 = p ^ {z3, z2, z1, 1'b0};
    assign sh = tprev ? s1 : s0;
endmodule

// ---------------------------------------------------------------------------
// Final sum select: sel is the late-arriving Ling carry -> MUX2 select pin.
// ---------------------------------------------------------------------------
module sum_sel4 (
    input  wire       sel,
    input  wire [3:0] s0,
    input  wire [3:0] sh,
    output wire [3:0] sum
);
    assign sum = sel ? sh : s0;
endmodule

// =============================================================================
// Top level
// =============================================================================
module adder64_ling_sp4 (
    input  wire [63:0] a,
    input  wire [63:0] b,
    input  wire        cin,
    output wire [63:0] sum,
    output wire        cout
);
    localparam NG = 16;   // number of 4-bit groups

    // hv/tv hold Ling (H, I) for group node k after level L at index L*NG+k.
    // Polarity: odd L -> inverted, even L -> true.
    wire [7*NG-1:0] hv;
    wire [7*NG-1:0] tv;

    // ---------------- Level 1 : fused PG + first Ling level -----------------
    wire [NG-1:0] h1n_hi, t1n_hi;   // span [4k+3 : 4k+2]
    wire [NG-1:0] h1n_lo, t1n_lo;   // span [4k+1 : 4k  ]

    genvar k, L;
    generate
        for (k = 0; k < NG; k = k + 1) begin : g_l1
            ling_l1_n u_hi (
                .ai(a[4*k+3]), .bi(b[4*k+3]),
                .aj(a[4*k+2]), .bj(b[4*k+2]),
                .ak(a[4*k+1]), .bk(b[4*k+1]),
                .hn(h1n_hi[k]), .tn(t1n_hi[k]));
            if (k == 0) begin : g_lo0
                ling_l1_cin_n u_lo (
                    .a1(a[1]), .b1(b[1]), .a0(a[0]), .b0(b[0]), .cin(cin),
                    .hn(h1n_lo[0]));
                assign t1n_lo[0] = 1'b1;  // unused (span reaches bit 0)
            end else begin : g_lo
                ling_l1_n u_lo (
                    .ai(a[4*k+1]), .bi(b[4*k+1]),
                    .aj(a[4*k]),   .bj(b[4*k]),
                    .ak(a[4*k-1]), .bk(b[4*k-1]),
                    .hn(h1n_lo[k]), .tn(t1n_lo[k]));
            end
        end
    endgenerate

    // ---------------- Level 2 : nibble (H,I), true polarity -----------------
    generate
        for (k = 0; k < NG; k = k + 1) begin : g_l2
            if (k == 0) begin : g_gry
                ling_gry_p u (.hn_hi(h1n_hi[0]), .tn_hi(t1n_hi[0]), .hn_lo(h1n_lo[0]),
                              .h(hv[2*NG+0]));
                assign tv[2*NG+0] = 1'b0;  // unused
            end else begin : g_blk
                ling_blk_p u (.hn_hi(h1n_hi[k]), .tn_hi(t1n_hi[k]),
                              .hn_lo(h1n_lo[k]), .tn_lo(t1n_lo[k]),
                              .h(hv[2*NG+k]), .t(tv[2*NG+k]));
            end
        end
    endgenerate

    // ---------------- Levels 3..6 : Kogge-Stone over 16 group tops ----------
    generate
        for (L = 3; L <= 6; L = L + 1) begin : g_ks
            // distance in groups = 1 << (L-3)  (written inline: Verilog-2001
            // does not allow localparam inside a generate block)
            for (k = 0; k < NG; k = k + 1) begin : g_node
                if (k < (1 << (L-3))) begin : g_pass
                    // already complete: invert to keep this level's polarity
                    assign hv[L*NG+k] = ~hv[(L-1)*NG+k];
                    assign tv[L*NG+k] = 1'b0;
                end else if (k < (2 << (L-3))) begin : g_gry
                    // lower operand already reaches bit 0 -> gray cell
                    if (L % 2) begin : g_n
                        ling_gry_n u (.h_hi(hv[(L-1)*NG+k]), .t_hi(tv[(L-1)*NG+k]),
                                      .h_lo(hv[(L-1)*NG+k-(1 << (L-3))]), .hn(hv[L*NG+k]));
                    end else begin : g_p
                        ling_gry_p u (.hn_hi(hv[(L-1)*NG+k]), .tn_hi(tv[(L-1)*NG+k]),
                                      .hn_lo(hv[(L-1)*NG+k-(1 << (L-3))]), .h(hv[L*NG+k]));
                    end
                    assign tv[L*NG+k] = 1'b0;
                end else begin : g_blk
                    if (L % 2) begin : g_n
                        ling_blk_n u (.h_hi(hv[(L-1)*NG+k]), .t_hi(tv[(L-1)*NG+k]),
                                      .h_lo(hv[(L-1)*NG+k-(1 << (L-3))]), .t_lo(tv[(L-1)*NG+k-(1 << (L-3))]),
                                      .hn(hv[L*NG+k]), .tn(tv[L*NG+k]));
                    end else begin : g_p
                        ling_blk_p u (.hn_hi(hv[(L-1)*NG+k]), .tn_hi(tv[(L-1)*NG+k]),
                                      .hn_lo(hv[(L-1)*NG+k-(1 << (L-3))]), .tn_lo(tv[(L-1)*NG+k-(1 << (L-3))]),
                                      .h(hv[L*NG+k]), .t(tv[L*NG+k]));
                    end
                end
            end
        end
    endgenerate

    // Unused low slots (levels 0,1 are not stored in hv/tv).
    assign hv[2*NG-1:0] = {2*NG{1'b0}};
    assign tv[2*NG-1:0] = {2*NG{1'b0}};

    // ---------------- Sums -------------------------------------------------
    grp0_sum u_g0 (.a(a[3:0]), .b(b[3:0]), .cin(cin), .sum(sum[3:0]));

    generate
        for (k = 1; k < NG; k = k + 1) begin : g_sum
            wire [3:0] s0, sh;
            ling_csel_grp4 u_pre (
                .a(a[4*k+3:4*k]), .b(b[4*k+3:4*k]),
                .tprev(a[4*k-1] | b[4*k-1]),
                .s0(s0), .sh(sh));
            sum_sel4 u_sel (
                .sel(hv[6*NG+k-1]),          // H[4k-1:0], true polarity
                .s0(s0), .sh(sh), .sum(sum[4*k+3:4*k]));
        end
    endgenerate

    // ---------------- Carry out: c64 = t63 & H[63:0] ------------------------
    assign cout = (a[63] | b[63]) & hv[6*NG+NG-1];

endmodule

/* Sequential Wrapper for Top-Level Integration */
module adder64(
    input wire [63:0] a,
    input wire [63:0] b,
    input wire cin,
    input wire clk,
    input wire reset_n,
    input wire start,
    output wire [63:0] sum,
    output wire cout,
    output reg done
);

    reg [63:0] a_r, b_r;
    reg cin_r;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            done <= 1'b0;
            a_r <= 64'b0;
            b_r <= 64'b0;
            cin_r <= 1'b0;
        end
        else begin
            done <= start;
            if (start) begin
                a_r <= a;
                b_r <= b;
                cin_r <= cin;
            end
        end
    end

    adder64_ling_sp4 my_adder(.a(a_r), .b(b_r), .cin(cin_r), .sum(sum), .cout(cout));

    // Register output? TBD

endmodule