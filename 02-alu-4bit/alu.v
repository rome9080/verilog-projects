// ALU, 4 bits by default (set by the WIDTH parameter)
//
// Inputs : a, b  [WIDTH-1:0]  operands
//          op    [2:0]        operation select
// Outputs: y     [WIDTH-1:0]  result
//          zero               1 when y is all zeros
//
//  op   operation
//  000  a + b
//  001  a - b
//  010  a AND b
//  011  a OR b
//  100  a XOR b
//  101  NOT a
//  110  a shifted left by 1
//  111  a shifted right by 1
//
// Purely combinational: no clock, no memory.

module alu #(parameter WIDTH = 4) (
    input  [WIDTH-1:0] a,
    input  [WIDTH-1:0] b,
    input  [2:0] op,
    output reg [WIDTH-1:0] y,
    output zero
);

    always @(*) begin
        case (op)
            3'b000: y = a + b;
            3'b001: y = a - b;
            3'b010: y = a & b;
            3'b011: y = a | b;
            3'b100: y = a ^ b;
            3'b101: y = ~a;
            3'b110: y = a << 1;
            3'b111: y = a >> 1;
            default: y = {WIDTH{1'b0}};
        endcase
    end

    assign zero = (y == {WIDTH{1'b0}});

endmodule
