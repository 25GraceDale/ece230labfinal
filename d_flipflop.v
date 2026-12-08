module d_flipflop(
    input D, clock, reset, enable,
    output reg Q

);

    initial begin
        Q <= 0;
    end

    always @(posedge clock, posedge reset) begin
        if (reset)
            Q <= 1'b0;
        else if (enable)
            Q <= D;
    end
endmodule