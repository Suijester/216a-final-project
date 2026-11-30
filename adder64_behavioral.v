/* Carried over from Lab 1 (behavioral 64-bit adder, synthesis picks the architecture)! */

/* This is a "baseline" alternative to adder64.v. They define the same adder64 wrapper, so compile either adder64.v/adder64_behavioral.v */

module adder64_behavioral(
    input wire [63:0] a, b,
    input wire cin,
    output wire [63:0] sum,
    output wire cout
);

    wire [64:0] result;
    assign result = a + b + cin;
    assign sum = result[63:0];
    assign cout = result[64];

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

    adder64_behavioral my_adder(.a(a_r), .b(b_r), .cin(cin_r), .sum(sum), .cout(cout));

endmodule
