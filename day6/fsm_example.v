// Day 6: Small synthesizable 3-state FSM for Yosys tech-mapping practice
// Uses active-low asynchronous reset (rst_n) so flip-flops map directly
// to DFFRNQ in ../day3/tutorial_day3/toy.lib (clear : "!RN").

module traffic_fsm (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       car_wait,
    input  wire       timer_done,
    output reg  [1:0] light_state
);
    // State encoding (binary baseline — Yosys `fsm` pass can re-encode!)
    localparam [1:0] S_RED    = 2'b00;
    localparam [1:0] S_GREEN  = 2'b01;
    localparam [1:0] S_YELLOW = 2'b10;

    reg [1:0] state, next_state;

    // Sequential state register -> mapped to DFFRNQ by dfflibmap
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            state <= S_RED;
        else
            state <= next_state;
    end

    // Combinational next-state logic -> mapped to INV/BUF/NAND2/MUX2 by abc
    always @(*) begin
        next_state = state;
        case (state)
            S_RED:    if (car_wait)   next_state = S_GREEN;
            S_GREEN:  if (timer_done) next_state = S_YELLOW;
            S_YELLOW: if (timer_done) next_state = S_RED;
            default:                  next_state = S_RED;
        endcase
    end

    // Registered-output view (kept combinational here for minimal FF count)
    always @(*) begin
        light_state = state;
    end
endmodule
