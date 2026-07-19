`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.07.2026 14:59:14
// Design Name: 
// Module Name: buad_generator
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module baud_generator(input clk,input reset,input sync_reset,output reg baud_tick);

  parameter baudrate=9600,clk_freq=50000000,phase_advance=0;
  reg [15:0]count;
  
  always@(posedge clk)
   begin   
    
    if(reset|sync_reset)
     begin
      count<=0;
      baud_tick<=0;
     end
   
    else if(count==((clk_freq/baudrate)-1-phase_advance))
     begin
      baud_tick<=1;
      count<=0;
     end
     
    else
     begin
      count<=count+1;
      baud_tick<=0;
     end

   end
    
endmodule
