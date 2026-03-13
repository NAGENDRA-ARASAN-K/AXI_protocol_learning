`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.02.2026 16:37:22
// Design Name: 
// Module Name: slave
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


module ram_design #(parameter addr_width = 32,
                    parameter data_width = 32,
                    parameter depth = 1024)(
  input clk,
  input rst,
  input w_en,
  input r_en,
  input [addr_width-1:0] addr,
  input [data_width-1:0] wdata,
  output reg [data_width-1:0] rdata
);
  reg [data_width-1:0] mem[0:depth-1];
  integer i;
  
  always @(posedge clk)
    begin
      if(rst)
        begin
          for(i=0;i <= depth;i=i+1)
              mem[i] <= {data_width{1'b0}};
        end
      else
        begin
          if(w_en)
            begin
              mem[addr]<=wdata;
            end
          else if (r_en)
            begin
              rdata<=mem[addr];
            end
        end
    end
endmodule

      