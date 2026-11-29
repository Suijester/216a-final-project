module ALU (
    input wire clk,
    input wire reset_n,

    input wire start,
    output reg done,

    input wire [7:0] a,
    input wire [7:0] b,
    input wire [2:0] opcode,
    
    output reg [15:0] result
);

    reg [7:0] a_q, b_q;
    reg [2:0] opcode_q;
    reg start_q;

    reg [15:0] result_d;
    
    always @(*) begin
        case (opcode_q)
            3'b000: result_d = {8'b0, a_q} + {8'b0, b_q};
            3'b001: result_d = {8'b0, a_q} - {8'b0, b_q};
            3'b010: result_d = {8'b0, a_q} * {8'b0, b_q};
            3'b011: result_d = {8'b0, a_q} & {8'b0, b_q};
            3'b100: result_d = {8'b0, a_q} ^ {8'b0, b_q};
            3'b110: result_d = ({8'b0, a_q} - {8'b0, b_q}) << 2;
            default: result_d = 16'b0;
        endcase
    end

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            a_q <= 8'b0;
            b_q <= 8'b0;
            opcode_q <= 3'b0;

            start_q <= 1'b0;
            result <= 16'b0;
            
            done <= 1'b0;
        end else begin
            done <= 1'b0;
            start_q <= start;

            if (start) begin
                a_q <= a;
                b_q <= b;
                opcode_q <= opcode;
            end
            
            if (start_q) begin
                result <= result_d;
                done <= 1'b1;
            end
        end
    end

endmodule
