`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.07.2026 19:20:48
// Design Name: 
// Module Name: UART_RX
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


module UART_RX(
    input clk,
    input reset,
    input baud_tick,
    input rx,
    
    output sync_reset,
    output reg [7:0] rx_data,
    output reg rx_done,
    output reg rx_error,
    output reg rx_busy
    );
    
    parameter IDLE=2'b00,START=2'b01,RECEIVE=2'b10,STOP=2'b11;
    reg [1:0]state,nxt_state;
    reg [3:0]count;   
    reg [7:0]shift_register;
    
    
    assign sync_reset = (state == IDLE) && (nxt_state == START);
    
    always @(posedge clk)
    begin
     if(reset)
      state <= IDLE;
     else
      state <= nxt_state;
    end
    
    
    
    always@(*)
        begin
            case(state)
                IDLE:                     
                     nxt_state=(rx==0)?START:IDLE;  
                START:
                     nxt_state = baud_tick ? RECEIVE : START;                       
                RECEIVE:
                    begin                        
                        nxt_state=((count==7)&&(baud_tick))?STOP:RECEIVE;   
                    end
                STOP:
                     nxt_state = baud_tick ? IDLE : STOP;
            endcase
        end
   

    always@(posedge clk)
        begin
            if(reset)
                begin
                   shift_register <= 8'b00;
                   rx_data        <= 8'b00;
                   count          <= 3'b0;

                   rx_busy        <= 1'b0;
                   rx_done        <= 1'b0;
                   rx_error       <= 1'b0;                    
                end

            else
                begin
                  case(state)                        
                      IDLE:                            
                          begin                                                                                              
                              rx_busy        <= 1'b0;                               
                              rx_done        <= 1'b0;                              
                              rx_error       <= 1'b0;                               
                          end
                       
                      START:
                           begin
                              rx_busy        <= 1'b1;
                              rx_done        <= 1'b0;
                              rx_error       <= 1'b0;
                                 
                              if(baud_tick)
                                 begin
                                  shift_register<=8'b00;
                                  count<=0;                                         
                                 end                        
                           end                                                                         
                      RECEIVE:
                           begin
                              rx_busy  <= 1'b1;    
                              rx_done  <= 1'b0;   
                              rx_error <= 1'b0;
   
                              if(baud_tick)    
                                begin        
                                   shift_register <= {rx, shift_register[7:1]};      
                                   if(count < 7)           
                                     count <= count + 1;    
                                end
                           end               
                      STOP:
                            begin
                               rx_busy <= 1'b1;
                               
                               if(baud_tick)
                                 begin
                                    if(rx == 1'b1)
                                      begin
                                         rx_data  <= shift_register;
                                         rx_done  <= 1'b1;
                                         rx_error <= 1'b0;       
                                      end      
                                    else
                                      begin
                                         rx_done  <= 1'b0;           
                                         rx_error <= 1'b1;      
                                      end    
                                 end  
                                
                            end                                                  
                       default:
                           begin  
                               rx_busy  <= 1'b0;  
                               rx_done  <= 1'b0;    
                               rx_error <= 1'b0;
                           end
                      endcase
                      
                  end                                               
            end

endmodule
    
    
    

    




