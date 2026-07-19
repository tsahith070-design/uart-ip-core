`timescale 1ns / 1ps

module UART_tb;
    reg clk, reset, tx_start;
    reg [7:0] tx_data;
    wire tx, tx_busy, tx_done;
    wire [7:0] rx_data;
    wire rx_done, rx_error, rx_busy;

    wire rx = tx;

    top_module uut (
        .clk(clk), .reset(reset),
        .tx_start(tx_start), .tx_data(tx_data),
        .tx(tx), .tx_busy(tx_busy), .tx_done(tx_done),
        .rx(rx), .rx_data(rx_data),
        .rx_done(rx_done), .rx_error(rx_error), .rx_busy(rx_busy)
    );

    always #10 clk = ~clk;

    task send_and_check(input [7:0] value);
        begin
            wait(tx_busy == 0);
            tx_data = value;
            @(posedge clk);
            tx_start = 1;
            @(posedge clk);
            tx_start = 0;
            wait(rx_done == 1);

            if (rx_data == value)
                $display("PASS: sent 0x%0h, received 0x%0h at time %0t", value, rx_data, $time);
            else
                $display("FAIL: sent 0x%0h, received 0x%0h at time %0t", value, rx_data, $time);

            #200;
        end
    endtask

    initial begin
        clk = 0;
        reset = 1;
        tx_start = 0;
        tx_data = 8'h00;

        #100;
        reset = 0;
        #40;

        send_and_check(8'hFF);
        send_and_check(8'h00);
        send_and_check(8'hA5);
        send_and_check(8'h3C);

        #1000;
        $finish;
    end

endmodule