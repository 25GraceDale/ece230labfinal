
module stopwatch(
    input clk,
    input rst,
    input en,
    output [5:0] state     //6-bits to represent the highest number 59
);
//Wires for output from adder and feeding the d flip flop input

wire [5:0] YD;
//Wires for the counter
wire [5:0] counter;
//Wires for carry in/out, reset with wraparound, and output
wire C12, C23, C34, C45, C56, res, outlogic;

//adders to add a counter to time state, synched with clock
full_adder stage0add(
    .A(counter[0]),
    .B(1'b1),
    .Cin(1'b0),
    .Y(YD[0]),
    .Cout(C12)
);
//D flip flops test for reset conditions, whose logic is listed lower. Essentially, if enable is on and
//current number isn't overflowing, and reset isn't triggered, proceed with writing data.
//If enable is not on, the number is overflowing, or reset is on, do not write data. Either reset to 0 or hold.
d_flipflop stage0store(
    //If res (logic below) is true, force bit to 0. If not true, use data from Y output from counter earlier
    .D(res ? 1'b0 : YD[0]),
    .clock(clk),
    .Q(counter[0]),
    .reset(rst),
    .enable(en)
);
full_adder stage1add(
    .A(counter[1]),
    .B(1'b0),
    .Cin(C12),
    .Y(YD[1]),
    .Cout(C23)
);
d_flipflop stage1store(
    .clock(clk),
    .D(res ? 1'b0 : YD[1]),
    .Q(counter[1]),
    .enable(en),
    .reset(rst)
);
full_adder stage2add(
    .A(counter[2]),
    .B(1'b0),
    .Cin(C23),
    .Y(YD[2]),
    .Cout(C34)
);
d_flipflop stage2store(
    .D(res ? 1'b0 : YD[2]),
    .clock(clk),
    .Q(counter[2]),
    .enable(en),
    .reset(rst)
);


full_adder stage3add(
    .A(counter[3]),
    .B(1'b0),
    .Cin(C34),
    .Y(YD[3]),
    .Cout(C45)
);
d_flipflop stage3store(
    .D(res ? 1'b0 : YD[3]),
    .clock(clk),
    .Q(counter[3]),
    .enable(en),
    .reset(rst)
);
full_adder stage4add(
    .A(counter[4]),
    .B(1'b0),
    .Cin(C45),
    .Y(YD[4]),
    .Cout(C56)
);
d_flipflop stage4store(
    .D(res ? 1'b0 : YD[4]),
    .clock(clk),
    .Q(counter[4]),
    .enable(en),
    .reset(rst)
);
full_adder stage5add(
    .A(counter[5]),
    .B(1'b0),
    .Cin(C56),
    .Y(YD[5]),
    .Cout()
);
d_flipflop stage5store(
    .D(res ? 1'b0 : YD[5]),
    .clock(clk),
    .Q(counter[5]),
    .enable(en),
    .reset(rst)
);//Force assigns state array to appropriate counter value

assign state[0] = counter[0];
assign state[1] = counter[1];
assign state[2] = counter[2];
assign state[3] = counter[3];
assign state[4] = counter[4];
assign state[5] = counter[5];

//res checks to see if value has hit 59 in binary (our max) or if the reset trigger is activated.
//if either condition is met, forces d flip flops to 0
assign res = (counter[5])&(counter[4])&(counter[3])&(~(counter[2]))&(counter[1])&(counter[0]) | rst;

//checks to see if it is allowed to give output that is not 0

d_flipflop final(
    .D(res),
    .reset(rst),
    .clock(clk),
    .Q(out)
    );

endmodule
  





