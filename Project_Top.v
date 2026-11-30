module Project_Top(
    input wire clk, reset_n,
    input wire req_valid,
    output wire req_ready,
    input wire [1:0] req_unit,
    input wire [2:0] req_opcode,
    input wire [63:0] req_a, req_b,
    input wire [3:0] req_addr,
    input wire req_cin, req_write,
    output wire resp_valid,
    output wire [64:0] resp_data,
    output wire [1:0] resp_unit
);

    // FIFO signals
    wire fifo_push, fifo_pop;
    wire fifo_full, fifo_empty;
    wire [138:0] fifo_din, fifo_head;

    // Power controller signals, one-hot {REG, ADD, ALU}
    wire [2:0] wake_req, sleep_req;
    wire [2:0] fu_active;

    // Functional unit control, one-hot {REG, ADD, ALU}
    wire [2:0] fu_start, fu_done;

    // Functional unit operands
    wire [7:0] ALU_a, ALU_b;
    wire [2:0] ALU_opcode;

    wire [3:0] rf_addr;
    wire rf_write;
    wire [15:0] rf_wdata;

    wire [63:0] adder_a, adder_b;
    wire adder_cin;

    // Functional unit results
    wire [15:0] ALU_result;
    wire [15:0] rf_result;
    wire [63:0] adder_result;
    wire adder_cout;

    // Request acceptance; full FIFO may still accept on a same-edge pop
    assign req_ready = reset_n & (!fifo_full | fifo_pop);
    assign fifo_push = req_valid & req_ready;

    // Packing must match dispatcher's unpacking of fifo_head
    assign fifo_din = {req_unit, req_opcode, req_a, req_b, req_addr, req_cin, req_write};

    // Module instantiations
    fifo #(
        .FIFO_DEPTH(3),
        .WIDTH(139)
    ) my_fifo(
        .clk(clk),
        .reset_n(reset_n),
        .push(fifo_push),
        .pop(fifo_pop),
        .data_in(fifo_din),
        .data_out(fifo_head),
        .full(fifo_full),
        .empty(fifo_empty)
    );

    dispatcher my_dispatcher(
        .clk(clk),
        .reset_n(reset_n),

        .fifo_empty(fifo_empty),
        .fifo_head(fifo_head),
        .fifo_pop(fifo_pop),

        .wake_req(wake_req),
        .sleep_req(sleep_req),
        .fu_active(fu_active),

        .fu_start(fu_start),

        .ALU_a(ALU_a),
        .ALU_b(ALU_b),
        .ALU_opcode(ALU_opcode),

        .rf_addr(rf_addr),
        .rf_write(rf_write),
        .rf_wdata(rf_wdata),

        .adder_a(adder_a),
        .adder_b(adder_b),
        .adder_cin(adder_cin),

        .fu_done(fu_done),

        .ALU_result(ALU_result),
        .rf_result(rf_result),
        .adder_result(adder_result),
        .adder_cout(adder_cout),

        .resp_valid(resp_valid),
        .resp_unit(resp_unit),
        .resp_data(resp_data)
    );

    power_controller #(
        .WAKE_CYCLES(10)
    ) my_power_controller(
        .clk(clk),
        .reset_n(reset_n),
        .wake_req(wake_req),
        .sleep_req(sleep_req),
        .fu_active(fu_active),
        .fu_waking()
    );

    ALU my_ALU(
        .clk(clk),
        .reset_n(reset_n),

        .start(fu_start[0]),
        .done(fu_done[0]),

        .a(ALU_a),
        .b(ALU_b),
        .opcode(ALU_opcode),

        .result(ALU_result)
    );

    adder64 my_adder64(
        .a(adder_a),
        .b(adder_b),
        .cin(adder_cin),
        .clk(clk),
        .reset_n(reset_n),
        .start(fu_start[1]),
        .sum(adder_result),
        .cout(adder_cout),
        .done(fu_done[1])
    );

    reg_file my_reg_file(
        .clk(clk),
        .reset_n(reset_n),

        .start(fu_start[2]),
        .done(fu_done[2]),

        .addr(rf_addr),
        .write(rf_write),
        .wdata(rf_wdata),

        .rdata(rf_result)
    );

endmodule