module fifo #(        // Synchronous FIFO
    parameter FIFO_DEPTH = 3,
    parameter WIDTH = 139
) (
    input clk,
    input reset_n,
    input push,
    input pop,
    input [WIDTH-1:0] data_in,
    output [WIDTH-1:0] data_out,
    output full,
    output empty
);

    reg [WIDTH-1:0] memory [0:FIFO_DEPTH-1];
    reg [$clog2(FIFO_DEPTH):0] rd_ptr, wr_ptr;

    // Read
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            rd_ptr <= 'b0;
        end
        else if (pop && !empty) begin
            // Non-power-of-two depth: wrap index at FIFO_DEPTH-1, toggle lap (MSB)
            if (rd_ptr[$clog2(FIFO_DEPTH)-1:0] == FIFO_DEPTH-1) begin
                rd_ptr <= {~rd_ptr[$clog2(FIFO_DEPTH)], {$clog2(FIFO_DEPTH){1'b0}}};
            end
            else begin
                rd_ptr <= rd_ptr + 1'b1;
            end
        end
    end

    assign data_out = memory[rd_ptr[$clog2(FIFO_DEPTH)-1:0]];

    // Write
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            wr_ptr <= 'b0;
        end
        else if (push && (!full || pop)) begin   // So that full FIFO accepts push on same-edge pop
            // Non-power-of-two depth: wrap index at FIFO_DEPTH-1, toggle lap (MSB)
            if (wr_ptr[$clog2(FIFO_DEPTH)-1:0] == FIFO_DEPTH-1) begin
                wr_ptr <= {~wr_ptr[$clog2(FIFO_DEPTH)], {$clog2(FIFO_DEPTH){1'b0}}};
            end
            else begin
                wr_ptr <= wr_ptr + 1'b1;
            end
        end
    end

    // Storage
    always @(posedge clk) begin
        if (push && (!full || pop)) begin
            memory[wr_ptr[$clog2(FIFO_DEPTH)-1:0]] <= data_in;
        end
    end

    // Flags
    assign empty = (wr_ptr == rd_ptr);
    assign full = (wr_ptr[$clog2(FIFO_DEPTH)] != rd_ptr[$clog2(FIFO_DEPTH)]) && 
                    (wr_ptr[$clog2(FIFO_DEPTH)-1:0] == rd_ptr[$clog2(FIFO_DEPTH)-1:0]);

endmodule