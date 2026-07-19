`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.07.2026 19:20:24
// Design Name: 
// Module Name: UART_TX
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


module UART_TX(
    input clk,
    input reset,
    input baud_tick,

    input tx_start,
    input [7:0] tx_data,

    output sync_reset,      //reset which helps to synchronise data
    output reg tx,
    output reg tx_done,
    output reg tx_busy

    );
    
    parameter IDLE=2'b00,START=2'b01,TRANSMIT=2'b10,STOP=2'b11;
    reg [1:0]state,nxt_state;
    reg [3:0]count;   
    reg [7:0]shift_register;
    
   assign sync_reset= (state==IDLE) && (nxt_state==START);
    
    always @(posedge clk)
    begin
     if(reset)
      state <= IDLE;
     else
      state <= nxt_state;
    end
   
   
    always @(*)
     begin
      case(state)
        IDLE:
            begin
            nxt_state = tx_start ? START : IDLE;
            tx =1;
        end
        START:
        begin
            nxt_state = baud_tick ? TRANSMIT : START;
            tx =0;
        end
        TRANSMIT:
        begin
            nxt_state = (baud_tick & (count == 7)) ?
                         STOP : TRANSMIT;
            tx= shift_register[0];
        end
        STOP:
        begin
            nxt_state = baud_tick ? IDLE : STOP;
            tx =1;
        end
        default:
        begin
            nxt_state = IDLE;
            tx =1;
        end
     endcase
    end
    
    
    always@(posedge clk)
    begin
    
     if(reset)
      begin
       shift_register <= 0;
       count <= 0;   
       tx_done <= 0;   
       tx_busy <= 0;  
      end
      
     else
      begin
       case(state)

            IDLE:
            begin
                tx_done <= 1'b0;
                if(tx_start)
                begin
                    shift_register <= tx_data;
                    count <= 3'b0;
                    tx_busy <= 1'b1;
                end
            end

            TRANSMIT:
            begin
                if(baud_tick)
                begin
                    shift_register <= shift_register >> 1;
                    count <= count + 1'b1;
                end
            end

            STOP:
            begin
                count <= 3'b0;
                if(baud_tick) begin
                  tx_busy <= 1'b0;
                  tx_done <= 1'b1;
                  end
            end

        endcase
       
      end
     
    end
     
    
    
endmodule
