module blinker (
    input clk,
    input rst,
    output led
);

    wire [7:0] count;

    counter c (
        .clk(clk),
        .rst(rst),
        .count(count)
    );

    assign led = count[7];

endmodule


