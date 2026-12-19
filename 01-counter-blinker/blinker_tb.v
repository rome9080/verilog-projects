`timescale 1ns/1ps

module blinker_tb;

    reg clk;
    reg rst;
    wire led;

    blinker uut (
        .clk(clk),
        .rst(rst),
        .led(led)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("blinker.vcd");
        $dumpvars(0, blinker_tb);
        rst = 1;
        #22 rst = 0;
        #6000 $finish;
    end

endmodule
