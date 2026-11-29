////////////////////////////////////////////////////////////////
//
// Module: Lab2_ALU.v
// Author: Aki Subramaniam
//
// Description:
//      ALU for Lab2
//
// Parameters:
//      This module has no parameters
//
// Inputs:
//      The inputs are the clock, reset, the 8-bit data inputs, and the instruction to be executed.
//
// Outputs:
//      The output is the result of the ALU.
//
////////////////////////////////////////////////////////////////


module ALU (
   clk_p_i,
   reset_n_i,
   data_a_i,
   data_b_i,
   inst_i,
   data_o
);


////////////////////////////////////////////////////////////////
//  Inputs & Outputs
input           clk_p_i;
input           reset_n_i;
input   [7:0]   data_a_i;
input   [7:0]   data_b_i;
input   [2:0]   inst_i;


output  [15:0]  data_o;


////////////////////////////////////////////////////////////////
//  reg & wire declarations
//  Complete all missing bit widths and logic expressions.
reg     [15:0]   ALU_out_inst;
reg     [15:0]   ALU_d2_r;


reg     [7:0]   Data_A_o_r;
reg     [7:0]   Data_B_o_r;
reg     [2:0]   Inst_o_r;


////////////////////////////////////////////////////////////////
//  Combinational Logic
assign data_o = ALU_d2_r;


// The output MUX
// Implement combinational logic without inferring latches
always @(*) begin
   case (Inst_o_r)
       3'b000:     ALU_out_inst = Data_A_o_r + Data_B_o_r;         // A+B
       3'b001:     ALU_out_inst = Data_A_o_r - Data_B_o_r;         // A-B
       3'b010:     ALU_out_inst = Data_A_o_r * Data_B_o_r;         // A*B
       3'b011:     ALU_out_inst = Data_A_o_r & Data_B_o_r;         // A&B
       3'b100:     ALU_out_inst = Data_A_o_r ^ Data_B_o_r;         // A^B
       3'b101:     ALU_out_inst = 0;                               // unused
       3'b110:     ALU_out_inst = (Data_A_o_r - Data_B_o_r) << 2;  // 4 * (A-B)
       3'b111:     ALU_out_inst = 0;                               // unused
       default:    ALU_out_inst = 0;                               // prevent latches, but unneeded
   endcase
end


////////////////////////////////////////////////////////////////
//  Registers
always @(posedge clk_p_i or negedge reset_n_i) begin
   if (reset_n_i == 1'b0) begin
       // zero all things on reset, insn can be unused
       ALU_d2_r    <= '0;
       Data_A_o_r  <= '0;
       Data_B_o_r  <= '0;
       Inst_o_r    <= 3'b111;
   end
   else begin
       ALU_d2_r    <= ALU_out_inst;
       Data_A_o_r  <= data_a_i;
       Data_B_o_r  <= data_b_i;
       Inst_o_r    <= inst_i;
   end
end


endmodule
