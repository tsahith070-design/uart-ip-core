`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.07.2026 13:05:56
// Design Name: 
// Module Name: top_module
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:S
// 
//////////////////////////////////////////////////////////////////////////////////

module top_module(
  input clk,
  input reset,
  
  // TX side
  input tx_start,
  input [7:0] tx_data,
  output tx,           // goes out to a PC/microcontroller/other FPGA
  output tx_busy,
  output tx_done,
  
  // RX side
  input rx,             // comes in from a PC/microcontroller/other FPGA
  output [7:0] rx_data,
  output rx_done,
  output rx_error,
  output rx_busy
);

  wire tx_baud_tick, rx_baud_tick;
  wire tx_sync_reset, rx_sync_reset;

  baud_generator u_baud_tx (
    .clk(clk), .reset(reset), .sync_reset(tx_sync_reset), .baud_tick(tx_baud_tick)
  );

 baud_generator #(.phase_advance(50)) u_baud_rx (
    .clk(clk), .reset(reset), .sync_reset(rx_sync_reset), .baud_tick(rx_baud_tick)
  );

  UART_TX u_tx (
    .clk(clk), .reset(reset), .baud_tick(tx_baud_tick),
    .tx_start(tx_start), .tx_data(tx_data),
    .sync_reset(tx_sync_reset),
    .tx(tx), .tx_done(tx_done), .tx_busy(tx_busy)
  );

  UART_RX u_rx (
    .clk(clk), .reset(reset), .baud_tick(rx_baud_tick),
    .rx(rx),
    .sync_reset(rx_sync_reset),
    .rx_data(rx_data), .rx_done(rx_done), .rx_error(rx_error), .rx_busy(rx_busy)
  );

endmodule
