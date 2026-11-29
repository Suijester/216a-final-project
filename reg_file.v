module reg_file (
    input wire clk,
    input wire reset_n,

    input wire start,
    output reg done,

    input wire [3:0] addr,
    input wire write,
    input wire [15:0] wdata,

    output reg [15:0] rdata
);

    reg [15:0] rf [0:15];
    integer i;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            for (i = 0; i < 16; i = i + 1)
                rf[i] <= 16'b0;

            done <= 1'b0;
            rdata <= 16'b0;
        end else begin
            if (start) begin
                if (write)
                    rf[addr] <= wdata;
                else
                    rdata <= rf[addr];
            end

            done <= start;
        end
    end

endmodule
