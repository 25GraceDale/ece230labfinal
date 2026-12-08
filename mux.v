module mux(
    input [5:0] A, B,
    input sel,
    output [5:0] Y
);

assign Y = sel == 'b000000 ? A : B;

endmodule
