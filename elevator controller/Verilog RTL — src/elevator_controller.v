`timescale 1ns/1ps

module elevator_controller (
    input  wire       clk,
    input  wire       reset,

    // Floor requests
    input  wire       floor0_req,
    input  wire       floor1_req,
    input  wire       floor2_req,
    input  wire       floor3_req,

    // Outputs
    output reg [1:0]  current_floor,
    output reg        motor_up,
    output reg        motor_down,
    output reg        door_open
);

    // FSM states
    localparam IDLE      = 2'b00;
    localparam MOVE_UP   = 2'b01;
    localparam MOVE_DOWN = 2'b10;
    localparam DOOR_OPEN = 2'b11;

    reg [1:0] state;
    reg [1:0] next_state;

    // Request for current floor
    wire current_floor_request;

    assign current_floor_request =
        (current_floor == 2'd0 && floor0_req) ||
        (current_floor == 2'd1 && floor1_req) ||
        (current_floor == 2'd2 && floor2_req) ||
        (current_floor == 2'd3 && floor3_req);

    // State register and floor movement
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            current_floor <= 2'd0;
            state         <= IDLE;
        end
        else begin
            state <= next_state;

            // Move elevator one floor per clock
            if (state == MOVE_UP) begin
                if (current_floor < 2'd3)
                    current_floor <= current_floor + 1'b1;
            end

            else if (state == MOVE_DOWN) begin
                if (current_floor > 2'd0)
                    current_floor <= current_floor - 1'b1;
            end
        end
    end

    // Next-state logic
    always @(*) begin

        next_state = state;

        case (state)

            IDLE: begin

                if (current_floor_request) begin
                    next_state = DOOR_OPEN;
                end

                else if (floor0_req &&
                         current_floor > 2'd0) begin
                    next_state = MOVE_DOWN;
                end

                else if (floor1_req &&
                         current_floor < 2'd1) begin
                    next_state = MOVE_UP;
                end

                else if (floor1_req &&
                         current_floor > 2'd1) begin
                    next_state = MOVE_DOWN;
                end

                else if (floor2_req &&
                         current_floor < 2'd2) begin
                    next_state = MOVE_UP;
                end

                else if (floor2_req &&
                         current_floor > 2'd2) begin
                    next_state = MOVE_DOWN;
                end

                else if (floor3_req &&
                         current_floor < 2'd3) begin
                    next_state = MOVE_UP;
                end
            end

            MOVE_UP: begin

                if (current_floor_request)
                    next_state = DOOR_OPEN;

                else if (floor0_req &&
                         current_floor > 2'd0)
                    next_state = MOVE_DOWN;

                else if (floor1_req &&
                         current_floor > 2'd1)
                    next_state = MOVE_DOWN;

                else if (floor2_req &&
                         current_floor > 2'd2)
                    next_state = MOVE_DOWN;

                else if (floor3_req &&
                         current_floor < 2'd3)
                    next_state = MOVE_UP;

                else
                    next_state = IDLE;
            end

            MOVE_DOWN: begin

                if (current_floor_request)
                    next_state = DOOR_OPEN;

                else if (floor3_req &&
                         current_floor < 2'd3)
                    next_state = MOVE_UP;

                else if (floor2_req &&
                         current_floor < 2'd2)
                    next_state = MOVE_UP;

                else if (floor1_req &&
                         current_floor < 2'd1)
                    next_state = MOVE_UP;

                else if (floor0_req &&
                         current_floor > 2'd0)
                    next_state = MOVE_DOWN;

                else
                    next_state = IDLE;
            end

            DOOR_OPEN: begin
                // Door remains open for one clock cycle
                next_state = IDLE;
            end

            default: begin
                next_state = IDLE;
            end

        endcase
    end

    // Output logic
    always @(*) begin

        motor_up   = 1'b0;
        motor_down = 1'b0;
        door_open  = 1'b0;

        case (state)

            MOVE_UP: begin
                motor_up = 1'b1;
            end

            MOVE_DOWN: begin
                motor_down = 1'b1;
            end

            DOOR_OPEN: begin
                door_open = 1'b1;
            end

            default: begin
                motor_up   = 1'b0;
                motor_down = 1'b0;
                door_open  = 1'b0;
            end

        endcase
    end

endmodule