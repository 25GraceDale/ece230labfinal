//Timer: Mod-60 downcounter with synchronous load
module timer(
    input clk,
    input rst,
    input en,               //Enables or Disables clock
    input load,             //If load=1, load the counter with "load_value"
    input [5:0] load_value, //Value to load into counter register. Counter will then start counting from this value
    output [5:0] state     //6-bits to represent the highest number 59
);

    wire [5:0] next_state_down; // Holds the value one less than the current state
    assign next_state_down[0] = ~state[0];
    assign next_state_down[1] = state[1] ^ ~state[0];
    assign next_state_down[2] = state[2] ^ (~state[1] & ~state[0]);
    assign next_state_down[3] = state[3] ^ (~state[2] & ~state[1] & ~state[0]);
    assign next_state_down[4] = state[4] ^ (~state[3] & ~state[2] & ~state[1] & ~state[0]);
    assign next_state_down[5] = state[5] ^ (~state[4] & ~state[3] & ~state[2] & ~state[1] & ~state[0]);
    
    wire is_zero; // If state = 0, is_zero = 1. This is used to prevent the circuit from trying to decrease past zero in a mux below.
    assign is_zero = (~state[0]) & (~state[1]) & (~state[2]) & (~state[3]) & (~state[4]) & (~state[5]);
    
    wire [5:0] btwn_mux1; // Transfers value between first & second mux
    wire [5:0] btwn_mux2; // Transfers value between second & third mux
    wire [5:0] next_update; // Gives the value the flip-flops will update to at the next rising edge of the clock
    
    // Muxes control behaviour of D flip-flops at rising edge of clock
    mux stop_at_zero( // Gives the value of the current state - 1 uness state is already at zero, then gives state
        .A(next_state_down[5:0]),
        .B(state[5:0]),
        .sel(is_zero),
        .Y(btwn_mux1[5:0])
    );
    mux pauser( // Gives the value of the current state unless the coundown is enabled, then counts down per the previous mux
        .A(state[5:0]),
        .B(btwn_mux1[5:0]),
        .sel(en),
        .Y(btwn_mux2[5:0])
    );
    mux loader( // Gives the value of the previous mux unless load is enabled, then gives loaded value
        .A(btwn_mux2[5:0]),
        .B(load_value[5:0]),
        .sel(load),
        .Y(next_update[5:0])
    );

    // D flip-flops store current value of timer. inst0 is LSB, inst5 is MSB
    dff d0(
        .d(next_update[0]),
        .clk(clk),
        .rst(rst),
        .q(state[0])
    );
    dff d1(
        .d(next_update[1]),
        .clk(clk),
        .rst(rst),
        .q(state[1])
    );
    dff d2(
        .d(next_update[2]),
        .clk(clk),
        .rst(rst),
        .q(state[2])
    );  
    dff d3(
        .d(next_update[3]),
        .clk(clk),
        .rst(rst),
        .q(state[3])
    );  
    dff d4(
        .d(next_update[4]),
        .clk(clk),
        .rst(rst),
        .q(state[4])
    );  
    dff d5(
        .d(next_update[5]),
        .clk(clk),
        .rst(rst),
        .q(state[5])
    );
    
endmodule