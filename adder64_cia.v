// =============================================================================
// adder64_cia : 64-bit carry-increment adder (two-level ripple)
//
//   {cout, sum} = a + b + cin        (cin enters at bit 0, cout leaves bit 63)
//
// A middle ground between a plain ripple-carry adder and a parallel-prefix tree.
//
//   * The 64 bits are split into NB = 64/BLK blocks (BLK = 8 by default).
//   * Inside each block, carries ripple as if the block carry-in were 0:
//         cl[i+1] = g[i] | p[i] & cl[i]            (cl = 0 at the block's first bit)
//     The carry out of that ripple is the block generate G; the running AND of
//     the bit propagates (pp) gives the block propagate P.
//   * Block carries ripple across the blocks:
//         C[j+1] = G[j] | P[j] & C[j]              (C[0] = cin)
//   * Each bit's real carry is its local carry, "incremented" by the block
//     carry-in when every lower bit in the block propagates:
//         c[i] = cl[i] | pp[i-1] & C[j]
//
// Critical path is about BLK + NB + 2 gate levels (about 18 for BLK = 8),
// versus 64 for a ripple-carry adder and about 7 for a Kogge-Stone tree.
// Per bit: one AND2 (g), one XOR2 (p), two AO21 (local and final carry),
// one AND2 (propagate prefix) and one XOR2 (sum). No duplicated sum logic
// and no prefix tree.
//
// BLK must divide 64. 8 is the best depth for a two-level ripple
// (BLK + 64/BLK is smallest at BLK = sqrt(64)); 4 or 16 give ~22 levels.
// =============================================================================
module adder64_cia #(
    parameter BLK = 8
) (
    input  wire [63:0] a,
    input  wire [63:0] b,
    input  wire        cin,
    output wire [63:0] sum,
    output wire        cout
);
    localparam NB = 64 / BLK;

    wire [63:0] g = a & b;          // bit generate
    wire [63:0] p = a ^ b;          // bit propagate (also the half-sum)

    wire [63:0]   cl;               // local carry into each bit, block carry-in = 0
    wire [63:0]   pp;               // pp[i] = AND of p from the block's first bit to bit i
    wire [63:0]   c;                // real carry into each bit
    wire [NB:0]   C;                // block carries, C[0] = cin
    wire [NB-1:0] G, P;             // block generate / propagate

    assign C[0] = cin;

    genvar j, i;
    generate
        for (j = 0; j < NB; j = j + 1) begin : g_blk
            // First bit of the block (j*BLK written inline: Verilog-2001 does
            // not allow localparam inside a generate block)
            assign cl[j*BLK] = 1'b0;
            assign pp[j*BLK] = p[j*BLK];
            assign c [j*BLK] = C[j];

            // Remaining bits: local ripple, propagate prefix, carry increment
            for (i = 1; i < BLK; i = i + 1) begin : g_bit
                assign cl[j*BLK+i] = g[j*BLK+i-1] | (p[j*BLK+i-1] & cl[j*BLK+i-1]);
                assign pp[j*BLK+i] = p[j*BLK+i] & pp[j*BLK+i-1];
                assign c [j*BLK+i] = cl[j*BLK+i] | (pp[j*BLK+i-1] & C[j]);
            end

            // Block generate / propagate and the carry into the next block
            assign G[j]   = g[j*BLK+BLK-1] | (p[j*BLK+BLK-1] & cl[j*BLK+BLK-1]);
            assign P[j]   = pp[j*BLK+BLK-1];
            assign C[j+1] = G[j] | (P[j] & C[j]);
        end
    endgenerate

    assign sum  = p ^ c;
    assign cout = C[NB];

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

    adder64_cia my_adder(.a(a_r), .b(b_r), .cin(cin_r), .sum(sum), .cout(cout));

    // Register output? TBD

endmodule