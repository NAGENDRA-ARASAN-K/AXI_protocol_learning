// Code your design here
module slave #(parameter addr_width = 32,
               parameter data_width = 32,
               parameter depth = 1024)(
  
  input clk,
  input reset,
  
  
  //write address channel signals
  input [addr_width-1:0] awaddr,
  input [3:0] awlen,
  input [2:0] awsize,
  input [1:0] awburst,
  input awvalid,
  //input awid[addr_width-1:0],
  
  output reg awready,

  //write data channel signals
  input [data_width-1:0] wdata,
  //input [3:0] wstrb,
  input wlast,
  input wvalid,
  
  output reg wready,
  
  //write response channel signals
  output reg [1:0] bresp,
  output reg bvalid,
  
  input bready,
  

  //read address channel signals
  input [addr_width-1:0] araddr,
  input [3:0] arlen,
  input [2:0] arsize,
  input [1:0] arburst,
  input arvalid,
  //input arid[addr_width-1:0],
  
  output reg arready,
  
  //read data signals
  output reg [data_width-1:0] rdata,
  output reg [1:0] rresp,
  output reg rlast,
  output reg rvalid,
  
  input rready,
  
  //FIFO signals
  output fifo_full,
  output fifo_empty
);
  
  //state inputs
  reg [1:0] curr_state, next_state;
  //state parameters
  parameter idle = 2'b00;
  parameter read_data_ch = 2'b01;
  parameter write_data_ch = 2'b10;
  parameter write_resp_ch = 2'b11;
  
  
  //internal reg
  reg [addr_width-1:0] reg_awaddr, reg_araddr;
  reg [3:0]  burst_len;
  reg [2:0]  burst_size;
  reg [1:0]  burst_type;
  reg [3:0]  beat_cnt;
        
  //response parameters
  parameter rest = 3'b111;
  parameter okay = 3'b000;
  parameter exokay = 3'b001;
  parameter slverr = 3'b010;
  parameter decerr = 3'b011;
  
  //read burst parameters
  parameter fixed = 2'b00;
  parameter incr = 2'b01;
  parameter wrap = 2'b10;
  
  //FIFO signals
  reg fifo_wr_en;
  reg fifo_rd_en;
  reg [data_width-1:0] fifo_wdata;
  wire [data_width-1:0] fifo_rdata;
  
  //instantiate FIFO device
  fifo_mem fifo_dut(
    .clk(clk),
    .rst(reset),
    .wr_en(fifo_wr_en),
    .rd_en(fifo_rd_en),
    .data_in(fifo_wdata),
    .data_out(fifo_rdata),
    .full(fifo_full),
    .empty(fifo_empty)
  );
  
  //RAM signals
  reg ram_w_en, ram_r_en;
  reg [addr_width-1:0] ram_addr;
  reg [data_width-1:0] ram_wdata;
  wire [data_width-1:0] ram_rdata;
  reg [7:0] wrap_size;
  reg [data_width-1:0] wrap_base;
  
  //instantiate RAM device
  ram_design ram_dut(
    .clk(clk),
    .rst(reset),
    .w_en(ram_w_en),
    .r_en(ram_r_en),
    .addr(ram_addr),
    .wdata(ram_wdata),
    .rdata(ram_rdata) 
  );
  
  // all channel combined
  always @(posedge clk)
    if(reset)
      begin
         curr_state <= idle;
         next_state <= idle;
      end
    else
      begin
         curr_state <= next_state;
      end
      
  always @(posedge clk)
    begin
      if(reset)
        begin
         reg_awaddr <= 0;
         reg_araddr <= 0;
         burst_len <= 0;
         burst_size <= 0;
         beat_cnt <= 0;
        end
      else
        begin
          case(curr_state)
            idle: 
              begin
               if(awready && awvalid)
                 begin
                   burst_len <= awlen;
                   burst_size <= awsize;
                   burst_type <=  awburst;
                   beat_cnt <= 0;
//                   reg_awaddr <= awaddr;
                   
                 end
               else if (arready && arvalid)
                 begin
                   burst_len <= arlen;
                   burst_size <= arsize;
                   burst_type <=  arburst;
                   beat_cnt <= 0;                   
                 end
             end
            write_data_ch:
              begin
                if(wready && wvalid)
                  begin
                    ram_addr <= reg_awaddr;
                    if(beat_cnt <= burst_len+1)
                        begin
                            beat_cnt <= beat_cnt + 1;
                        case(burst_type)
                            fixed:
                                //fifo_awaddr <= reg_awaddr
                                  ;
                            incr:
                                reg_awaddr <= reg_awaddr + (1 << burst_size);
                            wrap:
                                begin
                                    if((reg_awaddr + (1<<burst_size)) >= (wrap_base + wrap_size))
                                        begin
                                            reg_awaddr <= wrap_base;
                                        end
                                    else
                                        begin
                                            reg_awaddr <= reg_awaddr + (1 << burst_size);
                                        end
                                end
                        endcase                        
                        end
                  end
              end       
       
            read_data_ch:
              begin
                if(rready && rvalid)
                  begin         
                      ram_addr <= reg_araddr;         
//                    rdata <= ram_rdata;
                    if(beat_cnt <= burst_len+1)
                      begin
                        beat_cnt <= beat_cnt + 1;
                        case(burst_type)
                            fixed:
                                //fifo_awaddr <= reg_awaddr
                                  ;
                            incr:
                                reg_araddr <= reg_araddr + (1 << burst_size);
                            wrap:
                                begin
                                    if((reg_araddr + (1<<burst_size)) >= (wrap_base + wrap_size))
                                        begin
                                            reg_araddr <= wrap_base;
                                        end 
                                    else
                                        begin
                                            reg_araddr <= reg_araddr + (1 << burst_size);
                                        end
                                end
                        endcase
                      end
                  end 
              end
          endcase
        end 
    end
  //======FSM=======//
  always @(*)
  	begin
      awready = (curr_state == idle);
      wready = ((curr_state == write_data_ch) && (beat_cnt < burst_len+2));
      //bready = 1'b1;
      arready = (curr_state == idle);
      bvalid = (curr_state == write_resp_ch);
      
      ram_w_en = ((curr_state == write_data_ch) && (burst_type == incr) || (burst_type == wrap));
      ram_r_en = ((curr_state == read_data_ch) &&(burst_type == incr) || (burst_type == wrap));
      
      fifo_wr_en = ((wready && wvalid) && (burst_type == fixed) && !(fifo_full));
      fifo_rd_en = (rready && (burst_type == fixed) && !(fifo_empty));
      
      rvalid = ((ram_r_en || fifo_rd_en) && (beat_cnt <= burst_len+1));
      rlast = ((curr_state == read_data_ch) && (beat_cnt == burst_len+1));

  	  case(curr_state)
          idle: 
            begin
               rresp = rest;
               ram_addr = 2'b00;
               rlast = 1'b0;
               if(awvalid)
                begin
                  if(burst_type==wrap)
                    begin
                        wrap_size = (1'b1 << awsize)*(awlen + 1);
                        wrap_base = awaddr & ~(wrap_size - 1);
                        if(awaddr % (1 << awsize) != 0)
                            begin
                                reg_awaddr = ((awaddr>>awsize)<<awsize);
                            end
                    end
                  else
                      begin
                        reg_awaddr = awaddr;
                      end
                  next_state = write_data_ch;                  
                end
              else if(arvalid) 
                begin
                  if(burst_type==wrap)
                    begin
                        wrap_size = (1'b1 << arsize)*(arlen + 1);
                        wrap_base = araddr & ~(wrap_size - 1);
                        if(araddr % (1 << arsize) != 0)
                            begin
                                reg_araddr = ((araddr>>arsize)<<arsize);
                            end
                    end
                  else
                      begin
                        reg_araddr = araddr;
                      end
                  next_state = read_data_ch;
                end
            end
                 
          //write data operation
          write_data_ch:
            begin
              if(wvalid && wready)
                begin
                    if(burst_type == fixed)
                        begin
                            fifo_wdata = wdata;
                        end
                    else if(burst_type == incr)
                        begin   
                          ram_wdata = wdata;
                        end
                     else if(burst_type == wrap)
                        begin
                           ram_wdata = wdata; 
                        end 
                if(wlast)
                    begin
                      next_state = write_resp_ch;
                    end
                end
            end
          
          //write response channel
          write_resp_ch:
            begin
              bresp = okay;
              if (bvalid && bready)
                begin
                  next_state = idle;
                end
            end
            
          //read data channel  
          read_data_ch:
            begin
              if(rready && rvalid)
                begin
                    if(burst_type == fixed)
                        begin
                            rdata = fifo_rdata;
                        end
                    else if(burst_type == incr)
                        begin
                            rdata = ram_rdata;
                        end
                    else if(burst_type == wrap)
                       begin
                            rdata = ram_rdata;
                       end
                    if (rlast)
                        begin
                            rresp = okay;
                            next_state = idle;
                        end 
                end
              end
            endcase
          end
endmodule