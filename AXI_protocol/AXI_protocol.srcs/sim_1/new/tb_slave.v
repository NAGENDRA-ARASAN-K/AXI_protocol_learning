module tb_slave;

  reg clk = 0;
  reg reset = 1;

  // Write
  reg [31:0] awaddr;
  reg [3:0]  awlen;
  reg [2:0]  awsize;
  reg [1:0]  awburst;
  reg awvalid;
  wire awready;

  reg [31:0] wdata;
  reg wvalid;
  reg wlast;
  wire wready;

  wire [1:0] bresp;
  wire bvalid;
  reg bready;

  // Read
  reg [31:0] araddr;
  reg [3:0]  arlen;
  reg [2:0]  arsize;
  reg [1:0]  arburst;
  reg arvalid;
  wire arready;

  wire [31:0] rdata;
  wire [1:0] rresp;
  wire rlast;
  wire rvalid;
  reg rready;

slave dut(
  .clk(clk),
  .reset(reset),

  .awaddr(awaddr),
  .awlen(awlen),
  .awsize(awsize),
  .awburst(awburst),
  .awvalid(awvalid),
  .awready(awready),

  .wdata(wdata),
  .wvalid(wvalid),
  .wlast(wlast),
  .wready(wready),

  .bresp(bresp),
  .bvalid(bvalid),
  .bready(bready),

  .araddr(araddr),
  .arlen(arlen),
  .arsize(arsize),
  .arburst(arburst),
  .arvalid(arvalid),
  .arready(arready),

  .rdata(rdata),
  .rresp(rresp),
  .rlast(rlast),
  .rvalid(rvalid),
  .rready(rready)
);


  always #5 clk = ~clk;

  initial begin
    // Reset
    #20 reset = 0;

    // ---------------- WRITE ----------------
    @(posedge clk);
    awaddr  = 32'd10;
    awlen   = 5;          // 6 beats
    awsize  = 3;          // 4 bytes
    awburst = 2'b01;      // INCR
    awvalid = 1;

    wait(awready);
    @(posedge clk);
    awaddr  = 32'd0;
    awlen   = 0;          // 4 beats
    awsize  = 0;          // 4 bytes
    awburst = 2'b00;      // INCR
    awvalid = 0;
    
    #15
    @(posedge clk);
    // Send 4 data beats
    wvalid = 1;
    wdata  = $random;
    @(posedge clk);
    wvalid = 0;
    
    #27
    @(posedge clk);
    wvalid = 1;
    wdata  = $random;
    @(posedge clk);
    wvalid = 0;
    
    #17
    @(posedge clk);
    wvalid = 1;
    wdata  = $random;
    @(posedge clk);
    wvalid = 0;
    
    #9
    @(posedge clk);    
    wvalid = 1;
    wdata  = $random;
    wlast = 1;   
    @(posedge clk);
    wvalid = 0;
    wlast  = 0;

    // Response
    wait(bvalid);
    bready = 1;
    @(posedge clk);
    bready = 0;

    // ---------------- READ ----------------
    @(posedge clk);
    araddr  = 32'd10;
    arlen   = 2;          // 4 beats
    arsize  = 2;
    arburst = 2'b01;
    arvalid = 1;
    

    wait(arready);
    @(posedge clk);
    araddr  = 32'd0;
    arlen   = 0;          // 4 beats
    arsize  = 0;
    arburst = 2'b0;
    arvalid = 0;
    rready = 1;

    wait(rlast);
    @(posedge clk);
    rready = 0;

    #50 $finish;
  end
endmodule
